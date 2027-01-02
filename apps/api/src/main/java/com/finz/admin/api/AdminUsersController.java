package com.finz.admin.api;

import com.finz.admin.internal.AdminUsersService;
import com.finz.identity.api.AdminAccounts;
import com.finz.shared.api.PageResponse;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import java.util.UUID;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/admin/users")
public class AdminUsersController {
    private final AdminUsersService service;
    public AdminUsersController(AdminUsersService service){this.service=service;}
    public record ChangeStatus(@NotNull @Pattern(regexp="active|suspended") String status) {}

    @GetMapping
    public ResponseEntity<PageResponse<AdminAccounts.Account>> search(
            @RequestParam(required=false) String q,@RequestParam(required=false) String role,
            @RequestParam(required=false) String status,@RequestParam(defaultValue="0") int page,
            @RequestParam(defaultValue="20") int size) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(service.search(q,role,status,page,size));
    }
    @PatchMapping("/{userId}/status")
    public ResponseEntity<AdminAccounts.Account> changeStatus(@PathVariable UUID userId,@Valid @RequestBody ChangeStatus request) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(service.changeStatus(userId,request.status()));
    }
}
