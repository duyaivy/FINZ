# FINZ local AI workflow onboarding

Clone https://github.com/duyaivy/FINZ and open its root on macOS. This setup change
must first be reviewed, committed and integrated into `origin/main` by a human;
new Issue worktrees start at `origin/main`, so a commit only on a setup branch is
insufficient. Fetch that updated main before daily use. Uncommitted setup is absent
from new Issue worktrees and teammates' clones. No business feature is part of setup.

## Prerequisites

Use official installation sources; check `command -v` and versions before installing.
Working tools should remain installed as-is.

- Homebrew: https://brew.sh — use the official installer if absent.
- Git / GitHub CLI: https://git-scm.com and https://cli.github.com;
  `brew install git gh` only when missing.
- uv: https://docs.astral.sh/uv/getting-started/installation/ (`brew install uv`).
  Graphify supports Python 3.11.5–3.14; `uv tool install --python 3.12 graphifyy==0.9.126`
  supplies an isolated compatible Python even if system Python is newer.
- Java 21: `brew install openjdk@21`; set `JAVA_HOME` to that JDK locally.
  `check.sh api` discovers Homebrew Java 21 if JAVA_HOME is unset.
- Node.js LTS / npm: https://nodejs.org/en/download; this audit used Node 24.
  Retain `apps/admin/package-lock.json`; use `npm ci`.
- Flutter stable and bundled Dart: https://docs.flutter.dev/install/manual.
  FINZ requires Dart `^3.14.4`; verify `flutter --version` and `dart --version`.
  Homebrew's 3.50.1 bundle has Dart 3.14.0 and cannot resolve this repository.
  Use the official stable upgrade/archive compatible with the manifest rather than
  lowering the repository's SDK requirement. Add its bin directory to local PATH.
- Codex CLI: https://developers.openai.com/codex/cli (`npm install -g @openai/codex`
  only if missing); Claude Code: https://code.claude.com/docs/en/setup (official installer).
- Android builds additionally require SDK command-line tools, platform/build tools and
  developer-accepted licenses. iOS/macOS require full Xcode and platform dependencies.
  `flutter doctor -v` reports host gaps; don't accept licenses on someone else's behalf.

## Authenticate locally

Run `gh auth status`, `codex login status`, `claude auth status`. Do not print tokens,
copy auth files into FINZ or dump environment variables. If interactive login is
required, stop and let the developer run `gh auth login --hostname github.com`,
`codex login` or Claude's login flow. Retry after completion. A sandbox/network error
is not evidence that an existing credential is invalid.

On this audited host Claude's user settings route model requests to a localhost proxy.
Its configured credential check succeeds, but a real model request fails with
`ECONNREFUSED`. Excluding user settings with `claude --setting-sources project auth status`
reports no native login. Preserve that personal configuration; either repair the proxy
or deliberately sign into native Claude using `claude --setting-sources project auth login`,
then validate in a matching `--setting-sources project` session. Setup has not changed
the developer's provider or copied credentials.

Codex commands run without network by default. Use normal per-command network approval
for `gh`/Git fetch/push. The smoke-test GitHub read was also verified with a one-session
GitHub-only network policy (filesystem sandbox retained):

```bash
codex -a on-request -s workspace-write \
  -c 'sandbox_workspace_write.network_access=true' \
  -c 'features.network_proxy.enabled=true' \
  -c 'features.network_proxy.domains={"api.github.com"="allow","github.com"="allow"}'
```

This narrow smoke-test network policy cannot download Maven/npm/Flutter dependencies;
approve those separately as needed. Do not interpret networking failures as a login
failure or enable a blanket permission bypass. See the official
[agent approvals and security documentation](https://learn.chatgpt.com/docs/agent-approvals-security).

## Install and discover skills

Read the official docs first:
https://github.com/Graphify-Labs/graphify and https://github.com/obra/superpowers.
Run `bash .ai/scripts/bootstrap.sh`. This preserves working tools, installs Graphify
only if absent, runs its official project installers, and installs Superpowers only
when not already enabled. Review any installer changes before committing them.

Official platform mechanisms:

```bash
graphify install --project --platform codex
graphify install --project --platform claude
# Codex: official upstream repository includes a native marketplace manifest
codex plugin marketplace add obra/superpowers --ref 522986dabe61efd8bee711a6ffe30df679cf6195
codex plugin add superpowers@superpowers-dev
# Claude: official Anthropic marketplace, tracked project registration
claude plugin install superpowers@claude-plugins-official --scope project
```

Alternatively install Superpowers from Codex's official `/plugins` UI. Install it
once per harness, without adding a second enabled duplicate from another marketplace.
Codex's plugin cache is per user, so the tracked onboarding script/provenance is its
reusable team recipe. Claude's `.claude/settings.json` enables its project plugin.
Official Graphify skills/references are tracked per platform, not machine-specific
symlinks into home directories. `.agents/skills/graphify` is a relative link to the
Codex official copy for current native discovery; do not add a second skill copy.

Graphify's installer can replace its generated instruction section. Review that
section after rerunning: FINZ requires `.ai/scripts/graph.sh` for local deterministic
rebuilds. The FINZ policy at the top of AGENTS.md and GRAPHIFY.md takes precedence.
Restart both agents so skills are rediscovered. Approve repository trust/hooks only
after reviewing their tracked commands; no unsafe permission bypass is required.

## Generate and validate

```bash
bash .ai/scripts/graph.sh
bash .ai/scripts/check.sh workflow
bash .ai/scripts/check.sh api
bash .ai/scripts/check.sh admin
bash .ai/scripts/check.sh mobile
```

Graph cache and HTML stay local. Review the three allowlisted graph artifacts for
size/privacy/usefulness. Open `graphify-out/graph.html` locally; its Graphify-generated
visualization currently loads vis-network from a public CDN, so offline visualization
needs a locally cached asset. Graph generation and CLI querying need no external model.
Read `.ai/reports/setup-audit.md` for actual outcomes and limitations on the audited host.

## Validate each agent independently

Open a new Codex session in FINZ and send the content of
`.ai/prompts/validate-agent.md`. Repeat independently in a fresh Claude Code session.
Inspect both `.ai/local/validation/{codex,claude}.md` outputs and the tool logs, not just
the final prose. Required proof: discovered instructions/skills, shared graph query,
read-only assigned Issue access, local tests and evidence production. Missing access
or tools are BLOCKED. This smoke test never publishes; a real assigned Issue later
validates push/PR/CI under normal permissions. The setup task must never create a PR.

## Daily use

Create an Issue with acceptance criteria, assign yourself, open either agent at the
FINZ root, then type **Implement Issue #123**. The agent reads the full Issue/comments,
claims it, plans with Superpowers, implements/test/reviews, pushes its isolated feature
branch and opens a PR with evidence. A human reviews and merges. Do not run two agents
on the same Issue. Resolve stale locks through an explicit ownership handoff, never
delete a lock because it merely looks old. Different clones require team coordination.

Sample report: `.ai/reports/issue-123.example.md` (all unpublished fields NOT RUN).
Live reports: `.ai/reports/issue-123.md`. Raw logs: ignored `.ai/local/`.
