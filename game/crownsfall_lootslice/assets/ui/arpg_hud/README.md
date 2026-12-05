# ARPG HUD art (3D lab)
Copied from the 2D Crownfall HUD (`crownfall/assets/ui`, branch `claude/import-crownfall-godot`) — existing
owner-approved art, no generation. `potion_mana.png` is `potion.png` with the red liquid recoloured blue (PIL).
Layout follows the owner's HUD mockup ("AOTL 2.5D LAB v0.2", 2026-11-20; see `art/references/2026-11-20/README.md`).
hud_frame.png / hud_frame.json: the 2D game's edge-to-edge bottom frame (same source).
hud_left.png / hud_right.png / hud_mockup.json: cut from the owner's HUD mockup close-ups (2026-11-20) with
tools/cut_hud_mockup.py (OpenCV GrabCut); baked skill icons and key letters blanked; slot map in source pixels.

## 2026-12-04: dark iron + darker gold recolour (owner request)
The `hud2_*` frame, rail, pilaster, caps, sockets and corner art were recoloured from bright bronze to the approved
dark iron / darker gold palette (ui_skin.gd) with `tools/recolor_hud_iron.py` (free, PIL, lossless). The script reads the
bronze originals from git commit 4c62ab4, so it can be re-run; the life/mana globe glass in the corner art is kept as is.
