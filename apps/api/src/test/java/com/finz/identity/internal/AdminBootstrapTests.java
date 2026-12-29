package com.finz.identity.internal;
import static org.assertj.core.api.Assertions.*;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.transaction.support.TransactionTemplate;
import java.util.UUID;
@SpringBootTest @ActiveProfiles("test")
class AdminBootstrapTests {
    @Autowired IdentityStore store;
    @Autowired PasswordEncoder passwords;
    @Autowired AuthProperties properties;
    @Autowired TransactionTemplate tx;
    AuthProperties config(String email) { return new AuthProperties(properties.jwtSecret(),properties.issuer(),properties.accessTtl(),properties.refreshTtl(),properties.verificationTtl(),properties.resendCooldown(),properties.mailFrom(),true,email,"bootstrap-only-password"); }
    @Test void createsVerifiedAdminOnceWithoutResettingCredentials() {
        var email=UUID.randomUUID()+"@example.com";
        var runner=new AdminBootstrap(store,passwords,config(email),tx);
        runner.run(null);var user=store.byEmail(email,false);
        assertThat(user.role()).isEqualTo("admin");assertThat(user.canLogin()).isTrue();
        assertThat(passwords.matches("bootstrap-only-password",user.passwordHash())).isTrue();
        runner.run(null);assertThat(store.byEmail(email,false).passwordHash()).isEqualTo(user.passwordHash());
    }
    @Test void refusesToPromoteAnExistingPublicUser() {
        var email=UUID.randomUUID()+"@example.com";store.insertUser(UUID.randomUUID(),email,"hash","Learner");
        assertThatThrownBy(()->new AdminBootstrap(store,passwords,config(email),tx).run(null)).isInstanceOf(IllegalStateException.class);
        assertThat(store.byEmail(email,false).role()).isEqualTo("user");
    }
}
