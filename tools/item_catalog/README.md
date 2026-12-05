# AOTL item catalog

This review is pinned to the playable Godot branch at `18a21eba0b436c644c5bd57a7e23802421f953d2`. The catalog preserves 62 historic equipment concepts, 16 runtime base keys, six named unique and set records, 28 quest collectible definitions and 100 equipment reward references. Concept records and runtime bases have different IDs. A concept texture becomes a runtime portrait only after an explicit mapping and a style check.

## Item levels and affixes

The proposed AOTL item level caps at 70 and is independent of required character level. Base availability has its own level gate. Eligible affix tiers unlock at item levels 1, 10, 20, 30, 40, 50, 60, and 70. Normal and elite source levels inform drop level. Quest reward levels derive from authored reward context. Per-slot base growth applies to the base value above its unlock level. Fixed named effects keep their existing rules. This follows the separation of drop source, item level, requirements and affix eligibility in [PoE](https://www.poewiki.net/wiki/Item_level) and [PoE 2](https://www.poe2wiki.net/wiki/Item_level). Gates, weights, potency and the cap are AOTL tuning proposals.

The registry follows the slot allocation in [issue #89](https://github.com/mlyons0990/age-of-the-lost/issues/89). Shields get defensive affixes. Weapon profiles exclude resistance and defensive rolls. The leg-armor profile is reserved, and planned non-shield offhand allocations require review. Current game drops, saved IDs, equipment geometry and named effects use their existing runtime rules.

## Quest and artwork review

Quest collectibles use existing receipt IDs. The catalog checks their coverage against authored markers and counts. These are separate from randomly generated equipment rewards. Five Act 1 portrait candidates passed a visual check at 72 pixels for distinct silhouettes, aged AOTL materials, crisp contours and readable contrast. They also passed the 256 × 256 RGBA and transparent-border checks. The remaining 23 quest collectible portraits are open. The 61 historic equipment images remain reviewed candidates pending a current style check, and the historic catalog records one optional arquebus without art. Runtime base and named item portrait mappings remain open. End-to-end game acceptance and catalog-driven generation are still pending.

Run `python tools/item_catalog/build_catalog.py . tools/item_catalog/catalog.json --quest-art tools/item_catalog/quest_art_manifest.json` from a checkout with the pinned catalog inputs. The resulting catalog is a build and art-review artifact.
