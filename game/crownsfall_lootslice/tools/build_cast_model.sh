#!/bin/bash
# Step 4 Act I cast: one rigged Meshy model (multi_image_to_3d, A-pose, 1.8 m) -> models/cast/<key>.glb with the
# shared clip set. Clips move between Meshy 24-bone rigs by tools/merge_meshy_clips.py (world-space transfer).
#   build_cast_model.sh <rigged .glb> <key> <work dir>
# Env: B = Blender python (default /home/user/tools/bpyenv/bin/python).
set -e
B=${B:-/home/user/tools/bpyenv/bin/python}
G=$(cd "$(dirname "$0")/.." && pwd)            # game/crownsfall_lootslice
P=$G/models/higgsfield_pilot
C=$G/../../art/higgsfield_2026-11/clips/step4
mkdir -p "$3" "$G/models/cast"
$B "$G/tools/merge_meshy_clips.py" -- "$1" "$3/$2_merged.glb" "$3/$2_merged.blend" \
  Idle=$P/knight_pilot.glb@Idle Walk=$P/knight_pilot.glb@Walk Stance=$P/clip_combat_stance.glb \
  Attack=$P/knight_pilot.glb@Slash Hit=$P/clip_hit_reaction.glb Dead=$P/clip_dead.glb \
  Talk=$C/clip_313_Talk.glb Roar=$C/clip_386_Roar.glb
$B "$G/tools/shrink_cast_textures.py" -- "$3/$2_merged.blend" "$G/models/cast/$2.glb" 1024
rm -f "$3/$2_merged.glb" "$3/$2_merged.blend" "$3/$2_merged.blend1"
