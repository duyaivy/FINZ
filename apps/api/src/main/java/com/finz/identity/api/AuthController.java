package com.finz.identity.api;

import com.finz.identity.api.AuthDtos.*;
import com.finz.identity.internal.IdentityService;
import jakarta.validation.Valid;
import java.util.*;
import org.springframework.http.*;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    private static final org.slf4j.Logger LOG=org.slf4j.LoggerFactory.getLogger(AuthController.class);
    private final IdentityService identity;
    private final com.finz.identity.internal.PasswordResetService passwordReset;
    public AuthController(IdentityService identity, com.finz.identity.internal.PasswordResetService passwordReset) {
        this.identity=identity;this.passwordReset=passwordReset;
    }
    private static final Map<String,String> ACCEPTED=Map.of("message","If eligible, verification instructions will be sent.");
    @PostMapping("/register") ResponseEntity<?> register(@Valid @RequestBody Register body) {
        try { identity.register(body); }
        catch (org.springframework.mail.MailException ignored) { LOG.warn("Verification mail delivery failed; registration transaction rolled back"); }
        return accepted();
    }
    @PostMapping("/resend-verification") ResponseEntity<?> resend(@Valid @RequestBody EmailRequest body) {
        try { identity.resend(body.email()); }
        catch (org.springframework.mail.MailException ignored) { LOG.warn("Verification mail delivery failed; resend transaction rolled back"); }
        return accepted();
    }
    @PostMapping("/forgot-password") ResponseEntity<?> forgotPassword(@Valid @RequestBody EmailRequest body) {
        try { passwordReset.request(body.email()); }
        catch (org.springframework.mail.MailException ignored) { LOG.warn("Password reset mail delivery failed; transaction rolled back"); }
        return ResponseEntity.accepted().cacheControl(CacheControl.noStore())
                .body(Map.of("message","If eligible, password reset instructions will be sent."));
    }
    @PostMapping("/reset-password") ResponseEntity<Void> resetPassword(@Valid @RequestBody Reset body) {
        passwordReset.reset(body.token(),body.password());
        return ResponseEntity.noContent().cacheControl(CacheControl.noStore()).build();
    }
    @PostMapping("/verify-email") ResponseEntity<Void> verify(@Valid @RequestBody Verify body) {
        identity.verify(body.token(),body.password());return ResponseEntity.noContent().cacheControl(CacheControl.noStore()).build();
    }
    @PostMapping("/login") ResponseEntity<Tokens> login(@Valid @RequestBody Login body) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(identity.login(body));
    }
    @PostMapping("/refresh") ResponseEntity<Tokens> refresh(@Valid @RequestBody Refresh body) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(identity.refresh(body.refreshToken()));
    }
    @PostMapping("/logout") ResponseEntity<Void> logout(@Valid @RequestBody Refresh body) {
        identity.logout(body.refreshToken());return ResponseEntity.noContent().cacheControl(CacheControl.noStore()).build();
    }
    @GetMapping("/me") ResponseEntity<Me> me(@AuthenticationPrincipal Jwt jwt) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(identity.me(UUID.fromString(jwt.getSubject())));
    }
    private static ResponseEntity<?> accepted() { return ResponseEntity.accepted().cacheControl(CacheControl.noStore()).body(ACCEPTED); }
}
