package com.finz.identity.internal;

import java.sql.*;
import java.time.*;
import java.util.*;
import org.springframework.jdbc.core.*;
import org.springframework.stereotype.Repository;

@Repository
class IdentityStore {
    record User(UUID id, String email, String passwordHash, String displayName, String role,
            String status, Instant verifiedAt, int authVersion) {
        boolean canLogin() { return status.equals("active") && verifiedAt != null; }
    }
    record Session(UUID id, UUID userId, UUID familyId, Instant expiresAt, Instant revokedAt) {}
    record Challenge(UUID id, UUID userId, Instant expiresAt, Instant consumedAt) {}
    record ResetChallenge(UUID id, UUID userId, String tokenHash, Instant expiresAt, Instant consumedAt, int failedAttempts) {}
    ResetChallenge resetChallenge(UUID id, boolean lock) {
        return jdbc.query("select * from auth_challenges where id=? and challenge_type='password_reset'"+(lock?" for update":""),
            (rs,n)->new ResetChallenge(rs.getObject("id",UUID.class),rs.getObject("user_id",UUID.class),rs.getString("token_hash"),instant(rs,"expires_at"),instant(rs,"consumed_at"),rs.getInt("failed_attempts")),id).stream().findFirst().orElse(null);
    }
    private final JdbcTemplate jdbc;
    int update(String sql, Object... args) { return jdbc.update(sql,args); }
    int count(String sql, Object... args) { return jdbc.queryForObject(sql,Integer.class,args); }
    IdentityStore(JdbcTemplate jdbc) { this.jdbc=jdbc; }
    private static Instant instant(ResultSet rs, String key) throws SQLException {
        var value=rs.getObject(key,OffsetDateTime.class); return value==null?null:value.toInstant();
    }
    private final RowMapper<User> userMapper=(rs,n)->new User(rs.getObject("id",UUID.class),rs.getString("email"),rs.getString("password_hash"),rs.getString("display_name"),rs.getString("role"),rs.getString("status"),instant(rs,"email_verified_at"),rs.getInt("auth_version"));
    User byEmail(String email, boolean lock) {
        return jdbc.query("select * from users where email=?"+(lock?" for update":""),userMapper,email).stream().findFirst().orElse(null);
    }
    User byId(UUID id, boolean lock) {
        return jdbc.query("select * from users where id=?"+(lock?" for update":""),userMapper,id).stream().findFirst().orElse(null);
    }
    boolean insertUser(UUID id, String email, String passwordHash, String displayName) {
        return jdbc.update("insert into users(id,email,password_hash,display_name) values (?,?,?,?) on conflict (email) do nothing",id,email,passwordHash,displayName)==1;
    }
    Challenge challenge(String hash, boolean lock) {
        return jdbc.query("select * from auth_challenges where token_hash=? and challenge_type='email_verification'"+(lock?" for update":""),
            (rs,n)->new Challenge(rs.getObject("id",UUID.class),rs.getObject("user_id",UUID.class),instant(rs,"expires_at"),instant(rs,"consumed_at")),hash).stream().findFirst().orElse(null);
    }
    Session session(String hash, boolean lock) {
        return jdbc.query("select * from auth_sessions where refresh_token_hash=?"+(lock?" for update":""),
            (rs,n)->new Session(rs.getObject("id",UUID.class),rs.getObject("user_id",UUID.class),rs.getObject("family_id",UUID.class),instant(rs,"expires_at"),instant(rs,"revoked_at")),hash).stream().findFirst().orElse(null);
    }
    void revokeFamily(UUID family, String reason) {
        jdbc.update("update auth_sessions set revoked_at=coalesce(revoked_at,now()), revocation_reason=? where family_id=?",reason,family);
    }
    boolean validAccess(UUID userId, UUID sessionId, int version, String role) {
        return Boolean.TRUE.equals(jdbc.queryForObject("""
            select exists(select 1 from users u join auth_sessions s on s.user_id=u.id
            where u.id=? and s.id=? and u.status='active' and u.email_verified_at is not null
            and u.auth_version=? and u.role::text=? and s.revoked_at is null and s.expires_at>now())
            """,Boolean.class,userId,sessionId,version,role));
    }
}
