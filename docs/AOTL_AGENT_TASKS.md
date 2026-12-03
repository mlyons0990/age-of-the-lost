# AOTL agent task ledger

Created 2026-11-29. One row per task (Section 37.3). Claim a task by editing your row in a PR; confirm no one else holds it first. A claim from an ended session is stale: verify before takeover.

| Task ID | Prompt ID | Phase/cycle | Owner | Reviewer | Status | Dependency | Branch / commit | Writable files / asset locks | Actual tests | Visual evidence | Blockers | Last verified | Next action |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| D0 | 00 | G0 | unclaimed | integrator | NOT STARTED | none | - | docs/AOTL_SOURCE_INVENTORY.md, AOTL_BASELINE_MANIFEST.md, AOTL_DECISION_LOG.md, AOTL_CREDIT_LEDGER.md | NOT RUN | none | needs local Godot/Blender + Git LFS | - | Pick baseline per issue #59; snapshot; run suites |
| D1 | 18, 08 | Act 1 | unclaimed | integrator | NOT STARTED | D0 | - | Act 1 quest/zone scripts (assign on claim) | NOT RUN | none | needs Godot | - | Run AOTL_Quest_Drop_Recovery_Reproduction; fix if FAIL |
| D2 | P-LW-01 | LW-01..LW-04 | unclaimed | integrator | NOT STARTED | D0 | - | LivingWorldController + Crownsfall ambience paths (assign on claim) | NOT RUN | none | issue #84 gate | - | LW-01 schema, lifecycle, quality controls, test harness |
| D3 | 04, 06, 07 | Sprint A | unclaimed | integrator + owner visual | NOT STARTED | D0 | - | one writer per .blend/scene | NOT RUN | none | needs Blender + Godot | - | Camera comparison with real 3D Warrior |
| D4 | 05 | Sprint B | unclaimed | integrator + owner visual | NOT STARTED | D3 | - | zone scenes (assign on claim) | NOT RUN | none | - | - | Crownsfall-forest-ruin slice |
| DOC-1 | 35 | amendment | owner | integrator | IN REVIEW | none | PR #88 | docs/production/2026-11-29/PROMPT_27_1_AMENDMENT.md | n/a | n/a | merge + Drive sync | 2026-11-29 | Integrator reviews PR #88 |

Status words: ACCEPTED/INTEGRATED, COMPLETE ON BRANCH, IN PROGRESS, BLOCKED, UNVERIFIED, NOT STARTED. Test results: PASS / FAIL / NOT RUN.
