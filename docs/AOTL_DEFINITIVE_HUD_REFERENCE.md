# AOTL definitive HUD and tooltip reference

The owner approved the four November 30, 2026 AOTL images from the 10:44 PM New York conversation as the visual baseline. The full-scene image defines placement. The two lower-HUD close-ups define the globe, frame and slot artwork. The Flame Lash image defines the tooltip and typography. This direction applies when a prior HUD mockup differs. [Team checkpoint](https://github.com/mlyons0990/age-of-the-lost/issues/96)

## Visual acceptance

- **Health and mana** use deeply shaded ruby and cobalt glass, each with a bright glass highlight, an aged bronze ring and the owner-selected figure at the outside edge. The kneeling Warrior belongs to health and the seated Mage with staff and tome belongs to mana. Inset value plates sit over the adjacent bars. Values are live, grouped with commas, and readable with the globes partially depleted.
- **Potion belt** shows five tall glass flasks, normally three ruby and two cobalt, followed by a small inventory tile. Each key occupies a footer under its flask. Counts, cooldowns, key remapping and the utility button remain interactive.
- **Action bar** shows one row of five full-bleed square skill images with slim bronze frames. The active key belongs in its own footer under each square. The default letters are Q, W, E, R and T. The underlying three mouse skill assignments remain available through the bindings panel.
- **Experience** sits in a continuous low bronze channel that joins both HUD groups and extends beneath the button bars. The bright purple fill follows actual XP. A dark bronze lozenge at the center holds the current level.
- **Tooltip** opens above the hovered tile and attaches to it through a downward pointer. A square icon projects from the center of the card top. The sequence is title, small-cap skill heading, school and tags, description, live statistics, effects and an italic rank footer. Thin bronze rules and small diamonds divide the content. Long descriptions wrap without overprinting the effect or rank. Preserve the reference serif title treatment, Cinzel section labels and numeric emphasis, Lato body text, and italic Cinzel rank styling. [Tooltip implementation lane](https://github.com/mlyons0990/age-of-the-lost/pull/95)

Use the four approved images in the design conversation when reviewing pixels. The reference's mobile viewer controls and explanatory typography column are presentation material. For visual signoff, compare the in-game crop at 1920×1080, then verify complete layout at 1280×720, full and drained resources, empty and full XP, key remapping and clipping at the corners. Compare the glass, sculpting, metal colour, frame proportions, font sizing, panel order and tooltip pointer against the close-ups.

## First implementation

Blueprint v2.2 Prompt 13. The first pass changes the Crownsfall 3D HUD frame and controls. Its dark chamfered bars, dedicated key footers, formatted resource inset plates, inventory tile and center experience channel are wired to existing game state. The prior globe, flask and keyplate font assets are placeholders for the exact new artwork and typography. The in-game tooltip needs the integrated reference renderer. Keep the 2D Grimoire renderer work in PR #95 coordinated with this branch.

Use an isolated Godot save directory. Run the fixture at either resolution with Godot 4.6.3.

```bash
godot --headless --path game/crownsfall_lootslice --script res://tests/verify_reference_hud.gd -- 1080
```

Pass `720` for the smaller viewport. Omit `--headless` and add `--shot=/absolute/path/hud.jpg` for a live Crownsfall capture. Add `--painted-navigation-mesh` only when testing with the combined Act 1 navigation review stack. No paid generation was used.

The rendered Crownsfall fixture passed 21 checks at 1920×1080 and 21 at 1280×720 on the combined Act 1 review stack. This verifies layout, data binding and controls. Visual parity remains open for the hooded globes, tall flasks, exact fonts, painted material finishes and anchored tooltip.

[1080p live review](https://drive.google.com/drive/folders/1A6B0b6bIOetCsxDGFEQZfJnLerm-8s3k)

## Campaign tooltip and typography

The in-game action bar now opens a live skill card from the hovered slot. It uses the Cinzel and Lato typefaces and license files already present on the Grimoire review branch. The card uses live learned rank, an equipped upgrade, the configured resource cost and cooldown, and the noncritical damage range from the same calculation used for combat. Support skills omit ordinary damage. Rank caps and cooldowns come from the game rather than the illustrative Flame Lash numbers.

The projecting framed icon, school line, diamond dividers, highlighted effect labels and italic rank footer follow the reference. The downward pointer and hover highlight align to the equipped action tile. Opening inventory, bindings, and modal panels dismisses the card. The desktop captures use a disposable Mage with Kindle to exercise a real burning effect. The interface continues to use the prior globe and flask artwork while their revised assets are prepared.

The Grimoire renderer and rank interaction in #95 have a separate review surface. This gameplay card uses the same fonts and visual hierarchy. Its input and positioning use the Crownsfall action bar, and it leaves the other developer's files untouched.

The rendered Crownsfall fixture passed 31 checks at 1920×1080 and 31 at 1280×720. These include the equipped skill's actual rank and Kindle effect, Cinzel resource plates, the anchored pointer, support-card content, closing on mouse exit or panel open, and no overlap with the mana value.

## Warrior and Mage globes, tall flasks and tooltip detail

The owner selected the original AOTL kneeling Warrior for health and the seated staff-and-tome Mage for mana. The revised cutouts use the darker bronze and smooth ruby and cobalt glass from the reference. Both apertures are normalized to the same circular display diameter. The art cutouts have a transparent matte and the drain masks stop at the visible glass so the resource changes leave the statues and metalwork readable. The two flask textures use the narrow stoppered silhouette from the close-up. The existing five slots still use the regular potion bindings and counts.

The tooltip uses separate school and shape labels on one row, colored effect labels, gold emphasized damage and effect values, and a layered chamfered frame. Its tapered separation bars use inset bronze diamonds. The tooltip still reads damage, mana cost, cooldown, ranks and upgrades from the equipped skill.

The pinned cutout source, crop builder and runtime registration are kept separately. Source build instructions are in the artwork repository. Run the standard Crownsfall fixture with `--shot=/absolute/path/hud.jpg` and optionally `--drained-shot=/absolute/path/drained.jpg` for a real full and partially drained comparison.

Godot 4.6.3 passed 38 checks at both 1920×1080 and 1280×720 on the combined Act 1 stack. The full and partially drained captures verify the new art and tooltip in Crownsfall. Checkpoints include equal square glass bounds, transparent mattes, one-line element tags, contrasting element and damage colors, and clearance from the mana value. The launcher reported the expected software-renderer VSync and 2D MSAA warnings. Final owner visual signoff remains open.

### Current-base reconciliation

The HUD draft incorporates Game base `fe1f54d3f55c622eb7c50cc02770f2f3acef6c76`. It preserves the upstream minimap and quest-panel treatment, including the tracker height fix. The lower bar follows the owner's single visible Q–T row and keeps the other three skills configurable in bindings. The merge also preserves the upstream encounter toast wording.

After reconciliation, the Godot Crownsfall fixture still passed 38 checks at both resolutions. The updated HUD regression passed 75 checks in the Mage, Knight, and legacy rigs, including rebinding, resource drain, click-to-move, and potion and spell controls. The game was tested on the combined Act 1 review workspace. These are HUD checks rather than a full campaign release signoff.

### Flush edges and connected XP rail

The HUD aligns the visible globe outlines to the sides and bottom, using the measured alpha bounds of each sprite. The XP channel extends from the health-side bezel under the belt and skill bar to the mana-side bezel. The lower panels join the rail and the level badge stays centered.

### Statue placement at the screen edges

The original globe-and-statue sprites extend slightly past the sides so the statues themselves cover the edges. The HUD uses the measured sprite bounds and a scaled horizontal overlap. The continuous XP rail joins both groups. The lower HUD recalculates its position when the viewport aspect ratio changes and preserves the equipped skills and bindings.

### Clear globe surrounds

The potion belt and skill bar retain their dark fills and bronze frames. Shaped trim fills the inside corners next to the bezels, including the space beside the T slot, and reaches down to the XP rail. The dark XP rail connects both bars, and its backing ends on the bar side of each globe. The globe art and statues sit directly over the scene with transparent surrounds.
