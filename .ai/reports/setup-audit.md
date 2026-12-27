# FINZ AI workflow setup audit

Historical setup-phase snapshot before the later publication request. For the
subsequent explicit commit/direct-main-push authorization, see `setup-publication.md`.

Date: 2026-12-27, macOS local execution. Overall status: BLOCKED only for completing
Claude runtime validation; a pre-existing mobile format check also fails.
The workflow/configuration is implemented and uncommitted on `ai/workflow-setup`.
No business logic, application test source or dependency lockfiles were changed.
No setup commit, push, PR, merge, deployment or remote branch deletion was performed.

## Environment audit and verified executable paths

Initial repository was clean on main; origin was exactly https://github.com/duyaivy/FINZ.
Base commit: `2d0e2778f687fe8aca5ff028d10f6c3a74ee7c6c`.
OS: macOS 26.5.1 (25F80), arm64. Existing instructions/Graphify project configuration
were absent. Existing working tools were retained.

| Tool | Verified runtime version | Executable / location | Action |
| --- | --- | --- | --- |
| Homebrew | 7.0.22 | /opt/homebrew/bin/brew | Retained |
| Git | 2.50.1 (Apple Git-155) | /usr/bin/git | Retained |
| GitHub CLI | 2.108.0 | /opt/homebrew/bin/gh | Retained |
| Python system | 3.15.3 | /opt/homebrew/bin/python3 | Retained; stdlib helper scripts only |
| uv | 0.12.15 | /opt/homebrew/bin/uv | Retained |
| Graphify Python | 3.12.14 | ~/.local/share/uv/tools/graphifyy/bin/python | Existing compatible isolated runtime |
| Java | OpenJDK 21.0.12 | /opt/homebrew/opt/openjdk@21/bin/java | Retained; JAVA_HOME required for Maven wrapper |
| Node | v24.18.0 | ~/.nvm/versions/node/v24.18.0/bin/node | Retained |
| npm | 11.16.0 | ~/.nvm/versions/node/v24.18.0/bin/npm | Retained |
| Flutter | 3.50.4 stable | /opt/homebrew/bin/flutter → /opt/homebrew/share/flutter/bin/flutter | Missing: installed official SDK through Homebrew, then upgraded stable for Dart constraint |
| Dart | 3.14.4 | /opt/homebrew/bin/dart | Bundled with Flutter |
| Codex CLI | 0.180.0 | ~/.nvm/versions/node/v24.18.0/bin/codex | Retained |
| Claude Code | 2.1.358 | ~/.nvm/versions/node/v24.18.0/bin/claude | Retained |
| Graphify | graphifyy 0.9.126 | ~/.local/bin/graphify | Existing uv tool retained, actual import metadata checked |
| Android command-line tools | Homebrew cask 17093898 / Android CLI 1.1.17205650 | /opt/homebrew/bin/sdkmanager and /opt/homebrew/bin/android | Missing tools installed from official Android archive |

Homebrew's Flutter receipt still says 3.50.1; the actual SDK is 3.50.4 after its
official `flutter upgrade`. The older SDK's Dart 3.14.0 failed FINZ's ^3.14.4
constraint; no manifest was weakened. Android tools were linked into the existing
Android SDK without overwriting files. Gradle installed its required NDK under
pre-existing accepted licenses; this setup did not run an automated license-accept loop.
Final `flutter doctor -v` marks Android toolchain PASS, with a duplicate-adb warning.
Xcode remains incomplete and CocoaPods absent: native iOS/macOS work is BLOCKED;
Android debug build is PASS. Do not change global Java merely because Android Studio
uses its bundled JDK 25; backend checks explicitly use Java 21.

## Authentication

| Check | Status | Actual observation |
| --- | --- | --- |
| gh auth status with network | PASS | Account duyaivy, keyring credential, repo access verified; no token exposed |
| gh API identity / assigned Issue read | PASS | duyaivy; FINZ Issue #71 open/assigned, full body, zero comments |
| codex login status | PASS | Logged in using ChatGPT |
| claude auth status (existing user settings) | PASS for configured credential only | loggedIn true; localhost proxy configured |
| Claude actual model request | BLOCKED | API Error: Connection refused (ECONNREFUSED) |
| Claude with project-only settings | BLOCKED | loggedIn false / authMethod none; native login required if chosen |

An initial sandboxed gh auth check could not resolve api.github.com and misleadingly
reported an invalid credential. Network-enabled verification succeeded, so no gh
re-authentication or credential replacement was needed. Claude's private user settings
were preserved; only safe provider/model fields were inspected. The developer was
asked to choose proxy repair or native login before dependent validation continues.

## Installed skills and verification

Official upstream documentation read before installation:
[Graphify](https://github.com/Graphify-Labs/graphify),
[Superpowers](https://github.com/obra/superpowers), and
[Flutter installation](https://docs.flutter.dev/install/manual).
Source refs, mechanisms and versions are recorded in `.ai/skills.lock.json`.

- Graphify official project installers ran separately for Codex and Claude.
  Actual files: `.codex/skills/graphify/SKILL.md`, `.claude/skills/graphify/SKILL.md`,
  plus each platform's eight reference documents. Codex native project discovery
  uses `.agents/skills/graphify`, a verified relative symlink to the official Codex copy.
  Official portable hook configuration is tracked; no machine-specific absolute hook paths.
- Codex Superpowers: official obra/superpowers native marketplace,
  plugin `superpowers@superpowers-dev`, 7.1.0, actual root
  `~/.codex/plugins/cache/superpowers-dev/superpowers/7.1.0/skills`.
- Claude Superpowers: existing official plugin 7.0.2 retained and registered at project
  scope via `claude plugin install superpowers@claude-plugins-official --scope project`.
  Actual root `~/.claude/plugins/cache/claude-plugins-official/superpowers/7.0.2/skills`.
- All nine required skill files exist independently for both agents: brainstorming
  (including requirements analysis), writing-plans, executing-plans,
  test-driven-development, systematic-debugging, subagent-driven-development,
  requesting-code-review, receiving-code-review and verification-before-completion.
  No extra overlapping engineering plugin was installed. Different existing plugin
  versions follow one canonical FINZ policy; upgrade deliberately and revalidate.
- Codex's fresh runtime catalog and verification skill invocation/read were verified.
  Claude runtime discoverability remains BLOCKED by its provider, despite valid files.

Graphify redistributed skill files retain upstream license/notice texts under
`.ai/third-party/graphify/`. Superpowers stays in each official plugin cache; the
tracked bootstrap/provenance reproduces installation without vendoring a duplicate.

## Shared instructions and Issue-to-PR behavior

`AGENTS.md` and `CLAUDE.md` reference the same canonical policies:
`.ai/WORKFLOW.md`, `.ai/TESTING.md`, `.ai/GIT_POLICY.md`, `.ai/REPORTING.md` and
`.ai/GRAPHIFY.md`. CLAUDE.md imports AGENTS.md. Existing architecture docs and source
were inspected rather than assuming technologies or commands.

`issue.py` validates exact fetch and push repository URLs, API identity, an open
assigned Issue, full body and paginated comments. `start` fetches origin, atomically
claims a common-Git-dir lock, rejects existing Issue branches and creates an isolated
worktree under ignored `.ai/worktrees/` on `ai/issue-N-short-description` from origin/main.
It never commits or publishes. `verify-publish` checks branch/lock/assignment/origins
and clean intended state before publication. Ownership is local to a clone; separate
clones/machines need human coordination. Recovery never force-removes another agent's lock.

The policy requires requirements/architecture, Superpowers planning/TDD/debugging,
regression validation, full security/API/module review, Conventional Commits, explicit
feature push, PR with Closes #N, CI follow-up and evidence. No auto-merge/deploy/history
rewrite. The report uses a tested code SHA plus a separate evidence commit to avoid
an impossible self-referential SHA. Missing checks never become implicit passes.

## Actual validation results

| Check | Status | Command / working directory | Actual result |
| --- | --- | --- | --- |
| Initial guard test-first check | FAIL (expected red) | python3 -m unittest discover -s .ai/tests -v / root | Missing issue.py caused FileNotFoundError before implementation |
| Final guard tests | PASS | python3 -m unittest discover -s .ai/tests -v / root | 6 tests, OK, exit 0 |
| Shell syntax and tracked whitespace | PASS | bash .ai/scripts/check.sh workflow / root | guards, shell-syntax, whitespace each exit 0 |
| API unit/context/module tests | PASS | bash mvnw -B test / apps/api | Tests run: 2, Failures: 0, Errors: 0, Skipped: 0 |
| API verification/build | PASS | bash mvnw -B verify / apps/api with Java 21 | BUILD SUCCESS; modularity boundary test included |
| API standalone integration/lint | NOT RUN | POM inspection | No separate suite/plugin configured; context test is recorded as such |
| Admin dependencies | PASS | npm ci / apps/admin | Locked dependencies; audit found 0 vulnerabilities |
| Admin lint | PASS | npm run lint / apps/admin | oxlint, exit 0 |
| Admin build | PASS | npm run build / apps/admin | Vite built 17 modules, exit 0 |
| Admin tests/typecheck | NOT RUN | package.json inspection | No test/typecheck script or tsconfig; Vite build is not a substitute |
| Mobile dependencies | PASS | flutter pub get / apps/mobile | Resolved on Dart 3.14.4, exit 0 |
| Mobile lint/type analysis | PASS | flutter analyze / apps/mobile | No issues found, exit 0 |
| Mobile formatter | FAIL | dart format --output=none --set-exit-if-changed lib test / apps/mobile | Would change test/widget_test.dart; 2 files checked, 1 differs, exit 1; no file written |
| Mobile widget regression | PASS | flutter test / apps/mobile | 1 test, All tests passed!, exit 0 |
| Mobile Android build | PASS | flutter build apk --debug / apps/mobile | Built build/app/outputs/flutter-apk/app-debug.apk, exit 0 |
| Mobile standalone integration/iOS/macOS build | NOT RUN / BLOCKED | Configuration / doctor inspection | No integration_test suite; Xcode/CocoaPods unavailable |
| Source preservation | PASS | git diff -- apps | Empty: no application source/test/lockfile changes |
| Real Issue start/worktree ownership handoff | NOT RUN | Guard tests only | No business Issue was claimed during setup |
| Push/PR/CI end-to-end | NOT RUN | Explicit setup restriction | No setup publication authorized |

Raw command logs are ignored under `.ai/local/checks/` and `.ai/local/validation/`.
Relevant results above are retained in this tracked report for teammates. The final
mobile runner exited 1 because the existing formatter check fails; successful APK
build is not presented as a fully green mobile baseline. An earlier concurrent runner
edit caused an extra shell read error in a superseded run; the final stable-script
rerun produced only the real formatter failure. No tests were weakened or removed.

## Independent agents

See `.ai/reports/agent-validation.md` for per-agent evidence and limitations.
Codex independently read the policies, discovered nine skills, read the verification
and project Graphify skill, queried the shared graph, ran six tests, read assigned
Issue #71 after a scoped network retry and wrote its own evidence reports.
Claude's separate CLI attempt exited 1 before executing the smoke-test tools due to
its configured provider connection failure. File existence is not claimed as runtime proof.

## Sample daily workflow and evidence

1. Human creates Issue #123 with acceptance criteria and assigns themselves.
2. Open Codex or Claude Code locally at the FINZ root.
3. Send `Implement Issue #123`.
4. Agent follows `.ai/prompts/implement-issue.md` through evidence/PR/CI, retaining its lock.
5. Human reviews/merges; the agent never merges automatically.

`.ai/reports/issue-123.example.md` is an explicitly unexecuted example with every
required evidence field. `.ai/templates/issue-report.md` is the reusable template.
`.ai/SETUP.md` describes onboarding/auth, commands, local caches and independent validation.

## Remaining manual steps and limits

1. Repair the existing Claude localhost proxy or complete deliberate native login;
   rerun Claude's independent validation prompt. Runtime validation remains BLOCKED.
2. Review this uncommitted setup and have a human commit/share and integrate it into
   origin/main when ready. Issue worktrees start from origin/main and cannot inherit
   setup that exists only on a local setup branch. This task does not commit or merge.
3. Address existing mobile test formatting in a separately approved scope; the baseline
   stays FAIL. Backend/admin lack some dedicated checks; add them with real feature needs.
4. For iOS/macOS development install/initialize full Xcode and CocoaPods. Android is
   ready and built successfully; select one adb location locally if conflicts occur.
5. A real assigned Issue must later exercise commit/push/PR/CI. Local instructions
   are not GitHub branch protection; no repository protection/CI settings were changed.

Graph generation is local; HTML's vis-network CDN asset is a visualization dependency,
not a model/API extraction call. Offline viewing requires a cached asset. Graphify
manifest/runtime inference limitations and warnings are documented in GRAPHIFY.md.

## Final Graphify results and artifact review

Status: PASS. Local deterministic extraction; no model/API/backend requests.

Inputs: 66 files; scope counts: `{"apps/api/": 23, "apps/admin/": 8, "apps/mobile/": 17, "docs/": 2, "apps/api/src/main/java/com/finz/shared/": 4}` (shared is a subset of API).

Final graph: **285 nodes, 322 edges, 43 communities**.

Integrity/source-hash/scope validation PASS. Multigraph diagnostic: zero dangling/missing endpoints, exact duplicate edges or collapsed endpoint groups. Upstream repaired five field types and dropped zero nodes/edges. Fourteen config/code files yielded no structural symbols; external package dependencies and runtime HTTP relations remain limited as documented in GRAPHIFY.md.

Reviewed the shareable graph/report/coverage for size, usefulness, credentials and machine-specific paths. The final review caught absolute paths in Graphify skipped-source metadata; the adapter now normalizes them, and the validator enforces relative paths. Final scans found no host paths or detected credential patterns in the three shareable artifacts.

| Artifact | Bytes | Sharing |
| --- | --- | --- |
| `graphify-out/graph.json` | 181,225 | Reviewed/shareable |
| `graphify-out/GRAPH_REPORT.md` | 5,780 | Reviewed/shareable |
| `graphify-out/coverage.json` | 8,603 | Reviewed/shareable |
| `graphify-out/graph.html` | 226,309 | Local/ignored |
| `graphify-out/graph.graphml` | 236,485 | Local/ignored |
| `graphify-out/diagnostics.json` | 3,314 | Local/ignored |

Actual query findings:

```text
graphify explain ModuleHealthResponse --graph graphify-out/graph.json
Source: apps/api/src/main/java/com/finz/shared/api/ModuleHealthResponse.java L3
13 connections at query time, including six module controllers' imports/references.

graphify path IdentityHealthController.java ModuleHealthResponse --graph graphify-out/graph.json
Shortest path (1 hops): IdentityHealthController.java --imports [EXTRACTED]--> ModuleHealthResponse

graphify section "Modular monolith" --graph graphify-out/graph.json
Returned docs/architecture.md:L13-L22, including public-module-API boundary rules.
```

An ApiHealthController-to-ModuleHealthResponse query returned no directed path:
that controller returns a Map. The negative result was cross-checked in source.
Admin fetch/proxy and the intended-vs-implemented mobile HTTP connection were also
cross-checked. Graph cache/markers stay local; HTML currently uses a vis-network CDN asset.

Additional worktree integration: PASS in a temporary local shared clone with mocked
Issue metadata. Actual Git fetch/feature worktree creation, shared Git common dir,
preserved unrelated dirty status/content, source outside protected .git, duplicate
Issue branch rejection and token-owned release all passed. No real Issue was claimed;
no real-repository commit/push/PR was performed. Raw local result:
`.ai/local/validation/worktree-fixture.json`.

## Changed files / Git diff

See `.ai/reports/changed-files.md` for every new/modified file and symlink, sizes,
and Git's tracked diff summary. All changes are unstaged and uncommitted.
