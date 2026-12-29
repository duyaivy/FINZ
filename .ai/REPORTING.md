# Evidence conventions

Every Issue gets `.ai/reports/issue-123.md`, based on `templates/issue-report.md`.
Use exactly PASS, FAIL, BLOCKED or NOT RUN for each criterion/check. Missing evidence
never earns PASS. Include sanitized excerpts or persistent log links; local ignored
log paths alone cannot substantiate a claim for other team members.

Record the Issue ID/title/URL, each acceptance criterion, initial architecture,
Graphify commands/findings, plan, implementation, changed files, unit/integration
tests, red/green cycle, lint, typecheck, build, regressions, review findings/fixes,
tested code commit SHA, PR URL, CI status for the observed SHA, risks and limitations.
Every check records command, working directory, exit code, result and relevant output.
Retain local raw logs only locally; copy a reviewed concise excerpt into the report.
Never include tokens, environment dumps, private data or credentials.

## Language

Write the content of `.ai/reports/issue-*.md` in Vietnamese: headings, narrative,
acceptance criteria, validation explanations, review findings and limitations.
Use the Vietnamese `.ai/templates/issue-report.md`. Preserve exact commands,
paths, identifiers, SHA values, source titles and verbatim log excerpts; keep the
status labels PASS, FAIL, BLOCKED and NOT RUN unchanged. Evidence copied into the
PR body must remain Vietnamese. Do not translate unrelated code/docs or rewrite
historical results as part of this language preference.

Write the entire PR title and body in Vietnamese, including headings, summary,
scope, validation, migration/configuration, risks, reviewer checklist and evidence.
Keep the Conventional Commits prefix (`feat`, `fix`, `docs`, scope) in the PR title;
preserve exact commands, paths, identifiers, source titles, SHA values, verbatim logs,
`Closes #123`, and PASS/FAIL/BLOCKED/NOT RUN labels. Use the Vietnamese
`.github/PULL_REQUEST_TEMPLATE.md` for both `gh pr create` and `gh pr edit`.

Commit subjects/bodies remain English under GIT_POLICY.md, including commits whose
only change is Vietnamese documentation. Example: `docs(ai): record issue 123 evidence`.
A human squash merge must use an English Conventional Commit subject separately;
this does not authorize an agent to merge or rewrite existing history.

## Commit / PR sequencing without a circular SHA

1. Draft report during work, with unexecuted fields NOT RUN.
2. Commit reviewed code, tests, plan and draft report. Save `git rev-parse HEAD` as
   the **tested code commit**. Test that code; record any post-test changes and retest.
3. Push the Issue branch, create the PR with the draft evidence and `Closes #123`.
4. Inspect checks for the code commit; fill its SHA, PR URL and real outcomes into
   the report. Commit this evidence separately and push. A report cannot contain
   the SHA of its own enclosing commit; do not try to amend endlessly.
5. Read CI for the evidence head too. Update the PR body with the finalized report
   and final-head check links/status. Store final-head observations in the PR body
   (they cannot be included in that same commit). If new code is needed, repeat
   code verification and explicitly supersede the previous tested code SHA.

PR body: concise implementation summary, `Closes #123`, checks table, relevant risks,
link to `.ai/reports/issue-123.md` on the feature branch and its reviewed contents.
Use `gh pr edit --body-file` for finalized evidence. Pending or absent CI is explicit.
Final response links PR and report and states any remaining FAIL/BLOCKED/NOT RUN.
