package com.finz.admin.internal;

import com.finz.identity.api.AdminAccounts;
import com.finz.shared.api.PageResponse;
import java.util.UUID;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@PreAuthorize("hasAuthority('ROLE_admin')")
public class AdminUsersService {
    private final AdminAccounts accounts;
    private final JdbcTemplate jdbc;

    public AdminUsersService(AdminAccounts accounts,JdbcTemplate jdbc){this.accounts=accounts;this.jdbc=jdbc;}

    public PageResponse<AdminAccounts.Account> search(String query,String role,String status,int page,int size) {
        return accounts.search(query,role,status,page,size);
    }

    @Transactional
    public AdminAccounts.Account changeStatus(UUID userId,String status) {
        var change=accounts.changeStatus(userId,status);
        // Values are server-validated status literals; no submitted text or PII enters the audit.
        jdbc.update("""
                insert into admin_audit_logs(id,admin_id,action,entity_type,entity_id,changes)
                values (?,?,'user.status.changed','user',?,jsonb_build_object('before',?::text,'after',?::text))
                """,UUID.randomUUID(),change.actorId(),userId,change.previousStatus(),change.account().status());
        return change.account();
    }
}
