# Step 3D painted VFX flipbooks (12-05; owner: "approve D, 16")

Eight 2K sheets from gpt_image_2_6 (2 credits each; job IDs in `../tiers/jobsD.txt`): fire, frost, arcane, holy,
shadow, smoke, lightning, impact. Each is a 4x4 flipbook of one effect blooming and fading. They are cut to
1024 x 1024 RGBA (glow sheets carry alpha = brightness) in `game/crownsfall_lootslice/assets/vfx/<element>_4x4.png`,
next to the free `soft_dot.png` and `streak.png`.

`game/crownsfall_lootslice/scripts/three_d/spell_vfx.gd` builds real particle effects from them with CPUParticles3D
(works on the Compatibility renderer): flipbook cores, spark showers, rising motes, ground waves, light flashes.
Public effects: `burst`, `hit`, `nova`, `pillar`, `aura`, `trail`, `linger`. `game_director.gd` maps each skill
to an element (`SKILL_ELEMENT`) and its shape to an effect.
