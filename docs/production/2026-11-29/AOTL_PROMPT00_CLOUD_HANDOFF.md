# AOTL Prompt 00 — Cloud Source Reconnaissance and Preflight Handoff
**Date:** 2026-11-29
**Prompt:** 00 Source Recovery; 34 Coordinator; Section 37 Continuation/Non-overlap.
**Scope:** This branch is READ-ONLY DEVELOPMENT TOOLING; no gameplay scenes, visuals, assets or saved games changed.
**Source of comparison:** GitHub main at `6748a3973b4a993562c23aefd06eeba7eb0c8f00` when inspected. Main is a moving target; recheck before integration.

## What was actually inspected
- Root `AGENTS.md`, `CLAUDE.md`, prompt 00 and 34 in the production blueprint.
- GitHub repository main, `game/crownsfall_lootslice/README.md`, `docs/IMPLEMENTATION_STATUS.md`, `docs/3D_LAB.md`, `docs/REFERENCE_CAMERA_HUD_HANDOFF.md`, and open PR metadata.
- The PR #82 branch's `tools/act1_followup/HANDOFF.md`, which names the exact next gameplay verification step.
- This session **could not access the user's Windows Desktop AOTL checkout** or execute Godot/Blender against that checkout. Tool script was authored but **not yet run in the actual AOTL checkout**. Do not count tests as passed.

## Key source findings / avoid duplicate cycles
1. **Playable baseline differs from optional 3D pilots.** `game/crownsfall_lootslice/README.md` describes the Godot 4.6.3 playable painted-isometric slice (Warrior/Mage, item systems, UI, saves) and opt-in F7 58-bone/six-clip geometric 3D lab. The 3D lab documentation explicitly says it is NOT the finished production model or zone renderer. Do not rebuild or replace the stable game to implement the new TOS visual prototype.
2. **Act 1 recovery is an open continuation, not a fresh project.** [PR #82](https://github.com/mlyons0990/age-of-the-lost/pull/82) is a draft based on gameplay `80c5cf3e0f604d2afbf5740176232aa0a7d8d91e`; head `2df9394607a778ebf272930d599ae0a4ae7bb2f3`. It repairs quest-required pickup persistence and deferred UI placement. Current-geometry full campaign verification is still pending. The handoff instructs developers to prepare the exact gameplay revision and pinned art submodule with a bounded asset download; test dialogue/other UI closing and every collection quest's leave-before-pickup/re-entry/Continue path. It explicitly warns that indiscriminate Git LFS downloads can fill the available workspace. This branch should not edit PR #82's files.
3. **3D Knight/Mage work is also already in progress.** [PR #74](https://github.com/mlyons0990/age-of-the-lost/pull/74) Knight and [PR #75](https://github.com/mlyons0990/age-of-the-lost/pull/75) Mage are draft opt-in pilot branches. #75 reports the cast animation still uses the Warrior clip; a Mage-specific cast is a separate follow-on. Earlier test counts are reports tied to those branch heads, not proof that the integrated main game now uses the assets.
4. **UI and item tool branches exist.** [PR #76](https://github.com/mlyons0990/age-of-the-lost/pull/76) adds opt-in corner HUD revisions but still needs full LFS checkout/regression; [PR #79](https://github.com/mlyons0990/age-of-the-lost/pull/79) separately provides inventory QA and portrait tooling. Reuse and evaluate them, do not repeat.
5. **Citadel art is not art-approved.** [PR #55](https://github.com/mlyons0990/age-of-the-lost/pull/55) remains draft and specifically opt-in. Do not mistake imported geometry or tests for an approved Tree-of-Savior-inspired Crownsfall.

## New artifact in this branch
- `tools/aotl_preflight.py`: read-only Python standard-library tool. It records git HEAD/branch/uncommitted changes, project instructions and scene documentation presence, and whether Blender/Godot/Git executables are on PATH. It does NOT import, render, run tests, download LFS, modify files, incur paid usage or bypass permissions.
- Proposed local usage from a real checkout: `python tools/aotl_preflight.py --root . --json`. Capture output in a local report and review it before attempting any content work. **This invocation is untested here** because no local checkout/runtime was available.

## Next independent continuation steps (choose based on existing task owners)
1. On the Windows AOTL workstation or authorized runtime, pull appropriate checked-out branch and run the read-only preflight. Verify actual Godot 4.6.3 and Blender 5.2.x locations, LFS completeness, disk space and local uncommitted files.
2. Assign PR #82 owner/integrator to finish current-geometry campaign/UI/collection QA on its existing branch. Do not start an overlapping repair branch without coordination.
3. Assign 3D pilot owner to compare #74/#75 and latest accepted Warrior source against owner images and real render; identify a safe continuation for Mage-specific cast and equipment. Do NOT automatically merge draft 3D pilots.
4. Assign a **new unclaimed camera/environment workstream** to prototype one original AOTL Crownsfall street and small forest in an isolated feature branch after verifying the applicable existing zone/camera branches, with protected scene source and real Godot captures.
5. Record precise status and next step in the already established development tracker and handoff; re-read assigned prompt at each checkpoint. Obtain owner visual approval before scaling environment art.

## Acceptance and safety
- This preflight PR itself is an infrastructure candidate, **not a gameplay milestone**. Its next validator must execute `python -m py_compile tools/aotl_preflight.py` and `python tools/aotl_preflight.py --root . --json` on an actual checkout; review that status remains read-only and truthful.
- Never claim Windows or Blender/Godot execution from this cloud-only audit.
- **No Higgsfield credits used; no paid services.** Any future paid job still requires the owner's explicit approval of the exact individual cost.
- Protected gameplay, current PR branches, canonical .blend, Git history and project saves remain unchanged.

## Continuation checkpoint — follow-on session, 2026-11-29

- **Stayed on PR #83** rather than opening another development cycle or altering PR #82 or the Knight/Mage branches. Previous PR #83 handoff and Prompt 00 were re-read before source inspection.
- Improved `tools/aotl_preflight.py` to record Git submodule state, Git LFS availability and free disk space; added no-lazy-fetch and no-optional-git-locks environment settings to avoid incidental fetches/writes, and disabled the expensive untracked-file scan. This is still an inspection utility, not a gameplay modification.
- Added `tools/tests/test_aotl_preflight.py` with four standard-library unittest cases covering missing resources, warning on changed submodule/dirty source, inability to verify Git SHA and JSON serialization. The unit suite has been **authored but not executed against the fetched GitHub checkout** in this session; actual validation remains pending. A limited local mock/fixture sanity check exercised warning logic; it is NOT equivalent to running the committed test file or checking Godot/Blender.
- **Next developer action on actual checkout:** `python -m unittest discover -s tools/tests -p test_aotl_preflight.py -v`, followed by `python tools/aotl_preflight.py --root . --json`. Verify that tool captures real checkout SHA and current disk/LFS state without fetching assets or altering local files.
- Exact Task 00 status: **IN PROGRESS; tooling candidate plus tests committed, native AOTL PC validation outstanding**. No visual/camera/Warrior milestone complete in this branch. Do not merge a proposed QA script solely because it appears in source.
- No paid credits, asset generation, risky installs, or changes to game scenes/saves.

**Task owner:** PR #83 preflight infrastructure; no claim on PR #82 Act 1, PR #74/#75 Knight/Mage, PR #76 HUD or PR #79 inventory. Keep branch/file ownership separate.
