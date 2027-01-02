# Admin user management

Implemented routes require a verified active ADMIN bearer (`role=admin`). They expose account management only; they do not grant access to private spending/profile details or change roles. Responses use `Cache-Control: no-store` and the shared error/correlation contract. The existing admin resource page calls the list route when its mock mode is disabled; its mock remains available for development. Status action UI is a separate feature. Clients should render `displayName` from the minimal DTO.

## List users

`GET /api/v1/admin/users?page=0&size=20&q=learner&role=user&status=active`

- Zero-based `page >= 0`, `size` from 1 to 100 (default 20); stable `created_at ASC, id ASC` ordering.
- Optional `q` is trimmed, case-insensitive literal substring of email/displayName, at most 100 characters. `%`, `_` and SQL input are data, never a wildcard or expression.
- Optional `role`: `user` or `admin`; optional `status`: `active`, `suspended` or `disabled`. Invalid filters are 400.
- Result: `{items: [{id,email,displayName,role,status}], page,size,totalElements,totalPages}`. No password hashes, sessions, verification secrets, financial fields or learner preferences. An out-of-range page has empty items and retains totals.

## Suspend/reactivate

`PATCH /api/v1/admin/users/{userId}/status` with JSON `{"status":"suspended"}` or `{"status":"active"}` returns the same minimal account DTO. Actor identity is taken from the authenticated bearer, never the payload. Unknown JSON properties (including adminId or role) are rejected.

Only `active -> suspended` and `suspended -> active` are allowed. `disabled` is terminal for this API. No-op/repeated transition returns 409 `INVALID_STATE`; missing account is 404 `NOT_FOUND`; invalid body/UUID/filter is 400 `INVALID_REQUEST`. Anonymous is 401 `INVALID_CREDENTIALS`; USER is 403 `FORBIDDEN` even for its own account.

The last verified active administrator cannot be suspended (409 `LAST_ADMIN`); an unverified, suspended or disabled admin does not count as a usable fallback. Concurrent management changes are serialized using PostgreSQL transaction advisory lock `270027` across application instances. After waiting, the actor's current account and session are revalidated. Auth flows continue to acquire user row locks before session updates.

Each successful status transition increments `auth_version` and revokes **all** sessions of the target. Existing access and refresh tokens immediately stop working and remain invalid after reactivation. A reactivated account must log in again. Login/refresh lock the same user row, so they cannot leave a pre-change session usable after the status transaction commits.

Admin orchestration writes `admin_audit_logs` in the same transaction as the identity update/revocation: action `user.status.changed`, entity type `user`, actor/target UUIDs and changes `{"before":"active","after":"suspended"}` (or reverse). The audit contains no email, free text, password, token, private financial data or IP/device data. Failed/no-op requests create no audit. Audit failure rolls back the status/auth version/session change. Audit read/update/delete routes are not provided by this issue.

## Validation

Use only a disposable PostgreSQL test database as described in [database](../database/README.md):

```sh
bash .ai/scripts/check.sh api
```

`AdminUsersIntegrationTests` exercises real HTTP/JWT and PostgreSQL list/search/filter/pages, minimal DTOs, 401/403/ownership, invalid payload/state, last-admin/concurrent changes, stale waiting actor and atomic rollback on audit failure. `ModularityTests` verifies the narrow `identity::account-management` export and rejects internal cross-module dependencies. [OpenAPI](openapi.json) contains the implemented routes.
