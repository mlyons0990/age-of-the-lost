# Act 1 zone audio

P-LW-01 and Prompt 18, blueprint v2.2. LW-05 zone beds and mix. Work continued on PR #93. Gameplay `1a0ec51`, artwork `a44b5e6`. No generation credits or paid audio used. Software-generated loops are original project material.

Every Act 1 map in the playable registry has a distinct ambience loop and a named background score. The 56 Vorbis files are generated from the explicit zone table in `compose_zone_audio.py`. Forest beds combine wind, leaf-like rustle and sparse calls. Coastal beds combine wave breaks and stereo gull flybys. Cave and crypt beds use water impacts and short echoes. City, marsh, flooded chamber and temporal scenes have their own recipes. Each score has its own motif, tempo, harmony and instrumental color. The manifest lists titles, durations and audio hashes.

Both layers play together during ordinary gameplay, including when the optional visual Living World preview is off. Zone travel crossfades each layer over 0.9 seconds. Changing back to the same zone ID preserves the current position. Each layer keeps two voices during a fade and one afterward. Local waterfall and fountain emitters share the ambience bus. No Act 1 track is selected for later-act zones.

Options → Audio provides Master, Effects and combat, Music, and Ambience. The last three have independent saved values. Defaults use 100% effects, 50% music and 48% ambience, with the music source masters a little louder than the ambience masters. The existing sword impact playback gain is +6 dB relative to the previous value. Prior saved preferences take precedence over defaults.

## Verification

Godot 4.6.3 headless, isolated saves, local stack with PR #82. The main audio suite passed 71/71 checks without warnings. It loads and hashes all 56 files, starts both layers in Crownsfall, checks buses, verifies real Kingsroad travel and fades, persists independent sliders and verifies scene cleanup. The water/light suite passed 22/22 with the graphical preview enabled. Decoded RMS measurements describe the authored asset balance. Listening and final loudness tuning on the target speaker setups remain pending.

The three-excerpt audio preview uses the actual generated source tracks at default mix gains. It presents Whisperwood Forest, Wrecker’s Strand, then Mossbarrow Crypts. A sword impact is added near the end of the first excerpt as an illustrative comparison.

```sh
python tools/living_world/compose_zone_audio.py game/crownsfall_lootslice/assets/zone_audio
godot --headless --editor --path game/crownsfall_lootslice --import
godot --headless --path game/crownsfall_lootslice --script tests/verify_act1_zone_audio.gd
godot --headless --path game/crownsfall_lootslice --script tests/verify_act1_ambience.gd -- --living-world-preview
```
