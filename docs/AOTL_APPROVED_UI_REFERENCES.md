# Approved AOTL HUD and tooltip references

Owner-approved November 30, 2026. Use these references for UI implementation and review under Blueprint Section 13 and Prompt 13. They supersede earlier visual references for the components listed here.

| Reference | What to match |
| --- | --- |
| [Health orb and potion bar](https://drive.google.com/file/d/1Ebi--hU2GI-mfg8nqkaqqzit2Y71eUvX/view?usp=drivesdk) | Lower-left red globe, hooded sculptural surround, antique-gold bezel, separate HP readout, and recessed potion and utility slots. |
| [Mana orb and skill bar](https://drive.google.com/file/d/1KssmYEUIV2mLCQCu8H3xfZXWJMyGffE8/view?usp=drivesdk) | Lower-right blue globe with matching sculptural surround, separate MP readout, and five framed skill icons with dedicated key labels. |
| [Flame Lash tooltip and typography](https://drive.google.com/file/d/1yCSk-k7IKb5TEdubNWiydxqqmMyPc8ip/view?usp=drivesdk) | Shared visual standard for spell and equipment tooltips. Match the charcoal body, antique-gold double frame, centered icon overlapping the top edge, crisp serif title, diamond dividers, and clear stat hierarchy. |
| [Full Crownsfall HUD](https://drive.google.com/file/d/1uJMT_Nm493Azp5h3mLMv1FNQfAJAXWwG/view?usp=drivesdk) | Overall scale and placement. Keep both bar clusters bottom-anchored, the slim XP rail and level marker along the bottom, and the minimap and tracked objectives at upper right. Keep the center clear for combat. |

Use the [full-resolution Flame Lash reference](https://drive.google.com/file/d/1euVgrdRaB-EhsOSUECNusyeHvZs_LVVG/view) for typography and frame comparison. Use crisp serif titles, Cinzel section labels and values, Lato descriptions, and an italic rank or metadata line where applicable. Spells use elemental accents and live effects, costs, cooldowns and ranks. Equipment uses rarity accents and live stats, affixes, requirements and comparison values as applicable. Reuse the same visual frame across both.

Treat sample values and key labels as illustration. Bind HP, MP, XP, skill keys and potion states to runtime data and settings. Ignore phone viewer controls and letterboxing, lab status overlays, the dodge storyboard, and the “Option C” badge in production UI.

For UI review, capture the real Godot HUD and both tooltip types at 1080p and 1440p. Check viewport edges and longer descriptions for clipping. Compare the globe surround, bar artwork, icon and text hierarchy, and HUD placement against the corresponding references. Track the spell tooltip implementation in [PR #95](https://github.com/mlyons0990/age-of-the-lost/pull/95).
