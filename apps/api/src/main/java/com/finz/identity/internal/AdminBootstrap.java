package com.finz.identity.internal;

import com.finz.identity.api.AuthDtos;
import java.util.UUID;
import org.springframework.boot.*;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionTemplate;

@Component
class AdminBootstrap implements ApplicationRunner {
    private final IdentityStore store;
    private final PasswordEncoder passwords;
    private final AuthProperties properties;
    private final TransactionTemplate tx;
    AdminBootstrap(IdentityStore store,PasswordEncoder passwords,AuthProperties properties,TransactionTemplate tx) {
        this.store=store;this.passwords=passwords;this.properties=properties;this.tx=tx;
    }
    @Override public void run(ApplicationArguments args) {
        if(!properties.adminBootstrapEnabled()) return;
        var email=AuthDtos.normalizeEmail(properties.adminEmail());
        if(email==null || email.length()>254 || !email.matches("[^\\s@]+@[^\\s@]+\\.[^\\s@]+"))
            throw new IllegalStateException("Bootstrap requires a valid ADMIN_EMAIL");
        IdentityService.validatePassword(properties.adminPassword());
        var hash=passwords.encode(properties.adminPassword());
        tx.executeWithoutResult(status->{
            boolean created=store.insertUser(UUID.randomUUID(),email,hash,"Administrator");
            var user=store.byEmail(email,true);
            // A pre-existing public account must never acquire admin via environment configuration.
            if(!created && !user.role().equals("admin"))
                throw new IllegalStateException("Bootstrap refuses to promote an existing account");
            if(created)
                store.update("update users set role='admin',email_verified_at=now(),updated_at=now() where id=?",user.id());
        });
    }
}
