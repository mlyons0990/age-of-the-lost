# AGE OF THE LOST — COMPLETE GAME PRODUCTION BLUEPRINT
**Version:** 2.2 · **Date:** 2026-11-29 · **Status:** Developer handoff specification; implementation and release acceptance require actual verification.

## Developer handoff — 2026-11-30

Start here: read AGENTS.md / CLAUDE.md, Section 34 assigned prompt (including its Living World extension where applicable), Sections 36–40, and matching subsystem requirements. The 35 numbered prompts (00–34) plus P-LW-01 and P-AI-01 are the active prompt set. Read the latest verified handoff and task ownership before ordinary source inspection. Current priority: reconcile the newest playable branch and Crownsfall assets, then take the first unowned unfinished dependency for Crownsfall and LW-01–10; keep Phase 11 Citadel recovery (#59) separately gated and follow the dated audit in §40; do not restart accepted work. Shared independent work is allowed only with disjoint ownership. The seven-act, 105-zone, eight-base-class direction is a production target, not a completed or guaranteed release scope. Where historic instructions conflict, the latest explicit owner direction and Sections 36–39 prevail; preserve canonical lore, approved art, save compatibility and stable gameplay. No new paid spending or subscription upgrade is authorized. Main branch PR #85 must be reviewed and integrated by the designated integrator; until then use the live Drive blueprint and the PR branch for these requirements. Every handoff must identify actual model/effort, prompt and task IDs, commit, changed files, tests, blockers, cost and next executable step. Do not claim runtime implementation from documentation alone.

**Audience:** Executive technical director, engineering, technical art, character/animation, environment/level design, systems, narrative, UI/UX, VFX, audio, QA, build/release, and Codex specialist agents.

**Read with:** [Owner's Tree of Savior direction](../../AOTL_TREE_OF_SAVIOR_WORLD_ANIMATION_DIRECTION_2026-11-29.md), [prior production blueprint](../2026-11-21/README.md), approved AOTL visual references, playable Godot project documentation, and project AGENTS.md.

> **North star:** AOTL-original painterly anime fantasy; **Tree of Savior-like compact illustrated world zones and expressive, legible animation**, but **fully articulated 3D characters**, **Hades-like responsive ARPG combat**, the approved **Crownsfall atmosphere and black/gold UI**, and the Chronicle Engine / Lorecasting story. Inspiration is not copying. The owner has not approved any additional paid generation.

> **Owner-approved Living World update (2026-11-29):** Section 38 is mandatory for every playable scene. Read it and P-LW-01 before relevant work. See [issue #84](https://github.com/mlyons0990/age-of-the-lost/issues/84).

## 0. Document governance and hard rules

0.1 **Authority hierarchy.** Explicit owner-approved references/decisions override design proposals. Working verified source and current QA override historical status claims. This blueprint specifies a route to production; where a choice remains open, the technical director records the option, evaluation and decision. Do not treat an estimated count, performance target or milestone as an approved promise.

0.2 **Do not destroy existing work.** Protect stable working branches, editable sources, binaries and save files. No overwriting of local uncommitted files. Do not replace the playable Crownsfall scene merely to install a new renderer. Use opt-in scenes, feature flags, reversible branches and migration tests.

0.3 **Higgsfield cost rule — absolute.** **NEVER spend Higgsfield credits or any paid-generation credits without specific, explicit owner approval for that precise operation and its fresh quoted cost.** A phase budget, past approval, free-trial history or unattended job request is NOT authorization. This applies to re-rolls, upgrades, videos, images, rigging, textures, paid third-party APIs, cloud GPU and subscriptions. Read-only research and quotes are allowed. If a spend blocks one task, continue independent free tasks. Keep a ledger with quote, approval evidence, actual charge, provider job ID, result and balance; never infer an actual charge from a quote.

0.4 **Truth in QA.** Distinguish code built, assets imported, runtime executed, human visually approved and release accepted. Do not label unrun tests "passed." Every GIF/video claimed as gameplay or animation must come from the actual Blender/Godot implementation, not an AI-generated imitation.

0.5 **Copyright and licensing.** Use Tree of Savior/Ragnarok Online only as broad art-direction and design references. No copied proprietary maps, animations, sprites, audio, characters or level layouts. Record licenses for any third-party source and preserve attribution; "GitHub public" does not imply a license. Do not include the unlicensed Spine Hero implementation code; independently adapt its general testing ideas. Patch entries are individually licensed.

0.6 **Definition of a decision.** Every unresolved platform, camera, pipeline, content-volume and feature question gets a one-page ADR (architecture decision record) with options, evidence, owner approval if needed, rationale and rollback. Never block free engineering merely to request trivial preferences.

## 1. Reconcile the real baseline — mandatory before major edits

**Input locations:** (a) accessible Windows Desktop AOTL project, checking %USERPROFILE%\Desktop\AOTL and OneDrive Desktop variants; (b) GitHub https://github.com/mlyons0990/age-of-the-lost, including main, PR #66, #68, #73, #74, and newer heads; (c) main Google Drive AOTL folder https://drive.google.com/drive/folders/1idwSs7k1HUOgagQUgg-K7jjy9hMW1UU3 plus historic export subfolders; (d) connected Higgsfield AOTL 3D projects and reference art (read-only).

**Step-by-step:**
1. Discover each location and mark it ACCESSIBLE, INACCESSIBLE or NOT CHECKED. Never assert local Desktop inspection from a cloud-only session.
2. Inventory project.godot files, startup scenes, engine/plugin versions, GDScript/scripts, native modules, asset paths, Git LFS pointers, source .blend/.glb, animations, 2D artwork, tests, UI, save format, and known build artifacts.
3. Compare newest main, active branches and owner-approved visual checkpoints. Record exact Git SHAs, asset hashes, local timestamps *and* test evidence. Newest date alone does not establish superiority.
4. Review the existing November 21 blueprint and 162-task checklist; map every task to implemented / partial / blocked / obsolete / unverified. Keep the old document; do not duplicate its already-accepted outputs.
5. Verify that the accepted 2D painted fallback and experimental R50–R52 / newer rigged 3D candidates remain recoverable. Confirm which line actually runs the accepted HUD, inventory, combat and saves.
6. Create immutable recovery snapshots and a safe integration branch/worktree; record Git LFS handling. Tag or checksum the snapshot. Never force-push shared history.
7. Install/verify matching Godot 4.6.x and Blender 5.2.x, Python, optional Rust/Node, ffmpeg, Git/LFS. Verify plugins, import caches, platform export templates and shader compatibility before relying on them.
8. Run existing baseline test suites in their original environment; attach command, date, OS, tool versions, commit and logs. Launch actual game; walk, slash, dodge, open inventory, save/reload and verify audio. Record failures separately.
9. Build a **decision matrix** for any conflicting painted-actor versus 3D-actor implementations. Current owner direction prioritizes real 3D playable characters; retain painted versions as reference/rollback while testing the new one.
10. Publish baseline files: docs/AOTL_SOURCE_INVENTORY.md, docs/AOTL_BASELINE_MANIFEST.md, docs/AOTL_DECISION_LOG.md, docs/AOTL_CREDIT_LEDGER.md.

**Gate G0:** reproducible checkout/build on one real developer machine, source inventory, immutable fallback, working test commands, approved reference set and documented unresolved decisions. Do not rebuild the whole game from scratch.

## 2. Product definition and release scope

**Approved pillars:** visually coherent 2.5D quarter-view fantasy zones; responsive PC-first ARPG movement and combat; meaningful gear and deep classes; bespoke AOTL UI; ancient mystery, Lorecasting and rare-spawning dungeon discoveries.

**Scope decisions to record before mass content production:**
- Windows-first release versus Linux/macOS; mobile is a later adaptation, not a blocker.
- Single-player initial release versus optional co-op/networking (do not silently assume server architecture). Prefer one-player vertical slice until a funded, tested multiplayer decision.
- Target hardware, render resolution, FPS and maximum asset budget; establish empirical baseline on representative Windows hardware, then select thresholds. Proposed starting targets, not owner-approved: stable 60 FPS at 1080p on agreed midrange machine, no hard stutters on zone boundaries, bounded startup/save times.
- Campaign length, number of zones/acts/bosses, available classes at first release, equipment appearance diversity, crafting/trading, achievements and localization. Record MVP versus full-release versus post-release.
- Input baseline: mouse/keyboard, remappable keybinds and gamepad where practical; decide whether gamepad is release-critical after prototype.
- Distribution platform, patcher, telemetry/consent, multiplayer data/privacy, storefront requirements, age ratings and legal obligations; schedule these after vertical slice.
- Scope categories: CORE (required for launch), EXPANSION (post-slice only), DEFERRED (explicit non-goals). Build a playable loop before adding dozens of disconnected systems.

**Core player loop:** explore zone → fight readable encounters → collect loot/lore → compare/equip → gain levels/talents → unlock paths/skills → discover rare content → return to hub/services → save/reload → repeat, culminating in story and progression payoffs.

**Gate G1:** signed-off one-page product pillars, release scope and quality bar; feature acceptance contracts and measurable critical-path dependencies.

## 3. Visual style bible and comparison pipeline

1. Consolidate six approved class/reference sheets, Crownsfall examples, in-game camera/HUD reference and approved character silhouettes into a versioned canon registry. Reference images are specifications, not instructions to generate copyrighted lookalikes.
2. Define AOTL-only palette and material families: stone ivory/warm sandstone, aged gold/black iron, blue-gold banners, dark midnight blues, deep greens, warm window/torch lighting, violet Unwritten corruption. Establish map-specific variations.
3. Create **shot specifications**: gameplay viewport, isometric framing, relative actor height in pixels, zoom limits, world-scale measurements, image aspect ratio, lighting/time of day, color grading and HUD anchors. Use existing screenshot measurements rather than guessed universal degrees.
4. Build reference comparison tooling: standard character anchor, same camera, fixed exposure, neutral and lit render, alpha overlays, edge/silhouette checks, contact sheets and tagged image review. Run at real gameplay size and close-up.
5. Separate **shape**, **texture**, **lighting** and **compositing**. Avoid the trap of solving a wrong silhouette with a painterly post-process filter. Review character, environment, VFX and UI independently and as a composite.
6. Create an "art discrepancy" backlog with one screenshot and measured mismatch per task; prioritize the largest visual errors. Treat character chibi proportions, flat cel-shading, tails/furry races and generically modern UI as explicitly wrong.
7. Define source-asset deliverables: editable Blender scene, textures/maps, shader/material description, approved GLB and provenance; PNG source for 2D art; platform import settings; comparison captures.
8. Add a release art gate: technical import PASS is insufficient; assigned art reviewer must explicitly approve against the references.

**Gate:** same-frame screenshot comparisons demonstrate fidelity improvement; no false claim of exact match or generated-image substitute.

## 4. Camera, projection and 2.5D rendering architecture

1. Prototype **orthographic**, **near-orthographic long-lens** and limited perspective cameras using an identical real Crownsfall test courtyard and the approved HUD. Test yaw/pitch, zoom, camera tracking, target occlusion and enemy telegraphs. Choose by visual and playability evidence.
2. Keep quarter-view consistency across hub, field and dungeon, with local composition offsets rather than arbitrary camera rotations. If rotating camera is desired later, author full asset sides and add it as a separately costed feature.
3. Create one authoritative 3D world coordinate model for actors, attacks, navigation, projectiles, terrain elevations and physics; design a tested screen-to-world raycast for mouse targeting. Avoid mixing uncalibrated pixel coordinates with 3D meters.
4. Implement height-aware walkable surfaces, ramps, stairs, bridges and multi-level paths. Test collision, ground snapping, navigation links, projectile intercept, flying units and line of sight over obstacles.
5. Build foliage/tree/roof occlusion system: screen-depth detection, alpha fade/dither/ghost outlines, target silhouette emphasis, indoor roof hide policy, mouse hit testing and accessibility settings. Ensure multiple overlapping fades restore correctly.
6. Design lighting: authored sun/sky + probes/ambient fill, selective real-time torches/spells, contact shadows, controlled post-processing, outline and painterly surface breakup. Test normal map orientation, tone mapping, shadow filtering and alpha sort.
7. Decide 3D meshes versus painted cards versus impostors *per asset*, not globally. Characters/primary geometry = 3D; distant skyline/foliage/decals may be cards; rare sprite enemies require convincing contact shadows, depth, scale and hitbox matching.
8. Profile on target hardware in worst-case combat, rain, VFX and crowded Crownsfall. Budget mesh draws, transparency overdraw, shadow-casting lights, particles, animation bones, shaders and texture residency.
9. Provide a debug overlay toggling camera/height/occluders/world-ray, plus deterministic screenshot scenes.

**Gate:** camera feels ToS-like at a glance yet matches AOTL art and allows real ARPG targeting; no clipping/hidden threats or HUD drift.

## 5. World structure, zones and level design

1. Author a **world graph** of hubs, fields, ruins, settlements, dungeon discovery sites and story gates. Each node needs stable zone ID, entrances/exits, target level range (if applicable), biome, lighting profile, enemies, NPCs, quest dependencies, secrets and save flags.
2. For every zone create a one-page design brief: unique palette/landmark; 3–5 distinct view moments; exploration paths and loops; optional rewards; elevation plan; cover/occlusion; hazard tiles; biome kit; navigability.
3. Whitebox with primitives at chosen camera, then run actual character/controller through every path; validate encounter spacing, dodge width, stairs and enemy movement before costly art.
4. Sculpt 3D terrain and path corridors with clean gameplay collision. Avoid painting a fake walkable path with no collision. Use modular cliffs, arches, walkways, bridges, root systems, gates and facade kits.
5. Add ground paint/material blending and authored foliage placement. Distinguish foreground, actor-depth and distant cards; author wind animation without hiding threats. Use low-cost impostors only after visual and depth tests.
6. Create reusable **zone template** with metadata, world root, nav mesh, spawns, occluder groups, environmental audio, map capture, lighting profile, streaming boundaries and QA markers.
7. Build transition framework: source/destination spawn anchors, player orientation, fade/load, retain quest state and recover from failed loads; prevent duplicate spawns and infinite transition loops.
8. Create optional asynchronous/streaming path for large levels, but measure load times first. Separate scene loads may be simpler and more reliable for small detailed zones. Choose through profiling, not fashion.
9. Implement minimap: generated zone imagery, fog-of-war/discovery, player arrow, objective markers, secrets policy and stable zoom; align with approved upper-right HUD.
10. Build first **Crownsfall Plaza → Forest/Road Zone → Ancient Ruin Gate** sequence. Include one landmark, water/bridge, branching secret, camp/encounter, Lorecasting clue and return path. Do not force a permanent always-available dungeon if rarity is canon.
11. Scale production only after the template has survived a second independent contributor adding a new field without editing core loading code.
12. Create content production manifest for biomes: fields, dense forests, villages, marshlands, coasts, underground vaults, cathedral ruins and late-game Unwritten zones; all are candidates until release scope is approved.

**Gate:** traversable levels look like illustrated zones, have meaningful exploration, deterministic transitions and functional combat navigation. No empty procedural acreage passed as finished design.

## 6. Character modelling, materials, rigging and equipment

1. Select current accepted Warrior/experimental rig sources by hashes. Stage a **canonical humanoid specification**: unit scale, forward/up axes, rest pose, skeleton/joint semantics, origin, skinning conventions, sockets, LOD and naming. Maintain importer compatibility with Blender and Godot.
2. For each hero build front/side/back/three-quarter turnaround from approved art (locally, without paid generation unless separately approved). Fix proportions, face, eyes, hands, layered clothing, armor outlines and silhouette at gameplay size.
3. Mesh to deformation requirements: adequate loops at shoulders/knees/elbows/hips, non-intersecting armor clearance, separate rigid plates, purposeful fabric geometry; do not use naive box cutouts or uneditable overtriangulated generations as finished assets.
4. Prepare UVs, material atlas/texture sheets, PBR maps and painterly roughness/edge highlights; apply lighting correctly, avoid baking directional highlights that contradict moving lights.
5. Rig with true upper/lower limb articulation, pelvis/spine, clavicle, neck/head, wrists/ankles, finger support when visible, two-handed grip, and cloth/gear controls where needed. Reuse compatible existing ≥48/62-bone rig instead of rebuilding without reason.
6. Weight paint and correct deformation under extreme slash, block, roll, sprint, kneel and spell poses; audit joint weights and normalization; separate rigid armor weight behavior and cape simulation/baked secondary motion.
7. Define standardized equipment sockets: weapon main/offhand, shield, staff, tome, helm, back/cape, projectile spawn/FX anchors; ensure swapped meshes inherit motion and do not alter skeleton axes.
8. Provide gear-variant test: naked/base outfit, armored kit and weapon swap **during** idle/run/slash. Verify collision/IK/hit data and appearance.
9. Build Mage using its own approved silhouette and robes, not a reskinned rigid Warrior; retarget shared locomotion cautiously, author unique casts and robe/cloth deformation.
10. Establish enemy skeleton families: humanoid/revenant/skeleton, large brute, quadruped wildlife, floating wraith; retarget only where topology and locomotion match.
11. Export GLB with named reusable clips and materials; maintain editable .blend as authoritative source; test clean import and save source asset provenance.
12. Give every approved class/race candidate a design brief; do not silently create tails or furry features contrary to canon. Prioritize release roster, not the entire aspirational design list.

**Gate:** no major armor intersections, natural articulation, approved silhouette, correct gear swaps and actual Godot rendered comparison for each hero/enemy family.

## 7. Animation system and combat motion

1. Write an **animation contract** for each clip: ID, skeleton, length, blend transition, root motion/in-place choice, movement speed, ground contacts, event frames, weapon pose, interrupt/cancel conditions and playback flags.
2. Capture live baseline GIFs of idle, walk, run, stop, turns, dodge, slash, cast, hit, death; identify shoulder clipping, planted-foot drift, wrong blade orientation, knee snapping, cloth issues and camera-scale readability.
3. Implement **Blender keyframe authoring** with planted foot IK, pelvis compensation, proper rotation arcs, realistic contact/weight shift, complete elbows/knees, anticipation and follow-through. Maintain existing R50–R52 grounded slash as comparison/rollback candidate.
4. Use directional locomotion blendspaces or carefully blended 3D runs for 360° movement; handle stop/start, strafing, diagonal contact, reverse movement and turning without feet skating.
5. Design attacks as wind-up → active hit window → recovery with authored motion cues, sounds, VFX and animation events. Action timing must be controlled by gameplay data, not ad hoc animation frame comparisons.
6. Integrate responsive dodge (direction, start, duration, invulnerability if designed, stamina, cooldown, input buffer and recovery); never make prettier animation create unfair unresponsive control.
7. Implement transition-state graph (idle, move, attack, cast, dodge, hit, stagger, dead, interaction) with explicit allowed transitions and interrupt priority. Prevent damage event duplication on rapid state changes.
8. Support blend-friendly animation retargeting from shared base rigs, but verify hands meet weapons and armor doesn't clip. Large brute/wolf/wraith need unique locomotion families.
9. Add deterministic **3D motion gate**: heel/sole velocity while planted, floor penetration, knee/elbow hyperextension, animation loop continuity, displaced pelvis range, weapon/hand offsets, mesh/cape intersections and bounding box.
10. Build independent visual review from fixed 3D camera plus front/side/three-quarter captures, 2× feet/head/shoulder crops and animated GIFs. Capture test and validator must be implemented for our Godot/Blender pipeline; external Spine Hero scripts are not turnkey.
11. Test render and controller behavior at 30/60/120 FPS, time scale variance, skill cancels, hit-stun, death and respawn, and equipment switches.
12. Lock only accepted clips; maintain an animation library and QA ledger showing human review status.

**Gate:** seven-plus functional clips per initial hero, full pilot set (idle/walk/run/dodge/slash/cast/death etc.) free of high-severity artifacts, natural gameplay-size readability and responsive input-to-action.

## 8. Gameplay simulation, combat and player controls

1. Audit existing Godot player controller, dodge, damage feedback, attack hitbox, UI, input and save logic; choose an authoritative simulation/data layer rather than duplicating one for each visual candidate.
2. Implement or preserve buffered input queue, remappable hotkeys/mouse aim, gamepad option, diagonal normalization, dodge direction, interrupts and movement acceleration/deceleration; tune empirically against Hades-like control response.
3. Define a single **SkillData** schema: immutable ID, class, rank, targeting, resource and cooldown, cast time, windup/active/recovery, damage/heal formula, tags, allowed cancels, animation, VFX/SFX and UI icon.
4. Build attack resolution independent of rendering frame: physics-tick overlap/sweep, hit confirmation once per target per activation, dodge I-frames, armor/resistance, crit, statuses, knockback, friendly/enemy factions, wall/height collision and reliable death.
5. Implement click-to-move only if it is an approved control mode; for direct action movement, prioritize reliable directional steering. Avoid tab-targeted combat copied from TOS.
6. Build health/mana/stamina progression and the approved six attributes STR/DEX/VIT/INT/WIS/CHA; codify scaling/order/caps and tooltip explanations in tested data, not scattered constants.
7. Implement five active skill slots and class resources; preserve talents and equipment choices as identity drivers. Keep original Warrior, Mage, Rogue, Druid and approved eight-base-class architecture; level 20 specializations, 40 advanced classes and 60 heroic identities are data contracts with staged production.
8. Add practice arena with reproducible target dummy and damage log to test charge, slash, projectile, AoE, dot/hot, crowd control, LOS and combat status effects.
9. Balance early encounter pacing: time-to-kill, potion frequency, enemy telegraph readability, dodge risk/reward and skill cooldown synergy; log telemetry locally and avoid external data collection without consent.
10. Add fail-safe and exploit tests: action spam, duplicate damage, simultaneous death/transition, pause/resume, stuns during cast, loss of focus, device disconnect and time scale.

**Gate:** repeatable actual combat loop with fair telegraphs, working progression feedback, precise hitboxes and no control regressions.

## 9. Enemies, AI, encounters and bosses

1. Define enemy archetypes with reusable behavior-tree/state-machine components: sentry, charger, ranged caster, summoner, support, elite, patrol and boss.
2. Create data templates for aggro, perception, patrol, leash, target selection, navigation, attack range, telegraph, cooldown, phases, resistances, weaknesses, loot table and experience.
3. Author animation-to-combat event contracts for every attack; VFX cues must show damage timing before players take damage where telegraphs are expected.
4. Create enemies in family order: dummy → skeleton/undead basic → revenant knight → brute → wraith → wildlife as appropriate. Use 3D for core combatants; conditional stylized 2D for peripheral creatures only if they pass fidelity/depth QA.
5. Implement navmesh crowd handling, avoidance, obstacles, ledges, zone doors, offscreen sleep and combat activation distance. Test stair and bridge choke points.
6. Author boss phases with deterministic state transitions, clear tells, arena geometry, rewards, persistence and encounter resets; separate story bosses from optional rare dungeons.
7. Add encounter director to budget enemy counts, spawn fairness, elite modifiers, patrol intervals and replay value; keep handcrafted readable composition rather than random clutter.
8. Test AI edge cases: unreachable target, player leaves zone, simultaneous CC, unloading mid-attack, combat near transitions, death before loot spawn, monster stuck behind foreground props.

**Gate:** first forest has three distinct enemy roles plus one elite/mini-boss and no blocker AI/pathing issue.

## 10. Equipment, loot, inventory, vendors, crafting and economy

1. Reconcile canonical inventory implementation. Preserve paper-doll equipment arrangement and backpack grid; **helm 2×2, chest 2×3, one-handed sword 1×3** are known examples; all others come from canonical item data, not developer guesswork. No automatic gem/sockets system unless reapproved.
2. Define item schema: stable ID, footprint, slot, category, rarity, requirements, base/derived stats, affix pools, roll seed, value, icon, equipped appearance, drop mesh, tooltip localization, stack/crafting flags, version.
3. Implement deterministic loot table weights by zone/boss/difficulty, item-level scaling, rarity roll, affixes and anti-duplicate reward rules; test statistical distributions with simulated runs.
4. Implement pickup, stacking, drag/drop, rotate only if approved, equip/unequip, two-handed restrictions, offhand validation, gear swaps, sorting, compare tooltips and inventory-full recovery.
5. Build vendor UI and services (buy/sell, repair if designed, stash, quest rewards); ensure transactions are atomic across save/load and cannot duplicate gold.
6. Decide crafting/salvage/enchanting later via scope ADR; do not create complex systems without a complete item economy.
7. Build economy sink/faucet budget; prevent runaway inflation and make resource sources visible.
8. Create item/equipment visual pipeline and link inventory thumbnail, character paper-doll and equipped mesh by stable content IDs.
9. Test deletion/rollback, stack overflow, duplicate item GUID, save migration, inventory corruption, wrong-footprint insertion, server-free clock dependence and shop exploit.

**Gate:** complete loot→equip→stat change→combat→save/reload loop, no item loss, consistent UI and visual equipment sockets.

### 10.1 Canonical equipment-slot affix allocation (owner approved 2026-11-29)
Mandatory for all item design, generation, crafting (if scoped), rewards, vendors, equip validation, comparison and tooltips. [ITEM-AFFIX-01 / issue #89](https://github.com/mlyons0990/age-of-the-lost/issues/89).
- Weapons: damage, attack speed, critical chance, critical damage, offensive elemental modifiers. Never defensive affixes, including fire resistance.
- Offhand shields: armor, block, resistances, defensive attributes.
- Helmet: armor, health, resistances, attributes.
- Chest armor: armor, health, resistances, damage mitigation.
- Leg armor: armor, health, resistances; applies only if a canonical leg slot exists, not authorization to redesign paper doll.
- Gloves: attack speed, cast speed, critical chance, offensive modifiers.
- Boots: movement speed, armor, resistances, health.
- Belt: health, resistances, defensive attributes, potion modifiers.
- Rings: offensive and defensive modifiers.
- Amulet: offensive and defensive modifiers, attributes.
No arbitrary cross-slot modifiers or unique exceptions without explicit owner approval. Use AOTL-specific terminology and balance; PoE is inspiration only. Exact tiers, weights and values remain open for balance. Centralize versioned stable affix IDs, allowed slots, categories, item-level gates, tier ranges, weights, incompatibilities and approved class restrictions in one registry. All generation/import, loot, vendors, rewards, crafting, equip and tooltip paths consume it. Audit legacy items and use save-safe versioned migration with explicit repair policy; never silently delete gear. Test positive and negative slot matrix, seeded rolls, crafting/rewards, derived stats, save/reload and UI consistency. Preserve existing grid/slots, item IDs and no-gem rule. Implementation pending; no paid credits.


### 10.2 Procedural ordinary loot (owner direction 2026-11-29)
Normal, magic and rare equipment are generated instances from reusable base items and slot-specific weighted prefix/suffix pools, not separately authored copies for each modifier combination or item level. Unique and set equipment use fixed authored stats and mechanics, no ordinary random affix roll. v0.4 foundation consolidates 2,590 ordinary level records into 37 archetypes with exact level curves and 2,590 legacy aliases, retaining 714 fixed equipment candidates and 74 non-equipment items. No claim of identical artwork (assets unresolved). Proposed normal 0, magic 1–2 (1/side), rare 3–6 (3/side); actual rarity weights and tiers open. 27,750 prototype rolls checked for slot eligibility, determinism, duplicate groups and side caps; Godot NOT RUN. Fixed modifiers remain unassigned and fixed drops gated; preserve original saves and exact rolled values. Leg slot remains gated. Add meaningful distinct art/stat bases later, not copies for random affixes. v0.3 archive retained. No paid credits.


### 10.3 Item levels and ten-tier modifier pools (owner direction)
Read [v0.5 design contract](AOTL_ITEM_LEVEL_TIER_CONTRACT_V0_5.md) and [structured example](AOTL_ITEM_LEVEL_TIER_CONTRACT_V0_5.json). Every ordinary prefix/suffix family has ten tiers, T1 strongest; ilvl gates eligibility cumulatively, not guaranteed strength. Zone and monster levels control bounded drop ilvl; required character level separate; high-level monsters can drop gear requiring further leveling. Normal/magic/rare only; unique/set fixed. Numerical bands, weights, example health and required-level formula are proposals. Full v0.4 migration and runtime pending. No paid credits.


### 10.4 Dynamic modifier tier weighting (owner direction)
Read [v0.5a contract](AOTL_DYNAMIC_TIER_WEIGHTS_V0_5A.md) and [JSON](AOTL_DYNAMIC_TIER_WEIGHTS_V0_5A.json). Item level shifts probability as well as eligibility; at ilvl70 middle tiers most common, weak tiers collectively more common than top tiers. Supersedes static tier weights in v0.5; exact probabilities provisional. All 70 levels checked for monotonic expected tier, normalization and locked-tier exclusion. Fixed unique/set unchanged; full registry migration and runtime pending.


### 10.5 Approved endgame T1 target and additive workbench
Read [v0.6 design](AOTL_WORKBENCH_AND_TIER_TARGET_V0_6.md) and [JSON](AOTL_WORKBENCH_AND_TIER_TARGET_V0_6.json). Owner approves 20% T1 probability per eligible modifier at ilvl70 and workbench filling empty prefix/suffix capacity, max 3/3 rare. No replacing or rerolling existing mods; uniques/sets fixed. Other weights, cost, random versus targeted choice and magic/normal scope provisional. Atomic save-safe transaction, same slot/tier rules. Supersedes v0.5a T1 target. No runtime tested.

## 11. Progression, classes, skills and talents

1. Create a class register of eight approved selectable base classes, their resource, movement style, weapon proficiency, five initial skills and stat scaling. Treat class names beyond owner-approved entries as provisional.
2. For each class produce a combat-role brief, base skill progression table, level-20 specialization, level-40 advanced class and level-60 heroic identity; verify distinct playstyles without passive identity shortcuts.
3. Create data-driven skill/talent tree nodes with prerequisites, mutually exclusive branches, validation, respec rules (if approved), ranks, UI icons and tooltips.
4. Define experience curve, quest XP, level gates, death penalty (if any), skill unlocking, world balance and alternative leveling routes.
5. Implement save-safe character creation (race/class/appearance/name, validation, preview), including player-defined name; Ixll is development-only.
6. Prioritize production classes by release scope: Warrior and Mage fully playable first, then Rogue/Druid and additional base classes in measured increments; do not attempt simultaneous full art/skills for eight base classes before engine architecture is proven.
7. Simulate balance (burst/sustained DPS, survivability, AoE/control, resource starvation, progression exploits) at representative breakpoints using reproducible encounters.
8. Test ability unlock/respec, class-specific gear, invalid talent points, save migration and differences between displayed and simulated derived stats.

**Gate:** at least two fully distinct class loops at the chosen vertical-slice milestone and a credible measured plan to author the remainder.

### 11.1 Owner-approved class advancement (CLASS-08)
Owner-approved 2026-11-29: replace 13 selectable base classes with eight: Warrior (plate/Rage), Mage (cloth/Mana), Rogue (leather/Energy), Druid (leather/Essence), Ranger (mail/Focus), Oathkeeper (plate/Conviction), Occultist (cloth/Soul Essence), Artificer (mail/Charge). Level 1 base, level 20 specialization, level 40 advanced class, level 60 heroic specialization, level 70 endgame. Target three choices at each advancement, independently combinable within base class where mechanically compatible; 216 theoretical paths if all choices available. Mage level 20 Fire/Frost/Arcane. Owner approval clarification: retain the proposed level-40 names: Warrior—Berserker, Warlord, Dreadknight; Mage—Aethercaller, Chronomancer, Spellweaver; Rogue—Riftblade, Nightblade, Venomancer; Druid—Grove Warden, Primal Avatar, Stormcaller; Ranger—Deadeye, Beastmaster, Warden; Oathkeeper—Templar, Inquisitor, Fallen Oath; Occultist—Hexbinder, Necromancer, Voidcaller; Artificer—Machinist, Alchemist, Runeforger. Level-20 names other than Mage and exact level-60 skill mechanics remain to be finalized; do not assume historical v0.2 paths are all canonical. Owner-approved level-60 heroic names (2026-11-29): Warrior—Worldbreaker, Ironclad, Bloodreaver; Mage—Celestarch, Eonweaver, Archon; Rogue—Phantomblade, Deathwhisper, Voidstrider; Druid—Wildheart, Elderbloom, Stormborn; Ranger—Worldstalker, Primal Huntsman, Thornwarden; Oathkeeper—Dawnbreaker, Eternal Sentinel, Judicator; Occultist—Soulreaper, Gravelord, Abysswalker; Artificer—Forge Architect, Aetherforged, Cataclysmist. Heroic talent progression (owner-approved ten-point budget, 2026-11-29): unlock the selected heroic specialization and its dedicated tree at level 60. Award one separate heroic talent point for each level gained from 61 through 70, for exactly 10 total at level 70; selection itself costs no point (implementation convention). Do not mix with ordinary talent currency or increase five active slots. Each of the 24 heroic trees must offer meaningful skill/interaction choices under the ten-point budget; node counts, ranks, prerequisites, respec rules and individual effects remain design work. Validate level gates, multi-level XP gains, save/load, migration, no duplicate awards and no overspending. These 24 distinct names are canonical; supersede prior Iron Sovereign, Astral Sovereign, Starweaver and Dread Sovereign proposals. Preserve their intended gameplay identities; exact skills, tuning, and eligibility remain design/test work. No unapproved renames. Preserve five active slots, talent/gear identity, no gems, STR/DEX/VIT/INT/WIS/CHA. Repurpose legacy class concepts rather than delete existing IDs/assets/saves; archive legacy 13-class data and migrate only after explicit mapping and tests. Item database v0.2 is historical draft: rebind unique/set designs to base/L20/L40/L60 paths, retain stable item IDs and ordinary affix registry; level 70 gear supports cross-stage builds. Require transformative skill/resource/interaction effects and cumulative 2/3/5 set bonuses; no generic damage-only design. No paid credits. Implement Warrior/Mage first, then remaining classes incrementally. Verify unlock gates, choice compatibility, talent/skill interactions, respec policy, saves, UI and balance. No runtime implementation claimed.
Tracking: https://github.com/mlyons0990/age-of-the-lost/issues/90

### 11.2 Class interaction design draft v0.1
Read [class interaction design](AOTL_CLASS_INTERACTIONS_V0_1.md) and [machine-readable progression matrix](AOTL_CLASS_INTERACTIONS_V0_1.json) before designing class skills, talent trees, or class equipment. Covers 72 L20/L40 interactions and 216 draft combined paths across the eight approved classes. New L20 names, starter skills, mechanics and proposed 13-node heroic topology require review; approved L40/L60 names and ten-point budget remain canonical. Runtime not run. Do not treat generic composed paths as individual balance approval. Warrior/Mage prototype first; preserve five active slots and save IDs.


### 11.3 Mandatory Class & Skill Compendium Bible v1.0 (P-CLASS-01)
Before any class, spell, talent, resource, advancement, combat-effect, class equipment or associated UI work, read [Class & Skill Compendium Bible](AOTL_CLASS_SKILL_COMPENDIUM_V1.md), [structured design registry](AOTL_CLASS_SKILL_COMPENDIUM_V1.json), and Prompt 11. Google Drive mirror: https://docs.google.com/document/d/1Ep0o81ph6DyUQiJAABgbjOL37ZTbi74rKWZsZaORKzQ/edit. This is the common working implementation reference, with 80 proposed skill records, 72 L20/L40 interactions, 216 composed paths, 24 heroic trees with 312 draft nodes and 144 candidate L20/L40 nodes. Canonical names, eight-class structure, five active slots, ten heroic points, no gems and approved slot affixes are binding; all new skill IDs, tuning and node mechanics are draft and must be reconciled with actual source and tested. Do not treat this as balanced or playable. Use P-CLASS-01 at every milestone, preserve existing IDs/saves, and prioritize Warrior/Mage. No paid credits.


### 11.4 Warrior/Mage refinement v1.1
Read [design delta](AOTL_WARRIOR_MAGE_REFINEMENT_V1_1.md) and [structured delta](AOTL_WARRIOR_MAGE_REFINEMENT_V1_1.json) alongside v1.0. These supersede generic heroic node descriptions for Warrior/Mage only, retaining 78 stable draft node IDs and approved names. 54 example path loadouts and 12 statically legal ten-point builds; all mechanics and numbers are playtest seeds, runtime NOT RUN. Google compendium contains appended refinement. Remaining 18 heroic trees retain v1.0 pending refinement. Follow P-CLASS-01 and reconcile actual engine source before implementation.


### 11.5 Remaining heroic refinement v1.2
Read [remaining heroic design delta](AOTL_REMAINING_HEROIC_REFINEMENT_V1_2.md) and [structured delta](AOTL_REMAINING_HEROIC_REFINEMENT_V1_2.json) alongside v1.0 and Warrior/Mage v1.1. Supersedes generic heroic nodes for Rogue, Druid, Ranger, Oathkeeper, Occultist and Artificer, preserving 234 draft node IDs. All 24 trees now have authored nodes; 162 additional example path loadouts and 36 statically legal ten-point allocations checked. No claim of complete path compatibility or gameplay implementation. Skill binding, exact per-path trigger checks, bespoke earlier-stage talents, runtime and balance remain pending. No paid credits.


### 11.6 Specialization talents v1.3
Read [specialization talent delta](AOTL_SPECIALIZATION_TALENTS_V1_3.md) and [structured delta](AOTL_SPECIALIZATION_TALENTS_V1_3.json) with v1.0–1.2. Replaces 144 generic candidate L20/L40 nodes across 48 specializations with named skill-specific candidates. All draft skill aliases resolve in v1.0 registry; actual runtime IDs, ordinary point economy, full trees, exact five-slot path dependencies and combat tests remain pending. Total authored candidate nodes: 456 including 312 heroic. No new runtime IDs or paid credits authorized.


### 11.7 Five-slot audit v1.4 and remediation v1.4a
Read [audit](AOTL_FIVE_SLOT_AUDIT_V1_4.md) and [remediation](AOTL_FIVE_SLOT_REMEDIATION_V1_4A.md) with matching JSON. 216 paths audited; original core presence fit 124, alternate loadout fit 213, three blocked. Proposed contextual same-slot adapters conditionally resolve the three under modified static rules. All group constraints are design interpretations; exact event sequences, resources, capstones, weapons, actual skill IDs and Godot runtime remain unverified. No sixth slot or automatic extra cast. No paid credits.


### 11.8 Spellbook and ordinary talent expansion v1.5
Read [v1.5 design](AOTL_SPELLBOOK_TALENTS_V1_5.md) and [structured registry](AOTL_SPELLBOOK_TALENTS_V1_5.json) with earlier deltas. Adds 32 provisional learned skills, 48 base talent candidates and 192 ordinary specialization support candidates; totals 112 skills and 696 candidate talents including 312 heroic. Five equipped slots and ten heroic points remain binding. Ordinary point economy not approved; support templates need bespoke refinement, and aliases require actual source reconciliation. Static ID and ordinary graph prerequisite/cycle checks passed; runtime NOT RUN. Combat contract proposed, not actual engine behavior. No paid credits.


### 11.9 Universal attributes with class-specific coefficients
Owner direction: all six attributes useful to every class; primary and secondary stats receive stronger class-specific benefits. Warrior example STR +1.2% additive AP versus universal +0.8%, VIT +6 HP versus universal +4. See [structured attribute proposal](AOTL_CLASS_ATTRIBUTE_SCALING_V0_1.json). Owner clarification: apply the same primary/secondary scaling rule to every class, with no Warrior or other class-specific multiplier exception. Initial proposal: both enhanced attributes ×1.5, remaining four ×1.0; attribute assignments finalized by owner below; other numerical effects provisional. Apply once to raw attributes; preserve item rolls. Non-mana classes need meaningful resource-appropriate utility rather than unused mana bonuses; no new resource bar implied. Bind effects to gameplay before live affix activation, prevent recursive buffs/summon scaling, respect Lorecasting normalization. No runtime tested.

Owner tuning update: INT grants +3 max mana standard / +5 enhanced per point (explicit universal effect override); DEX grants +0.25% additive attack speed standard / +0.375% enhanced. All classes use identical rules. Stamina remains planned, not implemented in inspected player script; exact costs, regeneration and use cases not yet approved.

Owner-approved critical damage: base 150% for all classes except primary Dexterity Rogue and Ranger, which have 175%. Secondary Dexterity Artificer remains 150%. Additive critical damage stacks on base; opt-in implementation committed, runtime pending.

Owner-approved final primary/secondary pairs (unique even unordered): Warrior STR/VIT; Mage INT/WIS; Rogue DEX/STR; Druid WIS/CHA; Ranger DEX/CHA; Oathkeeper STR/WIS; Occultist CHA/INT; Artificer INT/DEX. Oathkeeper follows Paladin/Templar identity: plate, Conviction, melee combat, divine magic, healing and protection. Both enhanced attributes previously retained ×1.5 scaling (superseded below; INT mana explicit +3/+5); Rogue/Ranger retain 175% base critical damage. No other class changes.

Latest owner-approved scaling: primary ×1.50, secondary ×1.25, remaining attributes ×1.00 across all eight classes. Supersedes equal enhanced multipliers and earlier Warrior VIT example (now +5 HP per secondary VIT point). INT mana retains +3 standard / +5 primary; Occultist now has secondary INT, +3.75 mana per point provisional. DEX speed +0.25% standard / +0.3125% secondary / +0.375% primary. Base critical damage 150% standard, 175% Rogue/Ranger unchanged. Existing class pairs unchanged. Runtime not tested.

Owner-approved Occultist priority revision: CHA primary, INT secondary. Preserve Oathkeeper STR/WIS and Warrior STR/VIT; VIT intentionally secondary-only because of its health/stamina role. All eight unordered class pairs remain distinct. Prior INT/CHA Occultist assignment superseded. Existing primary DEX critical multipliers unchanged.

Latest owner-approved resource rule: INT and WIS increase maximum primary class resource; WIS increases primary class resource regeneration per second. Applies to Rage/Mana/Energy/Essence/Focus/Conviction/Soul Essence/Charge, not a secondary mana pool. Preserve prior numeric coefficients (INT +3/+3.75 provisional/+5, WIS +1/+1.25/+1.5 capacity and +0.12/+0.15/+0.18 per second). Supersedes mana-only language above. Generic attribute outputs and compatibility aliases implemented on development branch; actual class-specific resource generation, decay, spend rules, UI/save migration and engine tests pending. Do not apply both alias and generic outputs separately.

### 11.10 Class damage and resistance affinities
Owner direction: Oathkeeper physical/radiant; Druid frost alongside Mage; Artificer radiant via ancient technology countering holy powers. Every damage type must have at least two typical classes. Gear supplements resistances across all classes, with talent and skill defenses focusing on preferred affinities. Proposed full mapping: physical Warrior/Rogue/Ranger/Oathkeeper; fire Mage/Artificer; frost Mage/Druid; lightning Mage/Druid/Artificer; nature Druid/Ranger; arcane Mage/Occultist/Artificer; shadow Rogue/Occultist; radiant Oathkeeper/Artificer. See [affinity registry](AOTL_DAMAGE_RESISTANCE_AFFINITIES_V0_1.json). Affinities do not grant automatic passives, restrict gear access, or imply new offensive skill access. Physical armor remains distinct; no defensive weapon affixes. Exact skill/talent changes, resistance caps and tuning pending. Runtime not implemented.

### 11.11 Class resource economy (owner approved)
Owner-approved hybrid resource economy: convert universal attribute capacity and regeneration contributions once into the class resource scale after primary/secondary attribute scaling. Initial conversion and pool targets in [resource economy registry](AOTL_CLASS_RESOURCE_ECONOMY_V1.json); these are calibration targets, not hard caps or base curves. Flat, percent-of-maximum, hybrid, and bounded variable costs supported; free builders retain class identity. Approximate spending ability mix 65% flat, 20% percentage/hybrid, 15% variable is guidance, not quota. Snapshot cost at activation, validate affordability, charge only accepted activation, bound resource refunds and variable effects, prevent duplicate triggers. Native-unit equipment bonuses not double converted. Test 10/30/60-second encounters at levels 1/20/40/60/70 across representative builds; balance generation, costs, decay and progression using actual gear and attributes. Preserve class resources, existing spell identities, five slots, raw attribute coefficients and save compatibility. Proposed affix families must follow §10.1 legality and functional binding. Numerical curves, specific skill costs and resource rules require calibration. Runtime not implemented. Prompt 11 and Prompt 10 must use this contract.

### 11.12 Floating combat text
Owner-approved elemental color dictionary: physical #E4E1DA, fire #FF7628, frost #68D8FF, lightning #F5F542, nature #269D55, arcane #DA8BFF, shadow #7842B8, radiant #FFE4B5. Criticals retain identical elemental fill, larger numerals and stronger dark outline, no exclamation marks or elemental symbols. Initial size ratio 1.35 subject to visual tuning. Preserve approved Option B HUD, isometric camera and approved typography hierarchy with Cinzel Numeric combat numerals; verify exact font against approved reference. Dictionary is a design reference, not a persistent gameplay panel. See AOTL_FLOATING_DAMAGE_TEXT_V1.json. Runtime pending.

### 11.13 Mandatory typography hierarchy (owner locked)
Approved refined Flame Lash spell tooltip and Crownsfall Longsword equipment tooltip are authoritative visual references. Primary titles, major headers, spell/equipment names and window titles: restrained Diablo-inspired serif. Subheaders, labels, rarity and skill classification: Cinzel. Key numeric stats and floating damage: Cinzel Numeric (same face for normal and critical). Descriptions, tooltip body and quest objectives: Lato. Secondary metadata and ranks: Cinzel Italic treatment. Critical text retains identical elemental fill, larger size and thicker dark outline, no symbols or exclamation marks. Reference assets: a_refined_cleaner_version_of_the_same_spell_toolt.png and a_detailed_game_ui_screenshot_in_the_same_isometri.png. Do not reinterpret the HUD or use the title face for combat numerals. Verify actual font files/licensing before runtime implementation. All UI, combat feedback and item/spell tooltip agents must consult this hierarchy before authoring and at review.

## 12. Lore, narrative, quests, dialogue and rare dungeons

1. Assemble canon bible: Crownsfall royal history, Chronicle Engine resets, accumulated erased futures, the Unwritten, player discovery order, timeline and key revelations; avoid revealing late twists too soon.
2. Build zone-by-zone narrative flow with NPC motives, quest chains, environmental clues, camp interactions and alternate completion pathways. Reserve atmospheric quiet scenes to offset combat.
3. Define quest state machine: NOT_STARTED → ACTIVE → COMPLETED / FAILED / ABANDONED with objectives, triggers, shared event bus, prerequisite predicates, dialogue/marker references, rewards and save schema.
4. Implement dialogue: branching choices, conditional lines, subtitles, player name insertion, optional voice, conversations interrupted by combat/zone transfer, quest offer and turn-in.
5. Build **Lorecasting**: trigger conditions, reveal event, changed scene/material/voice/text, journal/collectible unlock, persistence and quest propagation. Recreate the approved ruined-cathedral royal-guard reveal as an original story milestone, not a generic monster encounter.
6. Define rare-spawning **dungeon itself** rather than merely random rare enemies: discovery rules, temporary entrance, world hints, uniqueness/seeding, expiration/persistence policy, reset/fail recovery and guaranteed player accessibility within intended rarity.
7. Design quests that teach movement, equipment, combat, class skills and Lorecasting without excessive tutorials.
8. Add journal and codex: unlocked memories, quest history, lore snippets, objective tracking, spoiler gating and accessibility.
9. Validate progression: out-of-order objectives, talking twice, killing before accepting quest, disconnect/exit mid-reveal, save after entrance disappears, missing quest item and completion without target NPC.

**Gate:** a self-contained introductory quest chain from Crownsfall through forest and ruin with one Lorecasting reveal, save/reload and coherent narrative payoff.


### 12.1 Universal Lorecasting spell compendium v0.1
Read [Lorecasting design](AOTL_LORECASTING_SPELL_COMPENDIUM_V0_1.md) and [structured registry](AOTL_LORECASTING_SPELL_COMPENDIUM_V0_1.json); Drive mirror https://docs.google.com/document/d/1-14OMyberdGAsjOOxE0c7oMAPJOUruV131qOIcLSJFQ/edit. Owner requested historical discovery abilities for every class. 26 proposed spells across seven acts, one of five active slots, cooldown-only cost and scaling are proposed. Preserve witness-only ambience (§38.4.2), story revelation order and rare dungeon optionality; never invent historical facts or runtime tests. Bind actual quest/item IDs after source reconciliation; prototype Vael's Last Stand first. No paid credits.


### 12.2 Lorecasting rare discoveries and regulators v0.2
Read [expansion design](AOTL_LORECASTING_EXPANSION_V0_2.md) and [structured delta](AOTL_LORECASTING_EXPANSION_V0_2.json) alongside v0.1. Adds eight rare-dungeon abilities from four existing narrative Bible dungeon suggestions and seven regulator abilities, for 41 total universal spell proposals. Four equipment interaction candidates are not yet migrated into the item database. Rare entrance/extraction mechanics, exact quest bindings, tuning and runtime remain unverified. No mandatory rare evidence, no extra slots, no witness-only rewards, no paid credits.

## 13. UI, UX, minimap and accessibility

1. Preserve the approved black/gold HUD, top-right minimap/objectives, red health orb bottom left, blue mana orb bottom right, five skill tiles, potion cluster, long XP bar, and ornate right-docked character/equipment/inventory panels.
2. Inventory paper doll uses no mandatory portrait and matches owner-approved exact equipment-slot arrangement and canonical item footprints; preserve ornate frame proportions.
3. Build reusable styled Godot controls: panel, button, item tile, cooldown mask, resource orb, tooltip, healthbar, minimap marker, keybind label, dialogue box, quest tracker, settings tabs and modal confirmation.
4. Implement UI scaling/DPI/ultrawide window layouts, mouse focus, controller focus and keyboard navigation, tooltip clamping, screen edges and overlays.
5. Separate UI from simulation through typed signals/data adapters. UI must never be the authority for stats, loot or quest completion.
6. Add accessibility options: subtitles, text scaling, colorblind-friendly status shapes (not only color), photosensitivity/flash reduction, screen shake slider, camera zoom policy, audio mix sliders, configurable hold/toggle interactions and remappable keys.
7. Build character creation, pause/settings, map/journal, skill/spellbook, talent trees, inventory, merchants, death/respawn, save slots and loading screens; test every one in the integrated scene.
8. Capture exact reference comparisons across 1080p, 1440p, 16:10, 21:9 and windowed mode, including UI overlap with combat and minimap.

**Gate:** all core interactions operable with chosen supported inputs; UI remains clearly AOTL, not TOS.

## 14. VFX, sound, voice and music

1. Create effect registry with stable ID, trigger, socket, impact location, lifetime, sorting, blend, GPU/CPU particle budget, camera shake strength, light flash, audio cue and optional decal.
2. Implement base palette/material language for physical impact, fire, frost, lightning, arcane, healing, loot rarities, portal, and violet Unwritten effects.
3. Build effects natively in Godot particles/shaders and simple Blender geometry; use sprite sheets selectively for detailed painterly impact frames, tested for depth and lighting. Adapt general ChatGPT Pixel Effects timing methods, but do not blindly import pixel-art scenes.
4. Couple FX to actual skill impact/cast events and never let FX fake hit timing. Create reduced-effects and photosensitivity modes.
5. Build sound bank of footsteps (surface variants), weapons, blocks, hits, dodges, ambience, UI, spells and cinematic stingers; use legally licensed source/provenance.
6. Create audio buses: Master, Music, Ambience, Combat/Effects, Voice, UI. Duck properly for dialogue; preserve positional audio readability.
7. Voice: prioritize selected NPC/enemy dialogue already piloted, subtitles and voice casting; no full-game narration obligation without separate scope.
8. Compose original zone themes and combat loops consistent with atmospheric fantasy tone; test seamless looping, encounter transitions and mix headroom.
9. QA with audio off, reduced volume, simultaneous cues, device changes and pause/resume.

**Gate:** coherent mixed soundscape and gameplay event sync without clipping, excessive flashes or missing attribution.

## 15. Tools, pipelines, external resources and costs

**Source hierarchy:** current protected assets → existing Blender/Godot sources → original manual/procedural modelling/animation → individually licensed free assets → specifically approved paid generation.

**Relevance of owner-supplied references:** Spine Hero Skill = process inspiration (no explicit upstream license found, do not copy code); Patch = per-asset license-verified prop discovery; ChatGPT Pixel Effects = MIT, adapt VFX/cleanup principles to painterly Godot; SpriteFusion normals = MIT, optional 2D lit elements; SpriteCook stacking = optional small experiments; Magic Asset Workshop = paid voxel/pixel output generally inconsistent with hero art, no automatic purchase.

**Higgsfield workflow:** quote selected exact model/config; compare against assets already available; prepare written generation brief + reference input and exact credit amount; request owner approval; only after explicit affirmative approval run one approved operation; record result and actual charges; inspect mesh, silhouette, topology, UV, rig, animation, license and import; reject failures or repair locally; any re-roll/new job requires renewed approval. Do not use an empty historical credit plan as standing consent.

**Asset pipeline:** intake request → owner canon/reference → model or handcraft → cleanup/editable source → normalized names/units → export validation → engine import → performance/visual capture → integration PR → provenance/backup/rollback.

**Automation:** Python Blender batch tasks, read-only GLB audits, GLTF import check, Godot headless unit/integration tests, automated screenshots, image contact sheets, normal-map tests, texture atlas generation, static asset dependency checks, credit ledger validation. All scripts need clean usage/help, tests and stable outputs.

## 16. Save games, persistence, content schemas and migrations

1. Map existing save schema and stable player/quest/inventory identifiers; document owned vs derived state and serialization version. Never reset users' game data to simplify new UI.
2. Use versioned, atomic save writes with temporary file + checksum + backup rotation; recover gracefully from interruption/corruption.
3. Save player chosen name, class/spec/level, attributes, inventory item instances, gold, skills/talents, world/zone spawn, quest states, Lorecasting discoveries, rare dungeon flags and options where applicable.
4. Migrate old checkpoint saves across 2D/3D visual branch and item schema changes; do not serialize transient scene node paths as permanent IDs.
5. Support fresh load, old-version load, invalid fields, missing content, removed quest, duplicate GUID, game version mismatch, power loss and disk full.
6. Confirm persistence boundaries when moving from hub to field/dungeon; prevent item duplication/quest event replay after reload.
7. Decide optional cloud sync/account features separately; local saves remain reliable without network.

**Gate:** save/load matrices pass and do not corrupt prior accepted snapshots.

## 17. Performance, platform builds and observability

1. Define performance scenes: calm Crownsfall, dense foliage zone, 20+ combatants, many spell FX, dungeon interiors, inventory/UI open and zone transition; adjust real counts to target hardware.
2. Instrument frame time (CPU/GPU), spikes, memory/VRAM, draw calls, lights, particles, physics ticks, nav path computations, audio voices, animation evaluation and scene load times.
3. Optimize in order: remove waste, batch modular geometry, atlas textures when viable, simplify invisible shadows/collision, LOD distant geometry, impostor foliage, material reuse, occlusion/visibility ranges, async resource loads, and pool common VFX.
4. Test fixed 30/60/120 FPS physics behavior and UI, high refresh, alt-tab, borderless/windowed, multiple monitors, resolution changes, varying DPI, gamepad hotplug and low-memory.
5. Build Windows exports from known Git SHA with reproducible project files and export templates; retain debug symbols/logs and launch/recovery procedure. Linux/macOS/iOS ports require separate technical gate.
6. Crash and error capture should respect privacy and opt-in telemetry; scrub personal files and avoid uploading logs without consent.
7. Keep CI cheap/free where possible; account for blocked GitHub Actions limits with local runner commands and artifact verification. A workflow YAML file is not proof that CI ran.
8. Benchmark every major rendering change and keep before/after reference; avoid performance regressions disguised by lower-quality settings.

**Gate:** stable measured performance on agreed target hardware and repeatable builds from clean checkout.

## 18. Test matrix and definition of done

**Unit:** formulas, class resource rules, loot RNG distribution, item footprints, action cooldown, save schemas, quest state and UI data formatting.

**Integration:** combat + animation event → hit → reward → equip → stat display; zone transition → quest progression → save/reload; class unlock → spellbook → HUD; enemy death → loot → journal.

**Visual:** actual player/zone screenshot at calibrated camera; 3D Warrior multi-view; deformation; foot IK; gear swaps; shadow/contact/occlusion; visual effects depth; UI against approved layout. Use real gifs/videos from engine.

**Exploratory playtest:** 30–60 minute complete slice, speedrun boundary conditions, intentionally invalid inputs, menu during combat, camera around tall scenery, low-health/quest interruption and game restart.

**Regression:** retain legacy R39/R50/R52 / merged main scenarios and known 994-assertion families where present, but verify by executing on current branch; label old results "historical" until rerun.

**Acceptance levels:**
- READY_FOR_REVIEW: implemented, self-tested, docs/provenance.
- TECHNICAL_ACCEPTED: tests, assets/import and safe integrations pass.
- VISUAL_ACCEPTED: actual capture and reference review accepted.
- RELEASE_ACCEPTED: feature meets accessibility, performance, balance, save, localization, packaging and product criteria.
- REJECTED/BLOCKED: explicit defect and recovery instructions.

**Severity:** BLOCKER (save corruption, broken launch/progression, security/rights), CRITICAL (crash, broken core combat, hidden unwinnable encounters), HIGH (visible major art mismatch or broken input), MEDIUM/LOW (polish). Blocker and critical prevent release.

## 19. Production milestones, dependency graph and exit gates

- **M0 — Recovery and scope:** baseline SHA, source manifest, backup, test suite, approved reference registry, scope ADRs. No mass purchases.
- **M1 — Camera/world-style prototype:** two or three actual Crownsfall angles, material/shader tests, occlusion + input ray, before/after images, selected projection.
- **M2 — Character animation pilot:** real rigged Warrior, equipment sockets, complete idle/run/dodge/slash/death examples, real rendered GIFs, gameplay controller and deformation QA.
- **M3 — Zone slice:** Crownsfall → original painterly forest → ruin approach with zone graph, navigation, NPC, enemy camps, transitions, minimap and zone art.
- **M4 — Combat-content slice:** Warrior and Mage (or one hero plus approved second), training dummy, three enemy roles, distinct skills, elite and loot/equipment loop.
- **M5 — Narrative/save slice:** short quest chain, Lorecasting reveal, rare dungeon discoverability prototype, dialogue/journal, robust save migrations.
- **M6 — Vertical slice acceptance:** playable 30–60 minute loop from hub to field/ruin and back, quality screenshots, performance profile, full input and regression checks. The owner evaluates visually, engineering verifies separately.
- **M7 — Production scaling:** freeze kits/tools and authoring contracts, onboard second contributor, estimate accepted asset throughput; lock reasonable content volume, class release roster and target hardware before producing full campaign.
- **M8 — Alpha:** all launch-critical systems and progression complete end-to-end with placeholder polish permitted; no major missing feature pathways.
- **M9 — Beta/content lock:** all launch content implemented, balanced, localized to approved languages, polished; reduce scope changes and concentrate on QA.
- **M10 — Release candidate:** clean install, executable, saves, accessibility, license notices, performance, crash path, update/rollback, storefront/legal readiness and signed/versioned artifact.
- **M11 — Post-launch:** crash/support triage, versioned patches, save compatibility, optional new classes/zones and documented future mobile port.

**Dependency caution:** M1 camera decision precedes mass zone art; M2 rig/animation acceptance precedes batch hero/enemy production; M3 zone schema precedes campaign map building; M4 item/skill contracts precede economy/loot scale; M6 validates production methodology before M7 volume. Parallelize independent tasks only.

## 20. Multi-agent structure and operating procedure

**Roles:** producer/integration lead, art director, camera/render engineer, technical character artist, animator, movement/combat programmer, zone/level designer, enemy AI, progression/item designer, narrative/quest writer, UI/UX, VFX/audio, QA automation, build/performance engineer. These are responsibility owners; not all require separate paid people or simultaneously active AI agents.

**Daily autonomous work loop:**
1. Read AGENTS.md, owner art canon, latest status, decisions and current branch. Inspect actual workspace availability.
2. Select highest-priority unblocked work item; write acceptance tests and boundaries (files owned, expected outputs and dependency).
3. Delegate independent tasks to actual subagents/worktrees only if supported. If not, execute in a disciplined sequence; do not claim fabricated parallel activity.
4. Build real implementation and editable asset, run local focused tests, capture visual proof.
5. Reviewer independently critiques errors, asset rights, visual fidelity and gameplay integration; author fixes or isolates.
6. Integrator handles merge conflicts, reruns relevant regressions, documents no-merge condition if blocked and commits to reversible development branch.
7. Update docs/AUTONOMOUS_DEVELOPMENT_STATUS.md, docs/AOTL_AGENT_TASKS.md, source provenance and credit ledger. Start next useful task.
8. End execution with exact commit, status, executable test commands and next action. Never claim to continue running asynchronously outside the available session.

**Repository conventions:** docs/production/ for reviewed plans; art/ for editable sources; game/crownsfall_lootslice/ for Godot; tests/ plus game test areas for actual runnable suites; external resource inventory for licenses; branch names with workstream/phase. Adopt existing conventions when they differ; do not reorganize repositories solely to match this outline.

**Pull request evidence template:** goal, approved art reference, changed files, source provenance, before/after screenshots and genuine GIFs, how to run, test logs, performance delta, save impact, cost/approval if any, blockers and rollback.

## 21. Complete subsystem dependency checklist

### Foundation
- [ ] Owner reference images indexed and assigned canonical IDs.
- [ ] Main/Desktop/Drive/Higgsfield provenance reconciled.
- [ ] Engine versions/dependencies reproducible.
- [ ] Protected stable fallback and recoverable branches.
- [ ] Test and visual capture scripts runnable.
- [ ] Scope and render pipeline ADRs recorded.

### Visual / environment
- [ ] Camera projection, angle, zoom and ground-ray finalized after comparison.
- [ ] Occlusion fading, shadows and depth sorting tested.
- [ ] Painterly material atlas and shader toolkit authored.
- [ ] Modular terrain, foliage, architecture, props and lighting kits.
- [ ] Zone template, minimap, transitions and multi-height nav.
- [ ] Crownsfall/forest/ruin vertical slice, then content scaling.
- [ ] Performance budgets across zones/biomes.

### Characters / animation
- [ ] Canonical 3D rig, rest pose, sockets and export naming.
- [ ] Warrior silhouette, materials, weighting, IK and animation pilot.
- [ ] Mage silhouette, weapon/tome and distinct casts.
- [ ] All required enemy rig families and AI-compatible animations.
- [ ] Gear swaps and armor/cloth intersection QA.
- [ ] Hit events, cancel windows, transitions and animation performance.

### Gameplay / economy
- [ ] Movement/input/gamepad and dodge stable.
- [ ] Combat hit/defense/status/resource math centralized.
- [ ] Five-active-skill and class data contracts.
- [ ] Talents/specializations/heroic progression.
- [ ] Enemy AI/encounters/bosses and loot rewards.
- [ ] Inventory/equipment footprints, affixes, vendors and economy.
- [ ] Practice arena and balancing telemetry.

### Story / UX / audio
- [ ] Narrative bible and spoiler/reveal pacing.
- [ ] Quests, journal, dialogue, Lorecasting.
- [ ] Rare-spawning dungeon logic and recovery.
- [ ] HUD, panels, minimap, UI scale, accessibility.
- [ ] VFX and SFX tied to actual game events.
- [ ] Zone music/voice integration and subtitle fallbacks.

### Engineering / release
- [ ] Versioned atomic saves, migrations and corrupt-file recovery.
- [ ] Tests (unit, integration, play, visual, performance).
- [ ] Crash logging/privacy, input/resolution/hardware matrix.
- [ ] Reproducible Windows exports and release archives.
- [ ] IP/license attribution, accessibility, packaging and store readiness.
- [ ] Alpha → beta → release candidate → post-launch process.

## 22. Exact first two development sprints (no-cost by default)

**Sprint A — 3D presentation evidence**
1. Pull current source + Git LFS, locate last accepted playable build and current 3D Warrior; make backups and inventory.
2. Build one test scene containing Warrior, cobblestone plaza, tree occluder, stairs, statue, torch and two enemy dummies using existing legal assets.
3. Capture identical view with orthographic, long-lens and fixed perspective alternatives, HUD on; record angle, zoom, actor size and occlusion.
4. Wire actual input ray/ground target and camera-follow; measure depth correctness and target clicking.
5. Repair shoulder armor/foot contact from actual rig source, render idle/locomotion/slash/dodge clips, and compare to approved character sheet.
6. Deliver reversible branch/PR with before/after PNGs, real GIFs, tests, decisions, failures and cost **0** unless an exact separately authorized job was run.

**Sprint B — Connected field production slice**
1. Define two zone IDs and transition anchors: Crownsfall Plaza ↔ forest path, plus inactive/test gated ruin entrance.
2. Whitebox forest loops with bridge, elevation, hiding landmark and objective, using scene-template metadata.
3. Make layered foliage materials, terrain atlas, depth fades and field ambient audio; create collision and nav meshes.
4. Add training dummy, two enemy archetypes, loot chest/drop and interactive Lorecasting memory marker.
5. Integrate quest objective, minimap, journal, return transition and save/reload. Test player abilities across zone boundary.
6. Execute unit/integration/headless plus real playtest and screenshots; document visual fidelity and measurable bottlenecks.
7. Confirm M1/M2/M3 pilot gates before any large-scale class/zone asset production or mass Higgsfield requests.

## 23. Resourcing, estimation and change control

- **Never promise a delivery date from a concept count.** After the vertical slice, measure accepted time per 3D character, animation clip, prop set, fully populated zone, enemy AI role, quest, ability and QA case. Estimate remaining content with integration/rework/review margins.
- Track tasks by dependencies and named accountable role. A multi-agent studio cannot bypass serial gates (rig spec before animations, camera before scenery, save schema before quest scale).
- A proposed feature that increases content exponentially—multiplayer, freely rotating camera, dozens of interchangeable armor sets, all eight base classes with full heroic trees, large open-world seamless streaming—requires an explicit scope-cost-performance decision.
- Maintain risks: art-reference mismatch, incomplete local backups, inaccessible cloud/Desktop, licensing ambiguity, missing Blender/Godot runtime, generation costs, fragility of imported 3D rigs, too-large class scope, overdraw from painterly foliage, save corruption, and inaccessible QA hardware.
- Keep change control proportional: reversible small polish proceeds autonomously; canon changes, large scope shifts, paid operations, protected branch merges, publication and destructive data changes require approval.
- Report the **difference between source implementation and released playable artifact** in every milestone. The final goal is a build a player can actually install and complete.

## 24. Release acceptance contract

AOTL is a **finished game** only when:
1. A fresh Windows install launches reliably and supports the selected input modes.
2. A complete agreed launch-length campaign begins, progresses, reaches an ending and permits normal replay or postgame.
3. Every launch-critical zone is distinct, navigable, logically connected, well-composed and free of blocker occlusion.
4. Every launch class is implemented with functional actions, progression, gear and approved animation quality; no placeholder primary character art remains.
5. Core combat is responsive, readable, stable and tested against representative enemies, bosses and difficulty settings.
6. Inventory/loot/build progression works end-to-end, including no-loss save/load and older save migration where promised.
7. Narratives, quests, Lorecasting and rare dungeons behave coherently, including exceptional states.
8. AOTL's own approved painterly art and black/gold HUD are maintained; TOS influence shows in zone layout and expressive motion, not copied assets.
9. Sound, VFX, accessibility, error reporting, performance, windowing and localization to declared launch languages are acceptable.
10. Final QA passes, legal/license records are complete, packaging/update paths are verified, and recoverable release source and binary hashes are archived.

**Stop/go principle:** If visual fidelity is not good enough, do not hide it behind feature counts. If gameplay cannot run, do not call screenshots a playable milestone. If a paid step has no exact owner approval, do not execute it. Keep building free, verifiable, reversible portions.

---
**This document specifies the full development program, but not every microscopic implementation choice.** Developers are expected to implement, measure, document and review unresolved decisions, prioritize scope and adapt based on actual tests. Preserve the owner's art/cost constraints and exact game identity throughout.
## 25. Mandatory Tree of Savior visual-parity proof

A written plan alone cannot guarantee a Tree of Savior-like result. The team must first demonstrate the LOOK and MOTION inside AOTL's actual Godot runtime, with original AOTL assets and the approved UI. ToS is an inspiration for illustrated quarter-view world composition and expressive animation, not a license to use its maps, source art, sprites, music, mechanics or exact movements.

### 25.1 Create a visual benchmark board (no paid generation)
1. Gather lawful screenshot links or notes for three visual situations: a ToS-like welcoming town street; winding outdoor field/forest; ancient ruin entrance. Add examples of character idle-to-run transitions and a readable combat animation.
2. Compare these with the owner's APPROVED AOTL gameplay-camera screenshot, six class/Crownsfall references, Warrior/Mage designs and black-gold interface.
3. For each board, label precisely what to borrow: winding paths, painterly surfaces, rich yet navigable prop groupings, background/foreground layering, warm atmosphere, near/far perspective, clear character silhouettes and readable attacks. Also label what not to borrow: copyrighted maps/art/sprites, chibi proportions, ToS UI and tab-target MMO combat.
4. Create a side-by-side real screenshot template. Record camera projection, pitch/yaw, distance, zoom limits, apparent actor height, key scene landmarks, density, illumination, shadow response, foliage occlusion, and target readability. Choose these from AOTL comparison evidence, not guessed universal ToS settings.
5. Separate creative review criteria: (a) illustrated zone composition, (b) surface/material cohesion, (c) 3D character integration, (d) motion personality and foot grounding, (e) ARPG responsiveness and readable combat, (f) existing UI identity, (g) FPS/loading. A passing importer or positive AI critique does not constitute visual approval.

### 25.2 Required first playable demonstration
Build an isolated feature-branch demo with all of these captured in REAL Godot/Blender files:
- **Street:** a winding Crownsfall cobblestone street/plaza, blue/gold banners, buildings, market elements, stairs, irregular paths, trees/plants, an architectural focal point, NPCs, occlusion fading and working collisions/navigation.
- **Field:** a connected original painted-feeling forest path with elevation change, bridge/roots, foreground trees, side route, secret/landmark, ambient depth and one encounter clearing. Not a flat repeating tile field.
- **Character:** approved 3D Warrior, not a flattened sprite; actual fully articulated idle, walk/run/turn, stop, dodge, slash and death motion with foot IK, arm/shoulder deformation, gear sockets and contact shadows.
- **Combat:** attack anticipation → active impact → recovery, responsive dodge and cancel windows, enemy telegraphs, damage, VFX, input targeting and steady performance.
- **Connection:** Crownsfall → field → ruin approach (gate can be discovery-locked) → return. Save/load player position, quest/inventory and appropriate spawn orientation; preserve the minimap and approved UI.
- **Comparison:** current verified AOTL baseline versus new scene screenshots, multiple character pose views, genuine engine GIFs, actual test logs and measured FPS. Owner must visually approve the prototype BEFORE mass zone and character asset production.

If the comparison falls short, adjust composition, camera/scale, surfaces, lighting, geometry or animation in the small demo first. Do not solve a failed art review by purchasing 30 unrelated props.

### 25.3 Required practical art pipeline
- Build reproducible 3D modular kits: path sections, stairs, arches, stone wall segments, roofs, banners, market props, two foliage families, rock/cliff elements and ground decals. Track origins, dimensions, textures, material slots, collisions, draw budget and LOD.
- Author material/shader examples using AOTL-specific palettes and lighting; do not apply a universal blurry watercolor filter. Keep clarity at real gameplay zoom.
- Author tree/roof/foreground transparency or dither/ghost policy; prove occluded enemies stay readable, targeting traces pass correctly and fading restores reliably.
- Produce a standard zone scene contract: stable zone ID, connection anchors, navmesh, collisions, height data, environmental lighting/audio, spawns, minimap image/metadata, quest hooks, secrets and save flags.
- Produce a standard character/animation contract: canonical editable .blend, armature/rest pose, texture maps, sockets, clip IDs, events, export GLB and deformation/foot-contact QA.
- Treat 2D foliage cards and distant painted impostors as selective optimization, NOT a reason to replace primary 3D characters.

## 26. Claude AI, Codex and other AI agents with Blender, Godot and AOTL

YES: **Claude Code and other execution-enabled AI agents can meaningfully author AOTL assets and code in Blender/Godot.** They must have actual authorized local shell/file access and installed tools. A cloud/chat-only agent cannot open a Windows Desktop .blend that is not shared or mounted, and writing a script does not prove it worked. The project lead must inspect permissions and available capabilities rather than promising full Blender access.

### 26.1 AI-agent setup procedure
1. On a permitted Windows/local machine, locate the existing AOTL Desktop folder, verify Blender 5.2.x, Godot 4.6.x, Git/LFS and project paths. A cloud team must establish a secure authorized mount or explicitly mark local access unavailable.
2. Give agents read access to the latest accepted references, root AGENTS.md, root CLAUDE.md, this blueprint, source inventory and task backlog. Do not duplicate inconsistent instructions per model.
3. Claude Code: define specialized subagents when supported for Blender rig QA, animation, environment, Godot integration, visual QA and build/release. Codex can use its comparable tools/agents if present. Where parallel agents do not exist, execute the same roles sequentially. Never claim nonexistent subagents.
4. Assign a SINGLE integrator to reconcile branches and merge reviewed work. Each agent gets its own branch/worktree, asset ownership, acceptance tests and resource limits; no competing edits to a canonical .blend or Godot scene.
5. Use least-privilege shell/network/MCP access, do not leak repo credentials or personal data, do not install arbitrary untrusted Blender scripts/add-ons, and do not run destructive commands in original source directories.
6. Track AI model/provider/tool use, any third-party licenses, the true cost/approval status, full output provenance and which runtime tests actually completed.

### 26.2 Exact Blender tasks an authorized AI agent can perform
1. Inspect a COPY of the actual editable .blend file with Blender Python API (bpy): mesh objects, armature hierarchy, rest transforms, bone counts, animation actions, skin weights, UV/material slots, sockets, modifiers and object scale.
2. Generate audit scripts and JSON: missing textures, weights not summing correctly, rigid armor clipping candidates, loose vertices, invalid transforms, missing clips/sockets and foot contact data.
3. On a reversible SOURCE COPY, script procedural geometry for original props, modular architecture, material assignments, bevels, UV fixes, correct origins and GLB exports. Use human/visual review for art quality and silhouettes.
4. Script rig improvements and editable animation keyframe proposals, grounded foot IK, pelvis/arm rotations, heel contact frames and cloth/gear secondary motion. Never use destructive mass edits or overwrite approved Warrior source.
5. Render real pose contact sheets (front, side, three-quarter, gameplay camera) and GIF sequences; scrutinize weight painting, shoulders, knees, feet, cape, sword grip and armor overlap.
6. Export GLB and verify Godot imports, character height, forward axis, textures, skeleton naming, action mapping, AnimationTree connections and gear swaps.
7. Submit exact .blend/.glb paths, render/QA outputs, Git SHA and rollback; art reviewer and engineer independently approve.

Illustrative command for a verified local Windows executable: blender --background approved_source_COPY.blend --python tools/blender/audit_character.py -- --report reports/rig_audit.json
The audit script is a PROPOSED deliverable, not a claimed existing file; validate executable paths, arguments and installed Blender before running.

### 26.3 Exact Godot tasks
1. Use GDScript and scene/resource files to implement 3D camera, nav/path systems, zone connections, shadow/foliage materials, skill events, animation state machine, HUD binding and save migrations, preserving the current working project.
2. Run actual Godot editor import in headless mode using verified installed executable and project path; then run project-specific unit/integration tests. Godot's built-in --test option is for an engine built with tests enabled, not an assumed generic test runner for every AOTL project.
3. Open an actual renderer-capable Godot session for gameplay screenshots, collision visualization and GIF capture; headless import success does NOT prove graphical quality.
4. Test movement, diagonal animation and hitboxes across 30/60/120 FPS; test tall-tree occlusion, bridge/stairs, UI overlays, rare entrances and save/reload across zone boundaries.
5. Preserve old scene/assets until opt-in candidate passes regression, performance and owner visual acceptance.

Illustrative import: godot --headless --path game/crownsfall_lootslice --editor --import --quit
Actual QA tests must use a discovered project-specific test runner or newly implemented one.

### 26.4 What AI can and cannot replace
- **Can help:** Blender procedural modelling and python tools, Godot scripts/shaders, documentation, class and item data, animation timing/retargeting scripts, procedural level-kit generation, material/palette tooling, screenshot comparison, asset audits, CI/test scripts, QA review, draft PRs and worktrees.
- **Cannot guarantee:** correct reference-art match, studio-quality animation, flawless cloth weighting, a finished campaign, local Windows app access from a cloud session, unreviewed model import as production quality, or continuous unattended development beyond an actual execution session.
- **Must be locally/professionally reviewed:** model silhouettes and faces, extreme animation deformation, weapon contact, gameplay feel, level composition, story pacing, sound mix, release/legal/attribution.
- **Paid tools:** Higgsfield is connected but connectivity IS NOT permission. No agent, API or MCP tool may spend ANY credit without separate precise explicit user approval of current quoted cost for each job, including re-rolls or conversions. Keep doing free work when one paid step blocks.
- **External resources:** Spine Hero is useful as independently reimplemented animation QA PROCESS but its published source lacks an explicit verified license; Patch assets have separate individual licenses; MIT tools may be adapted with notices. Audit before embedding.

### 26.5 Required agent handoff record
For EVERY task record task ID; agent role; actual running environment; source SHA and asset hash; canon target images; files it may change; expected source/output paths; run/test instructions; screenshots/GIFs; pass/fail results; licensing; paid quote and owner approval (or ZERO SPEND); rollback; next dependent task.

## 27. Exact starting execution order (do this before broad content production)

1. All developers read AGENTS.md, CLAUDE.md (if Claude), this blueprint, the 2026-11-29 art-direction notice and the existing 2026-11-21 plan; reconcile conflicts against latest explicit owner decisions.
2. Inventory current Desktop/GitHub/Drive art sources, last accepted playable scene and all R50/R52/later Warrior lines. Preserve backup before changing any.
3. Set up a clean Godot/Blender execution environment and run baseline imports/tests; record actual failures.
4. Prepare ToS-inspiration versus AOTL-approved side-by-side benchmark board with annotated zone/motion characteristics; establish shot list and art acceptance checklist.
5. Create camera/occlusion/lighting comparative test in an AOTL-original Crownsfall street. Do not switch the approved HUD or main actor identity.
6. Use Blender/Claude/Codex with real bpy access to audit and refine the Warrior's foot contact, upper-body deformation, natural locomotion, dodge and slash on a source copy; export GLB and render genuine GIF.
7. Build a short authored forest road zone, transition from Crownsfall and ruin entrance prototype with proper navigation, minimap, enemy, quest hooks and persistent return.
8. Integrate into a reversible playable slice with real screenshot/video evidence; perform independent animation, rendering and gameplay QA.
9. Obtain owner VISUAL sign-off on the prototype's ToS-inspired world feel and AOTL-specific fidelity. Owner approval is NOT permission for paid generation.
10. After acceptance, scale to second class/enemies, additional zones, skill trees, quests, Lorecasting, loot/economy, audio, UI, saves, alpha/beta/release as detailed in Sections 3–24. Preserve release scope and quality gates.

**Success criterion:** the actual playable AOTL world visibly has lush ToS-inspired illustrated quarter-view zones and lively animations, while remaining AOTL in original characters, more realistic anime proportions, black/gold HUD, ARPG combat, and Lorecasting. Verified game footage and owner approval are mandatory; writing a plan is not success.

**Up-to-date technical references:**
- Blender Python scripting/background mode: https://docs.blender.org/api/main/info_tips_and_tricks.html
- Godot 4.6 CLI import/headless: https://docs.godotengine.org/en/4.6/tutorials/editor/command_line_tutorial.html
- Claude Code subagents: https://claude.com/resources/articles/subagents-in-claude-code
- Claude Code workflow practices: https://www.anthropic.com/research/claude-code-best-practices

## 28. PROJECT-WIDE AUTHORIZATION TO USE TOOLS, SOFTWARE, ASSETS AND AI AGENTS (OWNER DIRECTIVE — 2026-11-29)

**This directive applies to every AOTL contributor and AI development agent (Claude Code, Codex, other agents, artists and engineers).** The owner explicitly wants the team to use **whatever appropriate tools and resources are necessary** to deliver the approved AOTL game; developers should not artificially restrict themselves to one AI, modeler, code editor or asset workflow. Use every **lawful, authorized, safe, cost-compliant** avenue to achieve the goal.

### 28.1 What developers are empowered to do without routine check-ins
1. Use installed or appropriately available free/open-source software: **Blender**, **Godot**, Python / Blender `bpy`, GDScript, shaders, Git/Git LFS, image/texture utilities, FFmpeg, Krita/GIMP, Rust/Node tooling, audio editors, renderers, profilers, testing frameworks, local procedural generators and compatible art-production software.
2. Use approved existing AOTL reference imagery, project meshes, rigs, scripts, materials, architecture, textures, audio, animation files and backups within authorized access. Retain the original content and source provenance.
3. Create new original artwork, 3D meshes, animation rigs/clips, UV maps, textures, shaders, VFX, music/audio prototypes, maps, props, UI art, character animation tools and test scenes using those tools.
4. Have Claude/Codex and other permitted AI agents **write and execute Blender Python scripts, Godot commands, asset conversion scripts, rendering/test jobs and automation** where those runtimes are actually present and access is granted. Delegate tasks to authorized subagents and coordinate via worktrees/branches.
5. Research, evaluate and obtain **free or open-source** plugins, add-ons, packages, templates, public assets and build tools needed for AOTL, provided licenses, trust and compatibility are checked. Use isolated test environments, verify download source/signatures or repository origin where practical, scan untrusted binaries and do not silently run elevated installers. Record added dependencies, versions, licenses, changes and rollback instructions.
6. Experiment with alternatives (Blender native rigs versus legal animation libraries; original meshes versus licensed kitbash; 3D geometry versus painterly cards; custom shader versus licensed plugin) and choose the approach with strongest measured quality, reliability and integration benefits.
7. Continue free/local/reversible work autonomously and submit actual editable sources, real Godot/Blender screenshots/GIFs, QA output, commits and peer-reviewed integration changes.

**Authorization to use a tool is not proof it is connected or accessible.** Agents must establish real tool/file permissions and runtime presence. No false claims about accessing the Windows desktop, Google Drive, Blender or other apps.

### 28.2 When developers must ask the owner
- **Any Higgsfield credits**, even if already in the account, plus every other paid AI/API/generation/GPU call, paid asset, subscription, trial auto-renewal, licensing fee, service charge or monetary commitment. Request the **specific tool/provider, job, current cost, source inputs and expected deliverable** and wait for explicit approval of that exact charge. Every re-roll/new operation is a separate approval.
- A needed connection, account login, OAuth scope, subscription, application install that requires admin privileges, private source, restricted repository or folder permission, credential, elevated device control, public publishing permission, or sharing project content with an external provider beyond existing granted scope. **Ask for access; do not bypass the restriction.**
- Irreversible/destructive actions such as deleting production assets, overwriting accepted source, rewriting Git history, altering protected branches, exposing private content, or changing owner-locked game canon/visual direction. No unauthorized auto-merge to protected release branches.
- Commercial or legally unclear assets, unclear licenses, assets requiring attribution/permission that cannot be satisfied automatically, or assets whose terms forbid game redistribution. Ask when necessary; do not assume a publicly downloadable asset is free to embed.

If blocked, **send an actionable access request**: what tool/file/account, exact permission needed, why it benefits AOTL, cost if any, and a free alternative. Continue unrelated approved development while awaiting consent.

### 28.3 Safe resource acquisition and installation playbook
1. Search existing repository/Drive/local cache and already installed programs before acquiring duplicates.
2. Identify reputable official source or trusted project release, current version, license (including dependencies), supported OS/Godot/Blender version and whether the asset may be redistributed with a commercial game.
3. Categorize acquisition: (A) existing authorized/free + read-only, (B) free install to isolated user-space environment with standard permissions, (C) requires new access/admin/elevated scope, (D) costs credits/money, (E) license/security uncertainty.
4. Proceed autonomously only with A and appropriately vetted B, if execution environment permits. Seek explicit owner authorization for C/D; quarantine or avoid E until reviewed.
5. Prefer pinned versions, virtual environments, source checksums, read-only source archives and separate scratch directories. Never run unexplained scripts from random sites with access to private repo credentials.
6. Test a simple sample in Blender/Godot and record actual outputs/performance/art match before adopting a dependency; update provenance, license and security register.
7. Preserve an easy uninstall/rollback and ensure release builds include all legally required notices and no unlicensed source/assets.

### 28.4 Agent ownership
- Claude Code may be the Blender rig/animation/asset author; Codex may be the Godot integration lead or vice versa. Other capable agents may build and review specialized subsystems.
- Keep the master blueprint and root AGENTS.md authoritative for all agents. CLAUDE.md provides Claude-specific onboarding, not separate incompatible rules.
- A task handoff must include available source files, actual permissions, editable result files, expected in-engine demo, tests, visual comparison, resource license and whether any paid operation was separately approved.
- Let developers choose appropriate free tools without seeking approval for each minor package or Blender utility **when the environment allows safe installation and there is no monetary, account-access, license or destructive impact**.

**Bottom line: the owner grants broad creative and technical freedom to pursue the finished AOTL game. The owner does not grant unlimited spending, access escalation, copyright infringement, security bypasses or irreversible modification. Ask for the missing permission whenever necessary and proceed with all other safe work.**


### 28.5 Explicit owner offer to approve permission changes (2026-11-29)

The owner has expressly confirmed: **if developers or AI agents need a change to existing permissions in order to advance AOTL, the owner can review and authorize that change.** This includes access to locally installed Blender/Godot programs and project directories, additional approved repositories or GitHub branches, Google Drive folders or sharing, connected services, OAuth permissions, local application installation/elevation and other project-essential software. **Permission changes are not pre-approved automatically.** When access is missing, do not circumvent security controls, request passwords/secrets in chat, or misrepresent access. Instead prepare a targeted owner request specifying (1) agent and task, (2) exact permission/resource needed, (3) minimal scope, (4) why it is necessary and expected deliverable, (5) financial/security implications and alternatives, and (6) how authorization can be confirmed. Wait for the owner's explicit action or confirmation and verify the granted access. Continue independent permitted work while blocked. This access permission is **separate from the absolute rule requiring specific owner approval for each paid Higgsfield/AI credit expenditure**.

## 29. Completeness audit — production contracts and content tracking (2026-11-29)

This addendum closes operational gaps found when rechecking Sections 0–28 and the existing 162-task/24-workstream plan. It does not represent work already implemented.

### 29.1 Authority, synchronization and decisions
1. GitHub's verified source commit is canonical for code and versioned implementation; approved owner reference images and decisions govern art and scope. Google Docs is the synchronized reading copy. Every handoff must record Git SHA, Godot/Blender version, content manifest version, documentation revision and backup.
2. Maintain decisions with proposed/approved/superseded/rejected status, owner, evidence, impact, dependencies and rollback. Do not let an older 2D/hybrid proposal override the later owner preference for fully articulated 3D playable characters.
3. Cross-reference the existing 162-task checklist and assignable tracker. Preserve original task IDs; add linked subtasks for the ToS-inspired zone prototype, animation visual parity, Claude/agent automation, access requests and release gates. Do not create a parallel contradictory checklist.
4. If a GitHub or Drive update fails, mark the copies out of sync rather than claiming publication. Agent README files are pointers to the canonical blueprint, not competing policies.

### 29.2 Freeze data contracts after vertical-slice tests

| Contract | Required contents | Proof |
|---|---|---|
| Zone | Stable zone ID, entrances/spawn anchors, scale/elevation, navmesh and collision, biome/lighting, minimap, NPC/enemy spawns, quests and save state | Crownsfall–forest–ruin travel and reload |
| Player and enemy | Actor/class/faction ID, transform/facing, health, status, stats, animation, equipment sockets and death state | Respawn, combat, zone and save integrity |
| Skill | Stable ID, targeting shape, damage/resource, timing/cooldown, cancels/I-frames, VFX/SFX, animation events, icon/localization | Physics-tick and single-hit validation |
| Item | Footprints, slots, instance IDs, requirements, affixes, inventory/world/equipped art, vendor value, migrations | Loot, equip, save, transaction and duplicate tests |
| Rig | Rest pose, axes/meters, sockets, bone/clip naming, IK, skin weights, source .blend and GLB metadata | Real multiview pose/GIF and Godot import |
| Quest/story | Quest and event IDs, prerequisites, dialogue and Lorecasting triggers, rewards, spoiler/state flags | Interrupted reveal and out-of-order completion recovery |
| UI/input | Action/keybind IDs, anchors, DPI focus, visual and text scaling, localization, accessibility | 1080p/1440p/ultrawide, keyboard and controller as scoped |
| Provenance | Upstream licenses, commercial rights, creator, hashes, generation approvals, editable source and rollback | Audit of every shipped asset |

Each contract needs schema version, sample content, importer/validator and migration procedure. Fail on duplicate IDs, missing references or incompatible export conventions.

### 29.3 Asset acceptance and production scaling
1. Every proposed art asset receives brief/reference, permitted usage/licensing record, editable source, engine export, collision/LOD/material/animation metadata as applicable, actual Godot screenshot/GIF, import test, reviewer and rollback SHA.
2. Distinguish candidate, technically accepted, visually accepted, integrated and release accepted. AI images or generated GLBs are candidates until proven in-game.
3. Before creating dozens of props, characters, zones or clips, validate one reusable zone kit, one skeleton family, one skill, one enemy AI template, one quest and one item schema; have a second contributor reproduce them from the docs.
4. Publish content manifest with actual release commitments, owner, milestones, test evidence and status. Counts like eight base classes, 30 props or 960 phases are aspirations until approved and produced.
5. Lock production content only after measured acceptance rate, authoring effort and performance support the launch scope. Explicitly distinguish a 30–60 minute vertical slice from a full campaign.

## 30. Release engineering, platform, security and legal details

1. Define a Windows clean-machine export: pin Godot/export templates, source Git SHA, asset versions and build flags. A release must launch without Blender, Python, editor installation or a developer workspace.
2. Test install/portable launch, full-screen/windowed/multimonitor, HiDPI, controls, graphics settings, cold shader cache, offline operation, long play sessions, alt-tab and controllers where supported.
3. Test update/rollback, interrupted download, failed load, corrupted settings, full disk, missing optional files and old save migrations. Ensure uninstallation does not erase saves without user consent.
4. Establish crash log location, optional diagnostics consent, privacy policy where needed, support/bug-report method and retention rules. Never upload users' private files by default.
5. Check licenses and commercial redistribution for all source art, external assets, plugins, AI-generated media, fonts, sound and music. Include required notices and original source/provenance records.
6. Choose distribution/storefront, ratings/age requirements, localized launch languages, supported minimum hardware and signing requirements through explicit decision gates. Don't claim signing or storefront compliance without real credentials/review.
7. Archive reproducible release source, exact binaries, checksums, patch/rollback instructions, change notes and support escalation path.
8. Maintain post-launch critical fixes, versioned patches, save compatibility and security response.

## 31. Full-game journeys and exceptional-state QA

**Critical end-to-end journeys**
1. Install → settings/controls → character creation/name → introductory combat → quest → loot → equip → first level/skill → save/reload.
2. Crownsfall → original forest field → multi-height traversal/bridge → secret encounter → ruin approach → return to Crownsfall with orientation, inventory and quest state intact.
3. Build a Warrior or Mage → select skill/talent → change equipment → real gameplay effect → death/revive → return to hub → reload correct build.
4. Trigger Lorecasting → scene/audio/journal change → interrupted animation/restart → no duplicate reveal or missed reward.
5. Discover a rare-spawning dungeon entrance → enter → exit/death/reload → consistent availability, recovery, loot and story access. Main-story critical quests must not become impossible due to pure random chance without a designed guarantee.
6. Fight a multi-phase boss → die/retry or win → reward and quest completion → story ending / allowed postgame.
7. Recover from full inventory, unavailable quest item, player death at transition, invalid save, interrupted asset load, UI overlay during attack, controller loss and temporary missing resource.

For every supported class, test representative low/mid/high level combat and economy: time to kill, telegraphs, XP progression, item drop distribution, resistances/status effects, potion supply and resource starvation. Test softlocks, duplication and exploits, occluded enemies, stuck nav agents, unreachable items and erroneous quest prerequisites.

**Release content register:** Before alpha signoff, lock the owner-approved list of launch classes/specs, skills, zones, enemies, bosses, quests, dungeons, items/gear, cutscenes, audio, localization, platform modes and ending conditions. Each entry must have implementer, exact file/ID, status and evidence. A visually polished vertical slice cannot be presented as the finished campaign.

## 32. Cross-agent collaboration, permissions and incident recovery

1. Respect Section 28: agents can use reputable free/open or already licensed tools where available. The owner welcomes requests to expand access, GitHub/Drive sharing, Windows file permission, Blender/Godot installation, connector authorization or required admin scope. Such changes still require specific owner action and verified access.
2. Every paid call (Higgsfield, other AI credits, cloud GPU, asset purchase, API fee, subscription or license) requires separate explicit owner approval of the exact current quote and job. No phase budget or earlier approval substitutes for this.
3. Do not install unknown software with repo credentials exposed, add untrusted MCP servers, share proprietary project art with third parties without authorization, commit secrets or override system access restrictions.
4. One integration lead owns merge acceptance. Give agents source SHA, exact allowed paths, tests, assets and visual target. Branch/worktree isolation for parallel edits; two agents must not overwrite the same .blend.
5. When blocked: preserve exact errors and partial work, report the minimum access permission or missing dependency and its risks/cost, ask the owner, and continue unrelated safe work. Do not fabricate finished builds, test results or ongoing background execution.
6. For credentials or unlicensed asset leaks: stop distribution, restrict access and notify the owner; rotate/revoke via authorized account settings; do not rewrite public/shared history without permission.
7. Sync every substantive GitHub blueprint change to the corresponding Google Doc, and update AGENTS.md / CLAUDE.md pointers if sections or authority change. Keep the existing permission/credit rules consistent.

## 33. Final audit overlay for milestone signoff

This is a gap-check overlay, NOT a replacement for the previous 162-task project tracker.

- [ ] Actual current source reconciled across accessible GitHub, Drive and local files; uninspected locations identified.
- [ ] Latest owner reference images, camera, Crownsfall, ToS-inspired influence and no-credit rule recognized by every agent.
- [ ] Camera and rendering pipeline visually approved in-game against canonical AOTL art, with actual Warrior animation GIF.
- [ ] Stable zone/character/skill/item/quest/UI schemas versioned and validated; source/tool versions pinned.
- [ ] Every shipping asset has editable source, correct rights/provenance, in-engine integration and visual QA.
- [ ] Another contributor reproduced core content using the documented pipeline.
- [ ] Launch content register and start-to-finish progression complete; no missing required systems or placeholder main character.
- [ ] Critical journeys, edge cases, crashes, softlocks, exploit and save migrations tested with logs.
- [ ] Performance and accessibility confirmed on specified supported hardware/input modes.
- [ ] Clean-machine installer/export, update, rollback, license notices and recoverable release archive tested.
- [ ] Project permissions, credit approvals and tool safety correctly administered; no unapproved spending.
- [ ] GitHub production blueprint, Claude/agent rules and Google Drive reading copy synchronized.
- [ ] Separate owner visual acceptance and independent technical/release signoff recorded.

**Audit conclusion:** This is a comprehensive production plan, but it cannot pre-decide every implementation choice. Camera projection, final launch class count, campaign size, platform scope, hardware target, optional multiplayer and dates remain explicit decisions at evidence-based gates; they should not become hidden assumptions.

## 34. Copy-paste AI agent prompt library

Model and resource preflight: apply Section 39 and P-AI-01 before every assigned task; select eligible model/effort using task matrix, record actual setting, preserve usage and never authorize purchases.

Mandatory Living World overlay: read Section 38 and P-LW-01 before work; apply relevant LW-GATE criteria, seven-act progression and witness-only storytelling. Individual effects are optional; no paid credits authorized.

**35 complete task briefs.** Copy an entire fenced prompt into Claude Code, Codex or another authorized development agent. Each prompt maps to the blueprint section with the same number; Prompt 34 is executive coordination. These are executable instructions, not work claims.

**Continuing reference mandate:** Agents MUST revisit their assigned prompt and matching blueprint section at task intake, each meaningful checkpoint, before changing approach, before merge/review and at handoff. Status updates must cite prompt ID and version, actual source SHA, tests, outputs and next dependent prompt. If facts demand prompt changes, propose tracked amendments for review; never alter owner rules silently.

**Required response template:** accessible environment; verified baseline SHA; changed file paths; steps actually completed; tests/commands and failures; real Godot/Blender captures where needed; licenses/cost/permissions; blockers; branch and rollback; owner approval status; next prompt ID.

### Prompt 00 — Recovery

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 00: Recovery.
Execute the following specific project assignment: Inspect all actually accessible GitHub branches and PRs, Drive AOTL backups and local Desktop project if mounted. Identify current Godot scene, accepted AOTL visual sources, best Warrior .blend and GLB, LFS, saves and test runners. Compare hashes, preserve snapshots and run real baseline tests. Produce source inventory, protected branch and access blockers.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 0 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 01 — Governance

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 01: Governance.
Execute the following specific project assignment: Read owner-approved canon, AGENTS, CLAUDE and existing 162-task tracker. Make a decision log with approved/proposed/superseded/rejected states, dependencies and responsible reviewers. Reconcile older 2D proposals with latest 3D character direction. Preserve stable IDs and avoid contradictory plans.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 1 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 02 — Scope

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 02: Scope.
Execute the following specific project assignment: Define complete gameplay loop and launch content register: classes, act/zone graph, quests, bosses, rare dungeons, loot, controls, hardware, campaign ending and postgame. Differentiate vertical slice, core release and deferred features. Escalate unresolved launch class counts and optional multiplayer to owner.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 2 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 03 — Style

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 03: Style.
Execute the following specific project assignment: Inspect six accepted character/Crownsfall image references plus UI and ToS inspiration. Establish original AOTL shape, anime proportions, blue/gold buildings, painterly terrain, foliage, camera composition and black/gold HUD. Create material swatches, comparison board, shot specification and visual rejection rules.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 3 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 04 — Camera

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 04: Camera.
Execute the following specific project assignment: In reversible Godot test scene compare orthographic and long-lens quarter-view camera using real Warrior and unchanged AOTL UI. Implement screen-to-world aim, zoom, grounded slopes/stairs, tree/roof fading, depth, contact shadows and enemy visibility. Capture real in-engine screenshots and FPS logs.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 4 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 05 — World zones

```text
Living World task extension: Build each scene's Living World profile before placement; audit existing work, use biome-specific motion, local audio, reactions and optional witness-only events. Crownsfall first; no zone completion before LW-GATE.

You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 05: World zones.
Execute the following specific project assignment: Author data schema and traversable Crownsfall→forest→ruin graph with winding paths, stairs/bridge, encounter clearing, landmark, secret and optional rare gate. Build original Blender/Godot modular world props, painted foliage/materials, navigation, lighting, minimap and scene transitions. Test return spawn and save.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 5 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 06 — Characters

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 06: Characters.
Execute the following specific project assignment: Inspect accepted editable Warrior source with Blender bpy for rest pose, bone hierarchy, mesh geometry, weights, materials, silhouette and sockets. Repair on copy, create rig/export conventions, sword/shield and Mage staff/tome attachment. Export GLB, import into Godot, render multi-view poses and gear swaps.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 6 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 07 — Animation

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 07: Animation.
Execute the following specific project assignment: Create/refine true 3D idle, walk, run, turn, stop, dodge, slash, cast, hit and death animations from the canonical rig. Use realistic weight shifts, foot IK, shoulder and knee joints; preserve grounded slash. Integrate Godot AnimationTree, timing, cancel windows, active events. Capture actual GIFs, foot slide and intersection QA.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 7 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 08 — Combat

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 08: Combat.
Execute the following specific project assignment: Reconcile current Godot movement, skill resources, hitboxes and input; implement responsive Hades-like movement, directional dodge, five active abilities and correct mouse targeting. Centralize resource/damage/timing/status rules; hit each target only as designed. Make training dummy; run frame-rate, interruption and collision tests.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 8 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 09 — Enemies

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 09: Enemies.
Execute the following specific project assignment: Implement archetype data and real navigation, perception, attack tells, stagger, damage, death and loot. Create compatible skeleton/revenant/brute plus floating or wildlife rigs as appropriate; author elite/boss phases. Test dense foliage occlusion, bridge/stairs, lost player, zone unload and combat timing.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 9 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 10 — Items

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 10: Items.
Mandatory: implement and validate the owner-approved §10.1 slot affix matrix (ITEM-AFFIX-01, issue #89); all item pipelines and tooltips must share the registry. No defensive weapon affixes. Preserve saves and existing slot geometry.
Execute the following specific project assignment: Preserve exact right-docked paper doll and grid: helm 2×2, chest 2×3, 1H sword 1×3 and other canonical footprints. Version item IDs, rarity, affixes, pickup, equip restrictions, vendors and actual equipped appearances. Test full bag, duplicate rewards, transactions and save integrity.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 10 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 11 — Progression

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 11: Progression.
Mandatory: read Class & Skill Compendium Bible v1.0 (§11.3, P-CLASS-01) and structured registry before implementation; reconcile actual source, then test every changed interaction.
Mandatory: follow §11.1 CLASS-08; supersedes all historical 13-base-class and level-40 heroic requirements. Preserve existing IDs and migrate only after validation.
Execute the following specific project assignment: Design eight approved base-class registry without inventing unapproved names, preserving Warrior/Mage/Rogue/Druid, five active abilities, STR/DEX/VIT/INT/WIS/CHA, levels 20 specialization, 40 advanced class and 60 heroic identity. Make Warrior and Mage fully playable with talent/spellbook and XP tests before mass class expansion.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 11 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 12 — Narrative

```text
Living World task extension: Map the seven-act emotional evolution (Curiosity, Unease, Wonder, Horror, Impossibility, Instability, Collapse) to scene profiles, narrative-safe triggers and revisits. Keep witness-only events rewardless and separate from quest/Lorecasting state. Invent varied anomalies; reverse rainfall is optional.

You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 12: Narrative.
Execute the following specific project assignment: Preserve Chronicle Engine resets, Unwritten, Crownsfall and Lorecasting; build original quest/dialogue/journal state and spoiler-safe gating. Implement royal-guard reveal in ruined cathedral and rare-spawning dungeon entrance, not only rare monsters. Test out-of-order objectives, interruptions and no RNG critical-path softlocks.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 12 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 13 — UI

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 13: UI.
Execute the following specific project assignment: Preserve ornate black/gold HUD, red HP left, blue mana right, skill tiles, potions, XP, minimap, quests and existing inventory/equipment. Build working menus, class/talent/spellbook, dialogue and settings; test binding to real game data, resolution/ultrawide, remapping, subtitles, flash/shake and keyboard/controller focus where scoped.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 13 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 14 — VFX/audio

```text
Living World task extension: Implement shared wind/water/light/audio/particle and temporal effect components with localized masks, lifecycle, culling, reduced motion and quality options. Choose effects contextually; preserve combat readability.

You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 14: VFX/audio.
Execute the following specific project assignment: Build original native Godot slash, fire, frost, lightning, healing, Ember Aura, loot beams, portal and violet Lorecasting effects. Tie FX/SFX to actual hit and state events; use legal source textures/materials and audio, sound buses, ambience, voice pilots and subtitle options. QA depth, reduced flash, simultaneous effects and performance.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 14 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 15 — Pipeline

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 15: Pipeline.
Execute the following specific project assignment: Use editable existing assets before free licensed resources and approved paid generation. Implement Blender audit/procedural kit scripts, UV/texture validations, glTF export/import tests, source manifests, licensing provenance, image and real GIF capture. Verify any Patch asset license and source-code permissions; prove one sample asset end to end.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 15 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 16 — Saves

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 16: Saves.
Execute the following specific project assignment: Inspect live save schema and migrate responsibly. Save chosen character name/class/stats, gear instance IDs, quests/Lorecasting, zone spawn and rare dungeon flags using stable IDs, atomic writes, checksum/backups and versioned migrations. Test corrupted save, disk full, zone unload, item duplication and prior-version recovery.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 16 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 17 — Performance

```text
Living World task extension: Measure ambience-on/off frame time and memory, culling, pooled emitters, voice counts and cleanup on representative hardware; profile worst-case concurrent effects.

You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 17: Performance.
Execute the following specific project assignment: Profile actual Windows Crownsfall, layered forest, many enemies/VFX and transition; track CPU/GPU, stutter, VRAM, draw calls, transparent overdraw and animation time. Optimize only measured bottlenecks through reuse, LOD, pooling and material handling. Produce pinned Godot clean export and reproducible results.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 17 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 18 — QA

```text
Living World task extension: Require LW-GATE evidence for each playable scene: real idle/traversal captures, depth, accessibility, audio, transitions, save/load, temporal trigger and cleanup tests; witness-only events never grant rewards.

You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 18: QA.
Execute the following specific project assignment: Run unit/integration/playtest/visual checks for skill math, grid items, enemy AI, quest flags, saves, height navigation, UI and actual animation/occlusion. Re-run historic tests on current source rather than borrowing pass counts. Record build SHA, command, real screenshots/GIFs, defects and separate art/engineering signoff.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 18 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 19 — Milestones

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 19: Milestones.
Execute the following specific project assignment: Create dependency graph of baseline→camera/world look→Warrior animation→connected zone→combat/loot/story/save slice→owner visual approval→production scale→alpha/beta/release. Assign owners, acceptance evidence, time assumptions based on real throughput and rollback. Enforce stop/go gates.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 19 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 20 — Agent management

```text
Living World task extension: Claim unique LW task and scene ownership before work, coordinate narrative/VFX/audio/QA agents and avoid overlapping paths. Use verified checkpoints, not duplicated cycles.

You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 20: Agent management.
Execute the following specific project assignment: Use Claude/Codex/humans for independent Blender, zones, Godot, AI, UI, QA roles according to actual installed tool access. Assign separate worktrees and one integrator; record exact paths, source SHA, outputs, actual tests, license and owner permission requests. Do not overwrite .blend or claim hidden background agents.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 20 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 21 — Tracker

```text
Living World task extension: Track LW-01–10 and per-scene LW-GATE, emotional beat, selected effects, witness-only rationale, ownership, evidence and next action; never equate asset creation with integration.

You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 21: Tracker.
Execute the following specific project assignment: Reconcile 162 existing task IDs and 24 workstreams with all blueprint sections, preserved statuses and evidence. Add linked tasks for ToS visuals, real 3D rigs, permissions, agent tooling, content completeness and Windows release. Produce single owner/accountable status tracker.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 21 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 22 — Sprints

```text
Living World task extension: Start with first unfinished dependency: reusable LW-01 then Crownsfall water/fountain, lights, wind and audio; do not start next zone before gate. Parallel work only on disjoint shared systems.

You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 22: Sprints.
Execute the following specific project assignment: Sprint A create real AOTL camera/Warrior courtyard with tree/stairs/dummy, IK and genuine GIFs. Sprint B connect original winding forest, bridge, secret, encounter, ruin entrance, minimap, Lorecasting clue and save/return. Use free-first reversible branches, run QA and present owner visual comparison.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 22 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 23 — Budget

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 23: Budget.
Execute the following specific project assignment: Measure accepted per-asset/clip/zone/quest time after vertical slice. Forecast staff/tools/QA/rework, review license and cost risks, label all numbers estimates. Obtain current exact per-job quote and explicit owner approval for EACH credit or paid operation; continue free alternatives.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 23 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 24 — Final product

```text
Living World task extension: Require LW-GATE across every playable scene and all seven acts, including revisit behavior and witness-only separation. No release signoff on static scenes or untested effects.

You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 24: Final product.
Execute the following specific project assignment: Complete actual scoped campaign with character creation through final boss/ending, all launch classes and levels, gear progression, story, UI, sound, accessibility and localization. Test clean Windows install, saves, performance, update/rollback and licenses; archive build SHA/hashes with distinct owner visual and release engineering approvals.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 24 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 25 — ToS visual proof

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 25: ToS visual proof.
Execute the following specific project assignment: Create lawful ToS inspiration board and AOTL reference pairs. Render original Crownsfall winding street, lush forest and ruin gate, using approved HUD and real rigged Warrior idle/run/dodge/slash. Provide same-camera images, actual Godot/Blender GIFs and art discrepancy report; iterate until owner approves before mass art generation.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 25 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 26 — AI tooling

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 26: AI tooling.
Execute the following specific project assignment: Configure Claude Code/Codex subagents and actual Windows Blender bpy/Godot CLI only after verifying installation and permission. Write source-copy rig audit, procedural prop test, GLB exporter and Godot importer; run real tests and produce GIF. Ask owner for required access; do not imply chat-only AI operates local apps.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 26 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 27 — Next session

```text
Living World task extension: Before checking sources, read §38 and applicable LW prompt; inspect current handoff and active task claims, then continue the earliest unowned incomplete dependency.

You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 27: Next session.
Execute the following specific project assignment: Read full blueprint, owner canon and matching prompts, inspect current SHA and select no-credit unblocked tasks on camera/Warrior/forest prototype. Delegate independent subtasks if available, implement and test, update issue prompt IDs, actual artifacts and owner access requests. Handoff exact next dependency, never promise out-of-session activity.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 27 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 28 — Tools/access

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 28: Tools/access.
Execute the following specific project assignment: Inventory Blender, Godot, Python, image/audio tools, legal 3D libraries and installed connectors. Acquire vetted free/open or already licensed resources where safely authorized; verify origin/license/compatibility and rollback. Ask owner for changes to permissions, admin, OAuth, Drive sharing or paid items; never self-escalate or buy unapproved credits.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 28 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 29 — Contracts

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 29: Contracts.
Execute the following specific project assignment: Version zone/actor/ability/rig/item/quest/UI/data schemas and asset provenance. Build validator to catch duplicate IDs, invalid weights, missing references, item footprint and export errors. Require editable source, legal rights, real Godot screenshots/GIF, reviewer and rollback; prove second contributor can follow recipe.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 29 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 30 — Release engineering

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 30: Release engineering.
Execute the following specific project assignment: Build pinned Godot export from clean repository and Git LFS, test actual Windows installation absent developer tools. Verify save migration, patches/rollback, offline, windows and DPI, alt-tab, controllers as supported, GPU driver compatibility and uninstall without save loss. Document license notices, privacy, support, exact artifact hash.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 30 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 31 — Full journey

```text
Living World task extension: Test the seven-act journey including early subtle anomalies, later complex anomalies and changing familiar locations; witness-only experiences must not affect progression or reward state.

You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 31: Full journey.
Execute the following specific project assignment: Test first launch→character create→combat→loot→level/talents→Crownsfall/forest/ruins→Lorecasting→rare dungeon→boss/ending. Also validate full inventory, missing quest item, dying during transition, corrupted save, controller loss, enemy stuck, rewards duplication and quest out of order. Log actual complete-playthrough evidence.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 31 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 32 — Cross-agent safety

```text
You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 32: Cross-agent safety.
Execute the following specific project assignment: Enforce least privilege and secure secrets, isolated branches, source-copy .blend work, provenance/license validation, paid-job approval and single integration lead. Write response plans for unlicensed art, accidental secret exposure, unmerged conflicting binary scenes and access blocked. Keep GitHub/Drive/AGENTS/CLAUDE synchronized.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 32 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 33 — Final completeness audit

```text
Living World task extension: Audit each playable scene against §38 and LW-GATE with actual evidence; identify gaps, do not mark unverified scenes complete.

You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 33: Final completeness audit.
Execute the following specific project assignment: Audit every requirement against actual playable source, art/GIF, class/zone/quest manifest, full campaign, save, release and security tests. Mark verified/partial/blocked/unverified with exact evidence and owner. Require owner visual signoff and independent release technical review; refuse status inflation.
DELIVERABLE CONTRACT: Preserve/edit actual project source; provide verifiable source files or reversible PR, screenshots and genuine animation GIFs when visually relevant, actual test commands and logs, defects, licenses, access blockers and next dependency. Read blueprint Section 33 for additional implementation details and acceptance tests.
REPEAT CHECKPOINT RULE: Re-read this task prompt and its numbered section at the start, at every material progress update, before a change of approach, before handing off and before claiming completion. Record the prompt ID, blueprint revision, source SHA and test evidence in the development tracker.
```

### Prompt 34 — Executive coordinator

```text
Living World task extension: Coordinate LW-01–10 across disciplines; preserve one-zone-at-a-time acceptance, open creative temporal repertoire, seven-act evolution, witness-only experiences, and no paid spend without explicit approval.

You are an authorized AOTL developer in repo mlyons0990/age-of-the-lost. FIRST read AGENTS.md, CLAUDE.md if using Claude, the master AOTL blueprint, owner's Tree of Savior design directive, approved reference art, current source and THIS task prompt. RE-READ the prompt and matching numbered blueprint section at each milestone, design change, handoff and final review; track prompt ID and source SHA. Create original ToS-inspired quarter-view painterly world zones with REAL fully articulated Blender 3D characters, approved mature-anime silhouettes/black-gold HUD, and responsive Hades-like ARPG combat, class/loot and Lorecasting lore. Never copy ToS assets. Work on protected copies and reversible branches, use actually accessible authorized free tools, and ask owner for missing permissions. NEVER spend Higgsfield/AI credits or buy anything without explicit owner approval for EACH exact quoted operation. Do not invent successful tests, access, real GIFs or autonomous background work.

TASK 34: Executive coordinator — consolidated owner directive (v2.2).
PRE-FLIGHT: Read AGENTS.md, CLAUDE.md if applicable, this complete Prompt 34, Sections 36–40, the corresponding subsystem prompt, and docs/AOTL_TREE_OF_SAVIOR_WORLD_ANIMATION_DIRECTION_2026-11-29.md before ordinary code inspection. Record task ID, model/actual effort, goals, acceptance tests, owner/reviewer, permissions and zero-cost constraints. Keep the painterly quarter-view, mature anime art, ornate black/gold UI, fully articulated Blender 3D player characters, five active skills, no skill gems, Hades-like movement and original AOTL lore. Do not copy proprietary ToS assets.
CONTINUE: Inspect previous handoff, current branches/PRs/issues, task and asset ownership; explicitly check #84 (Living World), #59 (approved Phase 11 Citadel recovery), #3 (equipment readiness), and any newer relevant blockers. Verify current source rather than inferring that old issue status is still accurate. On a clean isolated checkout run git lfs pull, verify LFS objects and record actual results; do not overwrite local work or alter GitHub shared history. Preserve the authentic approved Phase 11 Citadel before enabling new Citadel 3D art. A separate current gameplay branch may be used for independent work after reconciliation, not as a substitute for the missing approved Citadel. One integrator merges; never duplicate active or accepted cycles.
AUDIT: Follow Section 40. Capture the actual baseline SHA, engine/tool versions, local/remote access, asset hashes, LFS state, real headless test logs, launch and in-engine screenshots/GIFs. Produce docs/status/YYYY-MM-DD.md (append clearly named checkpoints or use a timestamped suffix if a daily report already exists). Classify all required systems as done/partial/missing/unverified with source evidence and distinct test/owner acceptance statuses. Do not assert runtime execution from remote source inspection. If execution is blocked, report exact access/tool needed and continue independent free work; prepare the runnable audit commands without inventing pass results.
MILESTONES: M1 owner-approved living-world visual vertical slice, M2 core ARPG loop, M3 data-driven content scale, M4 systems depth, M5 polish/release; use Section 40 gates and existing detailed Sections 19, 24, 29–33 together. These are executive reporting gates, not a new numbering system that restarts accepted phases. Verify existing evidence, only reopen genuine gaps, and obtain owner review before advancing the applicable gate. Crownsfall first for LW-GATE, then next zone; independent recovery/QA/tools may run in parallel with disjoint ownership.
DELIVERABLE CONTRACT: Actual reversible source/PR or evidence-backed audit; dated system gap table, prompt and blueprint revision, baseline/changed commit SHAs, files/asset ownership, actual commands and logs, authentic images/GIFs if visually relevant, test failures and unresolved risks, license/cost/access, milestone status, owner decision requests, next executable step and GitHub/Drive handoff. No paid credits, paid API, subscriptions, admin or new restricted access without specific owner approval. Re-read this prompt at each checkpoint, handoff, PR review and completion; do not claim asynchronous work or unavailable tests.
```

## 35. Prompt library maintenance and continual agent referencing

1. At session start, agents read AGENTS.md, CLAUDE.md when appropriate, owner-approved AOTL reference images, all blueprint sections and latest source/task status. Assign a numbered prompt to each role.
2. At EACH milestone, re-read the exact assigned prompt and corresponding blueprint section; compare actual outputs and test results to the required work, record completed/partial/blocked/unverified tasks with source SHA and real evidence.
3. At handoff, include complete prompt ID and canonical text/link, blueprint revision, source commit, edited files, tests, art captures, tool permissions, costs and next dependency. The receiving agent must read instructions again before executing.
4. If requirements evolve, draft a tracked prompt revision with evidence, dependencies, and affected QA checks. Preserve explicit owner rules, obtain approval for canon/permission/paid changes, and sync GitHub and Drive copies. Never silently edit prompt standards.
5. Before declaring a phase complete, independent reviewers must check prompt output against actual Blender/Godot scene, animation screenshots/GIF, full-game test and accepted visual direction. Owner visual approval is distinct from engineering signoff.
6. The 35 numbered prompts cover development Sections 0–33 and one overall coordinator; P-LW-01 and P-AI-01 supplement them. Section 35 governs permanent prompt review. The prior 162-task tracker remains a historical reference for finer tasks; reconcile it against current source and owner direction.

**No prompt grants paid spending or access escalation. Every charge requires explicit owner approval for that exact operation.**
## 36. PROMPT-FIRST SOURCE INSPECTION — mandatory for all developers

**Owner directive:** When asked to check GitHub, Google Drive, Blender, Godot, source files, project progress, or any related AOTL task, agents must **review the appropriate prompt library instructions FIRST**, then continue with the assigned inspection or development work. A vague request to "check GitHub" does not skip this rule.

**Required order:**
1. Read AGENTS.md and CLAUDE.md if Claude; identify the relevant Section 34 copy-paste prompt. For unspecific project-wide work begin with Prompt 34 (Executive coordinator), then select the relevant specialist prompt. Read that prompt in full, its matching blueprint section, the current AOTL art canon and safety rules. Accessing only those instruction files to locate prompts is permitted.
2. Record prompt ID, development objective, exact success outputs, expected tests, applicable source paths, and permitted tools/credit boundaries before routine inspection.
3. **Then inspect** appropriate GitHub branches/issues/PRs, Google Drive files, authorized local Blender/Godot projects, source assets or other resources. Mark unavailable sources honestly; ask owner for new permissions when needed.
4. Continue actual assigned work on a reversible branch or source copy, execute real relevant Blender/Godot tests, produce real screenshots/GIFs where relevant, and document results. Reading a prompt is not completing the underlying task.
5. Revisit the same prompt and matching section at each material checkpoint, change in technical approach, agent handoff, PR review and acceptance decision. If a task crosses subsystems, read the newly relevant specialist prompt too.
6. In progress reports and PR descriptions record: **Prompt ID and title; blueprint/source revision; sources inspected; work performed; actual test/render evidence; blockers/owner permission requests; exact credit approval if applicable; next prompt ID.**

**Preflight template:** "Prompt reviewed: [ID/title]; Blueprint/source SHA: [SHA]; Goal: [goal]; Planned inspected resources: [files/branches]; Required deliverables and tests: [evidence]; Permission/cost status: [zero or owner-approved individual quote]; Next step: [real action]."

**Non-negotiables:** The owner's existing no-unapproved-credit rule and permissions restrictions remain in effect. Agents must not self-authorize a charge or access change. Do not stop after reviewing prompts unless a genuine blocker requires owner action.

## 37. CONTINUATION AND NON-OVERLAP — MANDATORY CROSS-AGENT DEVELOPMENT PROTOCOL

**Owner directive:** Each AOTL developer, including Claude, Codex, subagents and human contributors, must **pick up exactly where previous developers stopped**. Do not restart a completed phase, duplicate work from another development cycle, overwrite an active contributor's changes, or assume a milestone finished without confirming actual source and QA evidence.

### 37.1 Required startup and resumption order
1. **Prompt-first:** Read AGENTS.md, CLAUDE.md if relevant, the assigned Section 34 copy-paste prompt, and its corresponding blueprint development section **before ordinary GitHub/Drive/project inspection** as required by Section 36.
2. **Read prior handoff/state:** Inspect the current authoritative progress/task ledger, last developer handoff, open issues and PRs, relevant worktrees/branches, exact source commit SHAs, asset hashes, tests and blocker reports. If a ledger or handoff does not yet exist, create it from verified evidence; do not invent previous agent results.
3. **Determine actual status:** Classify work as ACCEPTED/INTEGRATED, COMPLETE ON BRANCH (NOT INTEGRATED), IN PROGRESS, BLOCKED, UNVERIFIED, or NOT STARTED. The **next action is the earliest unfinished dependency** in the applicable development phase, not a fresh Phase 0 just because a new agent or chat began.
4. **Check active ownership:** Before beginning, confirm task ID/prompt ID, named owner and reviewer, cycle/revision number, dependencies, currently assigned branch/worktree, files and Blender .blend/GLB assets being edited, and whether another agent holds the task. Reserve a unique task and nonconflicting file scope; coordinate transfers explicitly.
5. **Continue from checkpoint:** Checkout/fetch the exact verified branch/commit; preserve existing assets and partial work. Re-run targeted validation to establish baseline, then implement only unfinished or defected portions. Reuse already accepted tools, rig, animations, classes, scenes and testing instead of recreating them.
6. **Integrate safely:** Create branch-specific commits or PR; do not force-push, merge unreviewed binary asset edits, or edit the same canonical .blend concurrently. Single integrator resolves dependencies and conflicts after actual regression and visual review.
7. **Write next handoff:** Record verified current commit, completed vs remaining work, tests and their environment, screenshots/GIFs, changed paths, task owner/lock status, next prompt and cycle/phase, blockers/access requests, separate paid approvals (or ZERO), and explicit next executable command/step.

### 37.2 Cycle and task ownership rules
- **No overlapping development cycles:** One canonical owner/integrator tracks current phase, loop/pass and revision. Parallel independent subprojects are allowed (e.g., environment kit vs combat tests) but must have **different task IDs and disjoint writable paths**, with shared dependencies frozen or intentionally coordinated. A new agent must not start "Cycle N" again if that cycle is already active or accepted; it must resume the remaining task or take the next unclaimed dependency.
- **Historical goals are not completed passes:** The aspirational 960 phase passes and 1,000 revision passes are roadmap targets, not work claimed completed. Never increment a pass counter without verifiable implemented changes and accepted tests. Avoid redoing visual/animation changes merely to raise a cycle count.
- **Binary asset ownership:** Assign one writer at a time for a canonical .blend, scene, texture atlas, rig and other binary/non-mergeable asset; contributors can work on separate copies/variants and pass reviewed exports to the integrator. Keep an asset ownership ledger, hashes and backup.
- **Task claim is not proof of live execution:** A historical agent claim may be stale if that session ended. Confirm current assignment before takeover; record reason and last checkpoint. If no claim registry is available, check issues/PRs/branches and coordinate with integrator instead of assuming nothing is in progress.
- **Completed work:** Reinspect only to validate dependencies or fix regressions; do not perform an unnecessary full rebuild. Accepted completed phases remain done unless a specific quality defect or owner change reopens them with explicit task and reason.
- **Conflicts:** When two agents modified overlapping paths, STOP automatic merge. Preserve both commits, identify newest accepted base, compare tests and art, nominate the integrator, resolve deliberately, and document chosen source and rejected/superseded variant.

### 37.3 Required living ledger and handoff
Developers shall maintain source-controlled records (or link to the team's already established equivalent):
- docs/AUTONOMOUS_DEVELOPMENT_STATUS.md — current integrated milestone/phase, actual game build SHA, validated features, tests, known blockers, owner approval state and next priority.
- docs/AOTL_AGENT_TASKS.md — one task per ID with prompt ID, cycle/pass, accountable agent, file ownership, branch SHA, status, dependency, reviewer, last verification and next step.
- docs/AOTL_DEV_HANDOFF.md — exact resume point for next developer, pending edits, tool commands/tests and required visual evidence.
- docs/AOTL_ASSET_OWNERSHIP.md — Blender source/.blend, Godot scene, texture/rig/GLB path lock owner, active branch and transfer record. Prefer an existing project tracking system over duplicate ledgers, but retain equivalent fields.

**Minimum task row:** Task ID | Blueprint prompt ID | Phase/cycle/revision | Owner | Reviewer | Status | Dependency | Branch and commit | Writable files/asset locks | Actual tests | Visual evidence | Blockers | Last verified | Next action.

**Minimum handoff:**
- Last verified playable commit / branch / workspace and Godot + Blender version.
- Prompt ID and phase/cycle; accepted, branch-complete and unfinished tasks clearly separated.
- Exact working files and hashes, test commands/results, actual render/GIF links, unresolved bugs.
- Asset/branch ownership or locks and how to transfer them; any uncommitted local files.
- Required permission from owner, per-operation Higgsfield approval status, and next **single concrete** step.
- Documentation sync state between GitHub and Google Drive.

### 37.4 Resume / duplicate-work test before every milestone
Before accepting a newly initiated development cycle, the reviewer must answer:
1. Did the agent read prompt first, then the latest progress/handoff?
2. Is this the newest verified source with all accepted previous work included?
3. Is this exact task unclaimed, genuinely incomplete or reopened with recorded reason?
4. Are changes isolated from other active developers' branches, file paths and binary assets?
5. Does the task advance an unmet acceptance criterion, rather than reproducing past screenshots or tests?
6. Are actual artifacts/tests and the next resumable step recorded for the following agent?

If any answer is **no or unknown**, clarify the handoff/ownership and reconcile source before beginning duplicate implementation. Continue safe independent tasks where possible. Never invent unavailable status.

**Strict guardrails unchanged:** all expanded tool/access permissions require the owner's authorization where needed; **every paid Higgsfield or other credit operation needs its own explicit owner approval before spending**. This section is a protocol for continuity, not permission to access restricted systems or perform background work.


## 38. LIVING WORLD — MANDATORY ENVIRONMENTAL AMBIENCE STANDARD (owner approved 2026-11-29)

### 38.1 Scope and release gate LW-GATE
Every playable environment and scene in all seven acts, including cities, wilderness, dungeons, interiors, arenas, rare dungeons, temporal variants, tutorials and endgame spaces, MUST include purposeful dynamic environmental ambience. A static painting or finished greybox is not a completed zone. Apply the appropriate effects to each scene rather than forcing every effect into every biome. Character selection and other non-playable presentation scenes may use restrained ambience where appropriate. Add LW-GATE to every environment task, zone completion checklist, milestone review and final release gate; retroactively audit accepted zones and reopen missing ambience as a targeted task, not a wholesale rebuild. Preserve approved camera, HUD, gameplay, collision, scene transitions and save identifiers. The following requirements apply in addition to Sections 34, 36 and 37, not in place of them.

### 38.2 Shared Living World architecture
Implement a reusable data-driven Godot 4.6.x LivingWorldController with a zone-scoped ambience profile, stable emitter IDs, scene/era/weather conditions, deterministic seed where useful, spatial bounds, layer/depth/mask, activation radius, intensity, particle budget, audio bus, reduced-motion behavior and cleanup on unload. Use independent visual, audio and interactive channels. Support painted 2.5D zones via local masked water/cloth/light overlays and depth-correct sprites; support real 3D environments with spatial shaders, GPUParticles3D, AnimationPlayer, materials and AudioStreamPlayer3D. Do not warp a whole baked painting or animate static collision. Use wind fields and per-instance phase offsets, not synchronized global oscillation. Pause/scale distant emitters, pool particles, limit overlapping lights and audio voices, avoid allocations per frame, respect occluders and layer ordering. Keep gameplay-authoritative timing separate from cosmetic randomness. No cosmetics may alter navigation, damage, loot, quest gating or save state unless separately specified and tested. Supply low/medium/high ambience quality, reduced-motion and flashing controls, adjustable ambience volume; avoid rapid flashing, intrusive camera shake or obstructed combat telegraphs. Profile representative target hardware at 1080p and document frame-time and memory deltas against the same scene with ambience off; no invented universal performance numbers.

### 38.3 Required scene profile and biome repertoire
For every playable scene identify at least one continuous or intermittent visual motion source, one localized audio bed or intentional silence rationale, and at least one contextual environmental reaction or meaningful environmental event where physically/narratively suitable. Document all applicable effects below and justify omissions. Prefer sparse believable layers with rest intervals to constant spectacle.
Crownsfall: animated waterfall flow with mist/foam, fountain jets and ripples, randomized lantern flame and warm light modulation, banners and market awnings moving in gusts, foliage and drifting leaves, chimney smoke, pigeons, bells and distant rooftop flight, warm windows, rain-wet cobbles/puddles, civilians shopping/sweeping/reading/carrying goods, patrols and quiet conversations. Add positional water, smithing, market, wagon and tavern audio. Pilot waterfalls/fountains and lanterns first without replacing approved plaza.
Whisperwood and other forests: independently phased canopy/branch sway, occasional falling leaves, shifting sun shafts, stream current and water around rocks, tall grass and footsteps reacting to player, butterflies/fireflies, spores, deer/rabbits/squirrels/birds that flee or pause, moving webs, dust and ancient ruin pulses, drifting ground mist, birdsong and rustling branches. Reuse existing forest kit; no unnecessary new art.
Marsh/fen: reeds moving with wind, swamp bubbles, ground fog, frogs/dragonflies, floating debris, branch droplets, water ripples and muffled ambience. Coast/harbor: waves, foam/sea spray, boat rocking, ropes and sails, gulls, lighthouse rotation, tide-pool ripples, creaking piers. Farmland/settlements: wheat/grass waves, cart wheels, windmills where appropriate, animals, cloth, insects, NPC routines. Crypts/cathedrals/caves: candle/torch flicker, drips, dust shafts, cobwebs, rats/bats, chains and inscriptions; respect darkness, safe paths and readable encounters. Mountain/desert/snow/war zones: windborne dust/snow, drifting embers, banners, loose grit, distant thunder or battle, appropriate footsteps and footprint fade. Golden Age: moving celestial mechanisms, waterworks, coherent energy conduits, machinery, public life and luminous infrastructure. Cataclysm: localized ash, fractured light, debris and temporal storms with safe visual readability. Unwritten/Chronicle domains: reverse rainfall, suspended debris, shifting shadows, disappearing footprints, historical figures, reflections of other eras and local architecture flicker.
Interactive details: grass bends around feet, material-aware footstep audio, shallow-water splashes and ripples, leaf scattering, dust on impacts, spell-driven foliage/cloth/candle responses, wildlife reactions, temporary footprints in mud/snow/sand. Cosmetic reactions must be rate-limited, pooled and not mistaken for combat indicators.

### 38.4 Temporal ambience — open creative repertoire and historical echoes
Design varied, location-specific temporal anomalies that express the history, era and instability of each scene. The following examples are non-exhaustive, optional and interchangeable; no single effect, including reverse rainfall, is required in every temporal scene. Developers are encouraged to invent original phenomena, including moments of silence, accelerated decay, repeating gestures, mismatched echoes, suspended water, drifting architectural fragments and localized changes in seasons. Select effects for narrative purpose, visual readability, variety and performance. If reverse rainfall is selected, implement it as a localized Unwritten or chronal disturbance, not global weather by default. Rain droplets visually rise from wet surfaces toward the sky; subtle reversed ripple/collection cues at ground level and a restrained upward audio texture may accompany it. Use a bounded particle volume with positive vertical velocity and controlled spawn/fade, independent of physics and projectile systems. Respect roof/interior masks, occlusion, camera framing, reduced motion, weather transitions and scene unload. For reverse rainfall, provide a normal-rain comparison; for any chosen anomaly, provide a repeatable activation/deactivation test and deterministic capture where practical. Do not reverse the hero, navigation or damage simulation. Early acts use rare, brief, ambiguous disturbances; later acts increase frequency and coherence as the impending catastrophe approaches. Additional motifs: a fountain briefly restored to Golden Age form with faint historical laughter; erased guards patrolling; restored facades; reflections showing the past; backwards clocks; suspended leaves; unowned footprints; fragments of forgotten conversation. Use narrative-approved triggers, avoid premature reveals, respect the canonical Ser Caldrin Vael cathedral scene and distinguish ambient echoes from quest-authoritative Lorecasting. No changes to established story without coordinated narrative review.

### 38.4.1 Seven-act temporal evolution — owner-approved design direction (2026-11-29)
Act I — Curiosity: rare, subtle, ambiguous disturbances; teach observation and basic Lorecasting through safe discoveries. A bell rings without a ringer, a leaf hangs motionless, a reflection briefly differs.
Act II — Unease: increasingly visible local contradictions; teach recognition of temporal anchors and how to investigate unstable spaces. Footprints precede their maker, seasons overlap, echoes repeat.
Act III — Wonder: coherent Golden Age glimpses and functioning historical spaces; teach sustained exploration, comparison of eras and reconstruction of historical evidence.
Act IV — Horror: places briefly relive the Cataclysm; teach safe traversal through unstable histories and distinguish ambient reconstruction from authored quest hazards.
Act V — Impossibility: overlapping erased realities and contradictory physical laws; expand the player's understanding of the Unwritten and the consequences of the Chronicle Engine.
Act VI — Instability: anomalies increasingly intrude into familiar present-day settlements, including revisited Crownsfall; show the approaching catastrophe through environmental storytelling and world-state changes, not exposition alone.
Act VII — Collapse: environments struggle to maintain continuity; culminate in narrative-coherent, readable manifestations of the Chronicle crisis and the player's accumulated understanding.
Use these emotional beats as a progression framework, not fixed quotas or a mandatory list of effects. Individual anomalies are optional, inventive and appropriate to the site. Distinguish ambient phenomena, interactive Lorecasting discoveries and exceptionally rare events; not every anomaly needs a quest, reward or marker. Escalate complexity and narrative meaning, not merely particle density. Preserve accessibility, combat readability, canonical story reveals and save/traversal safety. Avoid spoiling later truths in early acts. Returning locations should reflect campaign state where appropriate; retain deterministic quest logic and regression-test revisits. Include the act's intended emotional beat and temporal discovery level in each relevant scene profile and LW-GATE review. No paid credits authorized.

### 38.4.2 Witness-only environmental storytelling — owner-approved direction (2026-11-29)
Create optional moments that exist solely to be witnessed: no XP, loot, quest objectives, achievements, collectibles, completion counters, notification, mandatory interaction or progression advantage. The experience itself is the reward. Include both ordinary living-world moments and temporal anomalies, ranging from common subtle details to exceptionally rare spectacles. Illustrative, nonbinding examples: forgotten processions, suspended leaves, lost villages reflected in water, ancient fleets on the horizon, celestial alignments, distant historical choirs and briefly inhabited erased streets. Use location-specific and act-appropriate creative designs; preserve narrative reveals and allow players to observe or simply continue walking. Use varied timing, sensible cooldowns, spatial/era conditions and repeatable QA triggers; avoid intrusive presentation, forced camera control, FOMO, or requiring prolonged waiting. Do not convert witness-only events into collection or reward systems. Keep them separate from interactive Lorecasting discoveries and quest-authoritative events. Every environment profile should consider suitable witness-only storytelling, with justified omissions where the scene calls for quiet. Include representative in-engine evidence and lifecycle/accessibility checks in LW-GATE. No paid credits authorized.

### 38.5 Implementation order and ownership
LW-01 shared profile/schema, lifecycle, quality controls and test harness; LW-02 Crownsfall water/fountain masks and animation; LW-03 lanterns and lighting; LW-04 wind, banners, foliage; LW-05 positional audio and surface footsteps; LW-06 particles and reactions; LW-07 civilian/wildlife routines; LW-08 weather/day-night where art supports it; LW-09 varied temporal events (reverse rainfall is optional); LW-10 per-zone profile rollout and QA. Work one zone at a time to its acceptance gate, starting Crownsfall, then follow current canonical campaign registry and integrator ownership. Shared systems may be developed in parallel on disjoint paths. Check latest GitHub/Drive and existing asset kits before implementation; reserve task and avoid duplicating another developer's work. Use free procedural shaders, particles, existing assets and properly licensed or original audio first. Any new paid asset generation requires specific fresh quote and explicit owner approval; if blocked, continue independent free tasks. Record all licenses/provenance. Do not spend credits to remake existing suitable assets.

### 38.6 Scene acceptance checklist (required evidence per scene)
[ ] Profile exists with scene ID, biome/era, effect IDs, placement bounds, applicable requirements and justified omissions.
[ ] Idle scene visibly alive; movement is subtle, varied, coherent with local wind and lighting; no obvious loops/seams or baked-background distortion.
[ ] Player can traverse, interact, fight, read HUD and use Lorecasting normally; no new blockers or fake gameplay hazards.
[ ] Audio fades spatially and respects settings; no abrupt stacking or sound leaks across transitions.
[ ] Effects remain depth-correct behind foreground objects and within intended masks; no clipping or particle bleed through roofs.
[ ] Low/high quality and reduced-motion settings work; test pause, scene exit/re-entry, save/reload and temporal/weather transitions; no leaked nodes/voices/particles.
[ ] Actual Godot run at agreed resolution, representative traversal/combat capture, before/after screenshots and real-engine GIF/video demonstrating motion; performance comparison and exact test commands, commit, hardware, known issues recorded.
[ ] Reviewer confirms visual quality and all applicable tests; no unrun check marked passed. Publish profile, changed source, asset hashes, evidence and next task to GitHub and Google Drive. A zone is not COMPLETE until LW-GATE passes alongside existing acceptance gates.

### 38.7 Copy-paste agent prompt P-LW-01 (mandatory reading before environment work)
You are the AOTL environment/technical-art/audio developer. Read AGENTS.md, blueprint Sections 34, 36, 37 and 38 before ordinary source inspection. Locate the newest verified playable source, current zone registry and accepted art, inspect existing ambience implementation and claim one unowned LW task with disjoint paths. Do not restart completed work or overwrite approved paintings. Build or extend a reusable Godot Living World profile for the assigned playable scene, using biome-specific effects and the scene's era, camera, depth, collision and narrative constraints. Start with Crownsfall waterfall/fountain motion, lantern flicker, banner/foliage wind and localized sound. For chronal zones design varied, restrained, location-specific temporal phenomena as specified in 38.4; invent suitable original effects rather than repeating any one motif. Reverse rainfall is optional. Use free procedural methods and approved existing assets; never spend paid credits without fresh specific owner approval. Add quality and reduced-motion options, culling, deterministic test hooks, lifecycle cleanup and performance evidence. Run the actual game and targeted regression for navigation, combat, save/load and transitions; capture authentic screenshots and GIF/video. Report exact changed files, branch/SHA, tests, failures, visual evidence, credit ledger, reviewer and next unfinished task; publish GitHub and Drive handoff. Do not mark the zone complete until LW-GATE and its original gates pass.

Status: approved production requirement, not evidence of implemented ambience.


## 39. AI DEVELOPMENT RESOURCE ROUTING — model, reasoning effort, subscription and cost policy (2026-11-29)
### 39.1 Feasibility and budget. AOTL can be developed with ChatGPT Plus ($20/month), Claude Pro ($20/month), existing Higgsfield, Godot, Blender and GitHub. The seven-act, 105-zone, eight-base-class ambition is substantial; no subscription guarantees AAA quality, completion time or throughput. Upgrade only if measured agent usage is the bottleneck, not art quality, testing, integration or owner review. US monthly comparison, excluding Higgsfield/tax: both $20 = $40/month ($480/year); one $100 plus one $20 = $120 ($1,440/year); both $100 = $200 ($2,400/year); two $200 tiers if available = $400 ($4,800/year). Claude Max 5x $100 offers 5x Pro per-session capacity, not unlimited; Max 20x $200 has higher limits. ChatGPT Pro $100 offers increased Work/Codex capacity; consult current official plan/usage page rather than assuming a permanent multiplier. ChatGPT agentic features can share an allowance; API usage is distinct, and extra usage, resets, auto-reload, paid credits and subscription changes are NEVER authorized by this document. Recommended optional one-month trial: Claude Max 5x + ChatGPT Plus when Claude handles most implementation; instead consider ChatGPT Pro $100 + Claude Pro when Codex/Work is the bottleneck. Do not upgrade both by default. Owner alone approves each purchase. Keep Higgsfield current; no extra credit spend or rerolls without exact fresh quote and explicit approval.
### 39.2 Team routing. Owner = game director, canon/visual approval and playtest. ChatGPT GPT-6.2 = executive production, creative design, lore, documentation, artwork direction and independent review; medium/high as appropriate. Claude Code = lead gameplay engineering and integration; Sonnet for daily scoped tasks, Opus for complex systems, Haiku for mechanical work; latest available eligible aliases, no automatic paid fallback. Codex = specialist for Blender automation, shaders, tooling, implementation, testing and independent code review; prefer eligible GPT-6.2 Sol if offered, GPT-6/5.6 alternatives when available; higher-capability Astra/Pro only where entitled and appropriate. Higgsfield = approved production art/model work; free tools and existing assets first. ChatGPT images = concept art, not proof of runtime assets. GitHub and Drive = shared verified source/handoff. One integrator, unique task claims, no overlapping work; Sections 36–38 remain mandatory.
### 39.3 Reasoning effort ladder. Low: formatting, file organization, simple rename, minor bug, inventory of files. Medium: routine implementation, quest data, UI wiring, asset integration, straightforward tests. High: substantial gameplay, animation, combat, environmental systems, shaders, AI behavior and verification with edge cases. Very High/Extra High: complex architecture, rig/IK, rendering, integration, stubborn bugs, temporal shaders. Ultra/Maximum: bounded critical redesign, severe technical issue, final audit only; not daily default. Illustrative allocation by task count: 10% low, 35% medium, 40% high, 12% very high, 3% maximum; not measured usage, quota, or token percentages. Newer models may perform best at medium; calibrate against actual accepted output. Effort labels differ per provider/model; speed modes (e.g. Ultrafast) and Claude Ultracode workflow orchestration are not equivalent to thinking levels. Prefer standard speed and bounded single-agent tasks; no paid speed mode.
### 39.4 Task matrix (preferred / initial effort). Godot gameplay: Claude Sonnet/Opus high; Blender scripting: Codex Sol high; rigging/IK: Opus or Codex extra high; animation refinement: Opus/Codex high; combat: Opus high; inventory/UI: Sonnet/Sol medium; environment integration: Sonnet/Sol medium-high; Living World shared systems: Opus/Sol high; temporal anomaly shaders: Opus/Codex extra high; narrative/worldbuilding: GPT-6.2 high; quests: Sonnet medium; concept art: ChatGPT Images (no reasoning selector); production art: Higgsfield only with approved operation or genuinely free route; bug testing: Codex/Sonnet medium-high; final technical review: Opus or eligible Astra extra high. Choose medium when task is routine even within a complex subsystem, and high only when complexity warrants it. Escalate after a reproducible failure or difficult design tradeoff; downgrade for mechanical follow-up. Do not automatically run multiple models on the same task; independent review only after actual deliverable or material risk.
### 39.5 Verified commands and configuration. Before starting, check actual plan/authentication, installed CLI version/help, current model picker, permitted effort levels and any cost warning. Do not silently switch to metered API, auto-top-up, fallback models that cost extra, or modify account-wide settings. ChatGPT/Codex UI: choose available GPT-6.2 or Sol coding model in model menu; choose Medium/High/Extra High as supported. In CLI, use codex --help and interactive /model picker if present; select displayed model ID and effort there. For installed builds that explicitly document model_reasoning_effort and -c, example: codex -m "<verified-model-id>" -c 'model_reasoning_effort="high"'. This is version-dependent, not a guaranteed current model ID or command; do not run an unverified flag. Check help/settings; use picker or request owner selection if not supported. No API key requirement for subscription sign-in. ChatGPT prose instructions cannot themselves change the model or effort.
Claude Code: claude --version; claude --help; /model sonnet then /effort medium for routine work; /model opus then /effort high for engineering; /model opus then /effort xhigh for hard architecture; /model haiku then /effort low for mechanical edits if supported. /model opusplan for Opus planning and Sonnet execution when available. Terminal examples: claude --model sonnet --effort medium; claude --model opus --effort high; claude --model opus --effort xhigh. /effort max only if model supports it and task justifies it. /effort status (supported versions) and /model confirm applied settings; /effort auto resets saved preference where supported. /compact for long same-task context, /clear only after durable handoff before unrelated tasks. Claude Ultracode is orchestration, not maximum reasoning; leave off by default. Subagents may declare model/effort in supported frontmatter (e.g. model: sonnet, effort: medium); confirm installed version and effective inherited overrides. Use only subscription-authenticated sessions; no automatic extra usage. Commands are examples for the operator/authorized harness, not assertions that a chat agent can change its own model. If model/effort unavailable, record actual choice, choose nearest eligible no-extra-cost setting or request owner action.
### 39.6 Resource-efficient operating protocol. Read prompts first, inspect current handoff/ownership and repo status, reserve one task, select lowest adequate model/effort, record baseline SHA and bounded acceptance tests. Use targeted files, deterministic scripts, small diffs and targeted tests before full regression; avoid repeated full-repo scans, giant duplicated context, speculative rewrites and endless rerolls. Before usage runs out, commit safe checkpoint, document exact next command, tests, failures, asset locks and remaining work; hand off only to a genuinely available authorized agent with nonoverlapping scope. If no capacity, stop cleanly rather than buying usage. Track weekly accepted playable slices/zones, usable integrated assets, resolved defects, test results, rework, blocked time, usage consumed where exposed, and actual paid cost. Compare one-month upgrade against baseline; renew only if owner judges accepted output per dollar worthwhile. No claims that agent hours, messages, reasoning tokens or phase counts equal productivity.
### 39.7 Copy-paste agent prompt P-AI-01 — mandatory model and resource preflight.
You are an AOTL developer. FIRST read AGENTS.md, CLAUDE.md if applicable, Section 34 assigned prompt and Sections 36–39 before ordinary source inspection. Identify task ID, owner, reviewer, complexity, dependencies and writable scope. Use §39.4 to choose preferred eligible model and minimum adequate effort; record requested and actual model/effort, account plan and verified available capacity if displayed. Apply model/effort using supported UI or CLI commands only when you control the harness; otherwise tell the operator what to select. Never claim to switch models by prose alone. Do not purchase, enable auto-reload, use metered API, reset limits for a fee or spend Higgsfield credits without precise explicit owner approval. Inspect current checkpoint, continue first unowned incomplete dependency, run real tests, preserve accepted work, escalate reasoning only for documented difficult issues, and downgrade after resolution. Publish actual changes, evidence, next resumable command and usage/cost state to GitHub/Drive. For environments enforce §38 LW-GATE and witness-only storytelling; Crownsfall remains first unless verified integrator changes priority. No overlapping development cycles.
### 39.8 Reference links (verify availability at session start; checked 2026-11-29): https://help.openai.com/en/articles/9793128-about-chatgpt-pro-tiers ; https://help.openai.com/en/articles/20001625-understanding-chatgpt-and-codex-usage-limits ; https://help.openai.com/en/articles/11369540-using-codex-with-your-chatgpt-plan ; https://developers.openai.com/codex/cli/reference ; https://support.claude.com/en/articles/11049762-choose-a-claude-plan ; https://support.claude.com/en/articles/11049741-what-is-the-max-plan ; https://code.claude.com/docs/en/model-config ; https://support.claude.com/en/articles/11145838-use-claude-code-with-your-pro-max-or-ultra-plan . Plan features, model IDs and flags can change; do not hardcode an obsolete or inaccessible model. Status: production guidance only, no subscription change or spend authorized.


## 40. EXECUTIVE BASELINE RECOVERY, SYSTEM AUDIT AND MILESTONE GATES (v2.2; owner approved 2026-11-29)

### 40.1 Purpose and precedence
This section consolidates the owner's executive directive into Prompt 34 and adds operational details to the existing blueprint, not a competing plan. Sections 19, 24, 29–33 and 36–39 still govern; M1–M5 are reporting/acceptance gates mapped to existing verified work, not reasons to restart earlier phases. Protect the approved AOTL camera, UI, player-selected names, art, fully articulated 3D actors, save IDs, five actives, talent/specialization-based skill enhancements (no skill gems), and established narrative. Scope proposals (crafting/endgame depth, expansion content, etc.) require normal ADR/owner decisions. Preserve prior accepted work and use the actual verified source, not branch names or prior AI claims.

### 40.2 Baseline recovery and Git LFS preflight
First read instructions and relevant prompts, then inspect latest handoffs, task ownership, issues #84, #59 and #3, PR #85 and any newer relevant fixes or blockers. Treat issue bodies as historical snapshots until compared against current source/comments. Record current main and gameplay candidate SHAs, owner-approved fallback SHA/archive hash, open PR scopes, dependency and integration order. Do not assume main is the newest playable game. Never auto-merge unreviewed parallel branches.
On a clean authorized clone/worktree (or use a separate clone if current worktree is dirty), run: git status --short; git rev-parse HEAD; git lfs version; git lfs ls-files; git lfs pull; git lfs fsck; git status --short. Verify expected project.godot, source assets and binary hashes; verify LFS pointers are hydrated before imports. Record commands, exit codes and logs; do not reset, clean, force-push, fetch unauthorized content or incur paid LFS overages. If LFS unavailable or paid quota is exhausted, stop that path and request the exact access/cost approval or use an authorized verified archive. Do not claim LFS pull from connector-only access.
Issue #59 recovery lane: locate the authentic owner-approved Phase 11 Upper Citadel playable project on authorized Windows/local/Drive sources; confirm exact scene, NavigationRegion2D, entrance/exit, F4/F8/F10 controls, save schema and painted assets against owner-approved evidence. Phase 9/10 identical SHAs are not evidence of Phase 11. Run existing tools/phase18_citadel_recovery_audit.py, tools/phase18_citadel_immutable_backup.py and tools/phase18_stage_citadel_candidate.py only after inspecting their actual --help and paths on the chosen branch; write audit outside the original project, create immutable independent backup with archive integrity and SHA-256 verification, then dry-run candidate staging with the expected GLB checksum from #59. Keep 3D candidate inactive until genuine navigation, stair contacts, round-trip, fallback controls, HUD/save and 1080p/1440p visual tests pass and owner approves. Never substitute Phase 08, guess coordinates or modify canonical Citadel scenes before recovery. Independent current Crownsfall/Living World or audit work may proceed with verified disjoint paths; this blocker is not a global development freeze.

### 40.3 Repeatable test and launch protocol
Record platform, hardware, Godot/Blender versions, exact checkout, project path, time and test harness version. Discover existing test entrypoints, CI and expected fixtures from project documentation; reuse rather than invent duplicate suites. Example only, confirm actual flags and paths first: godot --version; godot --headless --path "<verified-project-directory>" --editor --import --quit; godot --headless --path "<verified-project-directory>" --script "res://tests/<verified-test-script>.gd"; godot --path "<verified-project-directory>". On Windows use the installed executable path (console build when required), save stdout/stderr/exit code to evidence outside the canonical project, isolate test user data/save fixtures, and run existing full suite plus targeted regressions. A zero exit code alone is not sufficient: inspect assertions, skipped tests, errors, warnings and coverage. Launch actual game, exercise movement/dodge/combat, UI, save/reload, zone traversal and applicable ambience; capture real screenshots and actual animation/gameplay GIFs or videos with commit, resolution and scene IDs. Compare accepted reference and current capture; no AI-generated stand-ins. Headless QA does not establish visual approval or Windows export acceptance. If engine/tool/local checkout unavailable, mark NOT RUN with reason and exact next command, request minimum necessary access, continue safe static audits or independent code work. Historical test reports remain labeled historical with their exact source SHA where known.

### 40.4 Dated audit and evidence contract
Write docs/status/YYYY-MM-DD.md for the current date (if a report exists, add a nonconflicting timestamped checkpoint or append with ownership coordination). Store/link actual logs, screenshots and GIFs with hashes; keep large binaries in authorized Drive archives when appropriate; link them from GitHub. Each row: subsystem | status (DONE/PARTIAL/MISSING/UNVERIFIED) | source evidence (path/SHA) | test command/result (PASS/FAIL/NOT RUN) | owner acceptance (accepted/pending/not applicable) | blocker | next task ID/owner. DONE means the scoped requirement is implemented and verified against its acceptance criteria; do not mark an entire subsystem DONE from one passing test. MISSING requires evidence of absence in the inspected scope, not merely unavailable access. Unknown is UNVERIFIED. Distinguish branch-complete from integrated, actual fresh tests from historical reported tests, and owner visual signoff from engineering signoff.
Audit at minimum: movement/dodge/input/camera; combat/hit timing; skills/resources and talent-based enhancements (no gems); passive/talent trees/class progression/specialization; itemization/affixes/rarity/crafting scope; inventory/stash/vendors/equipment footprints; enemy AI/packs/bosses; loot/reward/economy; zones/hand-authored or modular maps, navigation/streaming and rare dungeons; quests/NPC/dialogue/Lorecasting; HUD/UI/accessibility; audio/VFX/Living World and witness-only anomalies; saves/versioning/migrations; settings/input remapping; performance/observability; Windows export/install/recovery. Also include character rig/animation, asset provenance, test coverage and known technical debt. Audit actual class count against eight approved base classes; zone registry count is not proof of playable or finished zones. Keep each status scoped to the baseline SHA, not to hypothetical future features.
Minimum report header: date/time, prompt ID, blueprint version, actual model/effort or not exposed, task owner/reviewer, accessible sources, exact baseline SHA, LFS/engine status, cost (actual paid spend), active issues/PRs and locks. Report next executable command and expected evidence. Attach a release/blocker decision log; update existing task ledger rather than creating competing trackers.

### 40.5 Executive milestone crosswalk (M1–M5)
M1 Visual vertical slice (existing visual/pilot gates, §§3–7,25–27,38): one accepted ToS-inspired AOTL painterly quarter-view zone (Crownsfall), real articulated Blender character with locomotion/dodge/combat animation exported into Godot, approved HUD, readable occlusion, functional traversal and LW-GATE. Actual reference-versus-engine captures, performance, movement/animation/contact tests and owner visual review. Do not invalidate a previously accepted zone wholesale; reopen only missing criteria such as ambience. Citadel #59 remains separately gated.
M2 Core ARPG loop (§§8–14,16,18): playable skill/resource loop, enemy packs, loot/affixes/equipment, progression, death/respawn, save/reload, and existing UI. Real end-to-end regression, no duplicated rewards or blocked progression; owner review.
M3 Content scale (§§5,9,12,29–33,38): more accepted zones, enemy families, bosses, quests and items using canonical registries and data contracts. Add zones incrementally and prove transitions, authored composition, distinctive atmosphere, quest dependencies and LW-GATE per scene. Registry/framework generation is not finished content; don't batch-mark 105 zones complete. Owner review of representative and release-critical content.
M4 Systems depth (§§10–11,16,29–31): approved talent/class progression, crafting/stash, difficulty and map/endgame systems as scoped by owner; no automatic addition of skill gems or unapproved PoE mechanics. Test economy, edge cases, balance, migrations and endgame loop against chosen launch scope. Owner review.
M5 Polish/release (§§13–18,24,30–33,38): sound, settings, accessibility, balance, performance, reproducible Windows export/install, full-game journey, clean-machine test, human playtest pack, provenance and rollback. Release candidate requires actual test results and owner signoff; no claim of AAA quality from passing headless tests.
Every gate ends in immutable/reversible source checkpoint, audit update, real captures when applicable, known defect list, reviewer decision, exact next task and owner review. Gates may overlap only on independent tasks with explicit ownership; no automatic approval or broad rewrite.

### 40.6 Executive priority and permission escalation
Continue earliest unowned incomplete dependency after verifying current source. Prioritize hard blockers affecting accepted baseline, save loss, progression or build failure before optional polish; coordinate open fixes with their existing owner. Use §39 resource routing: medium for mechanical audits, high for complex reconciliation, extra high only for hard architecture; record actual setting if exposed. Ask owner for precise local project read-only access or verified archive, installed engine path, branch permission, or licensed asset approval as needed, including scope, cost, risk and safe alternatives. Do not request broad admin rights when read-only access is sufficient. No paid generation, LFS overage, subscription, usage reset, metered API or other purchase without exact explicit authorization. Do not claim background work. Complete safe independent work when one lane is blocked.

### 40.7 Reusable checkpoint template (copy into dated status report)
Prompt / blueprint revision:
Task / phase / milestone / owner / reviewer:
Baseline source branch+SHA / accepted fallback / LFS hydration:
Workspace and tool versions / actual model and effort:
Changed files / asset ownership / commit or PR:
System gap table / actual tests and exit codes / failures / NOT RUN:
Genuine screenshots/GIFs and hashes / owner visual acceptance:
Permissions, licenses, risks and actual paid cost:
Dependencies / next single executable command and expected evidence:
GitHub + Drive handoff links / integrator decision:
Status: owner-approved specification; not a claim of gameplay implementation, fresh tests, recovered Citadel or completed milestones.
