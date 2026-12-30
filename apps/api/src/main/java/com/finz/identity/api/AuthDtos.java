package com.finz.identity.api;

import jakarta.validation.constraints.*;
import java.util.*;

public final class AuthDtos {
    private AuthDtos() {}
    public static String normalizeEmail(String email) { return email==null?null:email.strip().toLowerCase(Locale.ROOT); }
    public record Register(@NotBlank @Email @Size(max=254) String email,
            @NotBlank @Size(min=12,max=72) String password, @NotBlank @Size(max=100) String displayName) {
        public Register { email=normalizeEmail(email); displayName=displayName==null?null:displayName.strip(); }
        @Override public String toString() { return "Register[redacted]"; }
    }
    public record Login(@NotBlank @Email @Size(max=254) String email, @NotBlank @Size(max=72) String password) {
        public Login { email=normalizeEmail(email); }
        @Override public String toString() { return "Login[redacted]"; }
    }
    public record EmailRequest(@NotBlank @Email @Size(max=254) String email) {
        public EmailRequest { email=normalizeEmail(email); }
    }
    public record Verify(@NotBlank @Size(max=128) String token,
            @NotBlank @Size(min=12,max=72) String password) {
        @Override public String toString() { return "Verify[redacted]"; }
    }
    public record Reset(@NotBlank @Size(max=128) String token,
            @NotBlank @Size(min=12,max=72) String password) {
        @Override public String toString() { return "Reset[redacted]"; }
    }
    public record Refresh(@NotBlank @Size(max=128) String refreshToken) {
        @Override public String toString() { return "Refresh[redacted]"; }
    }
    public record Tokens(String accessToken, String refreshToken, String tokenType, long expiresIn) {
        @Override public String toString() { return "Tokens[redacted]"; }
    }
    public record Me(UUID id, String email, String displayName, String role) {}
}
