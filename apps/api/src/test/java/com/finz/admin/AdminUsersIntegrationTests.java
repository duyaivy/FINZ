package com.finz.admin;

import static org.assertj.core.api.Assertions.*;
import java.net.URI;
import java.net.http.*;
import java.util.*;
import java.util.concurrent.*;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

@SpringBootTest(webEnvironment=SpringBootTest.WebEnvironment.RANDOM_PORT)
@ActiveProfiles("test")
class AdminUsersIntegrationTests {
    @LocalServerPort int port;
    @Autowired JdbcTemplate jdbc;
    @Autowired PasswordEncoder passwords;
    @Autowired javax.sql.DataSource dataSource;
    final HttpClient http=HttpClient.newHttpClient();
    final JsonMapper json=JsonMapper.builder().build();
    static final String PASSWORD="a-long-test-password!";
    String passwordHash;
    record Reply(int status,JsonNode body,HttpHeaders headers) {}
    record Account(UUID id,String access,String refresh) {}
    @BeforeEach void clean() {jdbc.execute("truncate users cascade");passwordHash=passwords.encode(PASSWORD);}
    Reply request(String method,String path,Object body,String bearer) throws Exception {
        var b=HttpRequest.newBuilder(URI.create("http://localhost:"+port+path)).header("Content-Type","application/json");
        if(bearer!=null)b.header("Authorization","Bearer "+bearer);
        b.method(method,body==null?HttpRequest.BodyPublishers.noBody():HttpRequest.BodyPublishers.ofString(json.writeValueAsString(body)));
        var r=http.send(b.build(),HttpResponse.BodyHandlers.ofString());
        return new Reply(r.statusCode(),r.body().isEmpty()?json.createObjectNode():json.readTree(r.body()),r.headers());
    }
    Account account(String email,String role) throws Exception {
        UUID id=UUID.randomUUID();
        jdbc.update("insert into users(id,email,password_hash,display_name,role,email_verified_at) values (?,?,?,?,?::user_role,now())",id,email,passwordHash,"Learner",role);
        var login=request("POST","/api/auth/login",Map.of("email",email,"password",PASSWORD),null);
        assertThat(login.status()).isEqualTo(200);
        return new Account(id,login.body().path("accessToken").asText(),login.body().path("refreshToken").asText());
    }
    Reply change(Account actor,UUID target,String status) throws Exception {
        return request("PATCH","/api/v1/admin/users/"+target+"/status",Map.of("status",status),actor.access());
    }
    @Test void listsSearchesFiltersAndPagesMinimalDtos() throws Exception {
        var admin=account("admin@example.com","admin");
        var first=account("alpha@example.com","user");
        account("beta@example.com","user");
        jdbc.update("update users set status='suspended',default_monthly_budget=900000 where id=?",first.id());
        var r=request("GET","/api/v1/admin/users?role=user&size=1&page=0",null,admin.access());
        assertThat(r.status()).isEqualTo(200);
        assertThat(r.body().path("items").size()).isEqualTo(1);
        assertThat(r.body().path("totalElements").asInt()).isEqualTo(2);
        assertThat(r.body().path("totalPages").asInt()).isEqualTo(2);
        assertThat(r.body().path("items").get(0).path("id").asText()).isEqualTo(first.id().toString());
        var names=new ArrayList<String>();r.body().path("items").get(0).propertyNames().forEach(names::add);
        assertThat(names).containsExactlyInAnyOrder("id","email","displayName","role","status");
        assertThat(r.headers().firstValue("Cache-Control").orElse("")).contains("no-store");
        var next=request("GET","/api/v1/admin/users?role=user&size=1&page=1",null,admin.access());
        assertThat(next.body().path("items").get(0).path("email").asText()).isEqualTo("beta@example.com");
        assertThat(request("GET","/api/v1/admin/users?role=user&size=1&page=2",null,admin.access()).body().path("items").isEmpty()).isTrue();
        var filtered=request("GET","/api/v1/admin/users?q=ALPHA&status=suspended&role=user",null,admin.access());
        assertThat(filtered.body().path("totalElements").asInt()).isEqualTo(1);
        assertThat(request("GET","/api/v1/admin/users?q=%25",null,admin.access()).body().path("totalElements").asInt()).isZero();
        assertThat(request("GET","/api/v1/admin/users?q=%27%20OR%201%3D1--",null,admin.access()).body().path("totalElements").asInt()).isZero();
    }
    @Test void userCannotListOrChangeOwnOrAnotherAccount() throws Exception {
        var user=account("user@example.com","user");var other=account("other@example.com","user");
        assertThat(request("GET","/api/v1/admin/users",null,null).status()).isEqualTo(401);
        assertThat(request("GET","/api/v1/admin/users",null,user.access()).status()).isEqualTo(403);
        assertThat(change(user,user.id(),"suspended").status()).isEqualTo(403);
        assertThat(change(user,other.id(),"suspended").status()).isEqualTo(403);
        assertThat(jdbc.queryForObject("select count(*) from admin_audit_logs",Integer.class)).isZero();
    }
    @Test void suspensionAuditsAndRevokesAllSessionsPermanentlyAcrossUnlock() throws Exception {
        var admin=account("admin@example.com","admin");var target=account("user@example.com","user");
        var second=request("POST","/api/auth/login",Map.of("email","user@example.com","password",PASSWORD),null);
        assertThat(change(admin,target.id(),"suspended").status()).isEqualTo(200);
        assertThat(request("GET","/api/auth/me",null,target.access()).status()).isEqualTo(401);
        assertThat(request("GET","/api/auth/me",null,second.body().path("accessToken").asText()).status()).isEqualTo(401);
        assertThat(jdbc.queryForObject("select count(*) from auth_sessions where user_id=? and revoked_at is null",Integer.class,target.id())).isZero();
        assertThat(request("POST","/api/auth/refresh",Map.of("refreshToken",target.refresh()),null).status()).isEqualTo(401);
        var audit=jdbc.queryForMap("select * from admin_audit_logs");
        assertThat(audit.get("admin_id")).isEqualTo(admin.id());assertThat(audit.get("entity_id")).isEqualTo(target.id());
        assertThat(audit.get("action")).isEqualTo("user.status.changed");assertThat(audit.get("entity_type")).isEqualTo("user");
        assertThat(json.readTree(audit.get("changes").toString())).isEqualTo(json.readTree("{\"before\":\"active\",\"after\":\"suspended\"}"));
        assertThat(change(admin,target.id(),"active").status()).isEqualTo(200);
        assertThat(request("GET","/api/auth/me",null,target.access()).status()).isEqualTo(401);
        assertThat(request("POST","/api/auth/refresh",Map.of("refreshToken",second.body().path("refreshToken").asText()),null).status()).isEqualTo(401);
        assertThat(request("POST","/api/auth/login",Map.of("email","user@example.com","password",PASSWORD),null).status()).isEqualTo(200);
        assertThat(jdbc.queryForObject("select auth_version from users where id=?",Integer.class,target.id())).isEqualTo(2);
        assertThat(jdbc.queryForObject("select count(*) from admin_audit_logs",Integer.class)).isEqualTo(2);
    }
    @Test void validatesQueriesPayloadAndStateWithoutAuditOrImpersonation() throws Exception {
        var admin=account("admin@example.com","admin");var target=account("user@example.com","user");
        for(String query:List.of("page=-1","size=0","size=101","page=2147483648","role=owner","status=deleted","q="+"a".repeat(101)))
            assertThat(request("GET","/api/v1/admin/users?"+query,null,admin.access()).status()).as(query).isEqualTo(400);
        assertThat(change(admin,target.id(),"active").status()).isEqualTo(409);
        assertThat(change(admin,target.id(),"disabled").status()).isEqualTo(400);
        assertThat(change(admin,target.id(),"bogus").status()).isEqualTo(400);
        assertThat(change(admin,UUID.randomUUID(),"suspended").status()).isEqualTo(404);
        for(Object body:List.of(Map.of(),Map.of("status","suspended","adminId",target.id()),Map.of("status","suspended","role","admin")))
            assertThat(request("PATCH","/api/v1/admin/users/"+target.id()+"/status",body,admin.access()).status()).isEqualTo(400);
        jdbc.update("update users set status='disabled' where id=?",target.id());
        assertThat(change(admin,target.id(),"active").status()).isEqualTo(409);
        assertThat(jdbc.queryForObject("select count(*) from admin_audit_logs",Integer.class)).isZero();
    }
    @Test void protectsLastUsableAdminIncludingUnverifiedFallback() throws Exception {
        var admin=account("admin@example.com","admin");
        assertThat(change(admin,admin.id(),"suspended").status()).isEqualTo(409);
        var other=account("unverified@example.com","admin");
        jdbc.update("update users set email_verified_at=null where id=?",other.id());
        assertThat(change(admin,admin.id(),"suspended").status()).isEqualTo(409);
        assertThat(jdbc.queryForObject("select count(*) from admin_audit_logs",Integer.class)).isZero();
    }
    @Test void concurrentAdminSuspensionsLeaveOneUsableAdministrator() throws Exception {
        var a=account("a@example.com","admin");var b=account("b@example.com","admin");
        try(var pool=Executors.newFixedThreadPool(2)) {
            var ready=new CountDownLatch(2);var go=new CountDownLatch(1);
            var x=pool.submit(()->{ready.countDown();go.await();return change(a,a.id(),"suspended");});
            var y=pool.submit(()->{ready.countDown();go.await();return change(b,b.id(),"suspended");});
            assertThat(ready.await(5,TimeUnit.SECONDS)).isTrue();go.countDown();
            assertThat(List.of(x.get(10,TimeUnit.SECONDS).status(),y.get(10,TimeUnit.SECONDS).status())).containsExactlyInAnyOrder(200,409);
        }
        assertThat(jdbc.queryForObject("select count(*) from users where role='admin' and status='active' and email_verified_at is not null",Integer.class)).isEqualTo(1);
        assertThat(jdbc.queryForObject("select count(*) from admin_audit_logs",Integer.class)).isEqualTo(1);
    }
    @Test void waitingMutationRechecksRevokedActorSession() throws Exception {
        var admin=account("admin@example.com","admin");var target=account("user@example.com","user");
        try(var connection=dataSource.getConnection();var pool=Executors.newSingleThreadExecutor()) {
            connection.setAutoCommit(false);
            try(var statement=connection.createStatement()){statement.execute("select pg_advisory_xact_lock(270027)");}
            var pending=pool.submit(()->change(admin,target.id(),"suspended"));
            long deadline=System.nanoTime()+TimeUnit.SECONDS.toNanos(5);
            while(jdbc.queryForObject("select count(*) from pg_stat_activity where wait_event='advisory'",Integer.class)==0 && System.nanoTime()<deadline)
                Thread.sleep(10);
            assertThat(jdbc.queryForObject("select count(*) from pg_stat_activity where wait_event='advisory'",Integer.class)).isGreaterThan(0);
            jdbc.update("update auth_sessions set revoked_at=now(),revocation_reason='logout' where user_id=?",admin.id());
            connection.commit();
            assertThat(pending.get(10,TimeUnit.SECONDS).status()).isEqualTo(403);
            assertThat(jdbc.queryForObject("select status::text from users where id=?",String.class,target.id())).isEqualTo("active");
            assertThat(jdbc.queryForObject("select count(*) from admin_audit_logs",Integer.class)).isZero();
        }
    }
    @Test void auditFailureRollsBackStatusAndRevocation() throws Exception {
        var admin=account("admin@example.com","admin");var target=account("user@example.com","user");
        jdbc.execute("alter table admin_audit_logs add constraint issue27_reject_audit check (action <> 'user.status.changed')");
        try {
            assertThat(change(admin,target.id(),"suspended").status()).isEqualTo(409);
            assertThat(jdbc.queryForObject("select status::text from users where id=?",String.class,target.id())).isEqualTo("active");
            assertThat(jdbc.queryForObject("select auth_version from users where id=?",Integer.class,target.id())).isZero();
            assertThat(request("GET","/api/auth/me",null,target.access()).status()).isEqualTo(200);
            assertThat(jdbc.queryForObject("select count(*) from admin_audit_logs",Integer.class)).isZero();
        } finally {jdbc.execute("alter table admin_audit_logs drop constraint issue27_reject_audit");}
    }
}
