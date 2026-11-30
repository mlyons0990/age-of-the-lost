# Procedural loot v0.6 implementation checkpoint
Prompt 10 / issue #89. Isolated branch feat/procedural-loot-v0-6 from main; systems.gd inspected blob a1568186e259b6f0890cf7476b746e305f64656d.
Added scripts/procedural_tiers.gd, tests/procedural_tiers_v06.gd, scripts/procedural_affixes.gd.
Tier kernel uses approved 20% T1 target, proposed remaining weights/gates, uniform drop band pending tuning. JS reference verified 70 levels; engine test NOT RUN.
Affix module is deliberately inactive: 11 supported-stat families only, provisional ranges; pool shortages prevent 3/3 on many slots. No unsupported stats activated, no legacy save changes. Focus offensive spell power is provisional pending subtype review. Workbench candidate is pure and does not debit or save; never expose as live crafting until atomic transaction and validation. Existing generator remains unchanged.
Next: complete slot registry and gameplay stat bindings, verify current main save/quest paths and character cap, integrate under opt-in flag only after headless QA. Command from project root: godot --headless --path . --script res://tests/procedural_tiers_v06.gd. Actual engine test not executed. No paid credits. No merge.
