package com.finz.identity.api;

import com.finz.identity.internal.OnboardingService;
import java.util.UUID;
import org.springframework.http.*;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/me")
public class OnboardingController {
    private final OnboardingService profiles;
    public OnboardingController(OnboardingService profiles) { this.profiles = profiles; }

    @GetMapping("/learning")
    ResponseEntity<OnboardingDtos.Snapshot> learning(@AuthenticationPrincipal Jwt jwt) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(profiles.read(UUID.fromString(jwt.getSubject())));
    }

    @PutMapping("/onboarding")
    ResponseEntity<OnboardingDtos.Snapshot> save(@AuthenticationPrincipal Jwt jwt, @RequestBody OnboardingDtos.Save request) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(profiles.save(UUID.fromString(jwt.getSubject()), request));
    }
}
