#!/usr/bin/env python3
"""Use only Graphify's deterministic local APIs, including its Markdown extractor."""
from datetime import datetime, timezone
import hashlib
import importlib.metadata
import json
from pathlib import Path
import subprocess

from graphify.build import build_from_json
from graphify.cluster import cluster
from graphify.detect import detect
from graphify.export import to_json
from graphify.extract import extract


def main():
    root = Path(__file__).resolve().parents[2]
    output = root / "graphify-out"
    output.mkdir(exist_ok=True)
    detection = detect(root)
    files = [Path(p) for p in detection.get("files", {}).get("code", [])]
    # Markdown sections/links/citations are extracted deterministically by Graphify;
    # deliberately never use its LLM-backed document/media semantic pipeline.
    docs = [Path(p) for p in detection.get("files", {}).get("document", [])
            if Path(p).suffix.lower() in (".md", ".mdx")]
    files = sorted(set(files + docs))
    result = extract(files, root=root, cache_root=root, parallel=False)
    if result.get("failed_sources"):
        raise RuntimeError("Graphify extraction failed for one or more sources; inspect local output")
    graph = build_from_json(result, directed=True, root=root, dedup=False)
    if not graph.number_of_nodes():
        raise RuntimeError("Graphify produced an empty graph")
    communities = cluster(graph, cache_dir=output)
    commit = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=root, text=True).strip()
    if not to_json(graph, communities, str(output / "graph.json"), force=True,
                   built_at_commit=commit):
        raise RuntimeError("Graphify refused graph export")
    hashes = {p.relative_to(root).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest() for p in files}
    coverage = {
        "generated_utc": datetime.now(timezone.utc).isoformat(),
        "graphify_version": importlib.metadata.version("graphifyy"),
        "base_commit": commit,
        "working_tree": "Source hashes describe the actual tree, including uncommitted setup docs",
        "mode": "deterministic AST + Markdown structure; no model/backend/API calls",
        "nodes": graph.number_of_nodes(), "edges": graph.number_of_edges(),
        "communities": len(communities), "source_sha256": hashes,
        "failed_sources": [Path(p).relative_to(root).as_posix() for p in result.get("failed_sources", [])],
        "skipped_sources": [Path(p).relative_to(root).as_posix() for p in result.get("skipped_sources", [])],
        "limitations": ["No semantic document/media extraction or model community labels",
                        "HTTP endpoint strings do not prove runtime client/server dependencies",
                        "Zero-node files may contain only configuration/assets/package annotations"],
    }
    (output / "coverage.json").write_text(json.dumps(coverage, indent=2, ensure_ascii=False) + "\n")
    # Machine-specific markers stay ignored and are regenerated after clone.
    (output / ".graphify_root").write_text(str(root))
    print(f"PASS: {len(files)} files, {graph.number_of_nodes()} nodes, {graph.number_of_edges()} edges")


if __name__ == "__main__":
    main()
