# Act 1 continuation — recent upload reconciliation

Checkpoint: 2026-11-29 (America/New_York). Prompt 34 coordination, Prompt 18 QA, Prompt 08 movement/combat; blueprint v2.2, Sections 36–40 and P-LW-01/P-AI-01 reviewed. Task D1 continuation: existing PR82 owner (Codex), integrator review pending. Actual model/effort not exposed by this harness; no model switch or paid service used. Cost: ZERO.

## Sources checked

- All 95 gameplay branch heads enumerated with committed dates (pagination complete), plus the artwork repository branch. Recent heads since November 27 reviewed for new work; older active model/UI branches remain protected.
- GitHub main: `6748a3973b4a993562c23aefd06eeba7eb0c8f00` — new instructions and production documentation, not the current playable baseline.
- Gameplay: `1a0ec51db55b8863d400a5f3065852ec6879eb00`. Relative to tested `80c5cf3`, changes are QA screenshots and campaign-test timestamps/debug starting quest only; runtime source, layouts and art pin unchanged.
- Artwork: `a44b5e6b7cafed6d1546c5117aa614f68513b7ee`, unchanged. All 462 tiles and 22 overviews already verified/imported.
- PR83 preflight branch `6de682a25217c4100fd710fec5604ec2fc0b1ad5`: tooling/handoff explicitly excludes PR82 files and preserves this continuation. Do not repeat its preflight implementation.
- PR85 blueprint branch `780e545c845780721eb336c97beefb720fa674e3`: new class compendium and Warrior/Mage refinement, Living World and production requirements. Planning is not runtime completion.
- PR88 amendment branch `41f8ece270684941618d34ffdc217454fbef8a77`: proposed prompt amendment and developer/task/asset ledgers. Its unclaimed/NOT STARTED D1 row is stale relative to PR82 evidence; this existing owner continues D1 rather than starting another repair cycle. Do not overwrite the separately owned amendment branch.
- Crownsfall production branch `76607fb468b5409bc12bda7661d17ba9808febe4`: existing art candidates/Drive index; preserve rather than regenerate.
- Drive recent-file search across accessible sources since November 27, main AOTL folder `1idwSs7k1HUOgagQUgg-K7jjy9hMW1UU3`, project handoff and artwork folders. Earlier checks limited to handoff/art folders missed three new documents in the main AOTL folder; this checkpoint corrects that coverage gap.

## New design documents and consequences

- [Production blueprint v2.2](https://docs.google.com/document/d/17cyjf6AKcg7fyIgufVXiKeDiARGEg4hctWvIMhq4qus/edit): Crownsfall-first Living World acceptance, current task ownership, separate Citadel recovery lane, verified source/test/visual evidence and no new spending. Read with PR85 until integrated.
- [Class & Skill Compendium](https://docs.google.com/document/d/1Ep0o81ph6DyUQiJAABgbjOL37ZTbi74rKWZsZaORKzQ/edit): eight base classes, five equipped actives, L20/L40/L60 advancement and ten heroic points at L61–70. Warrior/Mage refinement has six heroic trees and 54 design paths; numerical seeds, many names and effects remain working designs. Map stable runtime IDs and preserve legacy saves before implementation. Do not declare 216 theoretical paths implemented/tested.
- [World/animation direction](https://docs.google.com/document/d/1GRBC1t-74WSZiLmLK5w2BBBLagfkyK2b1MbxvzZtNS8/edit): Tree-of-Savior-inspired composition and expressive motion, AOTL art identity, articulated 3D principal characters and responsive ARPG controls. Prototype on protected sources; no wholesale engine/gameplay replacement.
- Issues #87/#89/#90: selected Option B dark antique-gold HUD; canonical equipment-slot affixes (weapons cannot roll defensive resistance); eight-class progression. Preserve current UI geometry and save identifiers. These are design requirements, not completed implementation.
- Issue #84/LW-GATE: a static zone or passing quest script is not a finished zone. Actual ambience, accessibility, cleanup, audio and visual evidence still required.
- Issue #59 remains a separate approved Phase11 Citadel recovery gate. No Citadel replacement or fallback activation in this task. Issue #3 remains equipment art readiness; no new art generation undertaken.

## Verified engineering state

| Work | Status | Evidence / limit |
|---|---|---|
| Artwork import | PASS | Godot 4.6.3; final import has no errors, one ignored-nested-test-project warning |
| Collection receipts helper | PASS | 10/10 on current build |
| Current-layout quest drop recovery | PARTIAL | 13/13 assertions pass; shutdown logs ObjectDB leak and two resources still in use |
| Current-layout normal-unlock/recovery campaign | PARTIAL | 77 passing assertions, zero assertion/runtime errors before 900-second timeout; last completed quest Q_A01_R07 in Sunken Chapel; no full-act pass |
| Deferred UI fixture | PASS, scoped | Four focused assertions; original nine deferred errors eliminated; full input/visual acceptance pending |
| Navigation | PARTIAL | Eager all-pairs visibility is costly on detailed traced polygons; isolated original Kingsroad probe stopped after >190s under shared CPU |
| PR86 lazy-link candidate | DRAFT | Full script parse passes; four original/proposed route fixtures identical, valid segments and repeat routes verified; real interactive route latency remains unresolved |
| Native grid experiment | FAIL, not integrated | With real <1.7m quest pickup radius, 12/15 experimental routes pass; three Cistern routes rejected because grid edges cross traced boundaries. Do not ship |
| Act 1 / Living World / Windows release | UNVERIFIED/PARTIAL | No complete ordinary-input playthrough, LW-GATE or Windows acceptance |

The new developer's 249-check campaign report is separate evidence; its test still force-activates missing quests. It does not replace the stricter normal-unlock continuation or ordinary-input acceptance.

## Continued task and ownership

D1 stays with PR82: quest-item recovery, UI lifecycle and dedicated tests/evidence. PR86 is a separate draft for navigation link scheduling, not a model/zone-art redesign. No canonical Blender/GLB/texture locks taken. No edits to other developers' preflight, class, HUD or Living World branches. One integrator reviews merges; none merged here.

An isolated combined review is running at `/workspace/aotl-act1-lazy-review`: PR82 fixes plus the PR86 lazy-link candidate on the same runtime/art baseline. This is a test stack, not an accepted build. It is intended to check whether eliminating eager visibility work lets the strengthened campaign finish; results remain pending until read from the actual logs.

Next executable step: read `/workspace/act1-followup/combined_suite_status.json` and the `*.combined.log` files. Inspect all errors/warnings and assertions, then diagnose shutdown resource leaks and remaining interactive pathfinding latency. Preserve original timeout evidence. Do not move on to character/class production as though Act 1 were complete.
