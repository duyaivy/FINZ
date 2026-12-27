# FINZ agent entry point

Both Codex CLI and Claude Code must read the canonical policies before work:

- `.ai/WORKFLOW.md` — Issue-to-PR lifecycle and shared engineering standards.
- `.ai/TESTING.md` — discovered commands and honest validation.
- `.ai/GIT_POLICY.md` — authorization, branch ownership and human control.
- `.ai/REPORTING.md` — evidence, PR and CI conventions.
- `.ai/GRAPHIFY.md` — shared graph and local-only generation constraints.

For `Implement Issue #123`, execute `.ai/prompts/implement-issue.md`.
Load the installed Superpowers skills. Use one Issue lock/coordinator and dedicated
worktree; never work on main, merge, deploy or overwrite unrelated changes.
Issue execution is preauthorized within these policies; ask only at their stop conditions.
FINZ's local-only Graphify policy overrides generation instructions in installed skills.
Query Graphify first, then inspect actual source before assuming architecture.

## Language conventions

- Write all new commit subjects and bodies in English using Conventional Commits.
- Write PR titles in English so squash-merge commit messages follow the same rule.
- Write evidence reports in `.ai/reports/issue-*.md` in Vietnamese, including headings,
  explanations, results and limitations. Keep commands, paths, identifiers, SHAs,
  verbatim logs and PASS/FAIL/BLOCKED/NOT RUN unchanged. Evidence copied into a PR
  remains Vietnamese. Use `.ai/templates/issue-report.md`.
- These repository rules apply to both Codex and Claude Code. Do not rewrite
  published history or translate unrelated source/docs to apply this preference.

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.

Rules:
- When graphify-out/graph.json exists, run `graphify query "<question>"` before your first grep, search or source-file read for a codebase question, and put this rule in every subagent prompt that explores code. Read raw files only for lines the graph or an earlier read already located. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. When the answer is under a Markdown heading, `graphify section "<heading>"` prints that section's text, so the .md need not be opened. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- Dirty graphify-out/ files are expected after hooks or incremental updates; dirty graph files are not a reason to skip graphify. Only skip graphify if the task is about stale or incorrect graph output, or the user explicitly says not to use it.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code or docs, run `bash .ai/scripts/graph.sh` per `.ai/GRAPHIFY.md` to keep the shared graph current using local deterministic extraction only.
- A graph rebuild rewrites graph.json. Inspect its size, privacy, source coverage and usefulness before staging; regenerate browser/cache artifacts locally.

# graphify
- **graphify** (`.claude/skills/graphify/SKILL.md`) - any input to knowledge graph. Trigger: `/graphify`
When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.
