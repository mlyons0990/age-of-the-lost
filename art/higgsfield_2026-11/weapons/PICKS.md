# Hero weapon picks (owner, 2026-12-04)

| Hero | Weapon | Pick | Source job | Notes |
|---|---|---|---|---|
| Knight | Longsword | A1 Crownsfall Relic (v2, long blade) | 913baded-410e-4741-b211-d38c6df9b378 | ~110 cm, blade ~3x hilt |
| Knight | Heater shield | A2 Crownsfall Relic | 6af2ce45-a85c-4cc8-971b-18a74e1fb5e1 | |
| Mage | Staff | C3 Echo-Silver | 052cfbb9-69c6-4031-84f7-05c15a61ba21 | |
| Rogue | Dagger x2 (mirrored) | B4 Riftforged, 59 cm (final) | 9f6b0ab9-7a1a-486c-8d8d-a7b74c4123af | owner: "The 59cm dagger is the one to use" |
| Cleric | Mace | A5 Crownsfall Relic | 509e29cb-e24f-4f29-a06b-df5c2a86b8e3 | |
| Cleric | Sun shield | A6 Crownsfall Relic | 6d12ba50-695e-495a-82fa-a436b183a866 | |

Glow / lightning in the concepts is done in-engine as VFX, not baked into the meshes.
3D quote (12-04, preflight only): Tripo H3.1 9/weapon, Higgsfield image_to_3d textured 30, Meshy 7 38.

3D pilot (A1, Tripo H3.1 standard, 9 credits): job 1ff0a568-365e-4420-8d8c-c56d1dfbc13e -> game/crownsfall_lootslice/models/weapons/a1_relic_longsword.glb (decimated 960k -> 24k faces, 1K PNG colour/ORM/normal).

## 3D models (Tripo H3.1 standard, 9 credits each; decimated, 1K PNG colour/ORM/normal)
| File | Job | Faces |
|---|---|---|
| models/weapons/a1_relic_longsword.glb | 1ff0a568-365e-4420-8d8c-c56d1dfbc13e | 24k |
| models/weapons/a2_relic_knight_shield.glb | 880e792b-ec72-49c9-bd8d-6c4447d39420 | 24k |
| models/weapons/c3_echo_staff.glb | 1dba8d72-85b9-4f1d-a5f0-f953693288cc | 20k |
| models/weapons/b4_rift_dagger.glb (mirror for left hand) | d86b29d4-80f6-4203-9d6c-92cb728e90c9 | 16k |
| models/weapons/a5_relic_mace.glb | 7f7ffac4-8137-4ab9-b5fc-5f99fb975ef5 | 20k |
| models/weapons/a6_relic_sun_shield.glb | 06cb1d88-0828-44c5-9666-18d2bbbd873e | 24k |

The C3 mist wisps and B4 lightning ribbons came out as solid spiral geometry; owner 12-04: "Keep the wisps and ribbons".

## Fitting pass (free, 12-04)
- `tools/weapons/finish_weapon_glbs.py`: repacks every Tripo texture as lossless PNG (Tripo embeds JPEG) and whitens the A1
  blade flats (gold texels on the blade faces -> white steel; the fuller and edge trim stay gold).
- `tools/weapons/swap_hero_weapons.py`: replaces each hero's placeholder prop in its armed source .blend. It keeps the
  placeholder's bone, orientation and grip point (long weapons) or back plane (shields), scales to the target length, and
  keeps the mesh names the game uses (knight WEAPON_Blade/Crossguard/Handle/Tip split by height, SHIELD_Shell, MAGE_Staff,
  WEAPON_DaggerR/L, WEAPON_Mace, SHIELD_Sun). Lengths: sword 1.05 m, knight shield 0.76 m, staff 1.70 m, daggers 0.59 m,
  mace 0.80 m, sun shield 0.58 m.
- Shields (owner 12-04: "the shield is facing straight on and not how a shield would normally be held"): no longer
  copied from the placeholder. Strapped to the outer face of the left forearm (skinned to LeftForeArm), face outward,
  forearm crossing the back at 45 degrees: upright and facing forward in the guard, facing out from the side at rest.
  The rest pose still leans while the idle arms are the stiff library A-pose (step C fixes the idle arms).
- In-game QA sheet: weapons/heroes_ingame_2026-12-04.png (tests/capture_hero_weapons.gd; rows knight, cleric, rogue,
  mage; columns idle front, idle shield side, idle weapon side, guard, attack).
- Rebuilt: knight_pilot_armed.glb, mage_pilot_armed.glb, rogue_armed.glb, cleric_armed.glb.


## Grip rebuild (free, 12-05) - owner: "still off, floating above the arm or not held correctly; compare to PoE"
Root causes found by measuring the hands: the placeholder-copied sword sat on the BACK of the hand (~5 cm off the palm
side), the shields were spaced by their rim lip so they stood off the forearm, the hands were open and flat (no finger
bones), and the idle / walk arms were the library A-pose. `tools/weapons/swap_hero_weapons.py` now:
- measures each hand (palm side, thumb/index edge, knuckle line) from the body mesh and bends the fingers of every
  holding hand into a fist around the real handle radius (fingers drawn together, thumb closed);
- puts each handle through the fist centre: blade / head out of the thumb-index side, edge in line with the knuckles,
  fist just under the guard (grip points from each model's radius profile);
- straps shields flush on the outer forearm (back surface measured against the bracer) with a leather grip bar in the
  off-hand fist (SHIELD_Grip) strapped to the shield back;
- moves the mage's animated MAGE_Staff_Grip bone into the fist;
- re-poses the Idle arms PoE-style (breathing kept): knight / cleric shield arm bent, shield upright at the front-left,
  weapon arm relaxed; rogue daggers low and forward. The in-game carry layer copies these arms onto Walk / Run.
QA: weapons/grips_blender_2026-12-05.png (Blender close-ups), weapons/heroes_ingame_2026-12-05.png (in game).

## Sword edge fix (12-05, later)
- The knight held the longsword flat: the blade cross-section is near square, so the width axis was misread.
  `width_axis` now reads the crossguard band (widest slice in the lower half), and the A1 blade is thinned
  to 42% depth (`BLADE_THIN`) so the edge reads as an edge.
- Width maps to the hand's finger direction (hammer grip: edge toward the knuckles, flat against the palm side).
- Checked in Blender: in `Slash`, the edge leads the swing on every frame (|edge·motion| 0.92–1.0).
- Rogue daggers rebuilt with the same rule. QA: `sword_edge_2026-12-05.png`.

## Swappable weapons + relaxed sword carry (12-05)
- Each armed hero GLB carries `SOCKET_weapon` / `SOCKET_offhand` grip frames (Godot imports them as BoneAttachment3D
  children of RightHand / LeftHand / LeftForeArm). Held weapons live in `models/weapons/held/*_held.glb`: grip at the
  origin, +Y to the tip, +X along the edge, HILT / TIP markers. Any held weapon fits any hero at identity.
- `rig_controller.equip_held(slot, path)`; debug keys F8 (weapon) / F7 (off hand) cycle them. `ItemVisual.model` now
  equips through the socket (gear_visuals). The hit segment follows the swapped weapon.
- Knight idle re-authored like a WoW / PoE one-hand carry: arm hanging, wrist tipped 29° toward the pinky, blade forward
  and a little down, edge down. The in-game wrist override is off for heroes with an authored grip.
- `tests/verify_weapon_swap.gd`: 42/42. QA: `weapon_swap_ingame_2026-12-05.png`.
