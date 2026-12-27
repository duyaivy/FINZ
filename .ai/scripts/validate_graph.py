#!/usr/bin/env python3
"""Validate graph integrity, source hashes and required FINZ scope without network."""
import hashlib
import json
from pathlib import Path


def main():
    root = Path(__file__).resolve().parents[2]
    out = root / "graphify-out"
    data = json.loads((out / "graph.json").read_text())
    nodes = data["nodes"]
    edges = data.get("links", data.get("edges", []))
    ids = {n["id"] for n in nodes}
    assert nodes and edges, "Graph must contain nodes and edges"
    assert len(ids) == len(nodes), "Duplicate node IDs"
    assert all(e["source"] in ids and e["target"] in ids for e in edges), "Dangling edges"
    for record in nodes + edges:
        source = record.get("source_file")
        if isinstance(source, str) and source:
            assert not Path(source).is_absolute(), "Machine-specific source path in graph"
    coverage = json.loads((out / "coverage.json").read_text())
    hashes = coverage["source_sha256"]
    for prefix in ("apps/api/", "apps/admin/", "apps/mobile/", "docs/", "apps/api/src/main/java/com/finz/shared/"):
        assert any(p.startswith(prefix) for p in hashes), f"Missing input scope: {prefix}"
        assert any(str(n.get("source_file", "")).startswith(prefix) for n in nodes), f"Missing graph scope: {prefix}"
    for path, digest in hashes.items():
        assert not Path(path).is_absolute(), "Machine-specific path in coverage"
        assert hashlib.sha256((root / path).read_bytes()).hexdigest() == digest, f"Stale graph input: {path}"
    assert not coverage["failed_sources"], "Failed extraction sources"
    assert all(not Path(p).is_absolute() for p in coverage["skipped_sources"]), "Machine-specific skipped source path"
    for filename in ("GRAPH_REPORT.md", "graph.html"):
        assert (out / filename).stat().st_size > 100, f"Missing/empty {filename}"
    print(f"PASS: graph integrity, current source hashes and all FINZ scopes ({len(nodes)} nodes / {len(edges)} edges)")


if __name__ == "__main__":
    main()
