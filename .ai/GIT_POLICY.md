# Git and human control

- Repository: `https://github.com/duyaivy/FINZ`; default workflow base: `origin/main`.
- Issue branch: `ai/issue-123-short-description`. Never implement/commit on main.
- Before work: status, remotes, fetch, assignment check, atomic Issue lock and isolated
  worktree via `.ai/scripts/issue.py`. Never reset, clean, stash or overwrite unrelated
  work. Existing branch/worktree or lock requires inspection and explicit handoff.
- Lock lives in the Git common directory so Codex and Claude worktrees share ownership.
  Keep it throughout code publication and CI follow-up. `release` requires the printed
  ownership token. Never auto-expire a lock; a stale lock needs a human-reviewed recovery.
  Across different clones/machines, coordinate with the developer before starting.
- Stage explicit paths after inspection; never blindly `git add .`. Inspect
  `git diff`, `git diff --cached`, `git ls-files --others --exclude-standard` and
  `git diff --check`. Review graph size, sensitive paths and usefulness before staging.
- Write every new commit subject and body in English; use Conventional Commits.
  Write PR titles and bodies in Vietnamese. Keep the Conventional Commits prefix,
  e.g. `feat(identity): bổ sung đăng ký và quản lý phiên đăng nhập`.
  PR language does not change the English commit-message rule: when squash merging,
  the human maintainer must write an English Conventional Commit subject rather than
  copy the Vietnamese PR title unchanged. Agents never merge.
  Preserve existing/published history; apply this rule to new commits without rebasing,
  amending published commits or force-pushing.
- Conventional Commits, e.g. `feat(catalog): add lesson filter (#123)` or
  `fix(identity): reject expired sessions (#123)`. Evidence: `docs(ai): record issue 123 evidence`.
- Before every push, recheck the current branch, origin, clean intended state and
  Issue ownership with `python3 .ai/scripts/issue.py verify-publish 123 --token <ownership-token>`.
  Use explicit `git push -u origin ai/issue-123-short-description`.
  Never force push, push main, rewrite shared history or delete remote branches.
- Create PR with `gh pr create --repo duyaivy/FINZ --base main --head <branch>
  --title <title> --body-file <reviewed-file>`. PR body includes `Closes #123`.
  Use files for multiline bodies; never interpolate Issue text into shell commands.
- Read final-head CI, investigate safe fixes and repush normally. Never merge PRs,
  deploy production, disable required checks, delete/relax tests or expose secrets.
- Shell permissions remain governed by each agent's local sandbox. Do not enable
  blanket dangerous bypass flags. Unexpected privilege or interactive login needs
  developer involvement. Repository policy is guidance, not GitHub branch protection;
  administrators should independently protect main in GitHub.
- This setup task is expressly excluded from commit, push and PR authorization.
