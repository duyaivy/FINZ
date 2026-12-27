#!/usr/bin/env bash
set -euo pipefail
root=$(git rev-parse --show-toplevel)
cd "$root"
graphify_exe=$(command -v graphify) || { echo 'BLOCKED: install graphifyy via uv'; exit 1; }
read -r shebang < "$graphify_exe"
interpreter=${shebang#\#!}
if [ ! -x "$interpreter" ]; then
  echo 'BLOCKED: expected an installed Graphify Python entry point; use uv tool install graphifyy' >&2
  exit 1
fi
# Invoke the package interpreter, never eval a shebang or use the system Python 3.15.
"$interpreter" .ai/scripts/build_graph.py
GRAPHIFY_NO_TIPS=1 GRAPHIFY_NO_CTA=1 graphify cluster-only . --no-label
graphify export graphml --graph graphify-out/graph.json
graphify diagnose multigraph --graph graphify-out/graph.json --json > graphify-out/diagnostics.json
python3 .ai/scripts/validate_graph.py
