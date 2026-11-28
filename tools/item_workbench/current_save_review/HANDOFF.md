# Current playable-game save review

## Result
Original module: **13/18 pass, 5 failed assertions representing two defects**.
Isolated candidate: **18/18 pass** on Godot 4.6.3. No production file changed.

The current gameplay branch is `art/higgsfield-phase1-heroes-2026-11-20`, pinned for this review to
`376547bc84be5a0a17fae4df4598f65a9e2534f7`. Its current game uses
`scripts/game/game_state.gd` and `scripts/three_d/aotl_save.gd`, saving to `user://aotl_save.cfg`.
The old `main.gd` / schema-six JSON save on main is a separate build. Prior PR79 equipment checks
remain evidence for that older build, not for this newer save system.

## Findings and proposed correction
1. **Newer saves can be downgraded (high priority).** `open()` only warns about a future meta version;
   `commit()` then stamps the older version and writes it. A stale in-memory ConfigFile can also
   overwrite a newer on-disk file. Four failing assertions cover rejection and byte preservation
   for both paths. The candidate refuses both writes before altering the candidate or disk.
2. **Empty primary masks backup (high priority).** Godot accepts a zero-byte file as a valid ConfigFile.
   `open()` returns that empty record instead of the useful backup. The candidate skips empty
   primary and backup configurations. This is an empty-file guard, not a full schema validator.

The warning when reading a future save remains intentional. The fix prevents writes; it does not
make the title screen or UI display a protected-save state. Callers must handle false save returns.
No guarantee of complete transactional safety is made: rename failure, power interruption, malformed
nonempty records, future backup-only records, and complete GameState validation require follow-up.

## Evidence and reproduction
`aotl_save.gd` is an exact source copy; source_manifest.json records its SHA-256 and commit.
`review.gd` exercises the real module on a real isolated filesystem, without disk mocks or art dependencies.
`build_candidate.py` creates the proposed copy and unified patch. Results and logs exist separately
for original and candidate. The original regression run intentionally exits 1; candidate exits 0.

```sh
python build_candidate.py
XDG_DATA_HOME=/tmp/aotl-review-original XDG_CONFIG_HOME=/tmp/aotl-review-config godot --headless --path . --script review.gd
XDG_DATA_HOME=/tmp/aotl-review-candidate XDG_CONFIG_HOME=/tmp/aotl-review-config godot --headless --path candidate --script review.gd
```

Use dedicated XDG directories: the fixture removes its own aotl_save.cfg and legacy test filenames.
Never run it with the live game's user-data directory. No real player save was accessed in this review.
Passing cases cover first/second publication, byte-exact backup, staging cleanup, multi-section reload,
missing-primary recovery, recovered publication, unknown future-section retention, legacy settings migration,
and the candidate's rejection/recovery safeguards. Full title/Continue/UI/GameState behavior is not tested.

## Integration handoff
Apply `proposed_fix.patch` only after comparing the target source hash with source_manifest.json.
If the branch has advanced, reconcile first. Run this fixture and existing game tests, then test Continue,
autosave and Save & Exit with a protected newer save. Add UI feedback for refusal before calling this
complete save-system acceptance. No changes were made to the other developer's active branch.

## Source and storage reconciliation
Checked GitHub and connected Drive before implementation:
- Main: `ef263e4aab4e0e1c98e81cdf06ae9e76bc99b60b`; PR79 remained draft at e54151e.
- Recent Drive GAME_LOOP (Chapter II): https://drive.google.com/file/d/13DhCpkx5ey-u9B5PWmIDOpnKfV-KiJVT/view
  Its described GameState path matches the inspected newer branch. The Drive handoff reports four classes,
  painted enemies/NPCs and Hollowmere; those features were not independently play-tested here.
- Blueprint addendum: https://drive.google.com/file/d/1oLV43SimSV1-42aZDoXSfhW5JASEtelj/view
  It identifies unresolved baseline integration; do not equate a lab branch with merged production.
- New artwork repo: https://github.com/mlyons0990/age-of-the-lost-art
  README verified: lossless PNG masters and zone tiles, game submodule at assets/art. Do not lossy-reencode.
- New artwork Drive: https://drive.google.com/drive/folders/1A6B0b6bIOetCsxDGFEQZfJnLerm-8s3k
  Verified title AOTL-Artwork; connector child search returned no entries. No artwork moved or duplicated.
- QA remains in the existing AOTL project Drive folder and tools/item_workbench on PR79.

Next priorities: versioned GameState validation; propagate save failures into UI/transactions;
fault-injected rename and backup recovery tests. No generation or credit spend was required.
