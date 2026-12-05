# Step 3 outfit tiers (12-05; owner: "Approve all 344 and approve D, 16")

Each class gets two new outfits on top of its base look: **T2 Veteran** (worn with rare body armour) and
**T3 Relic** (worn with legendary body armour). Common and magic armour keep the base outfit.

| Step | What | Model | Credits |
|---|---|---|---:|
| A | 16 front A-pose concepts (2 per outfit), from each hero's reference | gpt_image_2_6 2K | 32 |
| B | side + back views of the 8 picks | gpt_image_2_6 2K | 32 |
| C | 8 rigged, textured 3D outfits (front + side + back each) | multi_image_to_3d (35 each) | 280 |

Picks: knight v1 / v1, mage v1 / v2, rogue v1 / v1, cleric v1 / v2 (`<class>_t<tier>_v<n>.png`). Job IDs are in
`jobsA.txt`, `jobsB.txt`, `jobsC.txt`. Raw Meshy downloads are in `rigged/`. Renders: `outfits_3d_a.png`, `outfits_3d_b.png`.

## How an outfit goes in game

1. `tools/fit_tier_outfit.py`: poses the outfit's own auto-rig onto the class hero's rest skeleton bone by bone,
   bakes that into the mesh and re-skins it to the hero's armature (the 24 Meshy bones share names). The new body
   fits the hero's skeleton exactly, so the hero's clips drive it unchanged.
2. `tools/weapons/swap_hero_weapons.py`: the same weapon fit as the base outfit (fists curled around the grips).
3. `tools/export_outfit_body.py`: writes the body alone (armature + `char1`, no clips, no weapons) to
   `game/crownsfall_lootslice/models/outfits/<class>_t<tier>.glb`.

In game, `ItemVisual.outfit` (`data/item_visuals/<class>_armor_{rare,legendary}.tres`) names the outfit, and
`scripts/game/gear_visuals.gd` swaps only the body mesh and skin on the hero's own `char1` node. The skeleton,
clips, weapons and sockets are untouched. Outfits keep their own paint; the cloth and metal recolour applies only
to the base outfit. Test: `tests/verify_outfit_tiers.gd`.

## Rebuild

```bash
B=/path/to/blender-python; T=game/crownsfall_lootslice/tools; A=art/higgsfield_2026-11/tiers
# <hero>.blend = the class hero after the step 2 clip merge, before the weapon swap (see ../clips/step2/README.md)
for c in knight mage rogue cleric; do for t in 2 3; do
  $B $T/fit_tier_outfit.py -- out/$c.blend $A/rigged/${c}_t${t}_rigged.glb out/${c}_t$t.blend
  $B $T/weapons/swap_hero_weapons.py -- $c out/${c}_t$t.blend out/${c}_t${t}_armed.glb out/${c}_t${t}_armed.blend
  $B $T/export_outfit_body.py -- out/${c}_t${t}_armed.blend game/crownsfall_lootslice/models/outfits/${c}_t$t.glb
done; done
```
