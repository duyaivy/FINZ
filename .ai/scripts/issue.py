#!/usr/bin/env python3
"""Read-only preflight and guarded local worktree creation. Never commits or pushes."""
import argparse
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import re
import secrets
import subprocess
import sys

REPO = "duyaivy/FINZ"


def run(*args, cwd=None):
    return subprocess.run(args, cwd=cwd, check=True, text=True, capture_output=True).stdout.strip()


def validate_origin(url):
    if url not in (f"https://github.com/{REPO}", f"https://github.com/{REPO}.git",
                   f"git@github.com:{REPO}", f"git@github.com:{REPO}.git",
                   f"ssh://git@github.com/{REPO}", f"ssh://git@github.com/{REPO}.git"):
        raise ValueError("Origin must be the exact duyaivy/FINZ GitHub repository")


def validate_issue(data, number, login):
    if (number <= 0 or data.get("number") != number or "pull_request" in data
            or data.get("html_url") != f"https://github.com/{REPO}/issues/{number}"):
        raise ValueError("Expected a FINZ Issue, not a PR or foreign repository")
    if data.get("state") != "open":
        raise ValueError("Issue must be open")
    if login.casefold() not in {x["login"].casefold() for x in data.get("assignees", [])}:
        raise ValueError("Issue must be assigned to the authenticated developer")


def branch_name(number, title):
    if number <= 0:
        raise ValueError("Issue number must be positive")
    slug = re.sub(r"[^a-z0-9]+", "-", title.lower()).strip("-")[:55].rstrip("-") or "task"
    return f"ai/issue-{number}-{slug}"


def acquire_lock(path, metadata):
    path.parent.mkdir(parents=True, exist_ok=True)
    token = secrets.token_hex(24)
    payload = dict(metadata, token=token, created_at=datetime.now(timezone.utc).isoformat())
    # Exclusive creation is atomic across all worktrees using the same common Git dir.
    fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    with os.fdopen(fd, "w") as stream:
        json.dump(payload, stream, indent=2)
    return token


def release_lock(path, token):
    payload = json.loads(path.read_text())
    if not secrets.compare_digest(payload["token"], token):
        raise ValueError("Lock ownership does not match; do not remove another agent's lock")
    path.unlink()


def context(number):
    root = Path(run("git", "rev-parse", "--show-toplevel"))
    for direction in ((), ("--push",)):
        for url in run("git", "remote", "get-url", *direction, "--all", "origin", cwd=root).splitlines():
            validate_origin(url)
    # gh api consumes existing keychain credentials; it never prints the token.
    login = json.loads(run("gh", "api", "user"))["login"]
    data = json.loads(run("gh", "api", f"repos/{REPO}/issues/{number}"))
    validate_issue(data, number, login)
    pages = json.loads(run("gh", "api", "--paginate", "--slurp",
                           f"repos/{REPO}/issues/{number}/comments?per_page=100"))
    data["comments"] = [comment for page in pages for comment in page]
    common = Path(run("git", "rev-parse", "--path-format=absolute", "--git-common-dir", cwd=root))
    return root, common, login, data


def inspect(number):
    root, _, login, data = context(number)
    print(json.dumps({"repository": REPO, "developer": login, "root": str(root),
                      "issue": data}, ensure_ascii=False, indent=2))


def start(number, agent):
    root, common, login, data = context(number)
    # No Issue text is ever interpolated into a shell command.
    run("git", "fetch", "origin", cwd=root)
    base = run("git", "rev-parse", "--verify", "refs/remotes/origin/main", cwd=root)
    branches = run("git", "for-each-ref", "--format=%(refname)",
                   f"refs/heads/ai/issue-{number}-*",
                   f"refs/remotes/origin/ai/issue-{number}-*", cwd=root)
    if branches:
        raise ValueError("Issue branch already exists; inspect it and arrange an explicit handoff")
    lock = common / "finz-ai" / f"issue-{number}.lock"
    branch = branch_name(number, data["title"])
    # Source belongs outside .git, which agent sandboxes deliberately protect.
    # common.parent is stable when invoked from any linked FINZ worktree.
    worktree = common.parent / ".ai" / "worktrees" / branch.replace("/", "-")
    token = acquire_lock(lock, {"agent": agent, "developer": login,
                                "branch": branch, "worktree": str(worktree), "base": base})
    try:
        worktree.parent.mkdir(parents=True, exist_ok=True)
        run("git", "worktree", "add", "-b", branch, str(worktree), base, cwd=root)
    except Exception:
        release_lock(lock, token)
        # Git might have created a branch before failing. Never delete it automatically.
        raise
    print(json.dumps({"branch": branch, "worktree": str(worktree), "lock": str(lock),
                      "ownership_token": token, "base": base,
                      "next": "Enter worktree, read .ai/WORKFLOW.md, and keep token local"}, indent=2))


def release(number, token):
    common = Path(run("git", "rev-parse", "--path-format=absolute", "--git-common-dir"))
    release_lock(common / "finz-ai" / f"issue-{number}.lock", token)
    print("PASS: local Issue lock released; worktree and branch retained")


def validate_publication(number, branch, metadata, token, dirty):
    if not re.fullmatch(rf"ai/issue-{number}-[a-z0-9]+(?:-[a-z0-9]+)*", branch):
        raise ValueError("Publication requires this Issue's dedicated feature branch")
    if metadata.get("branch") != branch or not secrets.compare_digest(metadata.get("token", ""), token):
        raise ValueError("Publication requires ownership of this branch's Issue lock")
    if dirty:
        raise ValueError("Commit reviewed intended changes before publication; preserve unrelated changes")


def verify_publish(number, token):
    root, common, _, _ = context(number)
    branch = run("git", "branch", "--show-current", cwd=root)
    lock = common / "finz-ai" / f"issue-{number}.lock"
    metadata = json.loads(lock.read_text())
    validate_publication(number, branch, metadata, token, run("git", "status", "--porcelain", cwd=root))
    print(f"PASS: assignment, origin fetch/push URLs, branch ownership and clean worktree verified for {branch}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    for name in ("inspect", "start", "release", "verify-publish"):
        sub = commands.add_parser(name)
        sub.add_argument("number", type=int)
        if name == "start":
            sub.add_argument("--agent", choices=("codex", "claude"), required=True)
        if name in ("release", "verify-publish"):
            sub.add_argument("--token", required=True)
    args = parser.parse_args()
    if args.number <= 0:
        parser.error("Issue number must be positive")
    try:
        if args.command == "start":
            start(args.number, args.agent)
        elif args.command == "release":
            release(args.number, args.token)
        elif args.command == "verify-publish":
            verify_publish(args.number, args.token)
        else:
            inspect(args.number)
    except (ValueError, FileExistsError, FileNotFoundError, subprocess.CalledProcessError) as error:
        # Do not echo raw CLI stderr/remote URLs, which may contain credentials.
        if isinstance(error, subprocess.CalledProcessError):
            print(f"BLOCKED: {error.cmd[0]} failed (exit {error.returncode}); check network/auth/tooling locally",
                  file=sys.stderr)
        elif isinstance(error, FileExistsError):
            print("BLOCKED: Issue lock exists; arrange a handoff before retrying", file=sys.stderr)
        else:
            print(f"BLOCKED: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
