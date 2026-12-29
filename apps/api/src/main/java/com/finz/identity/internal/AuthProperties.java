package com.finz.identity.internal;

import java.nio.charset.StandardCharsets;
import java.time.Duration;
import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties("finz.auth")
public record AuthProperties(String jwtSecret, String issuer, Duration accessTtl, Duration refreshTtl,
        Duration verificationTtl, Duration resendCooldown, String mailFrom,
        boolean adminBootstrapEnabled, String adminEmail, String adminPassword) {
    public AuthProperties {
        if (jwtSecret == null || jwtSecret.getBytes(StandardCharsets.UTF_8).length < 32)
            throw new IllegalArgumentException("JWT_SECRET must contain at least 32 bytes");
        positive(accessTtl, "access TTL"); positive(refreshTtl, "refresh TTL");
        positive(verificationTtl, "verification TTL"); positive(resendCooldown, "resend cooldown");
        if (accessTtl.compareTo(Duration.ofHours(1)) > 0 || refreshTtl.compareTo(Duration.ofDays(90)) > 0)
            throw new IllegalArgumentException("Auth token TTL exceeds supported maximum");
    }
    private static void positive(Duration value, String name) {
        if (value == null || value.isNegative() || value.isZero())
            throw new IllegalArgumentException("Invalid " + name);
    }
    @Override public String toString() { return "AuthProperties[redacted]"; }
}
