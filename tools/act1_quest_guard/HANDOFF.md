# Act 1 progression guard and baseline audit

Baseline: art/higgsfield-phase1-heroes-2026-11-20 at 376547bc84be5a0a17fae4df4598f65a9e2534f7.
The older GAME_LOOP document describes the early Chapter I/II slice; current campaign data has
28 Act 1 quests and 28 Act 1 zones. Do not use the old Thornwarden epilogue as Act 1 completion.

## Delivered
- Narrow runtime fix in game_director.complete_quest: ignore unknown, unstarted or already completed quests.
  First completion from active or ready remains allowed. This prevents duplicate rewards and successor reset
  when a deferred or repeated callback fires. This is not an objective-validation or save-transaction change.
- Exact extracted method test with actual first campaign quest data: original 4/9, fixed 9/9.
  The host stubs state, UI and world dependencies; item rewards, full director loading and world behavior
  are not exercised. Do not label these full-game integration results. Source hashes recorded in manifest.json.
- Static Act 1 audit: 196/196 checks pass across 28 quests and 28 zones. All quests reachable through unlock
  references, all marker zones/NPCs exist, all Act 1 zones connected from Crownsfall and exit targets exist.
  Reachable references do not prove walkability, playable objectives, pacing, art acceptance or save continuity.

## Reproduce
With Python and Godot 4.6.3, run prepare.py --project /path/to/game/crownsfall_lootslice on the baseline
source. It writes original and fixed extracted-method fixtures in this directory. Run each with:

    XDG_DATA_HOME=/tmp/aotl-quest-test XDG_CONFIG_HOME=/tmp/aotl-quest-config XDG_CACHE_HOME=/tmp/aotl-cache godot --headless --path fixed --script test.gd

Original exits 1 (expected regression); fixed exits 0. To rerun data checks:

    python audit.py --project /path/to/game/crownsfall_lootslice --output campaign_audit.json

## Next Act 1 acceptance gates
1. Full engine run of tests/verify_campaign_act.gd --act=1 on current branch with lossless art submodule.
2. Real title-to-finale playthrough without force-killing enemies or teleporting between objectives.
3. Check actual mechanics against briefs: escort, investigation and Lorecasting descriptions must match actions.
   Static references and generic collect/kill handlers alone do not prove those mechanics exist.
4. Interrupt/reload at collection, boss, turn-in and finale; verify rewards and progress survive exactly once.
   Save-protection PR80 remains separate; callers still need visible failure handling.
5. Validate every arrival, collision boundary and occluder at the approved camera, plus readable UI and controller/input flows.
6. Review difficulty, gear progression, inventory capacity, towns/vendors and all optional branches.
7. Record outstanding art gaps from real captures; any paid generation requires approval.

Act 1 is NOT declared complete. Player model/class/skill-tree completion follows Act 1 acceptance per user priority.
No shared development branch was edited, no art changed and no credits spent. This patch is for review on an
isolated branch, with full-world verification still pending. Other developer's rig/UI/world work is preserved.
