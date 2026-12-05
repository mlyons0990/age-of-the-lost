# Hero toon pass (roadmap step 1, 12-05)
- `shaders/hero_toon.gdshader`: painted texture stays the colour source; light is banded into a lit band and a soft-edged
  cool lavender shade band (never black), one crisp highlight on metal, thin warm rim. Carries the armour-tier recolour
  (cloth / metal) and item tint / glow, so gear styling keeps the toon look.
- `shaders/hero_outline.gdshader`: inverted-hull ink line, ~1.4 px on screen (capped at 1.2 cm in the world), coloured
  as a dark warm version of the texture beneath it.
- `scripts/three_d/hero_toon.gd`: converts imported materials on every pilot hero and on held weapons when equipped.
  **F6** toggles it in game for comparison; `--toon=0` on `tests/capture_hero_weapons.gd` captures the old look.
- Tuning knobs (shader uniforms): `band`, `band_soft`, `shade_tint`, `shade_floor`, `lit_gain`, `rim_strength`,
  `spec_strength`, `saturation`; outline `width_px`, `max_width`, `ink`, `ink_mix`.
- QA: `toon_before_after_gamecam_2026-12-05.png` (top old, bottom toon), `toon_gear_tiers_2026-12-05.png`.
- Known: double-sided capes show faint outline speckles in close-ups (not visible at the game camera).
