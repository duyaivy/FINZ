package com.finz.identity;

import static org.assertj.core.api.Assertions.*;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.UUID;
import org.flywaydb.core.Flyway;
import org.flywaydb.core.api.FlywayException;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

/** Characterizes the applied V1–V4 baseline; no unapproved v0.5 schema is created. */
class LearningMigrationSafetyTests {
    private final String url = System.getenv().getOrDefault(
        "TEST_DATABASE_URL", "jdbc:postgresql://localhost:55432/finz_test");
    private final String username = System.getenv().getOrDefault("TEST_DATABASE_USERNAME", "finz_test");
    private final String password = System.getenv().getOrDefault("TEST_DATABASE_PASSWORD", "test-only");
    private String schema;
    private Connection connection;

    @BeforeEach void createIsolatedSchema() throws SQLException {
        schema = "issue81_" + UUID.randomUUID().toString().replace("-", "");
        connection = DriverManager.getConnection(url, username, password);
        assertThat(connection.getMetaData().getDatabaseProductName()).isEqualTo("PostgreSQL");
        execute("CREATE SCHEMA " + schema);
        connection.setSchema(schema);
    }

    @AfterEach void removeOnlyThisTestSchema() throws SQLException {
        if (connection != null) {
            try {
                if (schema != null) execute("DROP SCHEMA IF EXISTS " + schema + " CASCADE");
            } finally {
                connection.close();
            }
        }
    }

    private Flyway baseline(String target) {
        return Flyway.configure().dataSource(url, username, password)
            .schemas(schema).defaultSchema(schema).createSchemas(false)
            .locations("classpath:db/migration").target(target)
            .baselineOnMigrate(false).cleanDisabled(true).load();
    }

    @Test void freshDatabaseAppliesFourMigrationsAndValidatesWithoutRepeating() throws SQLException {
        Flyway flyway = baseline("4");
        assertThat(flyway.migrate().migrationsExecuted).isEqualTo(4);
        assertThat(snapshot()).hasSize(24);
        assertThat(scalar("SELECT count(*) FROM flyway_schema_history WHERE success")).isEqualTo(4);
        assertThat(scalar("SELECT count(*) FROM information_schema.tables WHERE table_schema='"
            + schema + "' AND table_name='event_publication'")).isEqualTo(1);
        flyway.validate();
        assertThat(flyway.migrate().migrationsExecuted).isZero();
    }

    @Test void populatedV1RetainsAccountsContentHistoryRewardsQuestsAndSpendingThroughV4()
        throws SQLException {
        assertThat(baseline("1").migrate().migrationsExecuted).isEqualTo(1);
        seedLegacyHistory();
        Map<String, String> before = snapshot();
        Flyway flyway = baseline("4");
        assertThat(flyway.migrate().migrationsExecuted).isEqualTo(3);
        assertThat(snapshot()).isEqualTo(before);
        assertThat(scalar("SELECT failed_attempts FROM auth_challenges")).isZero();
        assertThat(scalar("SELECT xp FROM user_bees")).isEqualTo(17);
        assertThat(scalar("SELECT count(*) FROM quiz_answers WHERE is_correct")).isEqualTo(2);
        assertThat(scalar("SELECT watched_seconds FROM lesson_progress")).isEqualTo(64);
        assertThat(scalar("SELECT amount FROM spending_entries")).isEqualTo(12000);
        flyway.validate();
        assertThat(flyway.migrate().migrationsExecuted).isZero();
        assertThat(snapshot()).isEqualTo(before);
    }

    @Test void invalidLegacyAccountRollsBackEntireV2ThenCanBeReconciledWithoutRepair()
        throws SQLException {
        baseline("1").migrate();
        execute("INSERT INTO users(id,email,password_hash,display_name,auth_version) VALUES "
            + "('00000000-0000-0000-0000-000000000001','legacy@example.com','test-hash','Legacy',-1)");
        assertThatThrownBy(() -> baseline("4").migrate()).isInstanceOf(FlywayException.class)
            .hasMessageContaining("users_auth_version");
        // V2 added the first two checks before the failing third check: both must roll back.
        assertThat(scalar("SELECT count(*) FROM pg_constraint WHERE connamespace='" + schema
            + "'::regnamespace AND conname IN ('users_normalized_email','users_display_name')")).isZero();
        assertThat(scalar("SELECT count(*) FROM flyway_schema_history WHERE success")).isEqualTo(1);
        assertThat(scalar("SELECT count(*) FROM flyway_schema_history WHERE NOT success")).isZero();
        assertThat(scalar("SELECT auth_version FROM users")).isEqualTo(-1);
        execute("UPDATE users SET auth_version=0");
        assertThat(baseline("4").migrate().migrationsExecuted).isEqualTo(3);
        baseline("4").validate();
    }

    @Test void nonemptyUntrackedDatabaseIsRejectedWithoutAutomaticBaseline() throws SQLException {
        execute("CREATE TABLE legacy_sentinel(value text NOT NULL)");
        execute("INSERT INTO legacy_sentinel VALUES ('retain')");
        assertThatThrownBy(() -> baseline("4").migrate()).isInstanceOf(FlywayException.class)
            .hasMessageContaining("non-empty schema");
        assertThat(scalar("SELECT count(*) FROM legacy_sentinel WHERE value='retain'")).isEqualTo(1);
        assertThat(scalar("SELECT count(*) FROM information_schema.tables WHERE table_schema='"
            + schema + "' AND table_name='users'")).isZero();
    }

    @Test void baselineKeysRejectDuplicateProgressAnswersAttemptNumbersAndOrphans()
        throws SQLException {
        baseline("4").migrate();
        seedLegacyHistory();
        assertSqlState("INSERT INTO lesson_progress SELECT * FROM lesson_progress", "23505");
        assertSqlState("INSERT INTO quiz_answers SELECT * FROM quiz_answers", "23505");
        assertSqlState("INSERT INTO quiz_attempts(id,user_id,quiz_id,attempt_no) SELECT "
            + "'00000000-0000-0000-0000-000000000099',user_id,quiz_id,attempt_no FROM quiz_attempts", "23505");
        assertSqlState("INSERT INTO quiz_answers(attempt_id,question_id) VALUES "
            + "('00000000-0000-0000-0000-000000000098','00000000-0000-0000-0000-000000000006')", "23503");
        assertThat(scalar("SELECT count(*) FROM quiz_attempts")).isEqualTo(1);
        assertThat(scalar("SELECT count(*) FROM quiz_answers")).isEqualTo(3);
    }

    private void assertSqlState(String sql, String expected) {
        assertThatThrownBy(() -> execute(sql)).isInstanceOf(SQLException.class)
            .satisfies(error -> assertThat(((SQLException) error).getSQLState()).isEqualTo(expected));
    }

    private void execute(String sql) throws SQLException {
        try (var statement = connection.createStatement()) { statement.execute(sql); }
    }

    private int scalar(String sql) throws SQLException {
        try (var statement = connection.createStatement(); ResultSet result = statement.executeQuery(sql)) {
            assertThat(result.next()).isTrue();
            return result.getInt(1);
        }
    }

    private Map<String, String> snapshot() throws SQLException {
        Map<String, String> rows = new LinkedHashMap<>();
        try (var statement = connection.createStatement(); ResultSet tables = statement.executeQuery(
            "SELECT table_name FROM information_schema.tables WHERE table_schema='" + schema
                + "' AND table_type='BASE TABLE' AND table_name NOT IN "
                + "('flyway_schema_history','event_publication') ORDER BY table_name")) {
            while (tables.next()) rows.put(tables.getString(1), "");
        }
        for (String table : rows.keySet()) {
            // V4 adds only this column; all pre-existing columns/rows must remain byte-equivalent as JSONB.
            String row = "to_jsonb(t)" + (table.equals("auth_challenges") ? "-'failed_attempts'" : "");
            try (var statement = connection.createStatement(); ResultSet result = statement.executeQuery(
                "SELECT coalesce(jsonb_agg(" + row + " ORDER BY (" + row + ")::text),'[]'::jsonb)::text FROM \""
                    + table + "\" t")) {
                result.next();
                rows.put(table, result.getString(1));
            }
        }
        return rows;
    }

    private void seedLegacyHistory() throws SQLException {
        execute("""
            INSERT INTO users(id,email,password_hash,display_name,goal_codes,email_verified_at)
              VALUES ('00000000-0000-0000-0000-000000000001','legacy@example.com','test-hash','Legacy','["saving"]','2027-01-01T07:00:00+07:00');
            INSERT INTO auth_sessions(id,user_id,family_id,refresh_token_hash,expires_at)
              VALUES ('00000000-0000-0000-0000-000000000002','00000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-000000000002','synthetic-session-hash',now()+interval '1 day');
            INSERT INTO auth_challenges(id,user_id,challenge_type,token_hash,expires_at)
              VALUES ('00000000-0000-0000-0000-000000000003','00000000-0000-0000-0000-000000000001','password_reset','synthetic-challenge-hash',now()+interval '1 hour');
            INSERT INTO topics(id,code,title) VALUES ('00000000-0000-0000-0000-000000000004','legacy-topic','Legacy topic');
            INSERT INTO lessons(id,topic_id,code,version,title,difficulty,status,video_url,duration_seconds)
              VALUES ('00000000-0000-0000-0000-000000000005','00000000-0000-0000-0000-000000000004','legacy-lesson',1,'Legacy lesson',1,'published','synthetic-video-key',100);
            INSERT INTO quizzes(id,lesson_id,code,version,title,quiz_type,status)
              VALUES ('00000000-0000-0000-0000-000000000009','00000000-0000-0000-0000-000000000005','legacy-quiz',1,'Legacy quiz','lesson','published');
            INSERT INTO questions(id,quiz_id,topic_id,prompt,options,correct_option_id,sort_order)
              SELECT ('00000000-0000-0000-0000-00000000000'||n)::uuid,'00000000-0000-0000-0000-000000000009','00000000-0000-0000-0000-000000000004','Synthetic question','[{"id":"A","text":"One"},{"id":"B","text":"Two"}]','A',n-5 FROM generate_series(6,8) n;
            INSERT INTO quiz_attempts(id,user_id,quiz_id,attempt_no,status,score,passed,submitted_at,evaluated_at,evaluated_local_date)
              VALUES ('00000000-0000-0000-0000-000000000010','00000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-000000000009',1,'evaluated',66.67,false,now(),now(),'2027-01-01');
            INSERT INTO quiz_answers(attempt_id,question_id,selected_option_id,is_correct,answered_at)
              SELECT '00000000-0000-0000-0000-000000000010',id,CASE WHEN sort_order<3 THEN 'A' ELSE 'B' END,sort_order<3,now() FROM questions;
            INSERT INTO lesson_progress(user_id,lesson_id,status,watched_seconds,last_position_seconds,completed_at,completed_local_date)
              VALUES ('00000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-000000000005','completed',64,80,now(),'2027-01-01');
            INSERT INTO user_bees(user_id,bee_type,xp) VALUES ('00000000-0000-0000-0000-000000000001','saving',17);
            INSERT INTO quests(id,lesson_id,code,title,instructions,completion_criteria,status)
              VALUES ('00000000-0000-0000-0000-000000000011','00000000-0000-0000-0000-000000000005','legacy-quest','Quest','Retain','{}','published');
            INSERT INTO user_quests(id,user_id,quest_id,status,completed_at)
              VALUES ('00000000-0000-0000-0000-000000000012','00000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-000000000011','completed',now());
            INSERT INTO budget_periods(id,user_id,period_start,period_end,timezone,scope_label)
              VALUES ('00000000-0000-0000-0000-000000000013','00000000-0000-0000-0000-000000000001','2027-01-01','2027-02-01','Asia/Ho_Chi_Minh','Synthetic');
            INSERT INTO purchase_checks(id,user_id,source,product_title,action)
              VALUES ('00000000-0000-0000-0000-000000000014','00000000-0000-0000-0000-000000000001','manual','Synthetic item','purchased');
            INSERT INTO spending_entries(id,budget_period_id,purchase_check_id,entry_type,amount,source,idempotency_key,occurred_at)
              VALUES ('00000000-0000-0000-0000-000000000015','00000000-0000-0000-0000-000000000013','00000000-0000-0000-0000-000000000014','expense',12000,'confirmed_purchase','synthetic-spend',now());
            """);
    }
}
