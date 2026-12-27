import semanticRelease, { getLogger, resolveConfig, resolveEnvCi } from '@semantic-release/core';
import config from './release.config.mjs';

const dryRun = process.argv.includes('--dry-run');
if (!dryRun && (process.env.GITHUB_REF !== 'refs/heads/main'
    || process.env.GITHUB_EVENT_NAME !== 'push' || process.env.GITHUB_ACTIONS !== 'true')) {
  throw new Error('Publication requires the successful main push CI release job');
}
const context = {
  cwd: process.cwd(),
  env: { ...process.env },
  stdout: process.stdout,
  stderr: process.stderr,
};
context.logger = getLogger(context);
context.envCi = resolveEnvCi({ cwd: context.cwd, env: context.env });
const resolved = await resolveConfig(context, { ...config, dryRun }, { buildPlugins: true });
context.options = resolved.options;
await semanticRelease({ context, plugins: resolved.plugins });
