# Graph Report - FINZ  (2026-12-27)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 285 nodes · 322 edges · 43 communities (16 shown, 27 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS · INFERRED: 1 edges (avg confidence: 0.95)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `2d0e2778`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Community 0
- Community 1
- Community 2
- Community 3
- Community 4
- Community 5
- Community 6
- Community 7
- Community 8
- Community 9
- Community 10
- Community 12
- Community 13
- Community 14
- Community 15
- Community 16
- Community 17
- Community 18
- Community 19
- Community 20
- Community 21
- Community 22
- Community 23
- Community 24
- Community 25
- Community 26
- Community 27
- Community 28
- Community 30
- Community 31
- Community 42

## God Nodes (most connected - your core abstractions)
1. `ModuleHealthResponse` - 13 edges
2. `FINZ local AI workflow onboarding` - 7 edges
3. `FINZ` - 7 edges
4. `FINZ shared engineering workflow` - 6 edges
5. `AppDelegate` - 5 edges
6. `scripts` - 5 edges
7. `spring` - 5 edges
8. `datasource` - 5 edges
9. `ApiHealthController` - 4 edges
10. `AdminHealthController` - 4 edges

## Surprising Connections (you probably didn't know these)
- None detected - all connections are within the same source files.

## Import Cycles
- None detected.

## Communities (43 total, 27 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.08
Nodes (27): dependencies, react@^19.3.1, react-dom@^19.3.1, devDependencies, oxlint@^1.98.0, @types/react@^19.3.4, @types/react-dom@^19.3.0, vite@^8.4.5 (+19 more)

### Community 1 - "Community 1"
Cohesion: 0.19
Nodes (8): AdminHealthController, CatalogHealthController, IdentityHealthController, LearningHealthController, PersonalizationHealthController, ApiHealthController, ModuleHealthResponse, SimulationHealthController

### Community 2 - "Community 2"
Cohesion: 0.10
Nodes (17): FINZ agent entry point, graphify, graphify, Authenticate locally, Daily use, FINZ local AI workflow onboarding, Generate and validate, Install and discover skills (+9 more)

### Community 3 - "Community 3"
Cohesion: 0.12
Nodes (6): AppDelegate, SceneDelegate, RunnerTests, Flutter, Testing, UIKit

### Community 4 - "Community 4"
Cohesion: 0.11
Nodes (17): dependencies, cupertino_icons, flutter, material_ui, description, dev_dependencies, flutter_lints, flutter_test (+9 more)

### Community 5 - "Community 5"
Cohesion: 0.13
Nodes (10): Shared local knowledge graph, build, FinzApp, HomePage, main, modules, Cổng mặc định, Kiến trúc FinZ (+2 more)

### Community 6 - "Community 6"
Cohesion: 0.12
Nodes (16): name, enabled, path, driver-class-name, password, url, username, console (+8 more)

### Community 7 - "Community 7"
Cohesion: 0.24
Nodes (3): Validation and baseline commands, FinzApplicationTests, ModularityTests

### Community 9 - "Community 9"
Cohesion: 0.18
Nodes (10): allowed-origins, web, include, finz, cors, management, endpoints, server (+2 more)

### Community 10 - "Community 10"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 12 - "Community 12"
Cohesion: 0.29
Nodes (6): 1. Read and claim, 2. Inspect architecture and plan, 3. Implement, validate, review, 4. Publish and follow CI, Authorization and method, FINZ shared engineering workflow

### Community 13 - "Community 13"
Cohesion: 0.33
Nodes (5): plugins, rules, react/only-export-components, react/rules-of-hooks, $schema

### Community 14 - "Community 14"
Cohesion: 0.33
Nodes (5): analyzer, exclude, include, linter, rules

### Community 16 - "Community 16"
Cohesion: 0.40
Nodes (4): App liên quan, Cách tái hiện, Hiện tượng, Kết quả mong đợi

### Community 17 - "Community 17"
Cohesion: 0.40
Nodes (4): Cách kiểm tra, Mục tiêu, Phạm vi, Việc cần làm

### Community 18 - "Community 18"
Cohesion: 0.50
Nodes (3): Chạy, FinZ API, Test

## Knowledge Gaps
- **98 isolated node(s):** `name`, `private`, `build`, `dev`, `lint` (+93 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 145 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **27 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **What connects `name`, `private`, `build` to the rest of the system?**
  _98 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.08143939393939394 - nodes in this community are weakly interconnected._
- **Should `Community 2` be split into smaller, more focused modules?**
  _Cohesion score 0.1 - nodes in this community are weakly interconnected._
- **Should `Community 3` be split into smaller, more focused modules?**
  _Cohesion score 0.11695906432748537 - nodes in this community are weakly interconnected._
- **Should `Community 4` be split into smaller, more focused modules?**
  _Cohesion score 0.1111111111111111 - nodes in this community are weakly interconnected._
- **Should `Community 5` be split into smaller, more focused modules?**
  _Cohesion score 0.13333333333333333 - nodes in this community are weakly interconnected._
- **Should `Community 6` be split into smaller, more focused modules?**
  _Cohesion score 0.125 - nodes in this community are weakly interconnected._