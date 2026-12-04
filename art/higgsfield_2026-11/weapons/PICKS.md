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

Known issues: the C3 mist wisps and B4 lightning ribbons were reconstructed as solid spiral geometry; A1 blade reads more gold than the white-steel concept. Fix in the fitting pass.
