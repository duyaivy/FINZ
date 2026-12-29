package com.finz.identity.internal;

import java.time.*;
import java.util.*;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.*;
import org.springframework.stereotype.Component;

@Component
class AccessTokens {
    private final JwtEncoder encoder;
    private final AuthProperties properties;
    private final Clock clock;
    AccessTokens(JwtEncoder encoder, AuthProperties properties, Clock clock) { this.encoder=encoder; this.properties=properties; this.clock=clock; }
    String issue(IdentityStore.User user, UUID session) {
        var now=clock.instant();
        var claims=JwtClaimsSet.builder().issuer(properties.issuer()).subject(user.id().toString())
            .audience(List.of("finz-clients")).issuedAt(now).expiresAt(now.plus(properties.accessTtl()))
            .id(UUID.randomUUID().toString()).claim("sid",session.toString()).claim("ver",user.authVersion()).claim("role",user.role()).build();
        return encoder.encode(JwtEncoderParameters.from(JwsHeader.with(MacAlgorithm.HS256).build(),claims)).getTokenValue();
    }
}
