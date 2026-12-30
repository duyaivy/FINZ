package com.finz.identity.api;

import java.util.UUID;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;
import org.springframework.stereotype.Component;

/** Public module policy: administrator authority does not bypass personal-data ownership. */
@org.springframework.modulith.NamedInterface("authorization")
@Component("ownership")
public class Ownership {
    public boolean isOwner(UUID ownerId) {
        var authentication = SecurityContextHolder.getContext().getAuthentication();
        return ownerId != null && authentication instanceof JwtAuthenticationToken jwt
                && jwt.isAuthenticated() && ownerId.toString().equals(jwt.getToken().getSubject());
    }
}
