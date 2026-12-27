#!/usr/bin/env bash
# Explicit onboarding: installs only missing tools; no credentials or machine paths tracked.
set -euo pipefail
root=$(git rev-parse --show-toplevel)
cd "$root"
for required in git gh uv node npm codex claude; do
  command -v "$required" >/dev/null || { echo "BLOCKED: install $required using .ai/SETUP.md"; exit 1; }
done
export UV_CACHE_DIR="$root/.ai/local/uv-cache"
if ! command -v graphify >/dev/null; then uv tool install --python 3.12 graphifyy==0.9.126; fi
if [ ! -f .codex/skills/graphify/SKILL.md ]; then graphify install --project --platform codex; fi
if [ ! -f .claude/skills/graphify/SKILL.md ]; then graphify install --project --platform claude; fi
# Codex current native project discovery uses .agents/skills. One symlink, no duplicate skill copy.
mkdir -p .agents/skills
if [ ! -e .agents/skills/graphify ]; then ln -s ../../.codex/skills/graphify .agents/skills/graphify; fi
if ! codex plugin list --json | python3 -c 'import json,sys; d=json.load(sys.stdin); sys.exit(0 if any(p.get("name")=="superpowers" and p.get("enabled") for p in d.get("installed",[])) else 1)'; then
  codex plugin marketplace add obra/superpowers --ref 522986dabe61efd8bee711a6ffe30df679cf6195
  codex plugin add superpowers@superpowers-dev
fi
if ! claude plugin list | grep -q 'superpowers@'; then
  claude plugin install superpowers@claude-plugins-official --scope project
fi
echo 'Restart both agents after plugin installation. Read .ai/SETUP.md and run graph/check smoke tests.'
