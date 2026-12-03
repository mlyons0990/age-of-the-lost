# AOTL Lorecasting expansion v0.2
Additive design delta; preserve all 26 v0.1 spell IDs. Narrative Bible §24 names four suggested rare dungeons and seven regulators; new encounters, spell names and effects below are proposals, not established history. Five active slots, eight classes, no additional resource, witness-only events untouched. No mandatory campaign/ending evidence in rare dungeons.

## Rare entrance lifecycle
Proposed deterministic eligibility by zone, act, save and discovery state. Entrance is rare, not merely a rare boss; seed stable within exploration session, no clock manipulation or paid rerolls. No forced waiting: optional clue and bounded opportunity/revisit fallback, exact probability pending tests. Once entered, preserve instance and exit until explicit abandon/completion. On death/reload restore safe checkpoint, preserve committed discoveries; no duplicate reward. Rare powers are sidegrades, never required for progression. All four dungeon names are existing Bible suggestions; locations and bosses below provisional.

### The Orchard at Midnight (Act II)
Entrance: An orchard path briefly aligns with an historical hunting route; proposed entrance from eligible western woodland.
Encounter: Reconstruct the hunters' route; optional encounter against a corrupted hunting echo, not a named historical person.
Completion: Recover a hunting record at the final clearing.
Safe exit after completion or abandonment; entry snapshot persists until explicit reset; no stranded save.

### Daro's Unlisted Workshop (Act III)
Entrance: A concealed workshop door appears during an eligible Golden Age reconstruction.
Encounter: Restore disconnected workstations; face an unstable maintenance mechanism.
Completion: Recover an unlisted labor record.
Safe exit after completion or abandonment; entry snapshot persists until explicit reset; no stranded save.

### The Rain King's Vault (Act V)
Entrance: An intermittent passage appears near a suitable displaced flood-defense structure.
Encounter: Route water defenses; confront a damaged regulator echo.
Completion: Recover flood-defense schematics.
Safe exit after completion or abandonment; entry snapshot persists until explicit reset; no stranded save.

### The Unfinished Republic (Act VI)
Entrance: A rare assembly chamber surfaces near a compatible historical crossing.
Encounter: Recover competing testimony; stop an unstable dismantling prototype.
Completion: Recover the safeguards record without forcing witness consent.
Safe exit after completion or abandonment; entry snapshot persists until explicit reset; no stranded save.

## Additional spells
- Midnight Hunt (lore.midnight_hunt) — Act 2, The Orchard at Midnight, 24s cooldown, direction. Mark a visible foe for 5s; next manual direct hit creates a spectral arrow from cast origin, capped at 0.6 normalized power; no mark transfer.
- Orchard's Stillness (lore.orchard_s_stillness) — Act 2, The Orchard at Midnight, 30s cooldown, ground. Create a 3s stillness field; first entering enemy is slowed; next manual hit consumes field for a bounded burst.
- Daro's Unlisted Design (lore.daro_s_unlisted_design) — Act 3, Daro's Unlisted Workshop, 28s cooldown, ground. Manifest one nonblocking tool construct for 4s; next manual direct hit commands one line pulse. No autonomous firing.
- Hands That Built the Age (lore.hands_that_built_the_age) — Act 3, Daro's Unlisted Workshop, 32s cooldown, self. Next eligible incoming hit creates a small absorb shield capped at 10% max health; next manual attack releases unused absorb as capped force, not both.
- Rain King's Deluge (lore.rain_king_s_deluge) — Act 5, The Rain King's Vault, 30s cooldown, direction. Create a directed surge that pushes eligible foes and deals one hit; bosses receive poise; no water terrain change.
- Crown of the Floodwall (lore.crown_of_the_floodwall) — Act 5, The Rain King's Vault, 36s cooldown, ground. Place a short nonblocking floodwall that reduces first eligible hostile projectile damage per ally; no ownership transfer.
- Unfinished Accord (lore.unfinished_accord) — Act 6, The Unfinished Republic, 35s cooldown, self. Next two distinct manual attacks each contribute one record; third manual cast releases one split area pulse; no forced identity merge.
- The People's Safeguard (lore.the_people_s_safeguard) — Act 6, The Unfinished Republic, 38s cooldown, ground. Protect up to 3 allies against one eligible displacement for 4s; boss scripted mechanics unchanged.
- Growth: Green Season (lore.growth_green_season) — Act 6, Greenwood Fracture, 24s cooldown, ground. Create a small patch that heals allies for a capped total and slows eligible enemies; does not create a Druid seed.
- Flow: Bellwater Current (lore.flow_bellwater_current) — Act 6, Bellwater, 22s cooldown, direction. Send a narrow current along aim; move eligible targets slightly, one hit per target.
- Passage: Greywake Beacon (lore.passage_greywake_beacon) — Act 6, Greywake, 26s cooldown, ground. Place legal beacon for 4s; same slot recast returns to beacon; shares cooldown group with First Anchor.
- Balance: Thermal Equilibrium (lore.balance_thermal_equilibrium) — Act 6, Blackpine, 28s cooldown, self. Reduce one incoming fire or frost hit by capped amount; next manual attack releases a neutral pulse proportional to absorption.
- Form: Riftglass Facet (lore.form_riftglass_facet) — Act 6, Riftglass, 25s cooldown, ground. Create one visual prism; next eligible manual ranged hit redirects bounded secondary pulse to aimed legal target; melee alternative releases from prism on direct hit.
- Boundary: Sentinel's Line (lore.boundary_sentinel_s_line) — Act 6, The Sentinel's Wall, 32s cooldown, ground. Create a nonblocking ward line for 3s; first eligible hostile crossing is slowed, allies get one capped absorb.
- Continuity: Timekeeper's Seal (lore.continuity_timekeeper_s_seal) — Act 6, The Last Timekeeper, 35s cooldown, self. Preserve one existing Lorecasting preparation for up to 2 extra seconds, never class resource, cooldown or health rewind; if none exists, apply minor shield.

## Candidate equipment interactions
- Vael's Remembered Signet (ring): After actual shield absorption, aim next manual class attack to direct its existing poise pulse; replaces automatic release, no extra damage. Linked spell: lore.vael_s_last_stand.
- Daro's Brass Measure (amulet): Manual construct pulse can originate at caster or construct via aim context; shared budget. Linked spell: lore.daro_s_unlisted_design.
- Rain King's Tread (boots): Surge leaves a brief movement-safe current for caster; no offensive ordinary boot affixes; unique mechanic requires owner approval under §10.1. Linked spell: lore.rain_king_s_deluge.
- The Unlisted Ledger (amulet): Recorded hit may be released from one prior legal position; no extra echo. Linked spell: lore.elyndor_s_marginalia.
All gear is a design candidate only; no v0.3 IDs guessed or migrated. Ordinary affix matrix remains binding; unique slot exceptions require explicit approval. No extra active slots, no duplicate damage, no recursive triggers. Regulator spell reward only after confirmed corresponding flag; exact quest bindings pending. Rare spell reward requires authored memory completion, not ambient witness. QA: eight classes, invalid targets, save/reload, entrance expiry, abandon, duplicate unlock, cooldown swaps, no scripted encounter bypass, no mandatory rare evidence. Runtime NOT RUN.
