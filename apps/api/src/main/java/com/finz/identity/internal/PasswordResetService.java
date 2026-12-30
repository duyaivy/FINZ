package com.finz.identity.internal;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.*;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

@Service
public class PasswordResetService {
    private final IdentityStore store;
    private final PasswordEncoder passwords;
    private final VerificationMail mail;
    private final AuthProperties properties;
    private final TransactionTemplate tx;
    private final Clock clock;
    private final Duration ttl;
    PasswordResetService(IdentityStore store, PasswordEncoder passwords, VerificationMail mail,
            AuthProperties properties, TransactionTemplate tx, Clock clock,
            @Value("${finz.auth.reset-ttl:PT15M}") Duration ttl) {
        if (ttl.isNegative() || ttl.isZero() || ttl.compareTo(Duration.ofHours(1))>0)
            throw new IllegalArgumentException("Password reset TTL must be positive and at most one hour");
        this.store=store;this.passwords=passwords;this.mail=mail;this.properties=properties;
        this.tx=tx;this.clock=clock;this.ttl=ttl;
    }
    public void request(String email) {
        tx.executeWithoutResult(status->{
            var user=store.byEmail(email,true);
            if (user==null || !user.canLogin()) return;
            var now=clock.instant();
            var cooldown=properties.resendCooldown().compareTo(Duration.ofMinutes(1))<0?Duration.ofMinutes(1):properties.resendCooldown();
            if (store.count("select count(*) from auth_challenges where user_id=? and challenge_type='password_reset' and created_at>?",user.id(),at(now.minus(Duration.ofHours(1))))>=5
                    || store.count("select count(*) from auth_challenges where user_id=? and challenge_type='password_reset' and created_at>?",user.id(),at(now.minus(cooldown)))>0) return;
            var id=UUID.randomUUID();var token=id+"."+TokenSecrets.create();
            store.update("update auth_challenges set consumed_at=? where user_id=? and challenge_type='password_reset' and consumed_at is null",at(now),user.id());
            store.update("insert into auth_challenges(id,user_id,challenge_type,token_hash,created_at,expires_at) values (?,?,'password_reset',?,?,?)",id,user.id(),TokenSecrets.hash(token),at(now),at(now.plus(ttl)));
            mail.sendReset(user.email(),token,ttl);
        });
    }
    public void reset(String token, String password) {
        IdentityService.validatePassword(password);
        if (password.isBlank()) throw new AuthFailure(400,"INVALID_REQUEST");
        UUID id;
        if (token==null || !token.matches("[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}\\.[A-Za-z0-9_-]{43}"))
            throw new AuthFailure(400,"INVALID_CHALLENGE");
        id=UUID.fromString(token.substring(0,36));
        Boolean done=tx.execute(status->{
            var found=store.resetChallenge(id,false);
            if (found==null) return false;
            // Match all identity mutations: user first, then challenge/session locks.
            var user=store.byId(found.userId(),true);var current=store.resetChallenge(id,true);var now=clock.instant();
            if (user==null || !user.canLogin() || current==null || current.consumedAt()!=null
                    || current.failedAttempts()>=5 || !current.expiresAt().isAfter(now)) return false;
            boolean valid=MessageDigest.isEqual(current.tokenHash().getBytes(StandardCharsets.US_ASCII),TokenSecrets.hash(token).getBytes(StandardCharsets.US_ASCII));
            if (!valid) {
                store.update("update auth_challenges set failed_attempts=failed_attempts+1,consumed_at=case when failed_attempts>=4 then ? else consumed_at end where id=?",at(now),id);
                return false;
            }
            var encoded=passwords.encode(password);
            store.update("update users set password_hash=?,auth_version=auth_version+1,updated_at=? where id=?",encoded,at(now),user.id());
            store.update("update auth_challenges set consumed_at=? where user_id=? and challenge_type='password_reset' and consumed_at is null",at(now),user.id());
            store.update("update auth_sessions set revoked_at=?,revocation_reason='password_reset' where user_id=? and revoked_at is null",at(now),user.id());
            return true;
        });
        // Invalid-attempt counters must commit; throw only outside the transaction.
        if (!Boolean.TRUE.equals(done)) throw new AuthFailure(400,"INVALID_CHALLENGE");
    }
    private static OffsetDateTime at(Instant time) {return time.atOffset(ZoneOffset.UTC);}
}
