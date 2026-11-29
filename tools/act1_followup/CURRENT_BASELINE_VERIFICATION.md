# Act 1 current baseline verification

Gameplay baseline: `80c5cf3e0f604d2afbf5740176232aa0a7d8d91e`.
Artwork submodule: `a44b5e6b7cafed6d1546c5117aa614f68513b7ee`.
Recovery and deferred UI fixes: PR #82, still draft. Existing developer changes, including the ambush completion state, are preserved.

## Verified

- Current campaign data: 198 static reference/reachability checks pass across 28 Act 1 quests and 28 zones. This checks the graph, not physical paths or player input.
- All 15 collection-item recovery positions resolve to walkable ground in current layouts. The isolated Godot fixture uses the current pixel-to-world conversion, polygon containment and recovery search radius. No applicable zone uses kit geometry. This does not exercise spawning, pickup or saving in the full game.
- All 462 lossless artwork PNGs and their 462 import sidecars downloaded at the pinned revision; byte size and Git blob SHA-1 verified per file. Source artwork was not re-encoded.
- All 22 changed zone overview PNGs verified against their Git LFS SHA-256 and byte size.
- GitHub gameplay/art revisions and project Drive handoffs checked again; no newer baseline or handoff found in the checked sources.

## Reproduce the focused geometry check

Run Godot 4.6.3:

```
godot --headless --path tools/act1_followup/geometry --script test.gd -- --project=/absolute/path/to/game/crownsfall_lootslice
```

Expected: `SUMMARY 15 checks 0 failures`, with no runtime errors. The fixture intentionally isolates polygon geometry; if future collection zones use kit geometry, extend it or use the full runtime test.

## In progress / not accepted yet

The current-layout isolated build has been prepared and Godot artwork import is running. A fresh full-runtime campaign test, broader drop recovery, cleanup-warning diagnosis and ordinary player-input/visual acceptance remain outstanding. Earlier 277-assertion campaign evidence used older geometry and must not be presented as validation of this revision. Act 1 is not complete.

The local build uses shared pre-existing imported resources and a separate source directory. No source artwork was deleted. Re-downloadable Git object caches and interrupted fetch temporary files were retired after validating a compact metadata pack against all three relevant repository trees. No credits spent.
