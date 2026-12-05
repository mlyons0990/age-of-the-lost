"""Build a review catalog from the current AOTL source records."""
import argparse
import json
from pathlib import Path

BASELINE = "18a21eba0b436c644c5bd57a7e23802421f953d2"
TAXONOMY = "art/item_taxonomy/2026-11-12"
GAME_DATA = "game/crownsfall_lootslice/data"
SHIELDS = {"shield", "buckler", "tower_shield", "kite_shield"}
ARMOR_SLOTS = {"head": "helm", "chest": "armor", "gloves": "gloves", "boots": "boots", "belt": "belt"}
RUNTIMES = {
    "weapon": "weapon", "staff": "caster_weapon", "wand": "caster_weapon",
    "focus": "caster_offhand", "offhand": "shield", "robe": "armor", "hood": "helm",
    "wraps": "gloves", "slippers": "boots", "ring": "ring",
}
BASE_UNLOCKS = {
    "two_hand_melee": 8, "ranged": 5, "one_hand_melee": 1, "caster": 1, "off_hand": 3,
    "jewelry": 4, "armor_cloth": 1, "armor_leather": 1, "armor_mail": 1, "armor_plate": 1,
}
OTHER_PICKUPS = (
    {"id": "health_potion", "name": "Health Potion", "kind": "consumable",
     "runtime_storage": "potions.health", "stack_cap": 99, "art_status": "approved_hud_ground_review_open"},
    {"id": "mana_potion", "name": "Mana Potion", "kind": "consumable",
     "runtime_storage": "potions.mana", "stack_cap": 99, "art_status": "approved_hud_ground_review_open"},
    {"id": "gold", "name": "Gold", "kind": "currency",
     "runtime_storage": "gold", "art_status": "item_portrait_missing"},
)
CAP = 70
GATES = (1, 10, 20, 30, 40, 50, 60, 70)
# Approved allocations from issue #89, with AOTL-specific values for tuning review.
AFFIXES = (
    ("added_physical", ("weapon",), "prefix", 3, 110),
    ("offensive_element", ("weapon", "caster_weapon", "ring", "amulet", "gloves"), "prefix", 2, 75),
    ("spell_power", ("caster_weapon", "caster_offhand", "ring", "amulet", "gloves"), "prefix", 3, 100),
    ("attack_speed_pct", ("weapon", "gloves", "ring", "amulet"), "suffix", 2, 55),
    ("cast_speed_pct", ("gloves", "caster_weapon", "caster_offhand", "ring", "amulet"), "suffix", 2, 55),
    ("crit_chance_pct", ("weapon", "caster_weapon", "gloves", "ring", "amulet"), "suffix", 1, 45),
    ("crit_damage_pct", ("weapon", "caster_weapon", "ring", "amulet"), "suffix", 3, 40),
    ("armor", ("shield", "helm", "armor", "legs", "boots"), "prefix", 5, 100),
    ("maximum_life", ("helm", "armor", "legs", "boots", "belt", "ring", "amulet"), "prefix", 5, 105),
    ("resistance_pct", ("shield", "helm", "armor", "legs", "boots", "belt", "ring", "amulet"), "suffix", 3, 65),
    ("block_pct", ("shield",), "suffix", 1, 45),
    ("defensive_attribute", ("shield", "helm", "belt", "ring", "amulet"), "suffix", 2, 60),
    ("offensive_attribute", ("helm", "ring", "amulet"), "suffix", 2, 55),
    ("mitigation_pct", ("armor",), "suffix", 1, 35),
    ("movement_speed_pct", ("boots",), "prefix", 2, 45),
    ("potion_effect_pct", ("belt",), "suffix", 2, 45),
)
# Only these effects are consumed by the current stats system.
RUNTIME_STATS = {
    "added_physical": ("dmg", "Physical Damage", 1.0),
    "spell_power": ("spell_power", "Spell Power", 1.0),
    "crit_chance_pct": ("crit", "Critical Strike Chance", 0.01),
    "armor": ("armor", "Armour", 1.0),
    "maximum_life": ("hp", "Maximum Life", 1.0),
    "defensive_attribute": ("vitality", "Vitality", 1.0),
    "offensive_attribute": ("strength", "Strength", 1.0),
}

# Flat gain in basis points of the base value for each item level above the base unlock.
BASE_GROWTH = {"weapon": 125, "caster_weapon": 115, "shield": 95, "caster_offhand": 85,
               "helm": 75, "armor": 125, "legs": 100, "gloves": 65, "boots": 70,
               "belt": 55, "ring": 45, "amulet": 55}


def read(root, name):
    if (root / name).is_file():
        return json.loads((root / name).read_text())
    path = f"{TAXONOMY}/catalog.json" if name == "taxonomy.source" else f"{GAME_DATA}/{Path(name).stem}.json"
    return json.loads((root / path).read_text())


def taxonomy_profile(entry):
    group, kind = entry["group"], entry["type"]
    if group.startswith("armor_"):
        return ARMOR_SLOTS[kind.split("_")[-1]]
    if group == "jewelry":
        return kind
    if group == "off_hand":
        if kind in SHIELDS:
            return "shield"
        if kind == "quiver":
            return "quiver"  # Slot allocation awaits owner design review.
        return "caster_offhand"
    return "caster_weapon" if group == "caster" else "weapon"


def art(path, state):
    return {"status": state, "path": path, "style_accepted": False}


def build(source, art_manifest, equipment_art, variants):
    taxonomy = read(source, "taxonomy.source")["entries"]
    runtime = read(source, "item_base_definitions.source")
    quests = read(source, "quests.source")["quests"]
    unique = read(source, "unique_and_set_proposals.source")["items"]
    unique_runtime = read(source, "runtime_unique_definitions.source")
    profiles = {
        profile: {
            "base_growth_basis_points_per_ilvl": growth,
            "affixes": [a[0] for a in AFFIXES if profile in a[1]],
            "approval": ("reserved_slot" if profile == "legs" else
                         "needs_affix_approval" if profile == "caster_offhand" else "candidate_values"),
        }
        for profile, growth in BASE_GROWTH.items()
    }
    equipment = []
    for entry in taxonomy:
        profile = taxonomy_profile(entry)
        path = entry.get("texture_path")
        equipment.append({
            "id": entry["asset_id"], "name": entry["name"], "kind": "equipment",
            "source_kind": "taxonomy_concept", "family": entry["group"], "type": entry["type"],
            "footprint": entry["cells"], "profile": profile,
            "candidate_base_unlock_item_level": BASE_UNLOCKS[entry["group"]],
            "runtime_enabled": entry["runtime_enabled"],
            "art": art(f"{TAXONOMY}/{path}" if path else None,
                       "historic_reviewed_candidate" if path else "missing"),
        })
    for item_id, entry in runtime.items():
        equipment.append({
            "id": item_id, "name": entry["name"], "kind": "equipment",
            "source_kind": "runtime_base", "footprint": entry["footprint"],
            "destination": entry["equipment_destination"], "two_handed": entry["two_handed"],
            "profile": RUNTIMES.get(item_id, entry["equipment_destination"]),
            "runtime_enabled": True, "source_rules": entry, "candidate_base_unlock_item_level": 1,
            "art": art(None, "runtime_portrait_requires_style_review"),
        })
    for entry in unique:
        existing = unique_runtime.get(entry["id"])
        # Reuse shipping definitions without applying ordinary affixes or changing the requirement.
        equipment.append({
            **entry, "kind": "equipment", "source_kind": "named_equipment",
            "footprint": runtime[existing["base"]]["footprint"] if existing else None,
            "runtime_enabled": existing is not None, "profile": "fixed_effect",
            "art": art(None, "runtime_portrait_requires_style_review" if existing else "missing"),
        })
    collectibles = []
    rewards = []
    for quest in quests:
        if quest.get("item_name"):
            markers = [m for step in quest["steps"].values() for m in step.get("markers", []) if m.get("page")]
            receipts = list(dict.fromkeys(m["page"] for m in markers))
            assert len(receipts) == quest["count"], (quest["id"], receipts)
            proposal = art_manifest.get(quest["id"])
            collectibles.append({
                "id": quest["id"], "name": quest["item_name"], "kind": "quest",
                "zone": quest["zone_id"], "world_zones": list(dict.fromkeys(m["zone"] for m in markers)),
                "count": quest["count"], "receipt_ids": receipts, "runtime_storage": "quest_receipts",
                "item_level": None, "equip_requirement": None, "affixes": [],
                "art": proposal if proposal else art(None, "missing"),
            })
        if quest["reward"].get("item_rarity") is not None:
            rewards.append({
                "quest_id": quest["id"], "rarity_index": quest["reward"]["item_rarity"],
                "selection": "runtime_equipment_reward",
            })
    # Review a candidate with the same entry constraints as upcoming runtime work.
    assert len({entry["id"] for entry in equipment}) == len(equipment)
    variants_by_source = {row["source_asset_id"]: (v_id, row) for v_id, row in variants.items()}
    present = {entry["id"] for entry in equipment}
    for source_id in sorted(set(variants_by_source) - present):
        _, row = variants_by_source[source_id]
        assert (row.get("held_model") or row.get("outfit_model")) and source_id in equipment_art
        equipment.append({
            "id": source_id, "name": row["name"], "kind": "equipment",
            "source_kind": "fitted_relic_base" if row.get("held_model") else "fitted_outfit_base",
            "footprint": row["footprint"],
            "profile": RUNTIMES.get(row["slot"], row["slot"]), "runtime_enabled": False,
        })
    assert set(equipment_art).issubset({entry["id"] for entry in equipment})
    for entry in equipment:
        if entry["id"] in equipment_art:
            entry["art"] = equipment_art[entry["id"]]
        if entry["id"] in variants_by_source:
            v_id, row = variants_by_source[entry["id"]]
            assert entry["footprint"] == row["footprint"] and entry["art"]["style_accepted"]
            entry["candidate_base_unlock_item_level"] = row["minimum_item_level"]
            entry["runtime_enabled"] = True
            entry["runtime_variant"] = {"id": v_id, **row}
    assert all(entry["art"]["path"] for entry in equipment if entry["art"]["style_accepted"])
    assert set(art_manifest).issubset({entry["id"] for entry in collectibles})
    assert all(entry["profile"] in profiles or entry["profile"] in {"quiver", "fixed_effect"} for entry in equipment)
    assert all(entry["art"]["path"] for entry in collectibles if entry["art"]["style_accepted"])
    assert all(a[0] not in profiles["weapon"]["affixes"] for a in AFFIXES if a[0] in
               {"armor", "maximum_life", "resistance_pct", "block_pct", "defensive_attribute"})
    return {
        "schema_version": 1, "baseline": BASELINE, "status": "catalog_and_balance_review",
        "reference": ["https://www.poewiki.net/wiki/Item_level", "https://www.poe2wiki.net/wiki/Item_level"],
        "scaling": {
            "candidate_item_level_cap": CAP, "tier_unlock_item_levels": list(GATES),
            "base_unlock_varies_by_base": True,
            "item_level_independent_of_required_character_level": True,
            "drop_source_level_offsets": {"normal": 0, "magic": 1, "rare": 2, "unique": 2},
            "reward_level_source": "authored quest or reward context",
            "affix_limits": {"normal": [0, 0], "magic": [1, 1], "rare": [3, 3]},
            "affix_limit_order": ["prefixes", "suffixes"],
            "runtime_affixes": sorted(RUNTIME_STATS),
            "notes": "Only registry entries with a runtime stat roll in the review build. Fixed named effects and quest receipts use their own rules.",
        },
        "profiles": profiles,
        "affixes": affix_registry()["affixes"],
        "equipment": equipment, "quest_collectibles": collectibles, "quest_equipment_rewards": rewards,
        "other_pickups": [
            {**entry, "item_level": None, "equip_requirement": None, "affixes": []} for entry in OTHER_PICKUPS
        ],
    }


def affix_registry():
    return {
        "schema_version": 1,
        "profiles_by_base": {
            "amulet": "amulet", "armor": "armor", "belt": "belt", "boots": "boots",
            "focus": "caster_offhand", "gloves": "gloves", "helm": "helm", "hood": "helm",
            "offhand": "shield", "ring": "ring", "robe": "armor", "slippers": "boots",
            "staff": "caster_weapon", "wand": "caster_weapon", "weapon": "weapon", "wraps": "gloves",
        },
        "rarity_caps": [
            {"prefix": 0, "suffix": 0}, {"prefix": 1, "suffix": 1},
            {"prefix": 3, "suffix": 3}, {"prefix": 3, "suffix": 3},
        ],
        "affixes": {
            affix: {
                "allowed_profiles": list(slots), "position": position, "exclusive_group": affix,
                "weight": weight,
                "tiers": [
                    {"tier": i, "minimum_item_level": level, "range": [unit * i, unit * i + unit - 1]}
                    for i, level in enumerate(GATES, 1)
                ],
                **({"runtime": dict(zip(("stat", "label", "multiplier"), RUNTIME_STATS[affix]))}
                   if affix in RUNTIME_STATS else {}),
            }
            for affix, slots, position, unit, weight in AFFIXES
        },
    }


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--quest-art", type=Path)
    parser.add_argument("--equipment-art", type=Path)
    parser.add_argument("--variants", type=Path)
    parser.add_argument("--affix-registry", type=Path)
    args = parser.parse_args()
    manifest = json.loads(args.quest_art.read_text()) if args.quest_art else {}
    equipment_art = json.loads(args.equipment_art.read_text()) if args.equipment_art else {}
    variants = json.loads(args.variants.read_text()) if args.variants else {}
    result = build(args.source, manifest, equipment_art, variants)
    args.output.write_text(json.dumps(result, indent=2) + "\n")
    if args.affix_registry:
        args.affix_registry.write_text(json.dumps(affix_registry(), indent=2) + "\n")


if __name__ == "__main__":
    main()
