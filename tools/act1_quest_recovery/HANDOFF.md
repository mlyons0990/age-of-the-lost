# Act 1: required item recovery and real-engine results

Act 1 remains in progress. These results do not certify normal playthrough, art, pacing or balance.
Base: 376547bc84be5a0a17fae4df4598f65a9e2534f7 (art/higgsfield-phase1-heroes-2026-11-20).
Integration: PR81, fix/act1-quest-completion-guard. PR80 save-format protection remains separate.

## Confirmed blocker and fix
In the real game, kill the first Kingsroad collection guardian, leave its quest item on the ground,
save, then reconstruct the zone. The save keeps the guardian dead and progress zero; the original
zone loader deletes the item and does not recreate its source. Original reproduction: 6/7 checks pass,
with item obtainability failing. This was reproduced in Godot, not inferred solely from source.

The patch stores collected page IDs in the existing persisted per-quest dictionary. On entering a
zone or activating quests it reconstructs missing required items from dead guardians, bounded by the
remaining quota. Existing live items are not duplicated. A duplicate/irrelevant pickup cannot increase
progress or reopen a completed quest. Markers disappear on collection instead of guardian death.
No character save top-level field or quest reward/balance value changes.

Legacy saves lack per-item receipts. Once per quest, existing progress is attributed to dead pages
in stable marker order; only the remaining quota is recoverable. This preserves counts, but cannot
recover historical page identity that the old save never stored. Restore points use authored markers,
with the same bounded walkable-ground search pattern used for encounter placement. If no nearby ground
is walkable, the drop is skipped; all restore locations still deserve visual/path QA.

## Verification (Godot 4.6.3, actual game scenes, isolated user-data paths)
- Original drop-loss reproduction: 6/7; original failure preserved in verify_quest_drop_recovery.log.
- Fixed initial reproduction: 7/7; expanded real-world test: 13/13, no runtime/script errors or warnings.
  Covers collection after recovery, duplicate suppression, actual ConfigFile save/load of receipts,
  and no respawn of collected pages after loading/reconstructing the zone.
- Recovery helper: 10/10, including legacy migration, idempotence, duplicate markers and quota caps.
- Original assisted campaign: 249 assertions, zero assertion failures.
- Baseline without forced quest activation: 277 assertions, zero assertion failures.
- Patched director + recovery helper, without forced activation: 277 assertions, zero assertion failures.

IMPORTANT: each campaign run reports nine deferred UI-placement runtime errors and one ObjectDB exit
cleanup warning. These pre-exist the recovery fix. They remain a release/QA follow-up; zero assertion
failures is NOT a clean runtime log. The targeted recovery/helper runs have no such errors.
Campaign suites teleport and force-kill foes, even with forced quest activation removed. They prove
assisted integration and unlock transitions, not ordinary input-driven play or difficulty.

## Reproduce safely
Use a checkout containing the patched module and full model/image payloads. Set dedicated XDG paths;
tests create new characters and overwrite their test save. Never use the live user's save directory.

    XDG_DATA_HOME=/tmp/aotl-qa-data XDG_CONFIG_HOME=/tmp/aotl-qa-config XDG_CACHE_HOME=/tmp/aotl-qa-cache godot --headless --path /path/to/game --script tests/verify_quest_drop_recovery.gd
    XDG_DATA_HOME=/tmp/aotl-qa-data XDG_CONFIG_HOME=/tmp/aotl-qa-config XDG_CACHE_HOME=/tmp/aotl-qa-cache godot --headless --path /path/to/game --script tests/verify_quest_item_receipts.gd

The stricter campaign script is included at tests/verify_act1_unlocks.gd in this package; copy into the
isolated project and run with --script tests/verify_act1_unlocks.gd -- --act=1. Its headless screenshot
waits are skipped. No visual screenshots were produced in these runs.

## Environment/evidence
1,419 runtime image/model payloads were restored and SHA-256/size verified. The pinned build predates
the new artwork-submodule layout. A nonessential seam-test image remained a pointer and produced an
import error; fetching it triggered excessive partial-clone downloads and was stopped. It is not used
by these suites. The engine suites ran to completion despite that unrelated fixture import issue.
Verified redundant LFS-cache copies were removed to recover disk space; checked-out source/art retained.
Do not run another broad LFS fetch without checking disk space. Models/assets/import cache are ready.

## Next work
1. Fix deferred panel placement on closed/freed Control objects (game_ui.gd, _place.call_deferred).
2. Rerun the stricter campaign with quest-item recovery at every collection boundary, including all
   recovery positions, leaving before pickup, returning, duplicate pickup and Continue.
3. Investigate ObjectDB exit warning and ensure no hidden runtime errors remain.
4. Verify ordinary title-to-finale input-driven progression, side quests, vendors, death/respawn,
   difficulty and inventory scaling; verify described escort/investigation/Lorecasting mechanics.
5. Integrate PR80 and propagate save failures into UI/transactions before release.
6. Complete Act 1 visual/art acceptance and outstanding mechanics before proceeding to full player
   model, class design, skill trees and remaining character systems, per user priority.

No credits spent. No changes pushed directly onto the other developer's active branch.
