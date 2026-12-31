package com.finz.identity;

import static org.assertj.core.api.Assertions.*;
import java.net.URI;
import java.net.http.*;
import java.time.*;
import java.util.*;
import java.util.concurrent.*;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.*;
import org.springframework.test.context.ActiveProfiles;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

@SpringBootTest(webEnvironment=SpringBootTest.WebEnvironment.RANDOM_PORT)
@ActiveProfiles("test")
class OnboardingIntegrationTests {
    @LocalServerPort int port;
    @Autowired JdbcTemplate jdbc;
    @Autowired JwtEncoder encoder;
    @Autowired javax.sql.DataSource dataSource;
    final JsonMapper json = JsonMapper.builder().build();
    final HttpClient http = HttpClient.newHttpClient();
    UUID user;
    String bearer;
    record Reply(int status, JsonNode body, HttpHeaders headers) {}

    @BeforeEach void setup() {
        jdbc.execute("TRUNCATE users CASCADE");
        user = UUID.randomUUID();
        bearer = account(user, "user");
    }
    String account(UUID id, String role) {
        jdbc.update("insert into users(id,email,password_hash,display_name,role,email_verified_at) values (?,?,?, ?,?::user_role,now())",
                id, id+"@example.com", "test-only-hash", "Learner", role);
        UUID session = UUID.randomUUID();
        jdbc.update("insert into auth_sessions(id,user_id,family_id,refresh_token_hash,expires_at) values (?,?,?,?,now()+interval '1 day')",
                session,id,UUID.randomUUID(),UUID.randomUUID().toString());
        var claims = JwtClaimsSet.builder().issuer("finz-api").subject(id.toString()).audience(List.of("finz-clients"))
                .issuedAt(Instant.now()).expiresAt(Instant.now().plusSeconds(600))
                .claim("sid",session.toString()).claim("ver",0).claim("role",role).build();
        return encoder.encode(JwtEncoderParameters.from(JwsHeader.with(MacAlgorithm.HS256).build(),claims)).getTokenValue();
    }
    Reply request(String method, String path, Object data, String token) throws Exception {
        var builder = HttpRequest.newBuilder(URI.create("http://localhost:"+port+"/api/v1/me/"+path));
        if (token != null) builder.header("Authorization", "Bearer "+token);
        builder.header("Content-Type","application/json").method(method, data == null ? HttpRequest.BodyPublishers.noBody()
                : HttpRequest.BodyPublishers.ofString(json.writeValueAsString(data)));
        var response = http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
        return new Reply(response.statusCode(),json.readTree(response.body()),response.headers());
    }
    Reply get() throws Exception { return request("GET","learning",null,bearer); }
    Reply put(Map<String,Object> answers, long revision, boolean confirm) throws Exception {
        return request("PUT","onboarding",body(answers,revision,confirm),bearer);
    }
    Map<String,Object> body(Map<String,Object> answers,long revision,boolean confirm) {
        return new LinkedHashMap<>(Map.of("answers",answers,"revision",revision,"confirm",confirm,
                "onboardingVersion","0.5","timezone","Asia/Ho_Chi_Minh"));
    }
    Map<String,Object> answers() {
        return new LinkedHashMap<>(Map.of("Q01","C","Q02","B","Q03","A","Q04",List.of("B","A"),"Q05","B","Q06","B"));
    }
    @Test void legacyReadIsSideEffectFreeAndDistinguishesUnknownFromZero() throws Exception {
        var r = get();
        assertThat(r.status()).isEqualTo(200);
        assertThat(r.body().path("profileRevision").asLong()).isZero();
        assertThat(r.body().path("mastery").isNull()).isTrue();
        assertThat(r.body().path("evidenceFamilyCount").asInt()).isZero();
        assertThat(r.body().path("goals").size()).isZero();
        assertThat(r.body().path("preferredLessonCodes").get(0).asText()).isEqualTo("T01-B01");
        assertThat(r.body().path("featureFlags").path("simulationEnabled").asBoolean()).isFalse();
        assertThat(r.headers().firstValue("Cache-Control").orElse("")).contains("no-store");
        assertThat(get().body()).isEqualTo(r.body());
    }
    @Test void restoresDraftAndCompletesOnlyOnServerConfirmation() throws Exception {
        var draft = put(Map.of("Q01","F","Q03","F"),0,false);
        assertThat(draft.status()).isEqualTo(200);
        assertThat(draft.body().path("onboardingStatus").asText()).isEqualTo("draft");
        assertThat(get().body().path("answers").path("Q01").asText()).isEqualTo("F");
        assertThat(jdbc.queryForObject("select onboarding_completed_at is null from users where id=?",Boolean.class,user)).isTrue();
        var complete = put(answers(),1,true);
        assertThat(complete.status()).isEqualTo(200);
        assertThat(complete.body().path("onboardingStatus").asText()).isEqualTo("completed");
        assertThat(complete.body().path("profileRevision").asLong()).isEqualTo(2);
        assertThat(complete.body().path("ageGroup").asText()).isEqualTo("18_22");
        assertThat(complete.body().path("role").asText()).isEqualTo("student_uni");
        assertThat(complete.body().path("moneySource").asText()).isEqualTo("family");
        assertThat(complete.body().path("goals").toString()).isEqualTo("[\"impulse\",\"budget\"]");
        assertThat(complete.body().path("topicQueue").toString()).isEqualTo("[\"T05\",\"T03\",\"T01\"]");
        assertThat(complete.body().path("effectivePace").asText()).isEqualTo("regular");
    }
    @Test void rejectsIncompleteInvalidDuplicateUnknownAndThirdGoalsWithoutWriting() throws Exception {
        var bad = new ArrayList<Map<String,Object>>();
        bad.add(Map.of("Q01","A"));
        for (Object goals : List.of(List.of(),List.of("A","A"),List.of("A","B","C"),List.of("Z"),"A",List.of(1))) {
            var a = answers(); a.put("Q04",goals); bad.add(a);
        }
        for (String question : List.of("Q01","Q02","Q03","Q05","Q06")) {
            var a = answers(); a.put(question,"Z"); bad.add(a);
        }
        var unknown = answers(); unknown.put("Q07","A"); bad.add(unknown);
        var wrongType = answers(); wrongType.put("Q05",List.of("A")); bad.add(wrongType);
        for (var a : bad) {
            var r = put(a,0,true);
            assertThat(r.status()).as(a.toString()).isEqualTo(422);
            assertThat(r.body().path("code").asText()).isEqualTo("INVALID_ONBOARDING");
        }
        assertThat(get().body().path("profileRevision").asLong()).isZero();
        assertThat(get().body().path("answers").size()).isZero();
    }
    @Test void rejectsInvalidDraftCodesTimezoneVersionAndInjectedPrivateData() throws Exception {
        assertThat(put(Map.of("Q01","Z"),0,false).status()).isEqualTo(422);
        for (var extra : List.of(Map.entry("timezone","Not/A_Zone"),Map.entry("onboardingVersion","999"))) {
            var b = body(answers(),0,true); b.put(extra.getKey(),extra.getValue());
            assertThat(request("PUT","onboarding",b,bearer).status()).isEqualTo(422);
        }
        for (String field : List.of("userId","xpTotal","balance","sourceUrl")) {
            var b = body(answers(),0,true); b.put(field,"private-value");
            var r = request("PUT","onboarding",b,bearer);
            assertThat(r.status()).isEqualTo(400);
            assertThat(r.body().toString()).doesNotContain("private-value");
        }
    }
    @Test void rejectsFractionalAndStringRevisionsAndNonBooleanConfirmationWithoutCoercion() throws Exception {
        for (Object revision : List.of(-0.9,0.1,"0",true)) {
            var b=body(answers(),0,true);b.put("revision",revision);
            assertThat(request("PUT","onboarding",b,bearer).status()).isEqualTo(422);
        }
        for (Object confirm : List.of("true","false",0,1)) {
            var b=body(answers(),0,true);b.put("confirm",confirm);
            assertThat(request("PUT","onboarding",b,bearer).status()).isEqualTo(422);
        }
        assertThat(get().body().path("profileRevision").asLong()).isZero();
    }
    @Test void acceptsAllDeclaredMappingsWithoutInventingMastery() throws Exception {
        String[] ages={"under16","16_17","18_22","23_25","26_plus","unknown"};
        String[] roles={"student_school","student_uni","employed","freelance","other"};
        String[] money={"family","salary","side_job","mixed","none","unknown"};
        String[] levels={"intro","basic","applied","advanced","unknown"};
        String[] paces={"light","regular","regular","regular","flex"};
        String[] goals={"budget","impulse","saving","debt","insurance","invest"};
        String[] primary={"T03","T05","T03","T01","T01","T03"};
        long revision=0;
        for(int i=0;i<6;i++) {
            var a=answers(); String code=String.valueOf((char)('A'+i));
            a.put("Q01",code);a.put("Q03",code);a.put("Q04",List.of(code));
            a.put("Q02",String.valueOf((char)('A'+i%5)));a.put("Q05",String.valueOf((char)('A'+i%5)));a.put("Q06",String.valueOf((char)('A'+i%5)));
            var r=put(a,revision++,true);
            assertThat(r.status()).isEqualTo(200);
            assertThat(r.body().path("ageGroup").asText()).isEqualTo(ages[i]);
            assertThat(r.body().path("role").asText()).isEqualTo(roles[i%5]);
            assertThat(r.body().path("moneySource").asText()).isEqualTo(money[i]);
            assertThat(r.body().path("selfLevel").asText()).isEqualTo(levels[i%5]);
            assertThat(r.body().path("effectivePace").asText()).isEqualTo(paces[i%5]);
            assertThat(r.body().path("dailyTimeCode").asText()).isEqualTo(String.valueOf((char)('A'+i%5)));
            assertThat(r.body().path("goals").get(0).asText()).isEqualTo(goals[i]);
            assertThat(r.body().path("topicQueue").get(0).asText()).isEqualTo(primary[i]);
            assertThat(r.body().path("mastery").isNull()).isTrue();
        }
    }
    @Test void retryDoesNotIncrementRevisionButStaleDifferentWriteConflicts() throws Exception {
        var a=answers();var saved=put(a,0,true);
        assertThat(saved.status()).isEqualTo(200);
        assertThat(put(a,0,true).body()).isEqualTo(saved.body());
        a.put("Q04",List.of("C"));
        var stale=put(a,0,true);
        assertThat(stale.status()).isEqualTo(409);
        assertThat(stale.body().path("code").asText()).isEqualTo("STALE_REVISION");
        assertThat(get().body().path("profileRevision").asLong()).isEqualTo(1);
    }
    @Test void concurrentDifferentUpdatesHaveOneWinnerAndIdenticalRetriesOneRevision() throws Exception {
        var a=answers();var b=answers();b.put("Q04",List.of("A"));
        var gate=new CountDownLatch(1);
        try(var pool=Executors.newFixedThreadPool(2)) {
            var first=pool.submit(()->{gate.await();return put(a,0,true);});
            var second=pool.submit(()->{gate.await();return put(b,0,true);});
            gate.countDown();
            assertThat(List.of(first.get().status(),second.get().status())).containsExactlyInAnyOrder(200,409);
        }
        assertThat(get().body().path("profileRevision").asLong()).isEqualTo(1);
        var current=get().body().path("answers");
        var winner=current.path("Q04").size()==1?b:a;
        try(var pool=Executors.newFixedThreadPool(2)) {
            for(var result:pool.invokeAll(List.<Callable<Reply>>of(()->put(winner,0,true),()->put(winner,0,true))))
                assertThat(result.get().body().path("profileRevision").asLong()).isEqualTo(1);
        }
    }
    @Test void goalsEditPreservesProgressQuizDraftXpAndFirstCompletion() throws Exception {
        assertThat(put(answers(),0,true).status()).isEqualTo(200);
        UUID topic=UUID.randomUUID(),lesson=UUID.randomUUID(),quiz=UUID.randomUUID(),attempt=UUID.randomUUID();
        jdbc.update("insert into topics(id,code,title) values (?,?,?)",topic,topic.toString(),"Topic");
        jdbc.update("insert into lessons(id,topic_id,code,title,difficulty) values (?,?,?,?,1)",lesson,topic,lesson.toString(),"Lesson");
        jdbc.update("insert into lesson_progress(user_id,lesson_id,status,watched_seconds) values (?,?,'in_progress',42)",user,lesson);
        jdbc.update("insert into quizzes(id,lesson_id,code,title,quiz_type) values (?,?,?,?,'lesson')",quiz,lesson,quiz.toString(),"Quiz");
        jdbc.update("insert into quiz_attempts(id,user_id,quiz_id,attempt_no) values (?,?,?,1)",attempt,user,quiz);
        jdbc.update("insert into user_bees(user_id,bee_type,xp) values (?,'saving',37)",user);
        var completed=jdbc.queryForObject("select onboarding_completed_at from users where id=?",OffsetDateTime.class,user);
        var a=answers();a.put("Q04",List.of("A"));
        var r=put(a,1,true);
        assertThat(r.status()).isEqualTo(200);
        assertThat(r.body().path("profileRevision").asLong()).isEqualTo(2);
        assertThat(r.body().path("xpTotal").asLong()).isEqualTo(37);
        assertThat(r.body().path("lessonProgress").get(0).path("watchedSeconds").asInt()).isEqualTo(42);
        assertThat(jdbc.queryForObject("select status::text from quiz_attempts where id=?",String.class,attempt)).isEqualTo("in_progress");
        assertThat(jdbc.queryForObject("select onboarding_completed_at from users where id=?",OffsetDateTime.class,user)).isEqualTo(completed);
        assertThat(put(Map.of("Q01","A"),2,false).status()).isEqualTo(422);
    }
    @Test void privateDraftsAreIsolatedEvenForAnotherAdminAndRequireAuthentication() throws Exception {
        assertThat(put(Map.of("Q01","F"),0,false).status()).isEqualTo(200);
        var other=account(UUID.randomUUID(),"admin");
        var r=request("GET","learning",null,other);
        assertThat(r.status()).isEqualTo(200);
        assertThat(r.body().path("answers").size()).isZero();
        assertThat(request("GET","learning",null,null).status()).isEqualTo(401);
        assertThat(request("PUT","onboarding",body(answers(),0,true),null).status()).isEqualTo(401);
        assertThat(get().body().path("answers").path("Q01").asText()).isEqualTo("F");
    }
    @Test void p31ProfilePrioritiesDoNotDependOnXpOrSyntheticShoppingData() throws Exception {
        assertThat(put(answers(),0,true).status()).isEqualTo(200);
        assertThat(get().body().path("preferredLessonCodes").toString()).isEqualTo("[\"T05-B01\",\"T03-B01\",\"T01-B01\"]");
        jdbc.update("insert into user_bees(user_id,bee_type,xp) values (?,'saving',9001)",user);
        jdbc.update("insert into purchase_checks(id,user_id,source,product_title,action) values (?,?,'manual','Synthetic P31 fixture','purchased')",UUID.randomUUID(),user);
        var after=get();
        assertThat(after.status()).isEqualTo(200);
        assertThat(after.body().path("xpTotal").asLong()).isEqualTo(9001);
        assertThat(after.body().path("preferredLessonCodes").toString()).isEqualTo("[\"T05-B01\",\"T03-B01\",\"T01-B01\"]");
        assertThat(after.body().path("profileRevision").asLong()).isEqualTo(1);
        assertThat(after.body().path("mastery").isNull()).isTrue();
    }
    @Test void storesUtcAndDefaultsTimezoneWithDeclaredFlexiblePace() throws Exception {
        var a=answers();a.put("Q05","D");a.put("Q06","E");
        var b=body(a,0,true);b.remove("timezone");
        var before=Instant.now().minusSeconds(1);
        var r=request("PUT","onboarding",b,bearer);
        assertThat(r.status()).isEqualTo(200);
        assertThat(r.body().path("timezone").asText()).isEqualTo("Asia/Ho_Chi_Minh");
        assertThat(r.body().path("effectivePace").asText()).isEqualTo("flex");
        assertThat(r.body().path("mastery").isNull()).isTrue();
        assertThat(jdbc.queryForObject("select onboarding_completed_at from users where id=?",OffsetDateTime.class,user).toInstant()).isBetween(before,Instant.now().plusSeconds(1));
    }

    @Test void additiveV5MigratesPopulatedV4WithoutChangingLegacyRecordsAndRepeatsSafely() throws Exception {
        String schema="onboarding_migration_"+UUID.randomUUID().toString().replace("-","");
        try {
            var old=org.flywaydb.core.Flyway.configure().dataSource(dataSource).schemas(schema).defaultSchema(schema).target("4").load();
            assertThat(old.migrate().migrationsExecuted).isEqualTo(4);
            try(var connection=dataSource.getConnection()) {
                connection.setSchema(schema);
                var legacy=new JdbcTemplate(new org.springframework.jdbc.datasource.SingleConnectionDataSource(connection,true));
                UUID id=UUID.randomUUID();
                legacy.update("insert into users(id,email,password_hash,display_name,goal_codes,onboarding_completed_at) values (?,?,?,?,'[\"legacy\"]',now())",id,id+"@example.com","legacy-hash","Legacy");
                legacy.update("insert into user_bees(user_id,bee_type,xp) values (?,'saving',17)",id);
                var before=legacy.queryForMap("select id,email,password_hash,display_name,goal_codes::text,onboarding_completed_at,auth_version from users where id=?",id);
                var next=org.flywaydb.core.Flyway.configure().dataSource(dataSource).schemas(schema).defaultSchema(schema).load();
                assertThat(next.migrate().migrationsExecuted).isEqualTo(1);
                assertThat(legacy.queryForMap("select id,email,password_hash,display_name,goal_codes::text,onboarding_completed_at,auth_version from users where id=?",id)).isEqualTo(before);
                assertThat(legacy.queryForObject("select xp from user_bees where user_id=?",Integer.class,id)).isEqualTo(17);
                assertThat(legacy.queryForObject("select profile_revision from users where id=?",Long.class,id)).isZero();
                assertThat(legacy.queryForObject("select onboarding_answers::text from users where id=?",String.class,id)).isEqualTo("{}");
                next.validate();
                assertThat(next.migrate().migrationsExecuted).isZero();
                connection.setSchema("public");
            }
        } finally {
            // This random schema is created and owned solely by this test.
            jdbc.execute("drop schema if exists "+schema+" cascade");
        }
    }
}
