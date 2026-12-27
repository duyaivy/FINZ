# FINZ engineering workflow setup plan

Goal: make an assigned GitHub Issue executable by either local agent under one policy.
Architecture: thin agent entry points reference `.ai` policies; official skills supply methods;
local scripts guard Issue ownership, concurrency, graph generation, and evidence collection.
Scope: configuration and tooling only. No business changes, commits, pushes, or setup PR.

- [x] Audit clean repository, architecture, executable paths, authentication, upstream docs.
- [x] Install only missing prerequisites and verify each agent's Superpowers separately.
- [x] Install official project Graphify skills and create one deterministic local monorepo graph.
- [x] Write shared workflow, test, Git, reporting, and onboarding policies.
- [x] Add guarded Issue preflight/start/release/publication verification, runner, report template, prompt.
- [x] Test guard behavior: foreign repo, unassigned Issue, duplicate lock, unsafe branch.
- [x] Run backend/admin/mobile baselines; record missing checks and the existing format failure.
- [x] Run each CLI independently; Codex runtime passes after scoped network retry.
- [ ] Complete Claude runtime validation after developer repairs proxy or signs into native Claude.
- [x] Review generated artifacts/privacy and final diff; no business files changed.

Review focus: preserve dirty worktrees; one Issue owner across worktrees; no main pushes;
no remote graph extraction; evidence must describe the tested code commit without a self-SHA cycle.
