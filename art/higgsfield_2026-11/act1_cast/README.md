# Step 4 Act I cast (12-05; owner: "Approve all 661")

Eight key NPCs and seven boss models in rigged 3D, plus two library clips. Spend is logged in
`docs/AOTL_HIGGSFIELD_CREDIT_LEDGER.md` and `../LEDGER.csv`.

| Step | What | Model | Credits |
|---|---|---|---:|
| N1 | 16 NPC front A-pose concepts (2 per NPC), the knight hero as style reference | gpt_image_2_6 2K | 32 |
| B1 | 14 boss concepts (2 per boss), knight style reference + the painted enemy family | gpt_image_2_6 2K | 28 |
| N2 / B2 | side + back views of the 15 picks | gpt_image_2_6 2K | 60 |
| N3 / B3 | 15 rigged, textured 3D models (front + side + back each; A-pose, 1.8 m, quad 30k) | multi_image_to_3d (35 each) | 525 |
| C1 | `3d_rigging` clips on the knight rig: #313 Talk_with_Hands_Open, #386 Zombie_Scream | 3d_rigging (8 each) | 16 |

Picks: every NPC v1; Kettle v2, Varro v1, Caldrin v1, Riftwarden v1, Velka v2, Thornwarden v1, golem v1.

- `<key>_front.webp`: the picked fronts (lossless WebP). `sheet_npcA.png` / `sheet_bossA.png`: both variants of
  every concept; `sheet_viewsB.png`: front / side / back of each pick.
- The side and back views and the unpicked variants are not stored here (disk); their Higgsfield job IDs are in
  `jobsA.txt` (concepts), `jobsB.txt` (front / side / back per pick), `jobsC.txt` (3D), `jobsD.txt` (clips), and
  `urls.txt` / `urlsB.txt` hold their download links. Prompts: `reqsA.json`.
- Clips: `../clips/step4/clip_313_Talk.glb`, `clip_386_Roar.glb` (armature-only).

## In game

`game/crownsfall_lootslice/models/cast/<key>.glb`: each model on its own Meshy rig with the shared clip set
Idle, Walk, Talk, Stance, Attack, Hit, Dead, Roar (hero clips moved across rigs in world space by
`tools/merge_meshy_clips.py`), textures 1K and kept inside the GLB (no extracted texture files are committed; a
local import may extract them next to the GLB, which is harmless). Boss bodies are drawn at most 3.2 m tall
(`monster.gd` `BODY_MAX_M`): the paintings stand up to 5 m, which reads as too big for a rigged body.

`data/cast_models.json` says who wears what:

- **NPCs** by display name: the 8 key NPCs wear their own model in every act; the other Act I NPCs (Ysolde,
  Widow Ansel, Bera, the traders, Brisk, Hode) wear a recoloured key-NPC model.
- **Bosses** by monster type: Kettle, Varro (Quell recoloured), the shared golem (Sluice Guardian, Crypt Warden,
  Anchor Sentinel, Orrery Golem, each tinted with its own rune glow), Caldrin Vael (Barrow-Lord Ostric recoloured),
  Riftwarden (the Court Tear recoloured), Velka (the Drowned Matron recoloured), Thornwarden (the Tollkeeper
  recoloured).
- **Echoes**: key-NPC models with a spectral tint and glow.
- **Elites** of the bruiser, bandit, revenant, brute and golem families wear that family's boss model, tinted by
  the type, with a gold affix glow. Everything else (the Echo Stag, slimes, the Millhaunt, the Choirmaster, the
  Clockwork Centurion, common enemies) keeps its painting.

`scripts/game/cast_body.gd` builds the body (toon shaded like the heroes; tint, glow and hit flash through the toon
material). `monster.gd` drives it from the same state machine as the paintings (roar on aggro, attack on wind-up,
hit, dead then sink). `game_director.gd` stands NPCs in 3D, turning to the hero and talking in dialogue.
Tests: `tests/verify_act1_cast.gd` (84 checks), and `tests/verify_rig_rom.gd`, the joint range-of-motion test
that every cast rig passes (see below).

## Joint range-of-motion test

`scripts/three_d/rig_rom.gd` checks any rigged character: every joint turns to its limit both ways about each local
axis, and the skin is skinned on the CPU to check that the bone turns by the angle asked, about its own pivot,
segments keep their length, the skin follows, unweighted skin stays put, nothing moves further than a rigid turn
allows, and the pose restores. It also checks that the bind poses agree at rest. `RIG_ROM.analyse(root)` returns the
report; `RIG_ROM.Driver.new().start(root)` plays the sweep live and ends with a 360 degree turn. In game, F12 runs it
on the player. All 27 shipped rigs pass: the 4 class heroes, 8 outfits and 15 cast models. A rig with two joints'
skin swapped fails.

## Rebuild

```bash
T=game/crownsfall_lootslice/tools
# <key>_raw.glb = the multi_image_to_3d download for that key (jobsC.txt)
$T/build_cast_model.sh <key>_raw.glb <key> /tmp/cast_work
```
