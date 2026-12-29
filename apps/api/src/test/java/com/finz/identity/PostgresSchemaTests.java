package com.finz.identity;

import static org.assertj.core.api.Assertions.*;
import java.sql.Connection;
import java.sql.SQLException;
import java.time.OffsetDateTime;
import java.util.UUID;
import javax.sql.DataSource;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;

@SpringBootTest
@ActiveProfiles("test")
class PostgresSchemaTests {
    @Autowired DataSource dataSource;
    @Autowired org.flywaydb.core.Flyway flyway;
    @Autowired JdbcTemplate jdbc;

    @Test void migratesTheSupplied24TablesOnRealPostgres() throws SQLException {
        try (Connection c = dataSource.getConnection()) {
            assertThat(c.getMetaData().getDatabaseProductName()).isEqualTo("PostgreSQL");
        }
        assertThat(jdbc.queryForObject("select count(*) from information_schema.tables where table_schema='public' and table_type='BASE TABLE' and table_name NOT IN ('flyway_schema_history','event_publication')", Integer.class)).isEqualTo(24);
        assertThat(jdbc.queryForObject("select count(*) from flyway_schema_history where success", Integer.class)).isGreaterThanOrEqualTo(2);
    }

    @Test void validatesAndRepeatsWithoutChanges() {
        flyway.validate();
        assertThat(flyway.migrate().migrationsExecuted).isZero();
    }

    @Test void enforcesUuidUniqueForeignKeysJsonAndTimezone() {
        UUID id = UUID.randomUUID();
        jdbc.update("insert into users(id,email,password_hash,display_name) values (?,?,?,?)", id, id+"@example.com", "test-hash", "Learner");
        assertThatThrownBy(() -> jdbc.update("insert into users(id,email,password_hash,display_name) select ?,email,password_hash,display_name from users where id=?", UUID.randomUUID(), id)).isInstanceOf(org.springframework.dao.DataIntegrityViolationException.class);
        assertThatThrownBy(() -> jdbc.update("insert into auth_sessions(id,user_id,family_id,refresh_token_hash,expires_at) values (?,?,?,? ,now()+interval '1 day')", UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID().toString())).isInstanceOf(org.springframework.dao.DataIntegrityViolationException.class);
        assertThatThrownBy(() -> jdbc.update("update users set goal_codes='broken'::jsonb where id=?", id)).isInstanceOf(org.springframework.dao.DataAccessException.class);
        jdbc.update("update users set email_verified_at='2027-01-01T07:00:00+07:00' where id=?", id);
        assertThat(jdbc.queryForObject("select email_verified_at from users where id=?", OffsetDateTime.class,id).toInstant()).isEqualTo(java.time.Instant.parse("2027-01-01T00:00:00Z"));
    }
}
