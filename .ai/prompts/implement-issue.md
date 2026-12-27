# Implement an assigned FINZ Issue

Trigger: `Implement Issue #123` (replace 123 with the requested positive integer).

Read AGENTS.md / CLAUDE.md and the four canonical `.ai` policies. Execute WORKFLOW.md
from Issue inspection through PR and CI evidence. Use the installed Superpowers
skills for brainstorming, requirements, planning, TDD, debugging, execution, review
and verification. Follow the FINZ autonomous authorization and stop conditions.

Start with `python3 .ai/scripts/issue.py inspect 123`, extract acceptance criteria
from body and all comments, then `python3 .ai/scripts/issue.py start 123 --agent codex`
(Claude uses `--agent claude`). Enter the returned worktree; keep its ownership token
private/local and retain the lock until the task or documented handoff is complete.

Query `graphify-out/graph.json`, inspect affected source/tests, save
`.ai/plans/issue-123.md`, implement with recorded red/green tests, run discovered
checks, review and fix the full diff, regenerate the local graph, commit and push
the dedicated feature branch. Create a PR with `Closes #123`, read its CI and fix
safe failures. Publish `.ai/reports/issue-123.md` and concise evidence in the PR.

Never merge, deploy, work on main, overwrite unrelated changes, weaken tests,
upload code for graph generation, or claim tests/CI passed without command evidence.
If interactive authentication is needed, pause for the developer to log in.
