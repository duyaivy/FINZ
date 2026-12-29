package com.finz.identity.internal;

import com.nimbusds.jose.jwk.source.ImmutableSecret;
import java.nio.charset.StandardCharsets;
import java.time.*;
import java.util.UUID;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.*;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.core.*;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.*;
import org.springframework.security.oauth2.server.resource.authentication.*;
import org.springframework.security.core.userdetails.*;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;

@Configuration
@org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity
@EnableConfigurationProperties(AuthProperties.class)
class IdentitySecurity {
    @Bean Clock authClock() { return Clock.systemUTC(); }
    @Bean PasswordEncoder passwordEncoder() { return new BCryptPasswordEncoder(12); }
    @Bean TransactionTemplate identityTransactions(PlatformTransactionManager manager) { return new TransactionTemplate(manager); }
    @Bean UserDetailsService noDefaultUsers() { return username->{ throw new UsernameNotFoundException("Use token authentication"); }; }
    @Bean JwtEncoder jwtEncoder(AuthProperties properties) {
        return new NimbusJwtEncoder(new ImmutableSecret<>(properties.jwtSecret().getBytes(StandardCharsets.UTF_8)));
    }
    @Bean JwtDecoder jwtDecoder(AuthProperties properties, IdentityStore store, Clock clock) {
        var key=new SecretKeySpec(properties.jwtSecret().getBytes(StandardCharsets.UTF_8),"HmacSHA256");
        var decoder=NimbusJwtDecoder.withSecretKey(key).macAlgorithm(MacAlgorithm.HS256).build();
        var timestamp=new JwtTimestampValidator(Duration.ZERO);timestamp.setClock(clock);
        OAuth2TokenValidator<Jwt> session=jwt->{
            try {
                if(jwt.getExpiresAt()==null || !jwt.getAudience().contains("finz-clients")) return invalid();
                UUID userId=UUID.fromString(jwt.getSubject());UUID sessionId=UUID.fromString(jwt.getClaimAsString("sid"));
                Object version=jwt.getClaims().get("ver");
                if(!(version instanceof Number number) || !store.validAccess(userId,sessionId,number.intValue(),jwt.getClaimAsString("role"))) return invalid();
                return OAuth2TokenValidatorResult.success();
            } catch(IllegalArgumentException e) {return invalid();}
        };
        decoder.setJwtValidator(new DelegatingOAuth2TokenValidator<>(timestamp,new JwtIssuerValidator(properties.issuer()),session));
        return decoder;
    }
    private static OAuth2TokenValidatorResult invalid() {
        return OAuth2TokenValidatorResult.failure(new OAuth2Error("invalid_token","Invalid authentication",null));
    }
    @Bean SecurityFilterChain identityFilterChain(HttpSecurity http) throws Exception {
        var roles=new JwtGrantedAuthoritiesConverter();roles.setAuthoritiesClaimName("role");roles.setAuthorityPrefix("ROLE_");
        var converter=new JwtAuthenticationConverter();converter.setJwtGrantedAuthoritiesConverter(roles);
        return http.cors(cors->{})
            // No cookie authentication: clients send bearer headers and refresh in JSON only.
            .csrf(csrf->csrf.disable()).sessionManagement(s->s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .requestCache(c->c.disable())
            .authorizeHttpRequests(a->a
                .dispatcherTypeMatchers(jakarta.servlet.DispatcherType.ERROR).permitAll()
                .requestMatchers(org.springframework.http.HttpMethod.GET,"/actuator/health","/api/health","/api/*/health").permitAll()
                .requestMatchers(org.springframework.http.HttpMethod.POST,"/api/auth/register","/api/auth/verify-email","/api/auth/resend-verification","/api/auth/login","/api/auth/refresh","/api/auth/logout").permitAll()
                .requestMatchers("/api/admin/**").hasAuthority("ROLE_admin").anyRequest().authenticated())
            .exceptionHandling(e->e.authenticationEntryPoint((req,res,ex)->error(res,401,"INVALID_CREDENTIALS"))
                .accessDeniedHandler((req,res,ex)->error(res,403,"FORBIDDEN")))
            .oauth2ResourceServer(o->o.jwt(j->j.jwtAuthenticationConverter(converter))
                .authenticationEntryPoint((req,res,ex)->error(res,401,"INVALID_CREDENTIALS")))
            .build();
    }
    private static void error(jakarta.servlet.http.HttpServletResponse response,int status,String code) throws java.io.IOException {
        response.setStatus(status);response.setContentType("application/json");response.setHeader("Cache-Control","no-store");
        response.getWriter().write("{\"code\":\""+code+"\",\"message\":\"Request could not be authorized\"}");
    }
}
