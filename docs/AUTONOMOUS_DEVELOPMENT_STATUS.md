# AOTL autonomous development status

Created 2026-11-29 from VERIFIED evidence only (Section 37.3). Anything not verified is marked NOT RUN, NOT CHECKED or UNVERIFIED. Do not upgrade a status without real evidence (commit SHA, test log, real Godot/Blender capture).

Blueprint: v2.1 (Drive Google Doc 17cyjf6AKcg7fyIgufVXiKeDiARGEg4hctWvIMhq4qus). Amendment proposed in PR #88 (Prompt 27 rev 27.1). PR #85 (blueprint to main) still needs the designated integrator.

## Source baseline
- Repo default branch: main. Head when this file was written: 6748a3973b4a993562c23aefd06eeba7eb0c8f00 (2026-11-29, docs-only commit).
- Game source: game/crownsfall_lootslice (Godot 4.6.3 per README). Language: GDScript.
- Last playable/art checkpoints documented in README (2026-11-12): art integration, skill tiles, actor feedback, camera/HUD, dialogue pilot. Their assertion counts (e.g. 831, 900, 1,039) are HISTORICAL until rerun on the current commit.

## Location access (this session: cloud connectors only)
| Location | Status |
|---|---|
| GitHub mlyons0990/age-of-the-lost | ACCESSIBLE (connector read/write) |
| Drive AOTL folder 1idwSs7k1HUOgagQUgg-K7jjy9hMW1UU3 | ACCESSIBLE (connector; recent files read) |
| Windows Desktop AOTL (incl. OneDrive variants) | NOT CHECKED (no local access from cloud session) |
| Godot 4.6.x / Blender 5.2.x runtime | NOT CHECKED (not available in this session) |
| Higgsfield AOTL projects | NOT CHECKED (connected; not inspected) |

## Open issues known at creation
- #59 Recover approved Phase 11 playable Citadel before enabling Phase 17-18 3D art - NOT STARTED/UNVERIFIED.
- #84 Mandatory Living World ambience gate (LW-GATE) - NOT STARTED/UNVERIFIED.
- #3 Equipment-first art production: 62-type taxonomy, Higgsfield originals, Godot integration - UNVERIFIED.
- Open PR list beyond #85 and #88 was NOT enumerated when this file was written; the next developer must list all open PRs.

## Milestone status (blueprint Section 19)
| Item | Status |
|---|---|
| G0 baseline reconciliation (D0) | NOT STARTED |
| Act 1 quest-drop regression (D1) | NOT RUN (script AOTL_Quest_Drop_Recovery_Reproduction_PENDING.gd in Drive) |
| LW-01 to LW-04 Crownsfall living world (D2) | NOT STARTED |
| Sprint A camera + Warrior courtyard (D3) | NOT STARTED |
| Sprint B Crownsfall-forest-ruin slice (D4) | NOT STARTED |
| Owner visual sign-off | NOT REQUESTED |

## Cost and approvals
ZERO SPEND recorded. No Higgsfield or paid operation approved. Every paid job needs separate explicit owner approval of the exact quote.

## Next executable step
D0 (see docs/AOTL_DEV_HANDOFF.md).
