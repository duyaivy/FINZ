# Issue #14 — Khôi phục mật khẩu

- URL: https://github.com/duyaivy/FINZ/issues/14
- Agent/ngày: Codex, 2026-12-29; nhánh ai/issue-14-be-13-p1-sprint-1-kh-i-ph-c-m-t-kh-u.
- Tổng thể local: PASS; code-head CI PASS; final evidence-head được cập nhật ở PR body.

## Tiêu chí nghiệm thu

| Tiêu chí | Trạng thái | Bằng chứng |
| --- | --- | --- |
| Reset hợp lệ, mật khẩu mới BCrypt, revoke mọi session | PASS | passwordResetChangesPasswordAndRevokesEveryLoginFamily; login cũ401/mới200, cả hai login families bị revoke, auth_version tăng |
| Token cũ/hết hạn/đã dùng thất bại | PASS | resetRejectsExpiryReplayWrongPurposeAndOldTokenAfterResend, concurrentPasswordResetHasOnlyOneWinner |
| Hash token, hạn dùng, giới hạn thử/resend | PASS | V4 failed_attempts 0..5; token sai5 lần bị consume; cooldown và cap5 mail/giờ; token_hash không chứa raw token |
| Email không tồn tại response trung tính | PASS | absent/unverified/suspended/cooldown/mail failure trả202 cùng body, không gửi mail cho ineligible |
| Có test, không log token/password | PASS | 39 test; review source chỉ fixed warning, DTO Reset redacted; không claim đã capture log bằng test (xem minor) |
| Review/hướng dẫn/không secret | PASS | Review độc lập không Critical/Important; docs/api/auth.md và database README; diff đã kiểm tra |

## Kiến trúc và Graphify

Baseline #5/#6 đã có IdentityStore/VerificationMail, user-first transaction locking, JWT auth_version và session check. Thêm PasswordResetService riêng trong identity.internal; public controller dùng DTO Reset, hai POST allowlist explicit. Password reset purpose đã có schema; V4 thêm failed_attempts integer NOT NULL DEFAULT0 CHECK0..5, không sửa migration cũ hoặc thêm business table.

Token là challengeId.secret, secret random32bytes, chỉ SHA256 toàn token lưu DB, constant-time so hash. Lookup challenge purpose=password_reset, lock user rồi challenge; sai secret commit counter trước throw. Issuance limit account dưới user lock, TTL15m có cấu hình tối đa1h, cooldown ít nhất60s, cap5/giờ. Reset success atomically BCrypt password, auth_version++, consume reset challenges và revoke mọi family. Không trả access token mới. SMTP failure rollback, response generic. Không tự đổi status/email_verified để bypass account lock.

Lệnh `graphify query "IdentityService IdentityStore auth_challenges VerificationMail AuthProperties" --graph graphify-out/graph.json --depth 1` dẫn tới service/store/mail/schema; cross-check source trước sửa. `bash .ai/scripts/graph.sh` local deterministic; graph integrity/source hashes/FINZ scopes PASS; graph dưới1MB, đường dẫn tương đối, không credential/cache/browser artifacts được stage.

Kế hoạch: [.ai/plans/issue-14.md](../plans/issue-14.md). Files: PasswordResetService, IdentityStore (ResetChallenge lookup), VerificationMail (sendReset), AuthController/AuthDtos (forgot/reset), IdentitySecurity (exact allowlist), application.yml (AUTH_RESET_TTL), V4 migration, AuthIntegrationTests, Auth/database docs, plan/report/graph.

## Kiểm chứng

Root worktree, Java21; final runner dùng `TEST_DATABASE_URL=jdbc:postgresql://localhost:55432/finz_issue_14_test`, PostgreSQL17 disposable không volume dữ liệu thật. Các flow HTTP dùng JWT/BCrypt/Flyway thật, mail transport substitute trong process.

| Kiểm tra | Trạng thái | Lệnh / cwd | Exit | Bằng chứng |
| --- | --- | --- | --- | --- |
| RED | PASS | bash mvnw -B -Dtest=AuthIntegrationTests#passwordResetChangesPasswordAndRevokesEveryLoginFamily+resetLocksChallengeAfterFiveWrongSecrets test / apps/api | 1 | 2 failures: route chưa public/triển khai trước feature |
| GREEN unit/integration/regression | PASS | bash .ai/scripts/check.sh api / root | 0 | test+verify exit0, 39 tests, Failures0 Errors0 Skipped0; BUILD SUCCESS |
| Build | PASS | runner bash mvnw -B verify / apps/api | 0 | JAR repackaged, BUILD SUCCESS |
| Module boundaries | PASS | ModularityTests trong runner | 0 | Không có import internal cross-module |
| Concurrent reset và reset/refresh | PASS | AuthIntegrationTests trong runner | 0 | Một reset204/một400; refresh200 hoặc401 và token cũ đều401 sau reset commit |
| Workflow | PASS | bash .ai/scripts/check.sh workflow / root | 0 | guards/shell-syntax/whitespace exit0 |
| Lint API riêng | NOT RUN | Không có plugin | — | Không suy luận PASS |
| Client UI, SMTP provider thực | NOT RUN | Ngoài scope backend; không có provider credentials | — | Test dùng mail substitute, không chứng minh inbox delivery |
| Review độc lập | PASS | review_issue14 | — | Không Critical/Important; hai minor test coverage ghi bên dưới |

Lần full suite đầu FAIL: fixture expiry đặt expires_at trước created_at vi phạm constraint challenges_expiry. Sửa fixture dịch cả created_at về quá khứ, giữ nguyên database constraint; full test+verify39 tests xanh. Không nới schema để làm test pass.

## Commit, PR và CI

- SHA mã nguồn đã kiểm thử: a06005431f9029f24062ed2ab326f8415a12021f (nội dung khớp full suite39 tests trước commit).
- PR: https://github.com/duyaivy/FINZ/pull/79.
- CI code-head: PASS — https://github.com/duyaivy/FINZ/actions/runs/52564443065 trên SHA a06005431f9029f24062ed2ab326f8415a12021f; api/admin/mobile/docker/tooling/checks SUCCESS, release SKIPPED đúng điều kiện PR. CI evidence-head sẽ được quan sát và ghi ở PR body.

## Rủi ro, giới hạn và minor deferred

- Minor từ review: case wrong-purpose hiện dùng verification token đã consume/format khác, nên không trực tiếp chạm DB purpose filter; source đã kiểm tra SQL predicate nhưng chưa có reset-shaped wrong-purpose fixture.
- Minor từ review: test tên LogSecrets chỉ assert HTTP body; chưa capture/assert logger output. Source warning là literal cố định, không log input/exception, DTO secret redacted; không claim tự động test log capture.
- Gateway cần IP/global rate limits; backend có account issuance limit và per-challenge attempt cap, không thay thế capacity protection nhiều instance. Generic response không chứng minh constant-time (SMTP đồng bộ).
- SMTP acceptance trước DB commit lỗi có thể gửi token không dùng được; resend là recovery, không có outbox trong schema. Cleanup lịch sử challenge/session và frontend reset UI chưa thuộc task này.
- Hai POST reset cần bổ sung vào OpenAPI khi tích hợp #7; Auth docs tại nhánh này mô tả đầy đủ request/response. Các PR cùng sửa AuthIntegrationTests/IdentitySecurity/graph; tích hợp cần giữ cả thay đổi, không merge/deploy ở đây.

## PR #79 conflict repair — 2026-12-30

This section supersedes the historical integration warnings and validation results above for the updated branch. Original PR head: `4bb7baee856b72ca1ab7b6e9ed52ba12c58fd86f`; incorporated main: `bce146e951ad90c9a5aa43b09bf94de8bd335350`.

Conflict reproduction: `git merge --no-commit --no-ff origin/main`, root, exit 1 (AuthIntegrationTests plus three graph artifacts). Combined both test sections and retained the automatically merged test imports. Shared ApiErrors/AuthFailure handling, method authorization/ownership, strict CORS/correlation and the two explicit public reset POSTs are retained. No original migrations or existing security tests were weakened. Added the two reset operations and Reset schema to OpenAPI and updated the auth documentation integration note. No new runtime behavior was requested, so no new behavior RED/GREEN cycle is claimed.

Graph commands: `graphify query "PasswordResetService AuthIntegrationTests IdentitySecurity AuthDtos" --graph graphify-out/graph.json --depth 1 --budget 1800` and `graphify query "openapi contract AuthController" --graph graphify-out/graph.json --depth 1 --budget 1200`. Cross-checked actual test/controller/DTO/security/service/store/mail/migration source. Restored the HEAD graph snapshot for querying while graph files had conflict markers, then regenerated from the resolved tree with `bash .ai/scripts/graph.sh`.

| Check | Result | Command / cwd | Exit | Evidence |
| --- | --- | --- | --- | --- |
| Compile production/tests and unit/module regression | PASS | `JAVA_HOME=<Java21> bash mvnw -B -Dtest=ModularityTests,CorsConfigTests,PageContractTests test` / apps/api | 0 | 6 tests, 0 failures/errors/skipped; BUILD SUCCESS |
| Parent regression preservation | PASS | Compare @Test methods against both Git parents / root | 0 | All 31 PR methods and all 30 main methods retained; 38 combined integration methods |
| OpenAPI consistency | PASS | Parse JSON, resolve local refs, check operationIds and compare existing paths/schemas with main / root | 0 | Existing operations/schemas unchanged; both reset POSTs public, matching DTOs, 202/204 and shared errors/correlation documented |
| Graph regeneration | PASS | `bash .ai/scripts/graph.sh`; `python3 .ai/scripts/validate_graph.py` / root | 0 | Before evidence updates: 1068 nodes / 1813 edges; local deterministic extraction, relative source paths, no private/cache/browser artifacts staged |
| Local full integration/build | BLOCKED | PostgreSQL prerequisite / root | — | No PostgreSQL server or Docker daemon available in this session; libpq client only. Full suite uses CI disposable PostgreSQL service |
| Independent reviewer | NOT RUN | Serial review against both parents / root | — | No separate reviewer for conflict repair; checked retained tests, reset allowlist and shared advice, no auth/schema relaxation |
| Workflow runner | PASS | `bash .ai/scripts/check.sh workflow` / root | 0 | 14 guard tests OK; shell syntax and whitespace PASS |
| Updated code-head CI | PASS | `gh run view 52751331627` / root | 0 | All six required jobs success; release skipped by PR condition |

### Conflict repair publication and CI evidence

- Tested repair SHA: `9b0d57d6e49f368bf4e7f15c170bbc45a61f5155`, incorporating main `bce146e951ad90c9a5aa43b09bf94de8bd335350` without rewriting history.
- GitHub reported MERGEABLE after publication. No PR merge/deployment performed.
- `bash .ai/scripts/check.sh api`, CI root, test exit 0 and verify exit 0. Downloaded api-evidence Surefire XML: **51 tests, 0 failures, 0 errors, 0 skipped**. PostgreSQL17 is isolated in CI. Local PostgreSQL limitation remains explicit and is covered by successful CI integration/build.
- CI code-head: https://github.com/duyaivy/FINZ/actions/runs/52751331627, conclusion success on this exact SHA.

| Code-head CI job | Result | Evidence |
| --- | --- | --- |
| tooling | PASS | [CI](https://github.com/duyaivy/FINZ/actions/runs/52751331627/job/163268768777) |
| mobile | PASS | [CI](https://github.com/duyaivy/FINZ/actions/runs/52751331627/job/163268769114) |
| api | PASS | [CI](https://github.com/duyaivy/FINZ/actions/runs/52751331627/job/163268769119) |
| admin | PASS | [CI](https://github.com/duyaivy/FINZ/actions/runs/52751331627/job/163268769133) |
| docker | PASS | [CI](https://github.com/duyaivy/FINZ/actions/runs/52751331627/job/163268769407) |
| checks | PASS | [CI](https://github.com/duyaivy/FINZ/actions/runs/52751331627/job/163270755492) |

Separate API lint is NOT RUN because none is configured. Live SMTP provider delivery and frontend reset UI remain NOT RUN/outside this backend integration scope. Independent conflict-repair review is NOT RUN; serial review is documented above.

Evidence is committed separately. Final evidence-head SHA, check statuses and links are recorded in the PR body to avoid a self-referential commit SHA.
