import test from 'node:test';
import assert from 'node:assert/strict';
import config from './release.config.mjs';
import { analyzeCommits } from '@semantic-release/commit-analyzer';

for (const [message, expected] of [
  ['fix(api): recover database connection', 'patch'],
  ['feat(catalog): add lesson search', 'minor'],
  ['feat(api)!: replace public API\n\nBREAKING CHANGE: remove legacy routes', 'major'],
  ['docs: update developer guide', null],
  ['chore: update build tooling', null],
]) {
  test(message.split('\n')[0], async () => {
    const result = await analyzeCommits({}, {
      commits: [{ hash: '1234567', message }], logger: { log() {} },
    });
    assert.equal(result, expected);
  });
}
test('release only main and publish traceable GitHub notes without npm publication', () => {
  assert.deepEqual(config.branches, ['main']);
  assert.equal(config.tagFormat, 'v${version}');
  assert.deepEqual(config.plugins, [
    '@semantic-release/commit-analyzer',
    '@semantic-release/release-notes-generator',
    ['@semantic-release/github', { successComment: false, failComment: false, releasedLabels: false }],
  ]);
});

import { generateNotes } from '@semantic-release/release-notes-generator';
import semanticRelease, { getLogger, resolveConfig } from '@semantic-release/core';
import { mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { execFileSync, spawnSync } from 'node:child_process';
import { Writable } from 'node:stream';

test('release notes link the exact commit', async () => {
  const hash = 'a'.repeat(40);
  const notes = await generateNotes({}, {
    cwd: process.cwd(), options: config,
    commits: [{ hash, message: 'fix(api): restore database health' }],
    lastRelease: { version: '1.0.0', gitTag: 'v1.0.0' },
    nextRelease: { version: '1.0.1', gitTag: 'v1.0.1' },
  });
  assert.ok(notes.includes(`https://github.com/duyaivy/FINZ/commit/${hash}`));
});

test('publication refuses a PR event before any release operation', () => {
  const result = spawnSync(process.execPath, ['release.mjs'], {
    env: { ...process.env, GITHUB_REF: 'refs/pull/74/merge', GITHUB_EVENT_NAME: 'pull_request', GITHUB_ACTIONS: 'true' },
    encoding: 'utf8',
  });
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /Publication requires/);
});

test('real Git dry-run computes SemVer and leaves an existing tag unchanged on rerun', async () => {
  const temp = mkdtempSync(join(tmpdir(), 'finz-release-'));
  const remote = join(temp, 'remote.git');
  const cwd = join(temp, 'work');
  const git = (...args) => execFileSync('git', args, { cwd, encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] }).trim();
  try {
    execFileSync('git', ['init', '--bare', '--initial-branch=main', remote], { stdio: 'ignore' });
    execFileSync('git', ['clone', remote, cwd], { stdio: 'ignore' });
    git('checkout', '-b', 'main');
    git('config', 'user.name', 'FINZ release test');
    git('config', 'user.email', 'test@example.invalid');
    git('commit', '--allow-empty', '-m', 'feat: initial release');
    git('push', '-u', 'origin', 'main');
    const output = new Writable({ write(chunk, encoding, callback) { callback(); } });
    const run = async () => {
      const context = { cwd, env: { ...process.env }, stdout: output, stderr: output,
        envCi: { isCi: true, isPr: false, branch: 'main' } };
      context.logger = getLogger(context);
      const resolved = await resolveConfig(context, {
        branches: ['main'], repositoryUrl: remote, tagFormat: 'v${version}', dryRun: true,
        plugins: [fileURLToPath(import.meta.resolve('@semantic-release/commit-analyzer'))],
      }, { buildPlugins: true });
      context.options = resolved.options;
      return semanticRelease({ context, plugins: resolved.plugins });
    };
    assert.equal((await run()).nextRelease.version, '1.0.0');
    assert.equal(git('tag'), '');
    git('tag', 'v1.0.0');
    git('push', 'origin', 'v1.0.0');
    const originalTag = git('rev-parse', 'v1.0.0');
    assert.equal(await run(), false);
    for (const [message, version] of [
      ['fix: reconnect database', '1.0.1'],
      ['feat: add resource', '1.1.0'],
      ['feat!: replace API\n\nBREAKING CHANGE: remove legacy routes', '2.0.0'],
    ]) {
      git('commit', '--allow-empty', '-m', message);
      git('push', 'origin', 'main');
      assert.equal((await run()).nextRelease.version, version);
      assert.equal(git('rev-parse', 'v1.0.0'), originalTag);
      assert.equal(git('tag'), 'v1.0.0');
    }
  } finally {
    rmSync(temp, { recursive: true, force: true });
  }
});
