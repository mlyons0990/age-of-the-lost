# Painted-zone navigation follow-up (draft)

Baseline: gameplay `80c5cf3e0f604d2afbf5740176232aa0a7d8d91e`, art `a44b5e6b7cafed6d1546c5117aa614f68513b7ee`.

New traced layouts make eager visibility-graph construction costly. Kingsroad has 426 walkable polygon vertices. The original isolated navigation probe had not completed its first route after more than 190 seconds while competing with other jobs. This is diagnostic evidence, not a controlled benchmark. The full runtime recovery test also spends substantial time before entering Kingsroad. Profile on the target hardware before setting budgets.

## Proposed narrow change

Keep the existing nodes, clearance, visibility sampling, edge weights and A* ordering. Build a node's outgoing links only when A* expands it; cache those links for the current zone. Clear the cache when rebuilding zone navigation. This avoids calculating all node pairs at zone entry and keeps direct routes on their existing fast path.

This remains a draft. The first tested Kingsroad route is valid but still takes too long. Deferred work alone does not make interactive pathfinding ready. No performance numbers are claimed for the full game, and this candidate was not substituted into the ongoing PR82 baseline test.

## Verification

The exact original and proposed navigation methods produce identical routes and lengths in four isolated Godot fixtures: open field, wall detour, disconnected islands, and overlapping walkable polygons. Every returned segment passes the existing clearance check. Repeated queries are identical. Each scenario rebuilds the navigation graph, exercising zone cache invalidation. Kit-grid dispatch is excluded from this polygon-only fixture; production kit dispatch is unchanged.

Reproduce for original and proposed `rig_lab.gd` separately:

```
python build_navigation_equivalence.py --source /path/to/rig_lab.gd --output /tmp/nav-fixture
godot --headless --path /tmp/nav-fixture --script test.gd
```

Compare the RESULT lines against `equivalence_original.log`.

## Separate grid experiment — do not integrate

A native AStarGrid2D experiment finishes much sooner, but two valid grid-cell endpoints can still have an invalid connecting segment against the traced boundary. The route validator rejects those segments. With the real quest pickup radius (strictly less than 1.7 metres), 12/15 candidate routes pass and three Old Crown Cistern routes fail the edge check. Initial exact-item-centre failures were overly strict because quest items auto-pick up within 1.7 m; those results do not establish inaccessible quests. The experimental grid is not production code and is not included in the proposed runtime change.

## Act 1 baseline status

All artwork and overview images have imported successfully. The final import log has no errors; its sole warning is that a nested test project is ignored. The current-build receipt helper passes 10/10. Full-runtime quest recovery and assisted campaign execution remain in progress. No ordinary-input playthrough or Act 1 acceptance claimed. No credits spent.
