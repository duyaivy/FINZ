# Validation and baseline commands

Always reread `apps/api/pom.xml`, `apps/admin/package.json`, and
`apps/mobile/pubspec.yaml` plus existing tests; commands may evolve.
Use `.ai/scripts/check.sh api|admin|mobile|workflow` from the repository root.
Logs and exit codes go to ignored `.ai/local/checks/`; summarize sanitized evidence
in tracked reports. The runner returns nonzero on any executed failed command.
Do not treat a zero runner exit as proof that absent checks exist.

| Area | Commands currently discovered | Coverage / gaps |
| --- | --- | --- |
| API | `bash mvnw -B test`; `bash mvnw -B verify` in apps/api | JUnit context and Modulith boundary checks plus real PostgreSQL schema, HTTP Auth, admin bootstrap and demo seed integration tests; verify builds JAR and repeats the configured test lifecycle. Requires a disposable PostgreSQL test database (see docs/database/README.md). No separate lint plugin configured. Do not claim those ran. |
| Admin | `npm ci`; `npm run lint`; `npm run build` in apps/admin | oxlint and Vite. No test or typecheck script and no tsconfig currently present; build is not a substitute for tests/typecheck. New behavior requires an appropriate test in the Issue scope. |
| Mobile | `flutter pub get`; `flutter analyze`; `dart format --output=none --set-exit-if-changed lib test`; `flutter test`; `flutter build apk --debug` | Analyzer covers lint/static types. APK requires Android SDK/licenses. Use another configured target when relevant and document it. No separate integration_test suite currently present. |
| Workflow | `python3 -m unittest discover -s .ai/tests -v`; `bash -n .ai/scripts/*.sh`; `git diff --check` | Guard and tooling validation; no business logic tests added for setup. |

The Maven wrapper is tracked without executable permission, so use `bash mvnw` on
macOS. Set `JAVA_HOME` to a Java 21 JDK; the runner discovers Homebrew's Java 21 when
unset, validates major version and never rewrites shell profiles. System `java`
being on PATH alone does not guarantee Maven's Java discovery works.
Flutter contains Dart; do not install an unrelated incompatible Dart separately.
Android/iOS builds have host SDK requirements; report BLOCKED when absent.

For each change, choose focused red/green tests plus affected regression suites,
then a full affected-app build. API contract changes affect clients: inspect admin
and mobile call sites and validate them. Do not invent scripts such as npm test or
npm run typecheck when absent. Preserve locks; never upgrade dependencies just to
get setup checks passing. A failing baseline remains visible and must be explained.
