# Act 1 follow-up: current-branch recovery and deferred UI safety

Base: 80c5cf3e0f604d2afbf5740176232aa0a7d8d91e, art/higgsfield-phase1-heroes-2026-11-20.
New branch: fix/act1-recovery-and-ui-lifecycle. Do not merge the stale former PR81 head wholesale.

## Reconciliation
The developer merged PR81 at 4986c1 (the original completion guard), then added Act 1 layout revisions,
art submodule a44b5e6b7cafed6d1546c5117aa614f68513b7ee, map overlays and an explicit ambush completion state.
Our later recovery work was pushed AFTER PR81 merged; it was never part of that merged commit. The old
PR description has been corrected. This follow-up starts at the new gameplay tip, preserves its data,
world/camera/overlay changes and preserves the developer's active/ready/ambush completion allowance.
GitHub refs and the connected gameplay Drive folder were checked before edits. No newer gameplay Drive
handoff was returned. Artwork repo HEAD matches the current submodule commit and is readable via Git.

## Changes
1. Carry forward the previously engine-tested required-item recovery module and director integration:
   collection receipts in quest records, legacy count preservation, recover missing drops after entry,
   duplicate pickup rejection, and marker visibility until collection.
2. Fix deferred UI placement: queue the panel's instance ID, resolve it when the callback executes,
   and ignore invalid/non-Control/queued-for-deletion instances. Live panel placement remains unchanged.

## Evidence and limits
- The current base UI code reproduces nine freed-Control argument conversion errors in a focused
  Godot 4.6.3 lifecycle fixture. Fixed code: zero runtime errors; four layout/lifecycle assertions pass.
  Dialogue, shop and epilogue coordinates are checked; nine freed panels and a queued deletion are exercised.
  The fixture extracts the actual schedule statement and placement functions, using real Godot Controls;
  it does not instantiate the complete gameplay UI or test its artwork/input.
- Recovery implementation previously passed 13 real-world recovery/save/load/duplicate checks and 10
  helper checks on 376547b. The assisted campaign passed 277 assertions on that older geometry, with nine
  UI errors. Those results DO NOT validate the newly revised 80c5cf3 layouts/art.
- Current-geometry full campaign and all-collection recovery testing remain pending. The import cache
  available locally belongs to the older artwork layout; do not call a mixed old-art/new-data build verified.
- Act 1 normal-input playthrough, collision/art/pacing acceptance and ObjectDB exit-warning diagnosis remain open.

## Run focused UI regression
    python prepare_panel_test.py --source /path/to/game_ui.gd --output /tmp/aotl-panel-fixture
    XDG_DATA_HOME=/tmp/aotl-panel-data XDG_CONFIG_HOME=/tmp/aotl-panel-config XDG_CACHE_HOME=/tmp/aotl-panel-cache godot --headless --path /tmp/aotl-panel-fixture --script test.gd

Gate on BOTH assertion failures and runtime errors. Godot can exit zero despite deferred call errors.
Use original/run.log and fixed/run.log to compare the reproduced failure with the proposed correction.

## Next execution task
Prepare the exact new gameplay revision and its pinned artwork submodule with a bounded asset download.
Do not perform broad Git LFS scans of the historical partial clone: they lazily download unrelated art
blobs and can fill the 7.9 GB workspace. Retained source/art and old import cache are intact; one large
re-downloadable promisor cache pack was removed to recover shell access. Current free space must be checked.
Then test UI closures and every collection quest's leave-before-pickup/re-entry/Continue paths on the new
geometry. Keep the goal on Act 1; full player-model/class/skill-tree completion follows Act 1 acceptance.

No credits spent; no direct push to the developer's active branch.
