# Current-game save protection and recovery

This integration change targets `art/higgsfield-phase1-heroes-2026-11-20` at
376547bc84be5a0a17fae4df4598f65a9e2534f7, not the old 2D main build.
It changes only `scripts/three_d/aotl_save.gd` in the game; other additions are isolated tests/evidence.

Changes:
- Skip empty ConfigFiles when choosing primary or backup.
- Reject a future meta-version record before changing the caller or writing temporary files.
- Recheck the on-disk selected record so stale sessions cannot overwrite a newer primary or recovery backup.

Validation: Godot 4.6.3, real filesystem, same 24 assertions before and after.
Original **14/24**; fixed **24/24**. Ten failing assertions on the original are multiple observations
of version-protection and empty-primary recovery defects, not ten independent bugs.
The expected future-version warning still appears. There are no script errors in verified logs.

Run from repository root (requires Godot on PATH):

```sh
python tools/current_save_regression/run.py --project game/crownsfall_lootslice --output /tmp/aotl-save-results
```

The runner copies the actual save module into a temporary minimal project, isolates all three XDG
paths, and deletes only its temporary test data. It does not launch the world or touch real player saves.
Use the runner; review.gd directly deletes test save names and belongs only in the temporary fixture.
Source hashes and engine version are recorded with the results. A nonzero original run is expected.

Remaining work for the developer:
1. Wire `save() == false` through autosave, transactions, New Game and Save & Exit to visible feedback.
   The existing game_state.new_character() ignores save returns; this patch cannot make that UI truthful.
2. Validate per-section GameState versions, containers, item ownership and skill data before applying them.
   This patch guards the meta version only; it is not a full game schema validator.
3. Add disk fault injection for failed rename, write and backup publication; do not infer crash safety
   from successful real-filesystem runs. The existing commit rename sequence is otherwise unchanged.
4. Exercise title/Continue and all save callers in the full game before merging/releasing.

An empty primary now loads a nonempty backup; subsequent saving still uses the existing backup rotation.
Nonempty semantically malformed configs are not rejected here. No balance, HUD, rig, artwork or live
shared-branch change is included. Review/cherry-pick this isolated change instead of merging the older
PR79 tooling branch into the active gameplay branch.

Pre-check: GitHub main and gameplay refs were unchanged; connected Drive search found no AOTL files
modified after the previously reviewed November 28 handoffs. Dedicated art locations remain
mlyons0990/age-of-the-lost-art and Drive folder 1A6B0b6bIOetCsxDGFEQZfJnLerm-8s3k.
This code/QA package belongs in the original project storage, not the artwork library. No credits spent.
