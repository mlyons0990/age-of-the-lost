# Step 2 skill clips (12-05, 120 credits, approved "approve all 15, 120 credits")

Fifteen Higgsfield `3d_rigging` library clips bought on the knight rig, stripped to armature-only GLBs. Every hero
shares the Meshy 24-bone rig, so `tools/merge_meshy_clips.py` moves them onto each class (world-space transfer
where rest poses differ). Each skill plays its clip through `SkillData.move` (`data/skills/<id>.tres`) as the
trimmed animation `Move_Skill_<id>`.

| Clip | Library action | Hero | Skill |
|---|---|---|---|
| clip_220_Shield_Charge | Shield_Push_Left | Knight | Shield Charge (lunges 9 m/s until contact) |
| clip_101_Rally | Sword_Shout | Knight | Rallying Cry |
| clip_102_Sundering | Sword_Judgment | Knight | Sundering Standard |
| clip_147_Reprisal | Sword_Parry | Knight | Citadel Reprisal |
| clip_130_ArcaneFold | mage_soell_cast_1 | Mage | Arcane Fold (after the blink) |
| clip_126_WinterCrown | Charged_Spell_Cast_1 | Mage | Winter Crown |
| clip_199_TwinCut | Weapon_Combo | Rogue | Twin Cut |
| clip_240_Shadowstep | Thrust_Slash | Rogue | Shadowstep (after the blink) |
| clip_239_SmokeVeil | Crouch_Pull_and_Throw | Rogue | Smoke Veil |
| clip_202_BladeDance | Weapon_Combo_1 | Rogue | Blade Dance (lunges 8 m/s until contact) |
| clip_221_DeathMark | Charged_Upward_Slash | Rogue | Death Mark |
| clip_127_Sanctuary | Charged_Ground_Slam | Cleric | Sanctuary |
| clip_365_Prayer | Kneel_on_One_Knee_and_Stand | Cleric | Prayer |
| clip_131_Dawnfall | mage_soell_cast_2 | Cleric | Dawnfall |
| clip_237_Consecrate | Charged_Axe_Chop | Cleric | Consecration |

The mage, rogue and cleric also take the knight's `Hit_Reaction` (heavy-hit stagger).

## Rebuild the hero GLBs

The committed `*_armed_source.blend` files predate these clips; merge them in, then refit the weapons:

```bash
B=/path/to/blender-python; D=art/higgsfield_2026-11/clips/step2; T=game/crownsfall_lootslice/tools
HIT=Hit_Reaction=game/crownsfall_lootslice/models/higgsfield_pilot/knight_pilot_armed.glb@Hit_Reaction
$B $T/merge_meshy_clips.py -- art/higgsfield_2026-11/pilot/knight_pilot_armed_source.blend out/knight.glb out/knight.blend Shield_Charge=$D/clip_220_Shield_Charge.glb Rally=$D/clip_101_Rally.glb Sundering=$D/clip_102_Sundering.glb Reprisal=$D/clip_147_Reprisal.glb
$B $T/merge_meshy_clips.py -- art/higgsfield_2026-11/mage/mage_pilot_armed_source.blend out/mage.glb out/mage.blend Arcane_Fold=$D/clip_130_ArcaneFold.glb Winter_Crown=$D/clip_126_WinterCrown.glb $HIT
$B $T/merge_meshy_clips.py -- art/higgsfield_2026-11/classes/rogue_armed_source.blend out/rogue.glb out/rogue.blend Twin_Cut=$D/clip_199_TwinCut.glb Shadowstep=$D/clip_240_Shadowstep.glb Smoke_Veil=$D/clip_239_SmokeVeil.glb Blade_Dance=$D/clip_202_BladeDance.glb Death_Mark=$D/clip_221_DeathMark.glb $HIT
$B $T/merge_meshy_clips.py -- art/higgsfield_2026-11/classes/cleric_armed_source.blend out/cleric.glb out/cleric.blend Sanctuary=$D/clip_127_Sanctuary.glb Prayer=$D/clip_365_Prayer.glb Dawnfall=$D/clip_131_Dawnfall.glb Consecrate=$D/clip_237_Consecrate.glb $HIT
```

Use the knight GLB from before this merge for `$HIT` (or any knight GLB with `Hit_Reaction`). Then for each hero:
`swap_hero_weapons.py -- <hero> out/<hero>.blend <hero>_armed.glb <hero>.blend` and copy the GLB into `models/`.
