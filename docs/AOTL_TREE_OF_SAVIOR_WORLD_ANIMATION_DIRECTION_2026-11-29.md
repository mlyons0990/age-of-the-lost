# AGE OF THE LOST — PROJECT-WIDE DESIGN DIRECTION
**Date:** 2026-11-29  
**Audience:** All AOTL developers, technical artists, animators, environment designers, Codex agents, and QA  
**Status:** Owner-directed future design target; prototype before broad migration

## Executive direction

Age of the Lost (AOTL) should increasingly adopt the **world-zone presentation, explorable map composition, and expressive animation language of Tree of Savior (TOS)**, understood as a modern evolution of the appeal of Ragnarok Online. This is an *inspiration target*, not an instruction to remake TOS or abandon AOTL's approved visual direction.

The intended combination is:

**Tree of Savior-inspired painterly 2.5D zone presentation and lively readable animation + AOTL's approved painterly-anime characters, Crownsfall identity, and ornate UI + responsive action RPG gameplay comparable in feel to Hades/modern ARPGs.**

This is a **presentation and content-authoring evolution**, not an authorization for a full gameplay or engine rewrite.

## What “2.5D” means for AOTL

- Use a consistently composed **quarter-view/elevated isometric or dimetric 3D camera**; test orthographic and long-focal perspectives at realistic gameplay zoom. Fine-tune pitch, scale, and occlusion in-engine against the approved AOTL screenshots rather than copying a fixed TOS angle.
- Preserve actual **Godot 3D environment geometry** and **fully articulated, skinned Blender 3D characters**. TOS is known for a hybrid sprite/3D presentation; AOTL need not adopt that exact implementation to capture the feeling.
- Favor painterly/illustrative materials, readable shapes, layered vegetation, curved paths, natural height changes, soft lighting, and carefully composed foreground/background depth.
- Allow 2D impostors or decals selectively for vegetation, wisps, decorative effects, and distant scenery, but never replace the principal player characters with flat cutouts or sprite-only rigs.

## World-zone design principles inspired by Tree of Savior

1. **Beautiful distinct zones.** Each zone should look like an explorable painting with its own palette, landmark, terrain forms, foliage, and atmospheric identity—not a generic repeated tile field.
2. **Compact but rich exploration.** Use winding roads, natural clearings, rivers/bridges, steps, ruins, branching side routes, secrets, NPC encounters, and rewarding off-path discoveries.
3. **Interconnected geography.** Design a zone graph that can connect Crownsfall to forests, fields, ruins, settlements, and dungeons by walkable boundaries/portals, with sensible transitions or streaming. Preserve player orientation across transitions.
4. **Vertical illusion and depth.** Use multi-height walkable terrain, elevated architecture, and foreground occlusion fades where necessary; preserve clear pathfinding, combat collision, and target readability.
5. **Dense hand-authored composition.** Favor scene-specific art direction and modular, reusable production kits over empty procedural expanses or random prop scattering.
6. **Existing AOTL lore stays intact.** Lorecasting reveals, the Chronicle Engine, forgotten histories, the Unwritten, and rare-spawning dungeons remain part of the world-design identity.

## Character motion and animation principles inspired by Tree of Savior

- Preserve the existing real Blender rigs, equipment attachment systems, foot IK, skin deformation, and Godot combat controllers.
- Make idles expressive but restrained: breathing, weight shifts, small gear and cloth motion, readable silhouettes.
- Give locomotion crisp starts, turns, transitions, stops and diagonals that remain fluid across 360-degree 3D orientation; avoid foot sliding and knee/hip popping.
- Make each attack legible through **anticipation → contact → follow-through → recovery**, meaningful weight transfer, varied poses, and distinct sword/staff/spell silhouettes.
- Integrate animation with weapon alignment, hit registration, motion timing, cancel windows, telegraphs, dodge invulnerability when appropriate, and player control response. Combat should remain **action-oriented**, not converted to an MMORPG tab-target or fixed-skill-lock experience.
- Review genuine Blender/Godot multi-angle renders, contact sheets, and real GIF clips; quantify foot drift and intersections, independently check visual artifacts. Preserve approved prior animation candidates.

## Things that must NOT change without a separate owner decision

- AOTL's **approved character designs and more realistic anime proportions** (do not make the cast chibi to imitate TOS).
- AOTL's established **Crownsfall environment identity**, blue-and-gold details, and painterly fantasy visual targets.
- The **ornate black/gold HUD, inventory paper-doll, red health globe, blue mana globe, five-skill bar, minimap and established UI arrangement**.
- Existing ARPG class design, five active skills, talents, equipment, resources, player-selected names, and responsive movement/combat.
- The full **3D rig-and-animation architecture** and protected stable builds.
- Copyright: do **not** copy TOS maps, meshes, character art, sprites, sound, textures, exact animations or proprietary game assets. Create AOTL-original implementations informed by high-level style and gameplay observation.

## Required implementation order (safe and reversible)

**Pass 0 — Baseline:** Inspect the Windows Desktop AOTL folder, GitHub project, Google Drive project files, current playable Godot scenes, approved screenshots, and Blender sources. Preserve original work and select a verified base. Do not assume historical R50–R52 is the latest state.

**Pass 1 — Camera/art-direction study:** On a feature branch, produce 2–3 actual in-engine quarter-view comparisons from a single Crownsfall scene. Test camera pitch, projection, zoom, foliage occlusion, lighting, contrast and character scale. Keep the approved HUD visible.

**Pass 2 — One hand-authored field:** Create a small painterly forest/road field connected conceptually to Crownsfall. Include a distinctive landmark, branching paths, layered plants, cliffs/steps, props, monsters and a readable exit. Reuse existing/appropriately licensed assets and create new material/geometry locally where possible.

**Pass 3 — Zone connection:** Implement a playable entry and exit between Crownsfall and that field, then a test ruin/dungeon entrance. Use zone metadata, spawn/transition points, saved state, camera continuity and loading/streaming as appropriate. Preserve rare dungeon discovery rather than making all dungeons permanent static portals.

**Pass 4 — Animation exemplar:** Apply the more expressive readable motion treatment to the actual existing Warrior with idle, walk/run/turn, dodge, and one attack. Preserve grounded IK, equipment, real 3D geometry, actual combat hitboxes and responsiveness.

**Pass 5 — Integrate and validate:** Test navigation, foliage occlusion, hit detection, enemy visibility, loading and performance, gamepad/mouse controls, UI placement, regression stability, and genuine screenshot/GIF reference comparisons. If results are good, plan incremental zone/world roll-out rather than rewriting all scenes at once.

## Acceptance evidence

For each pass deliver editable Godot/Blender sources, a playable test scene when relevant, real game captures/GIFs (not generated substitutes), an AOTL-versus-target visual comparison, QA findings, and a reversible Git commit or draft PR. Track unresolved discrepancies honestly.

**Use Tree of Savior as a presentation benchmark, not as the target license, visual clone, or new game mechanics.** The final game must still be immediately recognizable as Age of the Lost.

## Cost and autonomy rule — mandatory

All developers and AI agents may work autonomously on reversible, local and free development tasks. **NEVER spend Higgsfield credits or incur any other paid AI generation charge without explicit owner approval of the precise operation and current quoted cost.** Approval of a project phase or allocation is NOT approval for individual charges or re-rolls. Continue unpaid independent tasks while awaiting a paid-operation decision.

## Design research references

- Tree of Savior official developer interview: https://treeofsavior.com/page/news/view.php?n=337
- Tree of Savior on Steam (visual examples): https://store.steampowered.com/app/372000/Tree_of_Savior_English_Ver/
- AOTL source repository: https://github.com/mlyons0990/age-of-the-lost

**All AOTL contributors: read this notice before deciding on future world-zone, camera, environment or animation changes.**
