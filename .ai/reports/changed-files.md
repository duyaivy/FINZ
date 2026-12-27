# Setup changed-file inventory

Pre-publication snapshot: these changes are prepared for one commit under the developer’s subsequent explicit authorization. See `setup-publication.md`.

Modified existing files: 2. New files/symlinks: 56.

Git tracked diff before staging (untracked files are not included by git diff --stat):

```text
.gitignore | 17 +++++++++++++++++
 README.md  |  7 +++++++
 2 files changed, 24 insertions(+)
```

| State | File | Bytes / target |
| --- | --- | --- |
| Modified | `.gitignore` | 706 |
| Modified | `README.md` | 2,366 |
| New | `.agents/skills/graphify` | ../../.codex/skills/graphify |
| New | `.ai/GIT_POLICY.md` | 2,354 |
| New | `.ai/GRAPHIFY.md` | 3,906 |
| New | `.ai/REPORTING.md` | 2,185 |
| New | `.ai/SETUP.md` | 7,774 |
| New | `.ai/TESTING.md` | 2,505 |
| New | `.ai/WORKFLOW.md` | 5,973 |
| New | `.ai/plans/workflow-setup.md` | 1,515 |
| New | `.ai/prompts/implement-issue.md` | 1,430 |
| New | `.ai/prompts/validate-agent.md` | 2,241 |
| New | `.ai/reports/agent-validation.md` | 4,596 |
| New | `.ai/reports/changed-files.md` | This inventory |
| New | `.ai/reports/issue-123.example.md` | 1,874 |
| New | `.ai/reports/setup-audit.md` | 16,241 |
| New | `.ai/reports/setup-publication.md` | 1,775 |
| New | `.ai/scripts/bootstrap.sh` | 1,495 |
| New | `.ai/scripts/build_graph.py` | 3,222 |
| New | `.ai/scripts/check.sh` | 2,527 |
| New | `.ai/scripts/graph.sh` | 783 |
| New | `.ai/scripts/issue.py` | 7,900 |
| New | `.ai/scripts/validate_graph.py` | 1,997 |
| New | `.ai/skills.lock.json` | 1,233 |
| New | `.ai/templates/issue-report.md` | 1,738 |
| New | `.ai/tests/test_issue.py` | 3,765 |
| New | `.ai/third-party/graphify/LICENSE` | 11,358 |
| New | `.ai/third-party/graphify/LICENSE-MIT` | 1,068 |
| New | `.ai/third-party/graphify/NOTICE` | 335 |
| New | `.claude/settings.json` | 782 |
| New | `.claude/skills/graphify/.graphify_version` | 7 |
| New | `.claude/skills/graphify/SKILL.md` | 50,920 |
| New | `.claude/skills/graphify/references/add-watch.md` | 2,704 |
| New | `.claude/skills/graphify/references/exports.md` | 4,789 |
| New | `.claude/skills/graphify/references/extraction-spec.md` | 9,705 |
| New | `.claude/skills/graphify/references/github-and-merge.md` | 2,177 |
| New | `.claude/skills/graphify/references/hooks.md` | 2,109 |
| New | `.claude/skills/graphify/references/query.md` | 14,775 |
| New | `.claude/skills/graphify/references/transcribe.md` | 3,173 |
| New | `.claude/skills/graphify/references/update.md` | 12,335 |
| New | `.codex/hooks.json` | 218 |
| New | `.codex/skills/graphify/.graphify_version` | 7 |
| New | `.codex/skills/graphify/SKILL.md` | 51,680 |
| New | `.codex/skills/graphify/references/add-watch.md` | 2,704 |
| New | `.codex/skills/graphify/references/exports.md` | 4,789 |
| New | `.codex/skills/graphify/references/extraction-spec.md` | 5,423 |
| New | `.codex/skills/graphify/references/github-and-merge.md` | 2,177 |
| New | `.codex/skills/graphify/references/hooks.md` | 2,109 |
| New | `.codex/skills/graphify/references/query.md` | 14,775 |
| New | `.codex/skills/graphify/references/transcribe.md` | 3,173 |
| New | `.codex/skills/graphify/references/update.md` | 12,335 |
| New | `.graphifyignore` | 320 |
| New | `.graphifyrc` | 114 |
| New | `AGENTS.md` | 2,848 |
| New | `CLAUDE.md` | 365 |
| New | `graphify-out/GRAPH_REPORT.md` | 5,780 |
| New | `graphify-out/coverage.json` | 8,603 |
| New | `graphify-out/graph.json` | 181,225 |

Excluded: authentication files, secrets, SDKs, virtual environments, Graphify cache/browser exports, app build artifacts and local raw logs.

Business-source diff: empty (`git diff -- apps`). No new application files were introduced.
