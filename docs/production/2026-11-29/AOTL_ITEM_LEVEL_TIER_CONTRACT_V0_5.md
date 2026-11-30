# AOTL item level and ten-tier modifier contract v0.5-design
Owner direction: every ordinary prefix and suffix family has ten tiers, T1 strongest, T10 weakest. Zone and monster level control bounded item level drops; higher item level unlocks stronger tiers but never guarantees them. Normal/magic/rare only; fixed unique/set definitions bypass ordinary rolling. Preserve §10.1 slot rules, no gems, legacy instances and actual rolls.

## Proposed initial tuning (not owner-approved numbers)
Effective source level = clamp(monster level, zone level - 4, zone level + 4), then clamp to 1–70. Ordinary drop range = effective source level - 3 through +1; magic monster +1 upper bound, rare monster +2, boss +3. Clamp bounds to 1–70. Monster rank is not item rarity. Special quest rewards and fixed unique/set drops use authored rules. Choose item level from weighted offsets, initially center-biased; exact distribution pending. Equipment required character level is distinct from ilvl: proposed ordinary requirement = max(base requirement, ilvl - 2), capped 70; eligible bases must meet base requirement <= ilvl. Do not use player level to downscale zone drops. Prevent low-level base appearances in high-level zones only where a validated base progression exists; current 37 archetypes remain reusable. No new gear past level 70 without approval.

## Tier example: armor health
T1: ilvl >= 70, +126–150 HP, weight 150
T2: ilvl >= 63, +106–125 HP, weight 250
T3: ilvl >= 56, +86–105 HP, weight 350
T4: ilvl >= 49, +76–85 HP, weight 450
T5: ilvl >= 42, +61–75 HP, weight 550
T6: ilvl >= 35, +46–60 HP, weight 650
T7: ilvl >= 28, +31–45 HP, weight 750
T8: ilvl >= 18, +26–30 HP, weight 850
T9: ilvl >= 10, +11–25 HP, weight 950
T10: ilvl >= 1, +5–10 HP, weight 1000

## Generation order
1. Resolve zone, actual monster level/rank and loot table. 2. Roll bounded ilvl. 3. Select eligible base and rarity. 4. For normal/magic/rare, select prefix/suffix count and eligible modifier family by slot, subtype, incompatibility group and family weight. 5. Select eligible tier within family by tier weight (all unlocked lower tiers remain eligible); roll value in that tier's range. 6. Persist base ID, ilvl, required level, rarity, modifier ID/tier/value, seed, schema version, instance GUID. Fixed unique/set bypass steps 4–5. Never reroll existing saved equipment on load or balance update. Reject invalid tier or slot before commit. Avoid family weight inflation merely because more tiers unlock. Tooltip shows item level and required level separately; optional advanced view shows T1–T10 and range.

## Validation
Enumerated 15609 proposed source/rank/item-level combinations; bounds and cumulative tier eligibility passed. This is a design-only contract, not a migration of v0.4 registry or Godot runtime. Existing registry needs ten individually authored tier rows per family, proper subtype restrictions and tests for weighted selection, impossible pools and save compatibility. Numerical health example and rank bands are provisional; actual balance requires combat tests. No paid credits.
