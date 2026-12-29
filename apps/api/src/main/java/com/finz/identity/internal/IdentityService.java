package com.finz.identity.internal;

import com.finz.identity.api.AuthDtos.*;
import java.nio.charset.StandardCharsets;
import java.time.*;
import java.util.*;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

@Service
public class IdentityService {
    private final IdentityStore store;
    private final PasswordEncoder passwords;
    private final VerificationMail mail;
    private final AuthProperties properties;
    private final AccessTokens access;
    private final Clock clock;
    private final TransactionTemplate tx;
    private final String dummyPassword;
    IdentityService(IdentityStore store, PasswordEncoder passwords, VerificationMail mail, AuthProperties properties,
            AccessTokens access, Clock clock, TransactionTemplate tx) {
        this.store=store;this.passwords=passwords;this.mail=mail;this.properties=properties;
        this.access=access;this.clock=clock;this.tx=tx;this.dummyPassword=passwords.encode(TokenSecrets.create());
    }
    public void register(Register request) {
        validatePassword(request.password());
        var encoded=passwords.encode(request.password());
        tx.executeWithoutResult(status->{
            var id=UUID.randomUUID();
            if(store.insertUser(id,request.email(),encoded,request.displayName())) issueChallenge(id,request.email());
        });
    }
    public void resend(String email) {
        tx.executeWithoutResult(status->{
            var user=store.byEmail(email,true);
            if(user==null || !user.status().equals("active") || user.verifiedAt()!=null) return;
            var now=clock.instant();
            var count=store.count("select count(*) from auth_challenges where user_id=? and challenge_type='email_verification' and created_at>?",user.id(),at(now.minus(Duration.ofHours(1))));
            var recent=store.count("select count(*) from auth_challenges where user_id=? and challenge_type='email_verification' and created_at>?",user.id(),at(now.minus(properties.resendCooldown())));
            if(count>=5 || recent>0) return;
            issueChallenge(user.id(),user.email());
        });
    }
    private void issueChallenge(UUID userId, String email) {
        var now=clock.instant();var token=TokenSecrets.create();
        store.update("update auth_challenges set consumed_at=? where user_id=? and challenge_type='email_verification' and consumed_at is null",at(now),userId);
        store.update("insert into auth_challenges(id,user_id,challenge_type,token_hash,created_at,expires_at) values (?,?,'email_verification',?,?,?)",UUID.randomUUID(),userId,TokenSecrets.hash(token),at(now),at(now.plus(properties.verificationTtl())));
        mail.send(email,token);
    }
    public void verify(String token, String password) {
        validatePassword(password);
        Boolean done=tx.execute(status->{
            var hash=TokenSecrets.hash(token);var found=store.challenge(hash,false);
            if(found==null) return false;
            var user=store.byId(found.userId(),true);var challenge=store.challenge(hash,true);var now=clock.instant();
            if(user==null || !user.status().equals("active") || user.verifiedAt()!=null || challenge.consumedAt()!=null || !challenge.expiresAt().isAfter(now)) return false;
            // Only the email owner completing this one-use challenge chooses the usable password.
            var passwordHash=passwords.encode(password);
            store.update("update auth_challenges set consumed_at=? where id=?",at(now),challenge.id());
            store.update("update users set password_hash=?,email_verified_at=?,updated_at=? where id=?",passwordHash,at(now),at(now),user.id());return true;
        });
        if(!Boolean.TRUE.equals(done)) throw new AuthFailure(400,"INVALID_CHALLENGE");
    }
    public Tokens login(Login request) {
        var found=store.byEmail(request.email(),false);
        boolean matches=request.password().getBytes(StandardCharsets.UTF_8).length<=72 && passwords.matches(request.password(),found==null?dummyPassword:found.passwordHash());
        if(!matches || found==null) throw AuthFailure.unauthorized();
        Tokens result=tx.execute(status->{
            var user=store.byId(found.id(),true);
            if(user==null || !user.canLogin() || !user.passwordHash().equals(found.passwordHash())) return null;
            var now=clock.instant();
            store.update("update users set last_login_at=?,updated_at=? where id=?",at(now),at(now),user.id());
            return session(user,UUID.randomUUID(),null,now.plus(properties.refreshTtl()));
        });
        if(result==null) throw AuthFailure.unauthorized(); return result;
    }
    public Tokens refresh(String token) {
        Tokens result=tx.execute(status->{
            var hash=TokenSecrets.hash(token);var found=store.session(hash,false);
            if(found==null) return null;
            // All mutating flows lock user first, then challenge/session, to avoid deadlock.
            var user=store.byId(found.userId(),true);var current=store.session(hash,true);
            if(current.revokedAt()!=null) {store.revokeFamily(current.familyId(),"refresh_reuse");return null;}
            if(user==null || !user.canLogin() || !current.expiresAt().isAfter(clock.instant())) {
                store.revokeFamily(current.familyId(),"expired_or_inactive"); return null;
            }
            store.update("update auth_sessions set revoked_at=?,last_used_at=?,revocation_reason='rotated' where id=?",at(clock.instant()),at(clock.instant()),current.id());
            return session(user,current.familyId(),current.id(),current.expiresAt());
        });
        // Throw outside the transaction so reuse revocation is committed.
        if(result==null) throw AuthFailure.unauthorized();return result;
    }
    public void logout(String token) {
        tx.executeWithoutResult(status->{
            var current=store.session(TokenSecrets.hash(token),false);
            if(current!=null) {store.byId(current.userId(),true);store.revokeFamily(current.familyId(),"logout");}
        });
    }
    public Me me(UUID id) {
        var user=store.byId(id,false);
        if(user==null || !user.canLogin()) throw AuthFailure.unauthorized();
        return new Me(user.id(),user.email(),user.displayName(),user.role());
    }
    private Tokens session(IdentityStore.User user,UUID family,UUID previous,Instant expiresAt) {
        var id=UUID.randomUUID();var refresh=TokenSecrets.create();
        store.update("insert into auth_sessions(id,user_id,family_id,rotated_from_id,refresh_token_hash,created_at,expires_at) values (?,?,?,?,?,?,?)",id,user.id(),family,previous,TokenSecrets.hash(refresh),at(clock.instant()),at(expiresAt));
        return new Tokens(access.issue(user,id),refresh,"Bearer",properties.accessTtl().toSeconds());
    }
    static void validatePassword(String password) {
        if(password==null || password.length()<12 || password.getBytes(StandardCharsets.UTF_8).length>72)
            throw new AuthFailure(400,"INVALID_REQUEST");
    }
    private static OffsetDateTime at(Instant time) {return time.atOffset(ZoneOffset.UTC);}
}
