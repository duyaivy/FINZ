package com.finz.identity;

import static org.assertj.core.api.Assertions.*;
import java.net.URI;
import java.net.http.*;
import java.time.Instant;
import java.util.*;
import java.util.concurrent.*;
import java.util.regex.Pattern;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mail.*;
import org.springframework.mail.javamail.JavaMailSenderImpl;
import org.springframework.test.context.ActiveProfiles;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

@SpringBootTest(webEnvironment=SpringBootTest.WebEnvironment.RANDOM_PORT)
@ActiveProfiles("test")
@Import({AuthIntegrationTests.MailConfig.class, AuthIntegrationTests.AuthorizationProbe.class, AuthIntegrationTests.GuardedData.class})
class AuthIntegrationTests {
    @LocalServerPort int port;
    @Autowired JdbcTemplate jdbc;
    @Autowired com.finz.identity.internal.IdentityService service;
    @Autowired CapturingMail mail;
    @Autowired org.springframework.security.oauth2.jwt.JwtEncoder jwtEncoder;
    final HttpClient http = HttpClient.newHttpClient();
    final JsonMapper json = JsonMapper.builder().build();
    static final String PASSWORD = "a-long-test-password!";

    @TestConfiguration static class MailConfig {
        @Bean @Primary CapturingMail testMail() { return new CapturingMail(); }
    }
    static class CapturingMail extends JavaMailSenderImpl {
        final List<SimpleMailMessage> messages = new CopyOnWriteArrayList<>();
        volatile boolean fail;
        @Override public void send(SimpleMailMessage... messages) {
            if (fail) throw new MailSendException("simulated external SMTP outage");
            this.messages.addAll(Arrays.asList(messages));
        }
    }
    record Reply(int status, JsonNode body, HttpHeaders headers) {}
    Reply request(String method, String path, Object data, String bearer) throws Exception {
        var b=HttpRequest.newBuilder(URI.create("http://localhost:"+port+path));
        if (bearer!=null) b.header("Authorization","Bearer "+bearer);
        b.header("Content-Type","application/json");
        b.method(method, data==null ? HttpRequest.BodyPublishers.noBody() : HttpRequest.BodyPublishers.ofString(json.writeValueAsString(data)));
        var r=http.send(b.build(),HttpResponse.BodyHandlers.ofString());
        return new Reply(r.statusCode(),r.body().isEmpty()?json.createObjectNode():json.readTree(r.body()),r.headers());
    }
    Reply post(String path,Object body) throws Exception { return request("POST","/api/auth/"+path,body,null); }
    void register(String email) throws Exception {
        assertThat(post("register",Map.of("email",email,"password",PASSWORD,"displayName","Learner")).status()).isEqualTo(202);
    }
    String verificationToken() {
        var match=Pattern.compile("[A-Za-z0-9_-]{43}").matcher(mail.messages.getLast().getText());
        assertThat(match.find()).isTrue(); return match.group();
    }
    Reply verify(String token) throws Exception { return post("verify-email",Map.of("token",token,"password",PASSWORD)); }
    void verified(String email) throws Exception {
        register(email);
        assertThat(verify(verificationToken()).status()).isEqualTo(204);
    }
    Reply login(String email) throws Exception { return post("login",Map.of("email",email,"password",PASSWORD)); }
    String field(Reply r,String name) { return r.body().path(name).asText(); }
    @BeforeEach void clean() {
        jdbc.execute("TRUNCATE users CASCADE"); mail.messages.clear(); mail.fail=false;
    }

    @Test void registrationUsesTransactionalRepositoryProxy() {
        service.register(new com.finz.identity.api.AuthDtos.Register("diag@example.com",PASSWORD,"Learner"));
    }
    @Test void registersNormalizesHashesAndDoesNotEnumerate() throws Exception {
        register("  Student@Example.com  ");
        var user=jdbc.queryForMap("select * from users");
        assertThat(user.get("email")).isEqualTo("student@example.com");
        assertThat(user.get("role").toString()).isEqualTo("user");
        assertThat(user.get("email_verified_at")).isNull();
        assertThat(user.get("password_hash").toString()).startsWith("$2").doesNotContain(PASSWORD);
        var duplicate=post("register",Map.of("email","student@example.com","password",PASSWORD,"displayName","Another"));
        var absent=post("resend-verification",Map.of("email","absent@example.com"));
        assertThat(duplicate.status()).isEqualTo(202); assertThat(absent.status()).isEqualTo(202);
        assertThat(duplicate.body()).isEqualTo(absent.body());
        assertThat(jdbc.queryForObject("select count(*) from users",Integer.class)).isEqualTo(1);
        assertThat(jdbc.queryForObject("select token_hash from auth_challenges",String.class)).doesNotContain(verificationToken());
    }
    @Test void rejectsInvalidInputAndInjectedRoleOrStatus() throws Exception {
        for(var data:List.of(
            Map.of("email","broken","password",PASSWORD,"displayName","Learner"),
            Map.of("email","a@example.com","password","short","displayName","Learner"),
            Map.of("email","a@example.com","password",PASSWORD,"displayName","  "),
            Map.of("email","a@example.com","password","😀".repeat(30),"displayName","Learner"),
            Map.of("email","a@example.com","password",PASSWORD,"displayName","Learner","role","admin"),
            Map.of("email","a@example.com","password",PASSWORD,"displayName","Learner","status","active"))) {
            var r=post("register",data); assertThat(r.status()).isEqualTo(400);
            assertThat(r.body().path("code").asText()).isEqualTo("INVALID_REQUEST");
            assertThat(r.body().toString()).doesNotContain(PASSWORD,"Exception","stackTrace");
        }
    }
    @Test void preregistrationCannotBeActivatedWithoutOwnersPassword() throws Exception {
        register("owner@example.com");
        assertThat(post("register",Map.of("email","owner@example.com","password","owner-chosen-password!","displayName","Owner")).status()).isEqualTo(202);
        jdbc.update("update auth_challenges set created_at=now()-interval '2 minutes'");
        assertThat(post("resend-verification",Map.of("email","owner@example.com")).status()).isEqualTo(202);
        var activation=post("verify-email",Map.of("token",verificationToken()));
        assertThat(login("owner@example.com").status()).isEqualTo(401);
        assertThat(activation.status()).isEqualTo(400);
        assertThat(jdbc.queryForObject("select email_verified_at is null from users",Boolean.class)).isTrue();
    }

    @Test void emailOwnerSetsFinalPasswordAfterPreregistrationAndResend() throws Exception {
        register("owner@example.com");
        String ownerPassword="owner-chosen-password!";
        assertThat(post("register",Map.of("email","OWNER@example.com","password",ownerPassword,"displayName","Owner")).status()).isEqualTo(202);
        jdbc.update("update auth_challenges set created_at=now()-interval '2 minutes'");
        assertThat(post("resend-verification",Map.of("email","owner@example.com")).status()).isEqualTo(202);
        assertThat(post("verify-email",Map.of("token",verificationToken(),"password",ownerPassword)).status()).isEqualTo(204);
        assertThat(login("owner@example.com").status()).isEqualTo(401);
        assertThat(post("login",Map.of("email","owner@example.com","password",ownerPassword)).status()).isEqualTo(200);
        assertThat(jdbc.queryForObject("select count(*) from auth_challenges where consumed_at is null",Integer.class)).isZero();
    }

    @Test void invalidVerificationPasswordDoesNotConsumeChallengeOrActivateAccount() throws Exception {
        register("owner@example.com");var token=verificationToken();
        for(var body:List.of(Map.of("token",token),Map.of("token",token,"password","short"),
                Map.of("token",token,"password","            "),Map.of("token",token,"password","😀".repeat(30)))) {
            var r=post("verify-email",body);
            assertThat(r.status()).isEqualTo(400);
            assertThat(r.body().path("code").asText()).isEqualTo("INVALID_REQUEST");
        }
        assertThat(jdbc.queryForObject("select consumed_at is null from auth_challenges",Boolean.class)).isTrue();
        assertThat(jdbc.queryForObject("select email_verified_at is null from users",Boolean.class)).isTrue();
        assertThat(post("verify-email",Map.of("token",token,"password",PASSWORD)).status()).isEqualTo(204);
    }

    @Test void verifiedAccountCredentialsCannotBeReplacedByRegistrationOrChallengeReplay() throws Exception {
        verified("owner@example.com");var token=verificationToken();
        String originalHash=jdbc.queryForObject("select password_hash from users",String.class);
        String replacement="untrusted-replacement-password";
        assertThat(post("register",Map.of("email","owner@example.com","password",replacement,"displayName","Another")).status()).isEqualTo(202);
        assertThat(post("resend-verification",Map.of("email","owner@example.com")).status()).isEqualTo(202);
        assertThat(post("verify-email",Map.of("token",token,"password",replacement)).status()).isEqualTo(400);
        assertThat(jdbc.queryForObject("select password_hash from users",String.class)).isEqualTo(originalHash);
        assertThat(mail.messages).hasSize(1);
        assertThat(login("owner@example.com").status()).isEqualTo(200);
        assertThat(post("login",Map.of("email","owner@example.com","password",replacement)).status()).isEqualTo(401);
    }

    @Test void concurrentVerificationCommitsOnlyOneOwnersPassword() throws Exception {
        register("owner@example.com");var token=verificationToken();
        String firstPassword="first-owner-chosen-password";
        String secondPassword="second-owner-chosen-password";
        var gate=new CountDownLatch(1);
        try(var pool=Executors.newFixedThreadPool(2)) {
            var first=pool.submit(()->{gate.await();return post("verify-email",Map.of("token",token,"password",firstPassword));});
            var second=pool.submit(()->{gate.await();return post("verify-email",Map.of("token",token,"password",secondPassword));});
            gate.countDown();var a=first.get();var b=second.get();
            assertThat(List.of(a.status(),b.status())).containsExactlyInAnyOrder(204,400);
            String accepted=a.status()==204?firstPassword:secondPassword;
            String rejected=a.status()==204?secondPassword:firstPassword;
            assertThat(post("login",Map.of("email","owner@example.com","password",accepted)).status()).isEqualTo(200);
            assertThat(post("login",Map.of("email","owner@example.com","password",rejected)).status()).isEqualTo(401);
            assertThat(login("owner@example.com").status()).isEqualTo(401);
        }
    }

    @Test void verificationIsExpiringAndOneUse() throws Exception {
        register("a@example.com"); var token=verificationToken();
        assertThat(verify(token).status()).isEqualTo(204);
        assertThat(verify(token).status()).isEqualTo(400);
        assertThat(jdbc.queryForObject("select email_verified_at is not null from users",Boolean.class)).isTrue();
        register("b@example.com"); token=verificationToken();
        jdbc.update("update auth_challenges set created_at=now()-interval '2 hours', expires_at=now()-interval '1 hour' where consumed_at is null");
        assertThat(verify(token).status()).isEqualTo(400);
        assertThat(verify("invalid").status()).isEqualTo(400);
    }
    @Test void resendIsLimitedAndInvalidatesPreviousChallenge() throws Exception {
        register("a@example.com"); var old=verificationToken();
        assertThat(post("resend-verification",Map.of("email","a@example.com")).status()).isEqualTo(202);
        assertThat(mail.messages).hasSize(1);
        jdbc.update("update auth_challenges set created_at=now()-interval '2 minutes'");
        post("resend-verification",Map.of("email","A@example.com")); var current=verificationToken();
        assertThat(mail.messages).hasSize(2);
        assertThat(verify(old).status()).isEqualTo(400);
        assertThat(verify(current).status()).isEqualTo(204);
    }
    @Test void capsResendAtFiveMessagesPerHour() throws Exception {
        register("a@example.com");
        for(int i=0;i<6;i++) {
            jdbc.update("update auth_challenges set created_at=now()-interval '2 minutes'");
            post("resend-verification",Map.of("email","a@example.com"));
        }
        assertThat(mail.messages).hasSize(5);
    }
    @Test void smtpFailureRollsBackWithoutRevealingAccountEligibility() throws Exception {
        mail.fail=true;
        var r=post("register",Map.of("email","a@example.com","password",PASSWORD,"displayName","Learner"));
        assertThat(r.status()).isEqualTo(202);
        assertThat(r.body().toString()).doesNotContain("SMTP",PASSWORD,"Exception");
        assertThat(jdbc.queryForObject("select count(*) from users",Integer.class)).isZero();
        mail.fail=false;register("a@example.com");
        assertThat(jdbc.queryForObject("select count(*) from users",Integer.class)).isEqualTo(1);
    }
    @Test void smtpFailureDuringResendKeepsPreviousChallengeUsable() throws Exception {
        register("a@example.com");var old=verificationToken();
        jdbc.update("update auth_challenges set created_at=now()-interval '2 minutes'");
        mail.fail=true;
        assertThat(post("resend-verification",Map.of("email","a@example.com")).status()).isEqualTo(202);
        assertThat(verify(old).status()).isEqualTo(204);
    }
    @Test void concurrentRegistrationCreatesOneAccount() throws Exception {
        try(var pool=Executors.newFixedThreadPool(2)) {
            var tasks=pool.invokeAll(List.of(() -> post("register",Map.of("email","a@example.com","password",PASSWORD,"displayName","Learner")), () -> post("register",Map.of("email","A@example.com","password",PASSWORD,"displayName","Learner"))));
            for(var t:tasks) assertThat(((Reply)t.get()).status()).isEqualTo(202);
        }
        assertThat(jdbc.queryForObject("select count(*) from users",Integer.class)).isEqualTo(1);
    }
    @Test void loginIsGenericForBadPasswordAbsentUnverifiedAndBlocked() throws Exception {
        register("a@example.com"); var absent=login("absent@example.com");
        assertThat(absent.status()).isEqualTo(401); assertThat(login("a@example.com").body()).isEqualTo(absent.body());
        verify(verificationToken());
        assertThat(post("login",Map.of("email","a@example.com","password","wrong")).body()).isEqualTo(absent.body());
        for(String status:List.of("suspended","disabled")) {
            jdbc.update("update users set status=?::user_status",status);
            assertThat(login("a@example.com").body()).isEqualTo(absent.body());
        }
    }
    @Test void loginAccessRotationAndLogout() throws Exception {
        verified("a@example.com"); var r=login("A@example.com");
        assertThat(r.status()).isEqualTo(200);
        assertThat(field(r,"tokenType")).isEqualTo("Bearer");
        assertThat(r.headers().firstValue("Cache-Control").orElse("")).contains("no-store");
        var access=field(r,"accessToken"); var refresh=field(r,"refreshToken");
        assertThat(request("GET","/api/auth/me",null,access).body().path("role").asText()).isEqualTo("user");
        assertThat(jdbc.queryForObject("select refresh_token_hash from auth_sessions",String.class)).doesNotContain(refresh);
        var next=post("refresh",Map.of("refreshToken",refresh)); assertThat(next.status()).isEqualTo(200);
        assertThat(field(next,"refreshToken")).isNotEqualTo(refresh);
        assertThat(post("logout",Map.of("refreshToken",field(next,"refreshToken"))).status()).isEqualTo(204);
        assertThat(post("refresh",Map.of("refreshToken",field(next,"refreshToken"))).status()).isEqualTo(401);
        assertThat(request("GET","/api/auth/me",null,field(next,"accessToken")).status()).isEqualTo(401);
    }
    @Test void replayRevokesTheWholeFamilyEvenAfterSeveralRotations() throws Exception {
        verified("a@example.com"); var first=login("a@example.com");
        var second=post("refresh",Map.of("refreshToken",field(first,"refreshToken")));
        var third=post("refresh",Map.of("refreshToken",field(second,"refreshToken")));
        assertThat(post("refresh",Map.of("refreshToken",field(first,"refreshToken"))).status()).isEqualTo(401);
        assertThat(post("refresh",Map.of("refreshToken",field(third,"refreshToken"))).status()).isEqualTo(401);
        assertThat(jdbc.queryForObject("select count(*) from auth_sessions where revoked_at is null",Integer.class)).isZero();
    }
    @Test void concurrentRefreshCannotCreateTwoValidSuccessors() throws Exception {
        verified("a@example.com"); var first=login("a@example.com");
        var gate=new CountDownLatch(1);
        try(var pool=Executors.newFixedThreadPool(2)) {
            Callable<Reply> task=()->{gate.await();return post("refresh",Map.of("refreshToken",field(first,"refreshToken")));};
            var a=pool.submit(task);var b=pool.submit(task);gate.countDown();
            assertThat(List.of(a.get().status(),b.get().status())).containsExactlyInAnyOrder(200,401);
        }
        assertThat(jdbc.queryForObject("select count(*) from auth_sessions where revoked_at is null",Integer.class)).isZero();
    }
    @Test void rejectsExpiredRefreshAndInvalidOrExpiredBearer() throws Exception {
        verified("a@example.com");var r=login("a@example.com");
        jdbc.update("update auth_sessions set created_at=now()-interval '2 days',expires_at=now()-interval '1 day'");
        assertThat(post("refresh",Map.of("refreshToken",field(r,"refreshToken"))).status()).isEqualTo(401);
        assertThat(request("GET","/api/auth/me",null,field(r,"accessToken")).status()).isEqualTo(401);
        assertThat(request("GET","/api/auth/me",null,"invalid.jwt.value").status()).isEqualTo(401);
        assertThat(post("refresh",Map.of("refreshToken","invalid")).status()).isEqualTo(401);
        assertThat(request("GET","/api/auth/me",null,null).status()).isEqualTo(401);
    }
    @Test void rejectsExpiredWrongAudienceWrongIssuerAndTamperedJwt() throws Exception {
        verified("a@example.com");var r=login("a@example.com");
        var payload=json.readTree(Base64.getUrlDecoder().decode(field(r,"accessToken").split("\\.")[1]));
        for(String kind:List.of("expired","audience","issuer")) {
            var claims=org.springframework.security.oauth2.jwt.JwtClaimsSet.builder()
                .issuer(kind.equals("issuer")?"other":"finz-api").subject(payload.path("sub").asText())
                .audience(List.of(kind.equals("audience")?"other":"finz-clients"))
                .issuedAt(Instant.now().minusSeconds(120)).expiresAt(kind.equals("expired")?Instant.now().minusSeconds(60):Instant.now().plusSeconds(600))
                .claim("sid",payload.path("sid").asText()).claim("ver",0).claim("role","user").build();
            var header=org.springframework.security.oauth2.jwt.JwsHeader.with(org.springframework.security.oauth2.jose.jws.MacAlgorithm.HS256).build();
            var token=jwtEncoder.encode(org.springframework.security.oauth2.jwt.JwtEncoderParameters.from(header,claims)).getTokenValue();
            assertThat(request("GET","/api/auth/me",null,token).status()).isEqualTo(401);
        }
        var parts=field(r,"accessToken").split("\\.");
        parts[1]=Base64.getUrlEncoder().withoutPadding().encodeToString("{\"sub\":\"tampered\"}".getBytes(java.nio.charset.StandardCharsets.UTF_8));
        assertThat(request("GET","/api/auth/me",null,String.join(".",parts)).status()).isEqualTo(401);
    }
    @Test void adminCanUseAdminRoutesWithoutGrantingUserAdminAccess() throws Exception {
        verified("a@example.com");jdbc.update("update users set role='admin'");
        var r=login("a@example.com");
        assertThat(request("GET","/api/auth/me",null,field(r,"accessToken")).body().path("role").asText()).isEqualTo("admin");
        assertThat(request("GET","/api/admin/not-implemented",null,field(r,"accessToken")).status()).isEqualTo(404);
    }
    @Test void accountSuspensionAndAuthVersionInvalidateAccess() throws Exception {
        verified("a@example.com");var r=login("a@example.com");
        jdbc.update("update users set auth_version=auth_version+1");
        assertThat(request("GET","/api/auth/me",null,field(r,"accessToken")).status()).isEqualTo(401);
        r=login("a@example.com"); jdbc.update("update users set status='suspended'");
        assertThat(request("GET","/api/auth/me",null,field(r,"accessToken")).status()).isEqualTo(401);
        assertThat(post("refresh",Map.of("refreshToken",field(r,"refreshToken"))).status()).isEqualTo(401);
    }
    @Test void keepsHealthPublicAndRequiresAdminOnAdminRoutes() throws Exception {
        assertThat(request("GET","/api/health",null,null).status()).isEqualTo(200);
        assertThat(request("GET","/actuator/health",null,null).status()).isEqualTo(200);
        assertThat(request("GET","/api/identity/health",null,null).status()).isEqualTo(200);
        verified("a@example.com");var r=login("a@example.com");
        assertThat(request("GET","/api/admin/not-implemented",null,field(r,"accessToken")).status()).isEqualTo(403);
    }
    @TestConfiguration
    static class AuthorizationProbe {
        @Bean ProbeController authorizationProbe(GuardedData service) { return new ProbeController(service); }
    }
    static class GuardedData {
        @org.springframework.security.access.prepost.PreAuthorize("hasAuthority('ROLE_admin')")
        public Map<String,String> admin() { return Map.of("result","admin content"); }
        @org.springframework.security.access.prepost.PreAuthorize("@ownership.isOwner(#ownerId)")
        public Map<String,UUID> privateData(UUID ownerId) { return Map.of("ownerId",ownerId); }
    }
    @org.springframework.boot.test.context.TestComponent
    @org.springframework.web.bind.annotation.RestController
    static class ProbeController {
        private final GuardedData service;
        ProbeController(GuardedData service) { this.service=service; }
        @org.springframework.web.bind.annotation.GetMapping("/api/authorization-probe/admin")
        Map<String,String> admin() { return service.admin(); }
        @org.springframework.web.bind.annotation.GetMapping("/api/authorization-probe/private/{ownerId}")
        Map<String,UUID> privateData(@org.springframework.web.bind.annotation.PathVariable UUID ownerId) { return service.privateData(ownerId); }
    }
    @Test void methodAuthorizationRejectsIdorAndAdminPrivateDataBypass() throws Exception {
        verified("owner@example.com");var owner=login("owner@example.com");String ownerToken=field(owner,"accessToken");
        UUID ownerId=jdbc.queryForObject("select id from users where email='owner@example.com'",UUID.class);
        String path="/api/authorization-probe/private/"+ownerId;
        assertThat(request("GET",path,null,null).status()).isEqualTo(401);
        assertThat(request("GET",path,null,ownerToken).status()).isEqualTo(200);
        assertThat(request("GET","/api/authorization-probe/admin",null,ownerToken).status()).isEqualTo(403);
        verified("other@example.com");String otherToken=field(login("other@example.com"),"accessToken");
        assertThat(request("GET",path,null,otherToken).status()).isEqualTo(403);
        jdbc.update("update users set role='admin' where email='other@example.com'");
        String adminToken=field(login("other@example.com"),"accessToken");
        assertThat(request("GET","/api/authorization-probe/admin",null,adminToken).status()).isEqualTo(200);
        assertThat(request("GET",path,null,adminToken).status()).isEqualTo(403);
        assertThat(request("GET","/api/auth/me",null,otherToken).status()).isEqualTo(401);
    }
    @Test void corsPreflightAllowsOnlyConfiguredOriginsWithoutCredentials() throws Exception {
        for(String origin:List.of("http://localhost:5173","https://untrusted.example")) {
            var r=http.send(HttpRequest.newBuilder(URI.create("http://localhost:"+port+"/api/auth/me"))
                .header("Origin",origin).header("Access-Control-Request-Method","GET")
                .header("Access-Control-Request-Headers","authorization,x-correlation-id").method("OPTIONS",HttpRequest.BodyPublishers.noBody()).build(),HttpResponse.BodyHandlers.ofString());
            assertThat(r.statusCode()).isEqualTo(origin.contains("untrusted")?403:200);
            if(r.statusCode()==200) assertThat(r.headers().firstValue("Access-Control-Allow-Origin")).contains(origin);
            else assertThat(r.headers().firstValue("Access-Control-Allow-Origin")).isEmpty();
            assertThat(r.headers().firstValue("Access-Control-Allow-Credentials")).isEmpty();
        }
    }
    @Test void disabledAccountsAndRevokedSessionsCannotAccessMethods() throws Exception {
        verified("a@example.com");var first=login("a@example.com");var second=login("a@example.com");
        assertThat(post("logout",Map.of("refreshToken",field(first,"refreshToken"))).status()).isEqualTo(204);
        assertThat(request("GET","/api/auth/me",null,field(first,"accessToken")).status()).isEqualTo(401);
        assertThat(request("GET","/api/auth/me",null,field(second,"accessToken")).status()).isEqualTo(200);
        jdbc.update("update users set status='disabled'");
        assertThat(request("GET","/api/auth/me",null,field(second,"accessToken")).status()).isEqualTo(401);
        assertThat(post("refresh",Map.of("refreshToken",field(second,"refreshToken"))).status()).isEqualTo(401);
    }
}
