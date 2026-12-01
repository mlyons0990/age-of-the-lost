# AOTL definitive HUD and tooltip reference

The owner approved the four November 30, 2026 AOTL images from the 10:44 PM New York conversation as the visual baseline. The full-scene image defines placement. The two lower-HUD close-ups define the globe, frame and slot artwork. The Flame Lash image defines the tooltip and typography. This direction applies when a prior HUD mockup differs. [Team checkpoint](https://github.com/mlyons0990/age-of-the-lost/issues/96)

## Visual acceptance

- **Health and mana** use deeply shaded ruby and cobalt glass, each with a bright glass highlight, an aged bronze ring and a hooded figure at the outside edge. Inset value plates sit over the adjacent bars. Values are live, grouped with commas, and readable with the globes partially depleted.
- **Potion belt** shows five tall glass flasks, normally three ruby and two cobalt, followed by a small inventory tile. Each key occupies a footer under its flask. Counts, cooldowns, key remapping and the utility button remain interactive.
- **Action bar** shows one row of five full-bleed square skill images with slim bronze frames. The active key belongs in its own footer under each square. The default letters are Q, W, E, R and T. The underlying three mouse skill assignments remain available through the bindings panel.
- **Experience** sits in a low bronze channel between the two button bars. The bright purple fill follows actual XP. A dark bronze lozenge at the center holds the current level.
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
