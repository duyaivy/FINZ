package com.finz.identity.api;

import com.finz.shared.api.PageResponse;
import java.util.UUID;

/** Narrow account management boundary; it exposes neither credentials nor learner finances. */
@org.springframework.modulith.NamedInterface("account-management")
public interface AdminAccounts {
    record Account(UUID id, String email, String displayName, String role, String status) {}
    record StatusChange(UUID actorId, Account account, String previousStatus) {}

    PageResponse<Account> search(String query, String role, String status, int page, int size);
    StatusChange changeStatus(UUID userId, String status);
}
