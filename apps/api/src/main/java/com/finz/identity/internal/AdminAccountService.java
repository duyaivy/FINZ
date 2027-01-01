package com.finz.identity.internal;

import com.finz.identity.api.AdminAccounts;
import com.finz.shared.api.*;
import java.util.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.*;

@Service
@PreAuthorize("hasAuthority('ROLE_admin')")
public class AdminAccountService implements AdminAccounts {
    private final JdbcTemplate jdbc;
    private final IdentityStore store;

    public AdminAccountService(JdbcTemplate jdbc, IdentityStore store) {this.jdbc=jdbc;this.store=store;}

    @Override
    public PageResponse<Account> search(String query, String role, String status, int page, int size) {
        var pagination=new PageRequest(page,size);
        String q=query==null?"":query.strip();
        if(q.length()>100 || role!=null && !Set.of("user","admin").contains(role)
                || status!=null && !Set.of("active","suspended","disabled").contains(status))
            throw new ApiFailure(400,"INVALID_REQUEST");
        actor(false);
        var where=new StringBuilder(" where 1=1");var args=new ArrayList<Object>();
        if(!q.isEmpty()) {
            String escaped=q.toLowerCase(Locale.ROOT).replace("!","!!").replace("%","!%").replace("_","!_");
            where.append(" and (lower(email) like ? escape '!' or lower(display_name) like ? escape '!')");
            args.add("%"+escaped+"%");args.add("%"+escaped+"%");
        }
        if(role!=null){where.append(" and role::text=?");args.add(role);}
        if(status!=null){where.append(" and status::text=?");args.add(status);}
        long total=jdbc.queryForObject("select count(*) from users"+where,Long.class,args.toArray());
        args.add(size);args.add(pagination.offset());
        var items=jdbc.query("select id,email,display_name,role::text,status::text from users"+where+" order by created_at,id limit ? offset ?",
                (rs,n)->new Account(rs.getObject("id",UUID.class),rs.getString("email"),rs.getString("display_name"),rs.getString("role"),rs.getString("status")),args.toArray());
        return new PageResponse<>(items,page,size,total);
    }

    @Override
    @Transactional(propagation=Propagation.MANDATORY)
    public StatusChange changeStatus(UUID userId, String status) {
        if(userId==null || status==null || !Set.of("active","suspended").contains(status))
            throw new ApiFailure(400,"INVALID_REQUEST");
        // Serialize only administrative mutations, including across application instances.
        // All auth flows lock the user before its sessions; preserve that order here.
        jdbc.execute("select pg_advisory_xact_lock(270027)");
        var admin=actor(true);
        var target=store.byId(userId,true);
        if(target==null)throw new ApiFailure(404,"NOT_FOUND");
        if(target.status().equals("disabled") || target.status().equals(status))throw new ApiFailure(409,"INVALID_STATE");
        if(target.role().equals("admin") && target.canLogin() && status.equals("suspended")
                && store.count("select count(*) from users where role='admin' and status='active' and email_verified_at is not null")<=1)
            throw new ApiFailure(409,"LAST_ADMIN");
        store.update("update users set status=?::user_status,auth_version=auth_version+1,updated_at=now() where id=?",status,userId);
        store.update("update auth_sessions set revoked_at=coalesce(revoked_at,now()),revocation_reason='admin_status_change' where user_id=?",userId);
        return new StatusChange(admin.id(),new Account(target.id(),target.email(),target.displayName(),target.role(),status),target.status());
    }

    private IdentityStore.User actor(boolean lock) {
        var authentication=SecurityContextHolder.getContext().getAuthentication();
        if(!(authentication instanceof JwtAuthenticationToken jwt) || !jwt.isAuthenticated())throw new AccessDeniedException("FORBIDDEN");
        UUID id;
        try {id=UUID.fromString(jwt.getToken().getSubject());}catch(IllegalArgumentException e){throw new AccessDeniedException("FORBIDDEN");}
        var admin=store.byId(id,lock);
        if(admin==null || !admin.canLogin() || !admin.role().equals("admin"))throw new AccessDeniedException("FORBIDDEN");
        try {
            Object version=jwt.getToken().getClaims().get("ver");
            UUID sessionId=UUID.fromString(jwt.getToken().getClaimAsString("sid"));
            if(!(version instanceof Number number) || !store.validAccess(id,sessionId,number.intValue(),"admin"))
                throw new AccessDeniedException("FORBIDDEN");
        } catch(IllegalArgumentException e){throw new AccessDeniedException("FORBIDDEN");}
        return admin;
    }
}
