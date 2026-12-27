# Independent local agent smoke test

This is setup validation only. Do not implement any Issue, create branches/worktrees,
commit, push, create a PR, install tools, or delegate. Preserve all current changes.
Only write a report under `.ai/local/validation/`; no other repository edits.

1. Demonstrate which project entry instructions you discovered. Read AGENTS.md and
   CLAUDE.md and the canonical workflow/test/Git/reporting/Graphify policies.
2. Verify the Superpowers skills visible to this actual session, including brainstorming,
   writing-plans, executing-plans, test-driven-development, systematic-debugging,
   subagent-driven-development, requesting-code-review, receiving-code-review and
   verification-before-completion. Invoke/read verification-before-completion using
   your native skill mechanism. Give its real location; do not assume installed means loaded.
3. Invoke/read your project Graphify skill. Use query mode only: run
   `graphify query "health React Flutter shared API" --graph graphify-out/graph.json`.
   Report the exact graph path, node/edge counts if available, and a real useful finding.
   Do not generate or upload a graph and do not use any semantic/model backend.
4. Run `python3 .ai/scripts/issue.py inspect 71`. This is read-only access validation
   against an existing assigned Issue, not permission to implement it. Record repository,
   Issue number/title, authenticated developer and comments count. If network/auth is
   blocked, report BLOCKED honestly. Do not print tokens or authentication file contents.
5. Run `python3 -m unittest discover -s .ai/tests -v` and record actual exit/results.
6. Explain how `Implement Issue #123` uses an isolated branch/worktree and atomic lock,
   TDD, review, commit/push/PR, CI follow-up and evidence. State forbidden actions and
   which missing/failed checks block readiness. Explain report SHA sequencing.
7. Generate an evidence report at `.ai/local/validation/AGENT.md` (use your own agent
   name codex or claude) containing actual command outputs/excerpts and PASS, FAIL,
   BLOCKED or NOT RUN statuses. PR creation and commits must be NOT RUN for this test.
   Finish with a brief self-contained result; do not claim end-to-end PR validation.
