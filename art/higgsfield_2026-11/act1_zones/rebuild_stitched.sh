#!/bin/bash
# Rebuild every Act I zone's stitched canvas (gitignored, ~100 MB each) from its committed upscaled sections (JPEG).
# usage: bash rebuild_stitched.sh [zone ...]      then: python3 tools/campaign_build.py --acts 1 (from game/crownsfall_lootslice)
cd "$(dirname "$0")"
for k in ${@:-$(ls -d */ | tr -d / | grep -v raw)}; do
  (cd $k && S=$(python3 -c "import json;s=json.load(open('sections/sections.json'));print(json.dumps([{'img':'upscaled/'+x['name']+'.jpg','x0':x['x0'],'y0':x['y0'],'cw':x['cw'],'ch':x['ch']} for x in s]))") \
   && python3 ../../../../game/crownsfall_lootslice/tools/stitch_upscaled_sections.py stitched.png 3840 1648 "$S" | tail -1)
done
