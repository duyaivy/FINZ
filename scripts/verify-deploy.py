#!/usr/bin/env python3
"""Fail closed before a manually approved Coolify deployment. Never log API data."""
import json
import os
import re
import subprocess
import sys
from urllib.parse import urlsplit
from urllib.request import HTTPRedirectHandler, Request, build_opener


def verify_environment(data):
    if data.get('can_admins_bypass') is not False:
        raise ValueError('production approval must prohibit administrator bypass')
    rules = data.get('protection_rules', [])
    if not any(rule.get('type') == 'required_reviewers' and rule.get('reviewers')
               and rule.get('prevent_self_review') is True for rule in rules):
        raise ValueError('production requires reviewers with self-approval disabled')


def verify_release_sha(sha, approved_sha):
    if not re.fullmatch(r'[0-9a-f]{40}', approved_sha) or sha != approved_sha:
        raise ValueError('release commit changed after preflight approval selection')


def verify_ci(runs, sha):
    if not any(run.get('head_sha') == sha and run.get('event') == 'push'
               and run.get('head_branch') == 'main' and run.get('status') == 'completed'
               and run.get('conclusion') == 'success' for run in runs):
        raise ValueError('release commit has no successful completed main CI run')


def verify_application(data, sha):
    if (data.get('git_commit_sha') != sha
            or data.get('settings', {}).get('is_auto_deploy_enabled') is not False):
        raise ValueError('Coolify must pin the exact approved commit and disable auto-deploy')


def verify_url(value):
    url = urlsplit(value)
    if (url.scheme != 'https' or not url.hostname or url.username or url.password
            or url.query or url.fragment or url.path.rstrip('/') != '/api/v1'):
        raise ValueError('COOLIFY_URL must be an HTTPS API base without credentials/query')
    return value.rstrip('/')


def gh(path):
    result = subprocess.run(['gh', 'api', path], capture_output=True, text=True)
    if result.returncode:
        raise ValueError('GitHub preflight request failed; verify API read permissions')
    return json.loads(result.stdout)


class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


def coolify(base, path, token, payload=None):
    data = None if payload is None else json.dumps(payload).encode()
    request = Request(base + path, data=data, headers={
        'Authorization': 'Bearer ' + token, 'Content-Type': 'application/json',
    })
    with build_opener(NoRedirect).open(request, timeout=30) as response:
        return json.load(response)


def main():
    if os.environ.get('GITHUB_REF') != 'refs/heads/main' or os.environ.get('GITHUB_EVENT_NAME') != 'workflow_dispatch':
        raise ValueError('deployment is manual and main-only')
    repo = 'duyaivy/FINZ'
    tag = os.environ['RELEASE_TAG']
    if not re.fullmatch(r'v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)', tag):
        raise ValueError('select a stable vMAJOR.MINOR.PATCH release')
    release = gh(f'repos/{repo}/releases/tags/{tag}')
    if release.get('draft') or release.get('prerelease'):
        raise ValueError('release must be published and stable')
    sha = subprocess.check_output(['git', 'rev-parse', f'refs/tags/{tag}^{{commit}}'], text=True).strip()
    if '--deploy' in sys.argv:
        verify_release_sha(sha, os.environ.get('APPROVED_SHA', ''))
    subprocess.run(['git', 'merge-base', '--is-ancestor', sha, 'origin/main'], check=True, capture_output=True)
    verify_environment(gh(f'repos/{repo}/environments/production'))
    runs = gh(f'repos/{repo}/actions/workflows/ci.yml/runs?head_sha={sha}&event=push&per_page=100')
    verify_ci(runs['workflow_runs'], sha)
    if '--deploy' not in sys.argv:
        if os.environ.get('GITHUB_OUTPUT'):
            with open(os.environ['GITHUB_OUTPUT'], 'a', encoding='utf-8') as output:
                output.write(f'sha={sha}\n')
        print(f'Verified release commit: {sha}')
        print('PASS: published main release, exact-commit CI and required reviewers verified')
        return
    base = verify_url(os.environ['COOLIFY_URL'])
    uuid = os.environ['COOLIFY_APPLICATION_UUID']
    if not re.fullmatch(r'[A-Za-z0-9-]+', uuid):
        raise ValueError('invalid Coolify application UUID')
    token = os.environ['COOLIFY_TOKEN']
    verify_application(coolify(base, '/applications/' + uuid, token), sha)
    result = coolify(base, '/deploy', token, {'uuid': uuid})
    if not result.get('deployments'):
        raise ValueError('Coolify did not acknowledge a deployment')
    print('Coolify deployment queued; verify rollout and health in Coolify before declaring success')


if __name__ == '__main__':
    try:
        main()
    except Exception:
        # Exceptions can contain private URLs or API data. Keep diagnostics sanitized.
        print('BLOCKED: deployment preflight/request failed; check release, CI, protection rules and scoped configuration', file=sys.stderr)
        sys.exit(1)
