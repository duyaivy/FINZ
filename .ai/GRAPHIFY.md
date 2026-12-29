# Shared local knowledge graph

Official source: https://github.com/Graphify-Labs/graphify
Audited CLI: graphifyy 0.9.126 in its existing uv Python 3.12 environment. Do not run
it under the system Python 3.15, which is outside the documented supported range.

SQL schema/migration extraction requires the local optional parser `tree-sitter-sql`
(verified version 0.3.13). Install it in Graphify's existing uv Python environment,
not system Python: `uv pip install --python <Graphify-Python> tree-sitter-sql==0.3.13`.
Resolve `<Graphify-Python>` from the installed `graphify` entry point's shebang.
A missing parser must be reported/fixed; do not silently omit SQL or enable a hosted
semantic backend to work around it.

Run `bash .ai/scripts/graph.sh` at the FINZ root. This small adapter uses the official
Graphify deterministic `detect`, `extract`, `build_from_json`, `cluster`, and `to_json`
Python APIs, then official `cluster-only --no-label` and export/diagnose commands.
These APIs are version-sensitive; review/test the adapter when upgrading Graphify.
It includes all detected monorepo code/manifests and Markdown structure/links/citations,
including docs; it never invokes semantic document/media extraction or model labeling.
There are no API calls, hosted graph uploads, embeddings or remote model requests.
No git hooks are installed that might unexpectedly run a different generation path.

Both agents query **the same `graphify-out/graph.json` in the active worktree**:

```bash
graphify query "Spring modules health React Flutter" --graph graphify-out/graph.json
graphify explain "ModuleHealthResponse" --graph graphify-out/graph.json
graphify path "ApiHealthController" "ModuleHealthResponse" --graph graphify-out/graph.json
graphify section "Modular monolith" --graph graphify-out/graph.json
python3 .ai/scripts/validate_graph.py
```

One graph covers API, admin, mobile, backend shared package and docs. No separate
top-level shared source package exists today. Cross-language HTTP relationships need
source inspection: [App.jsx](../apps/admin/src/App.jsx) fetches `/api/health`, served by
[ApiHealthController.java](../apps/api/src/main/java/com/finz/shared/api/ApiHealthController.java).
[vite.config.js](../apps/admin/vite.config.js) configures the development proxy.
[main.dart](../apps/mobile/lib/main.dart) currently renders a static scaffold; the
[architecture document](../docs/architecture.md) describes the intended mobile HTTP
connection, which is not proof that a mobile API client is implemented. Use these
source citations with graph traversal; never invent inferred runtime edges.

Graphify's Maven manifest parser drops dependency edges whose external package nodes
are absent from this corpus. Do not treat that as evidence that Spring/Modulith
dependencies are absent; inspect `apps/api/pom.xml`. Configuration-only files may
yield zero symbols. Current upstream also repairs five edge/node field types during
export without dropping nodes or edges; the build log records the warning.

Graphify's installed skill may describe external semantic backends, automatic label
calls, and `graphify update .`. FINZ's explicit local-only policy takes precedence:
use `bash .ai/scripts/graph.sh` after source/docs edits so deterministic Markdown
coverage survives rebuilds. Do not invoke `/graphify .` with its default semantic
pipeline or enable model backends. Query-only commands are fine.

Track reviewed `graph.json`, `GRAPH_REPORT.md`, `coverage.json`; paths must be relative,
sizes reasonable, no credentials or private data. Keep graph.html, GraphML, diagnostics,
Python/root markers, query stamps and caches local/ignored. HTML is regenerated for
local browser viewing; inspect any CDN dependencies before treating it as offline.
Coverage records content hashes and base Git commit so dirty-tree builds are honest.
Every worktree has its own source snapshot and corresponding shared-agent graph;
never point an Issue worktree at a different branch's mutable graph.

Official skill installation was run separately:
`graphify install --project --platform codex` and
`graphify install --project --platform claude`. Current Codex discovers project skills
under `.agents/skills`; that path links to the official `.codex/skills/graphify` copy.
Claude uses `.claude/skills/graphify`. Their platform adapters differ; the graph does not.
