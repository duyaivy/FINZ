# Local containers, CI, releases and Coolify

## Local development

Both direct Java startup and Compose use PostgreSQL/Flyway; see [database setup](database/README.md) and [Auth configuration](api/auth.md). For Compose:

```sh
cp .env.example .env
# Edit POSTGRES_PASSWORD and generate JWT_SECRET; .env stays ignored.
docker compose config --quiet
docker compose up --build --wait
curl --fail http://localhost:8080/actuator/health
```

Requires Docker Engine/Desktop with Compose v2+ and network access for images/Maven.
API binds to localhost; PostgreSQL is available only inside the Compose network.
Change API_PORT if 8080 is busy. The named postgres-data volume persists after
`docker compose down`; restarting does not reset data. Do not remove volumes unless
you intend to delete the local database. Password changes require coordinating the
existing PostgreSQL user's password; changing .env alone does not alter initialized data.

The multistage image builds with Java 21 and runs a JRE as UID 10001. Build context is
apps/api. Container defaults to postgres profile, requires datasource credentials,
has no H2 dependency and exposes only health/info actuator endpoints with no details.
Actuator includes JDBC database health; /api/health is a static module overview.
Compose waits for PostgreSQL then the image's HTTP healthcheck. Flyway applies the reviewed 24-table baseline, identity constraints and Modulith infrastructure migration before Hibernate validates it. Do not enable Hibernate update. Review migrations, existing-schema compatibility, database permissions and backups before production startup. Mail health is opt-in (`MAIL_HEALTH_ENABLED`); configure SMTP separately for verification mail.

Run smoke checks against a disposable **isolated project** (the script writes/drops
an infra_smoke table and restarts PostgreSQL; never run against a shared database):

```sh
COMPOSE_PROJECT_NAME=finz-smoke API_PORT=18080 bash scripts/compose-smoke.sh
docker compose -p finz-smoke down
```

It validates config, builds the image, waits for health and verifies a row survives a
database restart. The volume is deliberately retained. Never log real credentials.

## CI and semantic releases

CI runs on every pull_request event targeting main, including synchronize, and pushes
to main. No path filters skip checks. API runs the actual Java 21 test/verify scripts;
Admin installs its lock and runs lint/build; Mobile pins Flutter 3.50.4/Dart 3.14.4 and
runs analyze, format, widget tests and debug APK build. Docker builds and smoke-tests
API/PostgreSQL. Tooling runs Python guard/deployment tests and locked release-tool tests.
CI uploads runner logs (including hidden .ai/local paths) for app checks. The aggregate
`checks` job requires every job to succeed, including rejecting cancelled/skipped jobs.
Configure branch protection to require `checks`, reviews, and prohibit direct/force
pushes. Workflow files alone do not configure repository branch protection.

There are currently no Admin test/typecheck scripts, no separate API lint plugin, and no mobile integration_test suite. Their absence is explicit, not PASS. API JUnit tests include real PostgreSQL schema/HTTP Auth checks and require a disposable database; CI supplies it. Docker smoke additionally checks container startup and database persistence.
Issue #69 retains future business regression, resilience and performance QA scope.

Release runs only for a main push after `checks` succeeds. PR jobs receive read-only
contents access; only release receives contents:write. No workflow_run/PR-target trust
boundary. Main runs are not cancelled; releases are serialized and reject superseded
main heads. Locked semantic-release core tooling uses Conventional Commits: fix -> patch,
feat -> minor, BREAKING CHANGE footer -> major, docs/chore alone -> no release.
Initial release is v1.0.0 according to semantic-release defaults. Use Conventional
Commit squash titles; include the BREAKING CHANGE footer for incompatible changes.
GitHub notes include commit links. No npm package is published, package versions are
not rewritten, and tags are never force-pushed or replaced. Reruns of an already
released head produce no new release. If publication fails after tagging, inspect the
existing tag/commit and restore missing GitHub notes through a reviewed recovery;
never move the tag. A main code commit must pass its own full CI; a previous PR check
is insufficient. Production deployment is not triggered by releases.

```sh
cd tools/release
# Release tooling requires Node 26.13+ (apps/admin continues to use Node 24).
npm ci --ignore-scripts
npm test
# Inspection only; never run a real release locally:
npm run release -- --dry-run
```

A feature-branch dry run is expected to skip publication. A real main release still
requires repository Actions write permissions and reachable GitHub. Do not use a PAT
with broader scope to bypass repository protection. Commit and release tests do not
prove hosted workflow execution; see the linked PR evidence for actual CI status.

## Coolify production setup (human administrator)

No production deployment is performed by Issue #74. The manual workflow becomes
available once merged to main. Before using it:

1. Create GitHub environment `production`, configure required reviewers, **prevent
   self-review**, disallow protection bypass, and restrict deployments to main. Confirm
   the repository plan supports required reviewers. A name alone is not protection;
   the workflow reads the environment configuration and fails closed if missing, unreadable, or administrator bypass is enabled. GITHUB_TOKEN must be able to read environment configuration and Actions.
2. Create a Coolify Git-backed Dockerfile application for duyaivy/FINZ. Set base directory
   `/apps/api`, Dockerfile `/Dockerfile`, port 8080 and health path `/actuator/health`.
   Configure TLS/domain and a managed PostgreSQL database on the private network.
   Disable automatic GitHub deployments and preview deployments. Never point this
   production app at the local Compose database.
3. Set runtime SPRING_PROFILES_ACTIVE=postgres, SPRING_DATASOURCE_URL (private JDBC URL),
   SPRING_DATASOURCE_USERNAME and SPRING_DATASOURCE_PASSWORD in Coolify's secret store.
   Also configure JWT_SECRET, authenticated SMTP settings and CORS_ALLOWED_ORIGINS for the real admin origin; see [Auth](api/auth.md). Flyway applies pending reviewed migrations before Hibernate validation; back up/reconcile existing schema first. Never expose Modulith management endpoints in production.
4. Enable Coolify API access. Create a resource-scoped token with **read + deploy**
   permissions (read validates the pinned application configuration; no write required).
   In the GitHub **production environment secrets**, set COOLIFY_URL to the HTTPS API
   base, e.g. https://coolify.example/api/v1, COOLIFY_APPLICATION_UUID and COOLIFY_TOKEN.
   Tokens, URLs and UUIDs must never be pasted into source or logs. Use expiry/rotation.
5. Choose a published stable vMAJOR.MINOR.PATCH release with successful main CI. In
   Coolify manually pin `git_commit_sha` to that release's exact 40-character SHA.
   Reviewers must verify the pin before approving. Start Deploy production manually
   **from main**, enter release_tag, and approve the environment request. Preflight
   checks run before approval and again afterwards: published release, main ancestry,
   exact-SHA successful main CI, reviewers/self-review protection. Before POST /deploy,
   it requires the tag to still match the SHA exported by preflight (shown in the approval job name), and checks Coolify's exact pin and that auto-deploy is disabled. HTTP redirects
   are refused so the Bearer credential cannot follow a redirect to another host.
6. Coolify's acknowledgement means queued, not healthy. Monitor the rollout, validate
   the deployed SHA and actuator/database health, then perform staging/business smoke
   checks. Record operator, approver, tag/SHA and rollout evidence. No live deployment
   verification is claimed until an operator actually runs this process.

Rollback: pin the previous known-good release SHA in Coolify, select that release in
an approved manual run, monitor health, and record evidence. Back up PostgreSQL first;
application rollback does not reverse schema migrations. Use a reviewed backward
compatible migration/recovery plan, never delete production volumes. If Coolify config
can change concurrently, freeze changes during approval and deployment; this workflow
does not lock administrators out of the Coolify dashboard.

Supported interfaces and protection behavior:
[Coolify deploy API](https://coolify.io/docs/api/endpoints/deployments/deploy-by-tag-or-uuid),
[application inspection](https://coolify.io/docs/api/endpoints/applications/get-application-by-uuid),
[API tokens](https://coolify.io/docs/core/security/credentials/api-tokens), and
[GitHub environments](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments).
Coolify's deploy `tag` parameter groups resources; it is **not** a Git release ref.
The workflow uses an application UUID and verifies the pinned commit instead.
