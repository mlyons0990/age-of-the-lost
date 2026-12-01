# AOTL playable hero model handoff

## Scope and baseline

This pass polishes Act 1's zone audio and makes the active Warrior and Mage rigs respect inventory equipment. It preserves the painterly anime styling, blue-and-gold Crownsfall palette, existing camera and class silhouettes. The Warrior reads through plate, cape, sword and shield. The Mage reads through layered robes and the tall crystal staff. The current playable assets remain the baseline for art and deformation work. This is a production candidate for integration review.

This work follows the production blueprint v2.2 Prompts 06, 07 and 18, §§6–7 and §18, the class bible, and the approved camera reference. Treat the owner gameplay-scale visual review as a release gate. The adjacent procedural loot and class UI branches are separate work.

- Gameplay baseline commit `1a0ec51db55b8863d400a5f3065852ec6879eb00` on `art/higgsfield-phase1-heroes-2026-11-20`.
- Warrior source `art/higgsfield_2026-11/pilot/knight_pilot_armed_source.blend` (Git blob `fc3ed6352322e1a90c51d074c72869380f158e35`). Runtime GLB `game/crownsfall_lootslice/models/higgsfield_pilot/knight_pilot_armed.glb` (LFS SHA-256 `8e2e2bbdb9ded63ba0c0a59559420abb303bbb8fa1fe8075789ef1a23096fcc6`).
- Mage source `art/higgsfield_2026-11/mage/mage_pilot_armed_source.blend` (Git blob `a43afa7f51ab4041ba2bdae8154b14c92eb46aa2`). Runtime GLB `game/crownsfall_lootslice/models/higgsfield_mage/mage_pilot_armed.glb` (LFS SHA-256 `7e983469cfa8e92343a9235fbe460bb89ee189ef558ea343ae9fcc760e46af66`).

Blender 4.3.2 opened both runtime exports and the local checksums match Git LFS. Source .blend references were verified in the Git tree. The checksum-verified Warrior source has a Blender 5.2 file header. The installed Blender 4.3.2 rejected that source, while the runtime GLB reads correctly. Re-export and source-level deformation editing require the compatible Blender version.

## This pass

The equipment controller owns visibility for recognized skinned weapons and offhands. Inventory sets eligibility. A replacement suppresses the baked prop while attached. The removed attachment hides immediately and a baked prop can return only when inventory still has an equipped item. The Mage main hand attaches to `MAGE_Staff_Grip`, which follows the right palm. The Mage tome and Warrior shield resolve through the left hand. The Warrior sword uses the right hand. Original visibility remains authoritative for meshes that ship hidden. Rarity and armor material styling continue through the existing ItemVisual pipeline. These changes use existing gear data and need no save migration.

Act 1 music and ambience now use equal-power crossfades. Travel between unrelated loops previously allowed a drop in both layers as their gains crossed. The separate music, ambience, combat effects and master settings still control their respective buses.

## Evidence

- Godot 4.6.3 ran 36/36 equipment checks headless on the standalone PR code and 36/36 in rendered Crownsfall on the combined review build. The new fixture boots the actual game scene with isolated user data. It checks starter props, real inventory unequip and re-equip, Mage staff and tome socket binding, replacing both hand props, and restoring only eligible baked meshes.
- Existing pilot checks passed 29/29 for the Warrior and 83/83 for the Mage. The Warrior tested the standard roll, actual sword sweep, locomotion speed calibration, feet and gameplay size. The Mage tested foot IK, grip and toe constraints, four separate cast clips, release timing, damage and cooldown. The existing equipment socket fixture passed 12/12.
- Real Godot screenshots show Crownsfall with the starter gear and empty main hand for both classes. The separate neutral-light idle capture shows front, side, back and three-quarter views of the actual armed GLBs, including the Mage test tome in the staged model. The tome is absent in the Mage's starter loadout. A 24-frame side-by-side GIF shows the actual controller playing Warrior Slash and Mage Bolt in the rig lab.
- Act 1 audio passed 73/73 checks in the integrated review, including both layers at 1.000 combined relative power during tested travel. Opening checks passed 15/15. Assisted campaign regression with enemy physics enabled passed 322/322 on the combined recovery, navigation and Living World review build, with one ObjectDB shutdown warning. A full manual playthrough and target hardware signoff remain open.

## Blueprint coverage and next production gates

| Area | Evidence in this pass | Remaining work and exit condition |
| --- | --- | --- |
| §6.1, 6.11 · Canonical source and export | Runtime hashes checked, source paths pinned. Both GLBs open in Blender 4.3.2 and Godot 4.6.3. | Pin the chosen source export and document the bind pose, units, forward/up basis, root pivot, joint naming and skin/export settings. Re-export with the team Blender version and verify clean import, animation names and the existing save fixture. |
| §6.2, 6.9, 6.12 · Silhouettes and class canon | Four-angle Godot idle renders plus the live Crownsfall camera. Warrior plate and cape and Mage robe and staff read separately. | Review the head/face, hand pose, cloth profile and gear silhouettes against the approved front/side/back art at gameplay scale. Keep the approved Mage robes and staff motif. Record art review for each release class separately. |
| §6.3–6.4 · Topology, UVs and materials | Warrior export has 63,647 triangles across 10 imported mesh objects. Mage has 62,631 across 4, including props. Both bodies have UVs. | Check mesh flow at elbows, knees, shoulders and hips. Keep rigid plate separate where it must resist bending. Prioritize forearm and shoulder clearance, then inspect UV seams and roughness under daylight, torchlight and spell light. Validate LOD by retained silhouette and target hardware performance. |
| §6.5–6.6 · Articulation and deformation | Baseline Warrior has 24 bones. Mage has 25 with a separate staff grip. Both animate pelvis, spine and limb joints. | Author and verify finger/grip controls where the weapon meets the hand. Cape, robe and fingers lack independent bones in these exports. Choose the smallest compatible rig extension that preserves retargeting. Check normalized weights, hard plate clearances and cloth overlap during slash, block, roll, sprint, kneel and cast. |
| §6.7–6.8 · Equipment and anchors | Four main/offhand bindings validated across the two classes. Existing attachments take precedence over baked props. | Author calibrated helm, back/cape and projectile/FX anchors. Hook approved replacement mesh variants to inventory, including light/base and armored sets, then test collision, grounded motion, prop alignment and visibility in idle, run, slash and cast. Test an older save and inventory-full failure on the final integration branch. |
| §7.1–7.8 · Clip contracts and gameplay states | Locomotion, roll timing, Warrior slash/contact, four Mage cast release phases, and cooldowns tested on the existing runtime. | Record each released clip's blends, stamina/mana, cancel window, speed, foot contacts, hit and FX/SFX events and start/end pose. Finish hit, stagger and interaction states, stopping, turning and diagonal transitions. Test retargets and directional blending at normal and stressed frame rates. |
| §7.9–7.12, §18 · Deformation and release QA | Fixed-camera stills, live scene screenshots, a real Slash/Bolt rig-lab GIF and test logs. Measured gates cover Mage toe height and staff drift and Warrior sweep contact and stride. | Record live GIFs and close crops of contact, hands, elbows, head and cloth through transitions. Measure planted foot drift, hyperextension, loop closure, cape intersections and gear clearance. Run 30/60/120 FPS input/cancel/respawn tests and profile peak encounter load. Archive owner-approved clip and art review decisions. |
| §6.10 · Enemy rigs | Separate from this playable hero patch. | Track humanoid/revenant, brute, quadruped and wraith skeleton families independently. Approve each family and its gait before applying shared animation. |

The first art task should use the pinned Warrior and Mage source scenes to address palm-to-prop grip and shoulder/cloth clearance on the existing silhouettes. The same neutral framing plus the Crownsfall camera makes it possible to compare pose and material changes directly. Start with idle, carry/run, Warrior slash and Mage cast, then extend to roll and hit reaction. Keep the working pilot exports as rollback while collecting motion evidence.

## Reproduce

From `game/crownsfall_lootslice`, prepare imported assets and use a disposable Godot user data directory for the fixtures.

```bash
godot --headless --path . --script res://tests/verify_hero_equipment_visibility.gd
godot --headless --path . --script res://tests/verify_pilot_knight_lab.gd
godot --headless --path . --script res://tests/verify_pilot_mage.gd
godot --path . --script res://tests/capture_hero_model_turnarounds.gd -- --out=/tmp/aotl-turnarounds
godot --path . --script res://tests/capture_hero_model_motion.gd -- --out=/tmp/aotl-motion
```

The gameplay equipment fixture also accepts `--screenshots=<existing absolute directory>` when run with a display. The tests change saves, so use isolated user data on every run.

## Hand grip and prop alignment

**Baseline.** PR #94 at `997373e7356a4a5b5a2b56aede55ec70af3c3fae`. Blueprint v2.2 Prompts 06 and 07, §§6–7. This pass applies to the pinned Warrior and Mage exports in this handoff.

The equipped main hand now uses a localized glove curl in the existing mesh. Unarmed hands restore the imported shape, and a replacement prop keeps the carry pose active. The correction affects 450 Warrior vertices and 534 Mage vertices, with maximum movements of 5.8 cm and 6.9 cm. The test verifies triangle order, UVs, skin joints and imported LOD buffers. Materials, arm motion, clip timing and the authored model binaries are preserved.

- **Warrior.** Seat the sword handle lower in the palm. Derive its sweep points from the corrected guard and tip. Equipment state suppresses the original sword sample when the sword is hidden.
- **Mage.** Place the staff grip farther down the right hand while retaining the animated shaft orientation. Bring the tome down and toward the left palm.
- **Both.** Replacement props and local offsets use metres even on the centimetre-scale skeletons. The tests mount a replacement with a 20 cm offset and check world-space scale and distance.

Godot 4.6.3 passed 24 grip checks, 29 Warrior checks, 83 Mage checks, 12 socket checks, 24 sweep checks, and 36 real-game inventory checks. The visual evidence uses the named Idle clip and the actual GLBs under matched lighting and camera framing. Automated motion coverage includes Warrior Slash, roll and the four Mage casts.

The carry shape is a pose correction for this rig pair. Independent finger and thumb articulation, left-hand shield hold detail, and source-level shoulder and cloth work remain open. Compare grip clearance across replacement variants and extreme motion in the compatible Blender version before visual signoff. No paid tools or new licensed assets were used.

Run from `game/crownsfall_lootslice` with isolated Godot user data.

```bash
godot --headless --path . --script res://tests/verify_pilot_hand_grips.gd
godot --path . --script res://tests/capture_pilot_hand_grips.gd -- --out=/tmp/aotl-grip-original --original
godot --path . --script res://tests/capture_pilot_hand_grips.gd -- --out=/tmp/aotl-grip-corrected
```

## Shared body and equipment artwork

The owner direction is one 3D body and rig across the playable classes. Class identity comes from artwork aligned to the shared body UVs. Equipping different gear may change its chest armor, helmet, main hand or offhand. Leg gear, boots, gloves, rings, amulets and belts affect inventory and stats only. This direction supersedes the older requirement to use separate Warrior and Mage body meshes.

### Runtime contract

- `ClassData.outfit` is an optional `ItemVisual` for the class base atlas or palette. The shared body retains its mesh, skin, skeleton and clips. Gear can supply a new atlas or palette for the chest using the same UV layout. Removing armor restores the class outfit. The compatibility fallback uses the imported GLB texture and the existing rarity visuals.
- `ClassData.gear_appearances` maps stable unique IDs, base IDs where available, or legacy item families to an `ItemVisual`. The resolved resource must match the destination slot. Legacy families still resolve after save/load, including hood → helmet, robe → armor, staff/wand → main hand and focus → offhand. No save migration is required. Import paths and transforms come from authored resources.
- `ItemVisual.model` is an optional standalone Node3D scene at one of the four standard sockets. Headgear and rigid chest shells use +Y up and +Z forward in the common body bind pose. Their origins are the Head and Chest/Spine pivots. Main/offhand pieces use the class-compatible grip frames. Local offsets and art scene dimensions are in metres. The composer compensates for existing centimetre-scale rigs.
- A mounted item replaces stock props only in its own slot. Repeat stat refreshes reuse the current node. Removing gear hides the retired model immediately. Temporary rig-lab attachments can cover the inventory model and return it intact on removal.
- Initial in-game examples are the Sallet, Scholar Hood and a shorter Mage wand made from the existing staff artwork. Existing chest tiers remain visible and the shield/tome retain their legacy fallback. These are the first item mappings. Further items need their own authored mappings and review.
- The QA fixture applies different class appearance profiles to one model and verifies that its body geometry and skeleton are reused. The production class selections still load their previous body assets. Their painted atlases use different UVs and their motion libraries depend on the existing rigs.

### Verification

Godot 4.6.3 passed 28 appearance checks on one body and skeleton across four current class profiles, 48 inventory checks in the actual Warrior and Mage game scene and 87 existing player skeleton checks. The inventory test equipped and removed headgear on both classes and swapped staff → wand → staff on Mage. The grip, socket, Warrior and Mage motion and sweep fixtures also passed. See the [Godot gear comparison](https://drive.google.com/file/d/1kaC3L4vaIf26fi5VhdEfg4QsIp4J9va3/view) for the rendered samples on the current production bodies.

### Next source milestone

Pin a neutral shared body with detachable gear and a stable UV layout before changing the default class model paths. Paint each class outfit against that layout and author chest variants over it. A deforming robe or loose coat needs skinning to the shared skeleton. The rigid chest mount is for fitted pieces. Retarget and verify the existing Mage, Rogue and Cleric combat moves on the common rig alongside Warrior Slash. Refit the headgear samples, test hair clearance and inspect the outfits in the approved Crownsfall camera and at close range. Ship the default switch only after gear changes, casts, foot contact and representative older saves pass.

### Reproduce

Run with a disposable Godot user data directory from `game/crownsfall_lootslice`.

```bash
godot --headless --path . --script res://tests/verify_shared_hero_appearance.gd
godot --headless --path . --script res://tests/verify_hero_equipment_visibility.gd
godot --path . --script res://tests/capture_hero_appearance.gd -- --out=/tmp/aotl-appearances
```

Asset generator `tools/build_pilot_headgear.gd` creates the two original headgear meshes as native Godot scenes. The wand reuses the project-owned Mage artwork. No paid generation or external art dependencies.

## Neutral shared body v1

The first editable shared-body candidate retains the approved Warrior face, gloves, rig and reference motion. Newly modeled neutral clothing replaces the old class armor. The body has one material surface and one UV layout. Helmet, chest plate, cloak, weapon and offhand meshes are absent from the base. [Editable assets and Godot review](https://github.com/mlyons0990/age-of-the-lost-art/pull/1)

The runtime donor is SHA-256 8e2e2bbdb9ded63ba0c0a59559420abb303bbb8fa1fe8075789ef1a23096fcc6. The v1 GLB is b4686b776e4ae6b718069fb6b971a094c3e29517bb43c1b55fcefe9d255f7bf2.

### UV and rig contract

- Preserve the packed lower-left face and glove islands. The atlas contains the retained donor texels plus mip padding. The upper-left quadrant is spare.
- Paint class body art using the torso, sleeve, leg and base shoe charts on the right. Equipped leg gear, boots, gloves, rings, amulets and belts remain stats-only. Body armor, helmet, main hand and offhand continue to use the four-slot appearance contract.
- Author chest textures on the common UVs or skin a deforming torso overlay to the common armature. Check joints and equipment in motion before enabling any new chest variants by default.
- The v1 preserves 24 named joints and the inherited 0.01 skeleton scale. Blender is Z-up with −Y forward. Godot is Y-up with +Z forward. Item scene offsets remain in metres. The Blender file contains editable reference actions. The generator copies the runtime GLB's exact reference sampler bytes and bind transforms by joint name.

### Verification

Blender 4.3.2 reopened the source with 4,826 vertices, 4,981 faces, 1,480 quads, one material and a packed 1024 × 1024 atlas. All vertices have weights, with up to four joint influences and weight sums within 0.005 of 1. Godot 4.6.3 passed 22 checks, including 11 clip samples per joint, all four equipment mounts and headgear from all four class profiles on the same candidate body.

The shoulder and sleeve joins need close deformation review before production outfit fitting. The first class atlases and non-Warrior animation retargets remain open. The existing docked inventory and class selection retain their production models and behavior during this review.

### Reproduce

Use the pinned Warrior GLB from the game repository and a writable output directory.

```bash
blender -b --factory-startup --python-exit-code 1 --python art/character_sources/shared_hero/build_shared_hero.py -- game/crownsfall_lootslice/models/higgsfield_pilot/knight_pilot_armed.glb /tmp/aotl-shared-build
blender -b --factory-startup --disable-autoexec /tmp/aotl-shared-build/AOTL_Shared_Hero_Neutral.blend --python-exit-code 1 --python art/character_sources/shared_hero/verify_shared_hero_source.py
godot --headless --path game/crownsfall_lootslice --script res://tests/verify_shared_hero_body.gd -- /tmp/aotl-shared-build/shared_hero_neutral.glb
```

The builder uses Blender's bundled NumPy and leaves the donor file intact.

## Shared body v2 shoulder and sleeve pass

The v1 shirt and sleeves intersected as separate pieces. Under motion they could form ridges, lift away from the shirt or reveal an open armhole. Both sleeves now connect to the torso through 16-edge welded armholes. Rounded transitions and blended chest, clavicle and upper-arm weights smooth the silhouette through the same reference clips.

The final GLB is SHA-256 d53fb491ce39ea8c9f170d1af3916eabb0c0adcc9500ab00c59636dff30dc31f. The 1024 × 1024 albedo retains its exact v1 bytes. The torso and sleeve chart rectangles remain in place. The welded sleeve geometry has updated UV alignment, so use the v2 UV guide for new outfit painting. The face and glove islands use the same art as v1.

### Checks and limits

- The Blender topology check verifies 16 manifold seam edges per shoulder, UV separation at each seam and manifold neighboring loops. It samples 104 edges at 13 positions per clip across all 11 reference actions.
- In the final pass, the 95th-percentile edge-length ratio is 1.62× for sprint, 1.58× for the reference left slash and 1.97× for the roll. A local roll edge reaches 3.43× rest length. Death contains the tightest compression. These values are local skinning diagnostics and the comparison images remain the visual evidence.
- The v2 source reopens in Blender 4.3.2 with 4,730 vertices, one packed atlas, normalized weights and at most four joint influences per vertex. Godot 4.6.3 passed all 22 shared-body checks again. The 24-joint bind pose, all 11 sampled clip transforms and four visible equipment mounts resolve as before.
- The artwork PR holds separate v1 and v2 directories. The current playable class defaults are unchanged. Use v2 when fitting the first painted class outfits. Recheck the extreme poses with each fitted chest piece. [Artwork and comparison](https://github.com/mlyons0990/age-of-the-lost-art/pull/1)

Run the existing neutral body build and importer checks with the updated generator. For the deformation report, reopen the output source with Blender and run the new audit.

```bash
blender -b --factory-startup --disable-autoexec /tmp/aotl-shared-build/AOTL_Shared_Hero_Neutral.blend --python-exit-code 1 --python art/character_sources/shared_hero/verify_shared_hero_shoulders.py
```

## Shared body class outfits v1

The Warrior and Mage looks are the first painted class atlases for the welded neutral v2 body. Warrior uses a navy tabard, steel panels, brass trim and a crown-and-sword badge. Mage uses violet cloth, parchment wraps and gold orrery embroidery. Both use the same body mesh, skin, UV layout and skeleton. The original face and glove pixels and reserved UV space match the neutral atlas byte for byte.

Each outfit provides a 1024 × 1024 sRGB albedo and a matching linear metallic/roughness PNG. The maps use glTF channels with green for roughness and blue for metallic. Red is unused. Set the maps together on the shared hero's ItemVisual resource. A class outfit provides the base pair. Armor styles that tint the base outfit retain its metallic/roughness map. An armor appearance that replaces the atlas uses its matching map when provided. Imported class materials and rarity behavior remain available when the new field is empty.

The Godot review applies each ItemVisual through GearVisuals to a single v2 body. It checks the protected pixels, slot mounts, the class texture swap, PBR channel bindings, headgear and rare chest overlays, and the stats-only slots. Godot 4.6.3 passed 18 checks. The existing 87-check player skeleton suite, 28-check shared appearance suite and 22-check shared body suite passed as well. Art previews use front, back, three-quarter, and reference motion renders. The gameplay-scale reference captures use Crownsfall's 31° pitch and 110-pixel height at 1080p on a neutral stage.

The outfits are a review pass for class readability. The production selector uses the current models until the common rig's remaining class-specific animations and gear fits are ready. Raised plate, cape and robe silhouettes require fitted pieces rather than an additional painted atlas. Revisit extreme motion poses after fitting those pieces. [Atlases and Godot captures](https://github.com/mlyons0990/age-of-the-lost-art/pull/1)

### Reproduce

The paint script uses Pillow and NumPy. Pass the original neutral atlas PNG from the art repository and a new output directory.

```bash
python art/character_sources/shared_hero/paint_shared_outfits.py /path/to/AOTL_Shared_Hero_Albedo.png /tmp/aotl-outfits
godot --headless --path game/crownsfall_lootslice --script res://tests/review_shared_class_outfits.gd -- /path/to/shared_hero_neutral_v2.glb /tmp/aotl-outfits
```

For the visual review, use a graphical Godot run and add a writable capture directory after the atlas directory. The renderer takes close, gameplay-scale, and equipped armor views. It samples the existing reference animations.

## Shared-body Mage cast retarget

The shared Mage lab candidate transfers the existing Bolt, Lance, Nova and Judgment cast actions to the neutral v2 body. The GLB retains the byte-identical shared geometry buffers and all 11 original body clip tracks. It adds an unweighted staff socket under RightHand and the four retargeted cast clips. Preview applies the existing Mage v1 paint and material maps and the standalone Mage staff with the regular equipment composer.

The build samples the original Mage actions at about 60 Hz and maps world-space rotation deltas onto the shared bind pose. The hips retain the shared horizontal pivot so the gameplay controller owns travel. Lance needed up to 6.5 mm of height correction at the toe joints. The other three actions needed zero. The staff orientation follows the original cast track. The shared rig uses physics-clock animation playback and caps blended cast-entry shaft tilt to 42°. The shared grip uses the candidate's authored palm position and the v2 body's glove weights.

### Verification

Godot 4.6.3 passed 34 checks in both headless and graphical lab runs. Each cast charged the existing mana cost, emitted one hit, damaged the training dummy and used the established cooldown. The shared leg bones resolved foot IK and the staff kept its scale and grip distance. Existing separate Mage, Knight, grip and player-skeleton fixtures passed.

| Cast | Expected release | Measured release | Measured clip phase |
| --- | ---: | ---: | ---: |
| Bolt | 0.413 s | 0.450 s | 0.333 |
| Lance | 0.620 s | 0.650 s | 0.317 |
| Nova | 1.242 s | 1.267 s | 0.695 |
| Judgment | 0.510 s | 0.533 s | 0.344 |

The captures show the running Godot lab with the original spell effects. Training meshes and UI are hidden in the visual framing. This is an opt-in lab candidate. Campaign validation, fitted armor clearance and the Rogue and Cleric animation retargets remain open before the production character switch. [Shared mage model, audit and motion preview](https://github.com/mlyons0990/age-of-the-lost-art/pull/1)

### Reproduce

The retarget builder uses NumPy and SciPy and takes the pinned v2 neutral and existing Mage GLBs. It reads both sources and writes a separate derivative.

```bash
python art/character_sources/shared_hero/retarget_shared_mage.py /path/to/shared_hero_neutral_v2.glb game/crownsfall_lootslice/models/higgsfield_mage/mage_pilot_armed.glb /tmp/shared_mage_casts_v1.glb
godot --headless --path game/crownsfall_lootslice --script res://tests/verify_shared_mage_casts.gd -- /tmp/shared_mage_casts_v1.glb /path/to/class_outfits_v1
```

For visual sampling, run the same Godot script with a graphical display, omit the headless flag and provide a writable capture directory as the third user argument.

## Shared Mage campaign preview

The campaign loader accepts an explicit local review directory for Mage characters. It validates the GLB and both texture maps, then composes the shared body with existing data, gear and skill resources. Invalid or missing packages fall back to the production Mage. The preview does not add fields to the save or mutate the cached class profile.

Use the three existing assets under these exact filenames in the same folder.

- shared_mage_casts_v1.glb
- AOTL_Shared_Mage_Albedo.png
- AOTL_Shared_Mage_Metallic_Roughness.png

Start the project normally with the user argument below, then create or resume a Mage. Omit the argument to use the usual class selector and art.

```bash
godot --path game/crownsfall_lootslice -- --shared-mage-review=/absolute/path/to/package
```

The loader mounts the existing staff in the shared right palm and the existing tome as the focus on the shared left hand. The wand and Scholar Hood use their existing item-family mappings. Switching from wand and focus to the two-handed staff clears the focus through the normal inventory rules.

### Validation

- The focused harness passed 38 checks in headless Godot and 40 in the graphical run, including the two captures. It booted the real campaign scene, equipped and removed visible items, crossed into Kingsroad, used Cinder Thread, Glacial Stitch, Ashen Ward and Starfall Script through the GameDirector, respawned and reconstructed the loadout on resume. The fixture advances its disposable character to level eight and stabilizes enemy positions for damage measurements.
- The combined Act 1 stack passed 323 assisted checks with enemy AI enabled. It exercised quest transitions, required item recovery, the court finale, Lorecasting and the 28-zone world map. This supplements the earlier Warrior campaign regression.
- A missing-folder control booted the production Mage and issued the intended fallback warning.
- Headless teardown reported a null material from Godot's dummy renderer for the shared candidate. The rendered campaign finished cleanly apart from the software display's VSync warning. The full assisted run also reported an ObjectDB warning at shutdown. Manual playthrough, target hardware validation and release signoff remain open.

The dedicated regression is available as res://tests/verify_shared_mage_campaign.gd with the same user argument. Use an isolated Godot save directory. Add --shots=/absolute/path in a graphical run to save the Crownsfall equipment views. The full assisted result used the recovery, navigation and zone audio review stack in combination with this Mage profile.

The standalone PR branch also passed all 38 focused checks. It reproduced the deferred inventory placement error after death that the Act 1 recovery patch addresses. Its headless teardown logged the dummy renderer material error and ObjectDB warning.

## Rogue and Cleric shared-rig melee motion

Both motion candidates use the neutral v2 body. The Rogue transfers Blade Spin and the Cleric transfers Hammer Swing and Double Combo. The builder uses the existing armed class models as motion donors and keeps horizontal movement under controller control. The current class resources still define the trim windows and impact phases for Slash and Cleave.

The headless Godot lab passed 20 checks across both classes, including successful import, the 24-bone skeleton, foot IK, one impact per move at the expected phase, and dummy damage through the existing controller.

Before campaign review, fit the Rogue daggers and Cleric mace and shield to the shared sockets, then check contact and clipping at the gameplay camera distance. Keep the Rogue's paired daggers under the existing main-hand item rules. The candidates currently use the neutral outfit and require their class artwork before visual approval.

### Reproduce

Use the neutral v2 GLB from `source/shared_hero/neutral_v2` in the artwork repository. The compiler uses the same NumPy and SciPy environment as the Mage retarget.

```bash
python art/character_sources/shared_hero/retarget_shared_melee.py rogue /path/to/shared_hero_neutral.glb game/crownsfall_lootslice/models/higgsfield_rogue/rogue_armed.glb /tmp/shared_rogue_moves_v1.glb
python art/character_sources/shared_hero/retarget_shared_melee.py cleric /path/to/shared_hero_neutral.glb game/crownsfall_lootslice/models/higgsfield_cleric/cleric_armed.glb /tmp/shared_cleric_moves_v1.glb
godot --headless --path game/crownsfall_lootslice --script res://tests/verify_shared_melee_moves.gd -- /tmp
```

## Rogue and Cleric equipment fit on shared v2

Blueprint v2.2 Prompts 06 and 07. The lab review began from game draft `ba31038bd6d6d5ddee734d7c21987783e0a35757` and artwork draft `7367767fd1167855258b1606e8f5a462c26d7ab9`. Development changes are in the existing drafts. No paid generation was used.

The review profile mounts the original AOTL dagger, mace and shield meshes with their original materials. It reads the rigid hand binds from the existing armed class models and adjusts the contact points to the shared glove geometry. The more closed grip is enabled for the shared melee candidates. Removing either prop opens its corresponding glove. The current Rogue main-hand item owns the pair of daggers. The left dagger uses the existing left-hand socket without occupying an inventory slot. The Cleric shield remains independently equippable in the regular offhand. Gameplay damage, timings, perks and item stats retain their existing data.

The same Godot 4.6.3 lab command also tests starter equipment, unequip and re-equip, glove changes, prop scale and both palm mounts at the impact frame of Slash and Cleave. The candidate still uses the neutral outfit. The rendered views sample idle and impact poses from front and rear at inspection distance and at Crownsfall's 31-degree pitch and camera scale. Attack timing and hits use the existing lab damage path. Strict weapon-sweep collision and continuous clearance during locomotion, dodge and blended attacks are separate checks. The lab passed 41 headless checks and 59 with rendered captures. The Warrior and Mage passed 48 equipment checks in the combined campaign stack after these changes. On screen, the neutral ready poses still need class identity and motion review alongside the class outfits.

Run the command above with an isolated Godot save directory. For the rendered review, omit `--headless` and pass a writable output directory as a second argument after the folder with both melee GLBs. The artwork draft includes the comparison sheet. Use the donor outfit artwork and native-resolution Godot renders in the next pass, then verify the class-specific skills and gear in Act 1 before proposing a class-selector switch. [Game draft](https://github.com/mlyons0990/age-of-the-lost/pull/94) · [Artwork draft](https://github.com/mlyons0990/age-of-the-lost-art/pull/1)

## Rogue and Cleric outfit atlases on shared v2

Blueprint v2.2 Prompts 06 and 07. The source check found the separate Grimoire tooltip draft PR #95. Its UI files are outside this character work. This review started from game draft `698683fc88a0dc6d13fa30e9f1ec908d0bca901a` and art draft `4f32c9a050d0e8848c3959bdd855710ce9c34db6`.

The class portraits informed the new surface art. The Rogue wears indigo over fitted brown leather with gold fasteners and pouches. The Cleric has an ivory sun vestment, blue trim, and silver mail. The existing neutral face and glove texels remain byte-identical. The body geometry, skeleton, inventory rules and starter prop set use the prior verified candidates. The companion finish maps separate cloth, leather, metal and trim in the existing glTF channel layout. This pass translates the references to the shared base silhouette. Raised hems, a shaped mantle and a long cape would need fitted attachments if selected later.

Godot 4.6.3 passed 53 headless checks and 71 checks with 18 graphical captures. New checks covered class profile isolation, albedo and PBR channel selection, normal rare armor equip and unequip and resetting to the base outfit. The previous weapon checks still pass. The 720p camera crops use Crownsfall's pitch and scale with a neutral stage. Gameplay skill checks, independent camera-distance clearance review and Act 1 integration for these two classes remain open.

The art draft publishes both map pairs under `source/shared_hero/melee_outfits_v1`. The build uses the neutral atlas from `source/shared_hero/neutral_v1`, whose outfit chart coordinates the v2 geometry retains. Use an isolated Godot save directory.

```bash
python art/character_sources/shared_hero/paint_shared_melee_outfits.py /path/to/AOTL_Shared_Hero_Albedo.png /tmp/aotl-melee-outfits
godot --headless --path game/crownsfall_lootslice --script res://tests/verify_shared_melee_moves.gd -- /path/to/melee_moves_v1 --outfits=/tmp/aotl-melee-outfits
```

Omit `--headless` and add an absolute output directory after the animation package argument for the visual review. The next integration should keep the candidate opt-in, then verify each class's real skill effects and equip/resume behavior through the existing Act 1 test path. No paid services were used.

## Rogue and Cleric Act 1 campaign preview

Blueprint v2.2 Prompts 06, 07 and 08. This review extends game draft `53206fdf4cbe1d64ae73504d93a8a7656fbc2fe3` and uses art draft `35e0002cc86bd2dbbb90c01a7101eb4308953a40`. This is a local opt-in for the two melee candidates. The normal character selector and existing saves remain usable. A missing package falls back to the current class model. The flag affects neither Warrior nor Mage. No paid services were used.

Copy the two `shared_*_moves_v1.glb` files from the art draft's `source/shared_hero/melee_moves_v1` and their four `AOTL_Shared_*_Albedo.png` and `AOTL_Shared_*_Metallic_Roughness.png` maps from `source/shared_hero/melee_outfits_v1` into one folder. To test a single class, include its GLB and both maps with the exact filenames.

```bash
godot --path game/crownsfall_lootslice -- --shared-melee-review=/absolute/path/to/package
godot --headless --path game/crownsfall_lootslice --script res://tests/verify_shared_melee_campaign.gd -- rogue --shared-melee-review=/absolute/path/to/package
```

Use the same test command for `cleric`, with an isolated Godot save directory. Add `--painted-navigation-mesh` on the combined Act 1 recovery, navigation and audio stack. For rendered QA, omit `--headless` and add `--shots=/absolute/path`.

The focused campaign fixture passes 44 headless checks for each class. It equips the starter weapons and a sallet, crosses from Crownsfall into Kingsroad, verifies the props stay on the hands over dodge and real campaign skill activation, death and respawn, then reloads the save into a fresh game scene. It exercises the six existing skills for each class, confirms two class-specific attack trims per class, and restores the tested rank-three modifier and action bar. Twin Cut and Smite use their configured zero skill cooldown. For reproducible damage tests the fixture raises the disposable character to level 12 and freezes enemy movement. The assisted full-act suite takes a separate route with enemy AI enabled.

The headless renderer still emits the known null-material shutdown message. The production character switch needs a human playthrough, target hardware validation and a visual pass for cloth and prop intersections during blended movement and combat.

Both candidates passed 46 checks in the graphical campaign fixture including the starter and resumed Crownsfall captures. Each class also passed all 323 assisted Act 1 checks with enemy AI enabled, including quest completion, the court finale, Lorecasting and the 28-zone world map. This suite uses scripted travel and kills. The assisted script is the PR #82 Act 1 recovery fixture with the starting class parameterized and an assertion for the shared profile. The standalone draft loader passed valid, missing and omitted package checks for all four classes. The graphical stack logs the software renderer's VSync and 2D MSAA warnings.

The Crownsfall shots reveal an unfinished visual detail. The common shared idle animates only a small arm movement around the bind pose. At gameplay scale both melee characters look stiff with their arms angled away from their sides. The next animation pass should author class-specific ready stances, then inspect the transition back from combat and the hands and equipment through movement. Keep the existing body, shoulder weights, sockets, and skill contact timing while authoring the stance.

## Armed ready poses for Rogue and Cleric

Blueprint v2.2 Prompt 07. This pass extends game draft `a70e78fe6e585cbbaefa4604ce238b72b64be856`. Both shared melee characters now have a class-specific pose in their idle loop. The Rogue holds the dagger pair low and apart. The Cleric brings the mace upright and faces the shield forward. The existing walk carry layer uses the same pose.

The builder duplicates the source idle and preserves its timing, breathing tracks and foot position. Godot omits constant GLB tracks on import. The new clip supplies explicit bind keys for those joints so the preceding attack or roll cannot leave them posed when the hero returns to idle. The armed recovery changes apply to the opt-in shared melee candidates.

The Godot lab passed 67 headless checks and 85 checks including the graphical captures. It verifies both wrist directions at rest, unchanged foot tracks, carry during walking, grip through dodge, and recovery after both attack trims. The Cleric shield face needs a closer clearance review with the new raised shield, and continuous cloth and prop checks in Crownsfall remain open. Production and full-campaign signoff are separate.
