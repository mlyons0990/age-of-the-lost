# AOTL class interaction design v0.1
Status: DESIGN DRAFT — not runtime implementation. Source: approved blueprint §11.1 / Prompt 11, CLASS-08 #90, ITEM-AFFIX-01 #89. Eight base names, level-40/60 names, Mage L20 names and 10 heroic points are approved. All other L20 names, skill labels, mechanics and balance are proposed; bind to verified skill IDs before implementation. Five equipped active slots; no gems or automatic standalone signature passive. All advancement choices modify equipped actives/talents/resources; no additional buttons. L60 selection opens tree; points awarded L61–70. All 3×3×3 paths per class are design targets, not proven compatible.

## Composition contract
L20 defines discipline reaction; L40 transforms delivery/trigger; L60 supplies a distinct heroic conversion or payoff. L60 effects must work with all nine earlier combinations via explicit typed tags, not replace the earlier choice. Only manual casts may initiate secondary effects unless specifically authorized; secondary effects cannot recursively trigger themselves. Enforce event origin, target limits, resource caps/expiry, cooldowns, boss alternatives, summon limits and deterministic ordering. No changes to item affix rules. All names of unverified skills are placeholders. No paid credits.

## Warrior — Plate, Rage
Proposed starter skill roles: Cleave, Shield Bash, Charge, Warcry, Heavy Strike.

| L20 discipline | Identity | Berserker | Warlord | Dreadknight |
|---|---|---|---|---|
| Weaponmaster | Weapon sequences and heavy strikes | Alternate weapon attacks build momentum; spend it on a sweeping finisher. | Weapon finishers extend Warcry effects on enemies struck. | Heavy strikes consume bleed stacks to release a dark shockwave. |
| Vanguard | Blocking and retaliation | Successful blocks feed Rage for a counterattack instead of requiring damage taken. | Shield Bash spreads a short Warcry mark to nearby enemies. | Blocked attacks store a dark retaliation charge released by Shield Bash. |
| Fury | Rage generation and bleeding | Bleeding kills refund a portion of Rage spent on a finisher. | Warcries trigger a controlled bleed tick on marked foes. | Spend Rage to harvest bleeds into a pursuing spectral slash. |

### Heroic choices
- **Worldbreaker**: Store impact from finishers; next heavy attack releases a directional fracture.
- **Ironclad**: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
- **Bloodreaver**: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.

### Combined paths (27)
| L20 | L40 | L60 | Interaction contract |
|---|---|---|---|
| Weaponmaster | Berserker | Worldbreaker | Alternate weapon attacks build momentum; spend it on a sweeping finisher. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture. |
| Weaponmaster | Berserker | Ironclad | Alternate weapon attacks build momentum; spend it on a sweeping finisher. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them. |
| Weaponmaster | Berserker | Bloodreaver | Alternate weapon attacks build momentum; spend it on a sweeping finisher. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow. |
| Weaponmaster | Warlord | Worldbreaker | Weapon finishers extend Warcry effects on enemies struck. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture. |
| Weaponmaster | Warlord | Ironclad | Weapon finishers extend Warcry effects on enemies struck. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them. |
| Weaponmaster | Warlord | Bloodreaver | Weapon finishers extend Warcry effects on enemies struck. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow. |
| Weaponmaster | Dreadknight | Worldbreaker | Heavy strikes consume bleed stacks to release a dark shockwave. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture. |
| Weaponmaster | Dreadknight | Ironclad | Heavy strikes consume bleed stacks to release a dark shockwave. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them. |
| Weaponmaster | Dreadknight | Bloodreaver | Heavy strikes consume bleed stacks to release a dark shockwave. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow. |
| Vanguard | Berserker | Worldbreaker | Successful blocks feed Rage for a counterattack instead of requiring damage taken. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture. |
| Vanguard | Berserker | Ironclad | Successful blocks feed Rage for a counterattack instead of requiring damage taken. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them. |
| Vanguard | Berserker | Bloodreaver | Successful blocks feed Rage for a counterattack instead of requiring damage taken. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow. |
| Vanguard | Warlord | Worldbreaker | Shield Bash spreads a short Warcry mark to nearby enemies. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture. |
| Vanguard | Warlord | Ironclad | Shield Bash spreads a short Warcry mark to nearby enemies. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them. |
| Vanguard | Warlord | Bloodreaver | Shield Bash spreads a short Warcry mark to nearby enemies. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow. |
| Vanguard | Dreadknight | Worldbreaker | Blocked attacks store a dark retaliation charge released by Shield Bash. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture. |
| Vanguard | Dreadknight | Ironclad | Blocked attacks store a dark retaliation charge released by Shield Bash. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them. |
| Vanguard | Dreadknight | Bloodreaver | Blocked attacks store a dark retaliation charge released by Shield Bash. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow. |
| Fury | Berserker | Worldbreaker | Bleeding kills refund a portion of Rage spent on a finisher. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture. |
| Fury | Berserker | Ironclad | Bleeding kills refund a portion of Rage spent on a finisher. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them. |
| Fury | Berserker | Bloodreaver | Bleeding kills refund a portion of Rage spent on a finisher. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow. |
| Fury | Warlord | Worldbreaker | Warcries trigger a controlled bleed tick on marked foes. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture. |
| Fury | Warlord | Ironclad | Warcries trigger a controlled bleed tick on marked foes. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them. |
| Fury | Warlord | Bloodreaver | Warcries trigger a controlled bleed tick on marked foes. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow. |
| Fury | Dreadknight | Worldbreaker | Spend Rage to harvest bleeds into a pursuing spectral slash. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture. |
| Fury | Dreadknight | Ironclad | Spend Rage to harvest bleeds into a pursuing spectral slash. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them. |
| Fury | Dreadknight | Bloodreaver | Spend Rage to harvest bleeds into a pursuing spectral slash. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow. |

## Mage — Cloth, Mana
Proposed starter skill roles: Fireball, Frostbolt, Arcane Pulse, Blink, Barrier.

| L20 discipline | Identity | Aethercaller | Chronomancer | Spellweaver |
|---|---|---|---|---|
| Fire | Burning layers and detonations | Burning targets seed celestial sparks; the next Fire spell detonates them. | Store a portion of burn damage in a timed echo; Fireball releases it. | Alternate Fire spells to fuse a traveling flame and a detonation. |
| Frost | Chill, shards and shatter | Shattering ice launches celestial shards toward chilled targets. | Delay shatter until a second Frost cast; release stored damage together. | Combine Frost casts to create a movable ice wall that shatters on impact. |
| Arcane | Arcane charges and sequencing | Arcane charge spend creates a constellation; the next spell connects its stars. | Store the last charge-spending cast as a bounded delayed echo. | Combine two distinct Arcane spell tags into a single augmented cast. |

### Heroic choices
- **Celestarch**: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
- **Eonweaver**: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
- **Archon**: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.

### Combined paths (27)
| L20 | L40 | L60 | Interaction contract |
|---|---|---|---|
| Fire | Aethercaller | Celestarch | Burning targets seed celestial sparks; the next Fire spell detonates them. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it. |
| Fire | Aethercaller | Eonweaver | Burning targets seed celestial sparks; the next Fire spell detonates them. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves. |
| Fire | Aethercaller | Archon | Burning targets seed celestial sparks; the next Fire spell detonates them. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag. |
| Fire | Chronomancer | Celestarch | Store a portion of burn damage in a timed echo; Fireball releases it. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it. |
| Fire | Chronomancer | Eonweaver | Store a portion of burn damage in a timed echo; Fireball releases it. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves. |
| Fire | Chronomancer | Archon | Store a portion of burn damage in a timed echo; Fireball releases it. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag. |
| Fire | Spellweaver | Celestarch | Alternate Fire spells to fuse a traveling flame and a detonation. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it. |
| Fire | Spellweaver | Eonweaver | Alternate Fire spells to fuse a traveling flame and a detonation. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves. |
| Fire | Spellweaver | Archon | Alternate Fire spells to fuse a traveling flame and a detonation. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag. |
| Frost | Aethercaller | Celestarch | Shattering ice launches celestial shards toward chilled targets. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it. |
| Frost | Aethercaller | Eonweaver | Shattering ice launches celestial shards toward chilled targets. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves. |
| Frost | Aethercaller | Archon | Shattering ice launches celestial shards toward chilled targets. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag. |
| Frost | Chronomancer | Celestarch | Delay shatter until a second Frost cast; release stored damage together. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it. |
| Frost | Chronomancer | Eonweaver | Delay shatter until a second Frost cast; release stored damage together. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves. |
| Frost | Chronomancer | Archon | Delay shatter until a second Frost cast; release stored damage together. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag. |
| Frost | Spellweaver | Celestarch | Combine Frost casts to create a movable ice wall that shatters on impact. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it. |
| Frost | Spellweaver | Eonweaver | Combine Frost casts to create a movable ice wall that shatters on impact. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves. |
| Frost | Spellweaver | Archon | Combine Frost casts to create a movable ice wall that shatters on impact. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag. |
| Arcane | Aethercaller | Celestarch | Arcane charge spend creates a constellation; the next spell connects its stars. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it. |
| Arcane | Aethercaller | Eonweaver | Arcane charge spend creates a constellation; the next spell connects its stars. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves. |
| Arcane | Aethercaller | Archon | Arcane charge spend creates a constellation; the next spell connects its stars. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag. |
| Arcane | Chronomancer | Celestarch | Store the last charge-spending cast as a bounded delayed echo. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it. |
| Arcane | Chronomancer | Eonweaver | Store the last charge-spending cast as a bounded delayed echo. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves. |
| Arcane | Chronomancer | Archon | Store the last charge-spending cast as a bounded delayed echo. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag. |
| Arcane | Spellweaver | Celestarch | Combine two distinct Arcane spell tags into a single augmented cast. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it. |
| Arcane | Spellweaver | Eonweaver | Combine two distinct Arcane spell tags into a single augmented cast. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves. |
| Arcane | Spellweaver | Archon | Combine two distinct Arcane spell tags into a single augmented cast. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag. |

## Rogue — Leather, Energy
Proposed starter skill roles: Quick Strike, Poison Blade, Shadow Step, Fan of Knives, Evasion.

| L20 discipline | Identity | Riftblade | Nightblade | Venomancer |
|---|---|---|---|---|
| Assassin | Execution marks | Marked targets open a short-lived rift; next dash strike exits beside them. | A marked target's defeat creates one shadow that attacks another mark. | Execution marks concentrate existing poison into a single burst. |
| Saboteur | Poison and traps | Remote trap triggers open a rift to a second armed trap. | Shadow Step leaves a decoy that can trigger one trap. | Traps spread one poison stack to targets hit by a manual strike. |
| Duelist | Parry and combo finishers | Parry opens a rift behind the attacker for a finisher. | A successful parry creates a shadow that mirrors the next finisher. | Alternating combo attacks apply complementary toxins; finisher consumes them. |

### Heroic choices
- **Phantomblade**: Manual finishers command one shadow echo from a saved position.
- **Deathwhisper**: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction.
- **Voidstrider**: Place a return anchor on mobility use; recast via the same slot to return and strike along the path.

### Combined paths (27)
| L20 | L40 | L60 | Interaction contract |
|---|---|---|---|
| Assassin | Riftblade | Phantomblade | Marked targets open a short-lived rift; next dash strike exits beside them. Heroic payoff: Manual finishers command one shadow echo from a saved position. |
| Assassin | Riftblade | Deathwhisper | Marked targets open a short-lived rift; next dash strike exits beside them. Heroic payoff: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction. |
| Assassin | Riftblade | Voidstrider | Marked targets open a short-lived rift; next dash strike exits beside them. Heroic payoff: Place a return anchor on mobility use; recast via the same slot to return and strike along the path. |
| Assassin | Nightblade | Phantomblade | A marked target's defeat creates one shadow that attacks another mark. Heroic payoff: Manual finishers command one shadow echo from a saved position. |
| Assassin | Nightblade | Deathwhisper | A marked target's defeat creates one shadow that attacks another mark. Heroic payoff: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction. |
| Assassin | Nightblade | Voidstrider | A marked target's defeat creates one shadow that attacks another mark. Heroic payoff: Place a return anchor on mobility use; recast via the same slot to return and strike along the path. |
| Assassin | Venomancer | Phantomblade | Execution marks concentrate existing poison into a single burst. Heroic payoff: Manual finishers command one shadow echo from a saved position. |
| Assassin | Venomancer | Deathwhisper | Execution marks concentrate existing poison into a single burst. Heroic payoff: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction. |
| Assassin | Venomancer | Voidstrider | Execution marks concentrate existing poison into a single burst. Heroic payoff: Place a return anchor on mobility use; recast via the same slot to return and strike along the path. |
| Saboteur | Riftblade | Phantomblade | Remote trap triggers open a rift to a second armed trap. Heroic payoff: Manual finishers command one shadow echo from a saved position. |
| Saboteur | Riftblade | Deathwhisper | Remote trap triggers open a rift to a second armed trap. Heroic payoff: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction. |
| Saboteur | Riftblade | Voidstrider | Remote trap triggers open a rift to a second armed trap. Heroic payoff: Place a return anchor on mobility use; recast via the same slot to return and strike along the path. |
| Saboteur | Nightblade | Phantomblade | Shadow Step leaves a decoy that can trigger one trap. Heroic payoff: Manual finishers command one shadow echo from a saved position. |
| Saboteur | Nightblade | Deathwhisper | Shadow Step leaves a decoy that can trigger one trap. Heroic payoff: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction. |
| Saboteur | Nightblade | Voidstrider | Shadow Step leaves a decoy that can trigger one trap. Heroic payoff: Place a return anchor on mobility use; recast via the same slot to return and strike along the path. |
| Saboteur | Venomancer | Phantomblade | Traps spread one poison stack to targets hit by a manual strike. Heroic payoff: Manual finishers command one shadow echo from a saved position. |
| Saboteur | Venomancer | Deathwhisper | Traps spread one poison stack to targets hit by a manual strike. Heroic payoff: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction. |
| Saboteur | Venomancer | Voidstrider | Traps spread one poison stack to targets hit by a manual strike. Heroic payoff: Place a return anchor on mobility use; recast via the same slot to return and strike along the path. |
| Duelist | Riftblade | Phantomblade | Parry opens a rift behind the attacker for a finisher. Heroic payoff: Manual finishers command one shadow echo from a saved position. |
| Duelist | Riftblade | Deathwhisper | Parry opens a rift behind the attacker for a finisher. Heroic payoff: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction. |
| Duelist | Riftblade | Voidstrider | Parry opens a rift behind the attacker for a finisher. Heroic payoff: Place a return anchor on mobility use; recast via the same slot to return and strike along the path. |
| Duelist | Nightblade | Phantomblade | A successful parry creates a shadow that mirrors the next finisher. Heroic payoff: Manual finishers command one shadow echo from a saved position. |
| Duelist | Nightblade | Deathwhisper | A successful parry creates a shadow that mirrors the next finisher. Heroic payoff: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction. |
| Duelist | Nightblade | Voidstrider | A successful parry creates a shadow that mirrors the next finisher. Heroic payoff: Place a return anchor on mobility use; recast via the same slot to return and strike along the path. |
| Duelist | Venomancer | Phantomblade | Alternating combo attacks apply complementary toxins; finisher consumes them. Heroic payoff: Manual finishers command one shadow echo from a saved position. |
| Duelist | Venomancer | Deathwhisper | Alternating combo attacks apply complementary toxins; finisher consumes them. Heroic payoff: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction. |
| Duelist | Venomancer | Voidstrider | Alternating combo attacks apply complementary toxins; finisher consumes them. Heroic payoff: Place a return anchor on mobility use; recast via the same slot to return and strike along the path. |

## Druid — Leather, Essence
Proposed starter skill roles: Bramble Lash, Primal Strike, Grove Seed, Gust, Renew.

| L20 discipline | Identity | Grove Warden | Primal Avatar | Stormcaller |
|---|---|---|---|---|
| Verdant | Seeds, roots and growth | Seeds mature into rooted sentries that repeat one growth reaction. | Transforming consumes a seed to add a root strike to the next melee attack. | Wind moves seed spores; lightning germinates one planted seed. |
| Feral | Primal forms and combo attacks | Primal strikes plant seeds that bloom on a finishing hit. | Alternate form attacks to build a temporary empowered form. | Primal finishing strikes discharge stored lightning along the attack path. |
| Tempest | Wind and lightning | Gust carries grove spores and roots enemies at the landing point. | A storm cast charges the next form attack with lightning. | Alternate wind and lightning to steer a persistent storm zone. |

### Heroic choices
- **Wildheart**: Transform or stance-swap to carry one selected discipline effect into a primal strike.
- **Elderbloom**: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill.
- **Stormborn**: Converge two distinct weather or discipline effects into a bounded moving storm.

### Combined paths (27)
| L20 | L40 | L60 | Interaction contract |
|---|---|---|---|
| Verdant | Grove Warden | Wildheart | Seeds mature into rooted sentries that repeat one growth reaction. Heroic payoff: Transform or stance-swap to carry one selected discipline effect into a primal strike. |
| Verdant | Grove Warden | Elderbloom | Seeds mature into rooted sentries that repeat one growth reaction. Heroic payoff: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill. |
| Verdant | Grove Warden | Stormborn | Seeds mature into rooted sentries that repeat one growth reaction. Heroic payoff: Converge two distinct weather or discipline effects into a bounded moving storm. |
| Verdant | Primal Avatar | Wildheart | Transforming consumes a seed to add a root strike to the next melee attack. Heroic payoff: Transform or stance-swap to carry one selected discipline effect into a primal strike. |
| Verdant | Primal Avatar | Elderbloom | Transforming consumes a seed to add a root strike to the next melee attack. Heroic payoff: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill. |
| Verdant | Primal Avatar | Stormborn | Transforming consumes a seed to add a root strike to the next melee attack. Heroic payoff: Converge two distinct weather or discipline effects into a bounded moving storm. |
| Verdant | Stormcaller | Wildheart | Wind moves seed spores; lightning germinates one planted seed. Heroic payoff: Transform or stance-swap to carry one selected discipline effect into a primal strike. |
| Verdant | Stormcaller | Elderbloom | Wind moves seed spores; lightning germinates one planted seed. Heroic payoff: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill. |
| Verdant | Stormcaller | Stormborn | Wind moves seed spores; lightning germinates one planted seed. Heroic payoff: Converge two distinct weather or discipline effects into a bounded moving storm. |
| Feral | Grove Warden | Wildheart | Primal strikes plant seeds that bloom on a finishing hit. Heroic payoff: Transform or stance-swap to carry one selected discipline effect into a primal strike. |
| Feral | Grove Warden | Elderbloom | Primal strikes plant seeds that bloom on a finishing hit. Heroic payoff: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill. |
| Feral | Grove Warden | Stormborn | Primal strikes plant seeds that bloom on a finishing hit. Heroic payoff: Converge two distinct weather or discipline effects into a bounded moving storm. |
| Feral | Primal Avatar | Wildheart | Alternate form attacks to build a temporary empowered form. Heroic payoff: Transform or stance-swap to carry one selected discipline effect into a primal strike. |
| Feral | Primal Avatar | Elderbloom | Alternate form attacks to build a temporary empowered form. Heroic payoff: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill. |
| Feral | Primal Avatar | Stormborn | Alternate form attacks to build a temporary empowered form. Heroic payoff: Converge two distinct weather or discipline effects into a bounded moving storm. |
| Feral | Stormcaller | Wildheart | Primal finishing strikes discharge stored lightning along the attack path. Heroic payoff: Transform or stance-swap to carry one selected discipline effect into a primal strike. |
| Feral | Stormcaller | Elderbloom | Primal finishing strikes discharge stored lightning along the attack path. Heroic payoff: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill. |
| Feral | Stormcaller | Stormborn | Primal finishing strikes discharge stored lightning along the attack path. Heroic payoff: Converge two distinct weather or discipline effects into a bounded moving storm. |
| Tempest | Grove Warden | Wildheart | Gust carries grove spores and roots enemies at the landing point. Heroic payoff: Transform or stance-swap to carry one selected discipline effect into a primal strike. |
| Tempest | Grove Warden | Elderbloom | Gust carries grove spores and roots enemies at the landing point. Heroic payoff: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill. |
| Tempest | Grove Warden | Stormborn | Gust carries grove spores and roots enemies at the landing point. Heroic payoff: Converge two distinct weather or discipline effects into a bounded moving storm. |
| Tempest | Primal Avatar | Wildheart | A storm cast charges the next form attack with lightning. Heroic payoff: Transform or stance-swap to carry one selected discipline effect into a primal strike. |
| Tempest | Primal Avatar | Elderbloom | A storm cast charges the next form attack with lightning. Heroic payoff: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill. |
| Tempest | Primal Avatar | Stormborn | A storm cast charges the next form attack with lightning. Heroic payoff: Converge two distinct weather or discipline effects into a bounded moving storm. |
| Tempest | Stormcaller | Wildheart | Alternate wind and lightning to steer a persistent storm zone. Heroic payoff: Transform or stance-swap to carry one selected discipline effect into a primal strike. |
| Tempest | Stormcaller | Elderbloom | Alternate wind and lightning to steer a persistent storm zone. Heroic payoff: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill. |
| Tempest | Stormcaller | Stormborn | Alternate wind and lightning to steer a persistent storm zone. Heroic payoff: Converge two distinct weather or discipline effects into a bounded moving storm. |

## Ranger — Mail, Focus
Proposed starter skill roles: Aimed Shot, Quick Shot, Snare, Call Companion, Evade.

| L20 discipline | Identity | Deadeye | Beastmaster | Warden |
|---|---|---|---|---|
| Marksman | Precision marks and ranged finishers | Consecutive precision hits expose a weak point for a piercing shot. | Companion attacks designate a weak point that your next aimed shot consumes. | A precision mark anchors a snare field at the target. |
| Tracker | Traps and terrain control | Shots into trap-marked targets ricochet toward an armed trap. | Companion commands move or trigger one armed trap. | Overlapping traps form a bounded linked territory with a manual trigger. |
| Beastkeeper | Companion commands | Companion commands designate a target for a piercing follow-up shot. | Alternate companion and ranged attacks to unlock a coordinated pounce. | Companion patrols a designated snare zone and intercepts enemies entering it. |

### Heroic choices
- **Worldstalker**: Track a target through manual attacks; consume the track with a piercing follow-up.
- **Primal Huntsman**: Command the companion to mirror one compatible discipline action, with a shared cooldown.
- **Thornwarden**: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it.

### Combined paths (27)
| L20 | L40 | L60 | Interaction contract |
|---|---|---|---|
| Marksman | Deadeye | Worldstalker | Consecutive precision hits expose a weak point for a piercing shot. Heroic payoff: Track a target through manual attacks; consume the track with a piercing follow-up. |
| Marksman | Deadeye | Primal Huntsman | Consecutive precision hits expose a weak point for a piercing shot. Heroic payoff: Command the companion to mirror one compatible discipline action, with a shared cooldown. |
| Marksman | Deadeye | Thornwarden | Consecutive precision hits expose a weak point for a piercing shot. Heroic payoff: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it. |
| Marksman | Beastmaster | Worldstalker | Companion attacks designate a weak point that your next aimed shot consumes. Heroic payoff: Track a target through manual attacks; consume the track with a piercing follow-up. |
| Marksman | Beastmaster | Primal Huntsman | Companion attacks designate a weak point that your next aimed shot consumes. Heroic payoff: Command the companion to mirror one compatible discipline action, with a shared cooldown. |
| Marksman | Beastmaster | Thornwarden | Companion attacks designate a weak point that your next aimed shot consumes. Heroic payoff: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it. |
| Marksman | Warden | Worldstalker | A precision mark anchors a snare field at the target. Heroic payoff: Track a target through manual attacks; consume the track with a piercing follow-up. |
| Marksman | Warden | Primal Huntsman | A precision mark anchors a snare field at the target. Heroic payoff: Command the companion to mirror one compatible discipline action, with a shared cooldown. |
| Marksman | Warden | Thornwarden | A precision mark anchors a snare field at the target. Heroic payoff: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it. |
| Tracker | Deadeye | Worldstalker | Shots into trap-marked targets ricochet toward an armed trap. Heroic payoff: Track a target through manual attacks; consume the track with a piercing follow-up. |
| Tracker | Deadeye | Primal Huntsman | Shots into trap-marked targets ricochet toward an armed trap. Heroic payoff: Command the companion to mirror one compatible discipline action, with a shared cooldown. |
| Tracker | Deadeye | Thornwarden | Shots into trap-marked targets ricochet toward an armed trap. Heroic payoff: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it. |
| Tracker | Beastmaster | Worldstalker | Companion commands move or trigger one armed trap. Heroic payoff: Track a target through manual attacks; consume the track with a piercing follow-up. |
| Tracker | Beastmaster | Primal Huntsman | Companion commands move or trigger one armed trap. Heroic payoff: Command the companion to mirror one compatible discipline action, with a shared cooldown. |
| Tracker | Beastmaster | Thornwarden | Companion commands move or trigger one armed trap. Heroic payoff: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it. |
| Tracker | Warden | Worldstalker | Overlapping traps form a bounded linked territory with a manual trigger. Heroic payoff: Track a target through manual attacks; consume the track with a piercing follow-up. |
| Tracker | Warden | Primal Huntsman | Overlapping traps form a bounded linked territory with a manual trigger. Heroic payoff: Command the companion to mirror one compatible discipline action, with a shared cooldown. |
| Tracker | Warden | Thornwarden | Overlapping traps form a bounded linked territory with a manual trigger. Heroic payoff: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it. |
| Beastkeeper | Deadeye | Worldstalker | Companion commands designate a target for a piercing follow-up shot. Heroic payoff: Track a target through manual attacks; consume the track with a piercing follow-up. |
| Beastkeeper | Deadeye | Primal Huntsman | Companion commands designate a target for a piercing follow-up shot. Heroic payoff: Command the companion to mirror one compatible discipline action, with a shared cooldown. |
| Beastkeeper | Deadeye | Thornwarden | Companion commands designate a target for a piercing follow-up shot. Heroic payoff: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it. |
| Beastkeeper | Beastmaster | Worldstalker | Alternate companion and ranged attacks to unlock a coordinated pounce. Heroic payoff: Track a target through manual attacks; consume the track with a piercing follow-up. |
| Beastkeeper | Beastmaster | Primal Huntsman | Alternate companion and ranged attacks to unlock a coordinated pounce. Heroic payoff: Command the companion to mirror one compatible discipline action, with a shared cooldown. |
| Beastkeeper | Beastmaster | Thornwarden | Alternate companion and ranged attacks to unlock a coordinated pounce. Heroic payoff: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it. |
| Beastkeeper | Warden | Worldstalker | Companion patrols a designated snare zone and intercepts enemies entering it. Heroic payoff: Track a target through manual attacks; consume the track with a piercing follow-up. |
| Beastkeeper | Warden | Primal Huntsman | Companion patrols a designated snare zone and intercepts enemies entering it. Heroic payoff: Command the companion to mirror one compatible discipline action, with a shared cooldown. |
| Beastkeeper | Warden | Thornwarden | Companion patrols a designated snare zone and intercepts enemies entering it. Heroic payoff: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it. |

## Oathkeeper — Plate, Conviction
Proposed starter skill roles: Radiant Strike, Consecrate, Aegis, Judgment, Shield Charge.

| L20 discipline | Identity | Templar | Inquisitor | Fallen Oath |
|---|---|---|---|---|
| Retribution | Judgment marks and radiant strikes | Radiant strikes carry judgment into a consecrated lane. | Apply escalating verdict marks; a manual finisher consumes them. | Spend a verdict mark to convert a radiant strike into a dark-radiant cleave. |
| Bulwark | Blocks and protective counters | Blocks create a radiant charge for the next shield attack. | Retaliation applies a verdict mark to the attacker. | Sacrifice a portion of an active barrier to power a shield counter. |
| Sanctuary | Consecration and restoration | Consecration follows the next Shield Charge for a short duration. | Enemies entering consecration gain a verdict mark once. | Consume a consecrated zone to create a temporary dark-radiant pulse. |

### Heroic choices
- **Dawnbreaker**: Convert a manually triggered judgment or protection reaction into a directional radiant wave.
- **Eternal Sentinel**: Store a capped portion of blocked or absorbed damage and release it with a manual counter.
- **Judicator**: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill.

### Combined paths (27)
| L20 | L40 | L60 | Interaction contract |
|---|---|---|---|
| Retribution | Templar | Dawnbreaker | Radiant strikes carry judgment into a consecrated lane. Heroic payoff: Convert a manually triggered judgment or protection reaction into a directional radiant wave. |
| Retribution | Templar | Eternal Sentinel | Radiant strikes carry judgment into a consecrated lane. Heroic payoff: Store a capped portion of blocked or absorbed damage and release it with a manual counter. |
| Retribution | Templar | Judicator | Radiant strikes carry judgment into a consecrated lane. Heroic payoff: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill. |
| Retribution | Inquisitor | Dawnbreaker | Apply escalating verdict marks; a manual finisher consumes them. Heroic payoff: Convert a manually triggered judgment or protection reaction into a directional radiant wave. |
| Retribution | Inquisitor | Eternal Sentinel | Apply escalating verdict marks; a manual finisher consumes them. Heroic payoff: Store a capped portion of blocked or absorbed damage and release it with a manual counter. |
| Retribution | Inquisitor | Judicator | Apply escalating verdict marks; a manual finisher consumes them. Heroic payoff: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill. |
| Retribution | Fallen Oath | Dawnbreaker | Spend a verdict mark to convert a radiant strike into a dark-radiant cleave. Heroic payoff: Convert a manually triggered judgment or protection reaction into a directional radiant wave. |
| Retribution | Fallen Oath | Eternal Sentinel | Spend a verdict mark to convert a radiant strike into a dark-radiant cleave. Heroic payoff: Store a capped portion of blocked or absorbed damage and release it with a manual counter. |
| Retribution | Fallen Oath | Judicator | Spend a verdict mark to convert a radiant strike into a dark-radiant cleave. Heroic payoff: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill. |
| Bulwark | Templar | Dawnbreaker | Blocks create a radiant charge for the next shield attack. Heroic payoff: Convert a manually triggered judgment or protection reaction into a directional radiant wave. |
| Bulwark | Templar | Eternal Sentinel | Blocks create a radiant charge for the next shield attack. Heroic payoff: Store a capped portion of blocked or absorbed damage and release it with a manual counter. |
| Bulwark | Templar | Judicator | Blocks create a radiant charge for the next shield attack. Heroic payoff: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill. |
| Bulwark | Inquisitor | Dawnbreaker | Retaliation applies a verdict mark to the attacker. Heroic payoff: Convert a manually triggered judgment or protection reaction into a directional radiant wave. |
| Bulwark | Inquisitor | Eternal Sentinel | Retaliation applies a verdict mark to the attacker. Heroic payoff: Store a capped portion of blocked or absorbed damage and release it with a manual counter. |
| Bulwark | Inquisitor | Judicator | Retaliation applies a verdict mark to the attacker. Heroic payoff: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill. |
| Bulwark | Fallen Oath | Dawnbreaker | Sacrifice a portion of an active barrier to power a shield counter. Heroic payoff: Convert a manually triggered judgment or protection reaction into a directional radiant wave. |
| Bulwark | Fallen Oath | Eternal Sentinel | Sacrifice a portion of an active barrier to power a shield counter. Heroic payoff: Store a capped portion of blocked or absorbed damage and release it with a manual counter. |
| Bulwark | Fallen Oath | Judicator | Sacrifice a portion of an active barrier to power a shield counter. Heroic payoff: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill. |
| Sanctuary | Templar | Dawnbreaker | Consecration follows the next Shield Charge for a short duration. Heroic payoff: Convert a manually triggered judgment or protection reaction into a directional radiant wave. |
| Sanctuary | Templar | Eternal Sentinel | Consecration follows the next Shield Charge for a short duration. Heroic payoff: Store a capped portion of blocked or absorbed damage and release it with a manual counter. |
| Sanctuary | Templar | Judicator | Consecration follows the next Shield Charge for a short duration. Heroic payoff: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill. |
| Sanctuary | Inquisitor | Dawnbreaker | Enemies entering consecration gain a verdict mark once. Heroic payoff: Convert a manually triggered judgment or protection reaction into a directional radiant wave. |
| Sanctuary | Inquisitor | Eternal Sentinel | Enemies entering consecration gain a verdict mark once. Heroic payoff: Store a capped portion of blocked or absorbed damage and release it with a manual counter. |
| Sanctuary | Inquisitor | Judicator | Enemies entering consecration gain a verdict mark once. Heroic payoff: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill. |
| Sanctuary | Fallen Oath | Dawnbreaker | Consume a consecrated zone to create a temporary dark-radiant pulse. Heroic payoff: Convert a manually triggered judgment or protection reaction into a directional radiant wave. |
| Sanctuary | Fallen Oath | Eternal Sentinel | Consume a consecrated zone to create a temporary dark-radiant pulse. Heroic payoff: Store a capped portion of blocked or absorbed damage and release it with a manual counter. |
| Sanctuary | Fallen Oath | Judicator | Consume a consecrated zone to create a temporary dark-radiant pulse. Heroic payoff: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill. |

## Occultist — Cloth, Soul Essence
Proposed starter skill roles: Soul Bolt, Curse, Raise Servant, Drain, Void Step.

| L20 discipline | Identity | Hexbinder | Necromancer | Voidcaller |
|---|---|---|---|---|
| Malediction | Curses and expiration effects | Alternate curses to bind an enemy; manual curse cast detonates the oldest. | Cursed defeats empower one servant command. | Expired curses create a void seed consumed by Soul Bolt. |
| Gravecraft | Undead commands and remains | Servant attacks apply a minor curse; manual curse consumes it for a command. | Consume remains to upgrade one servant temporarily, within summon cap. | Servant dismissal opens a brief void field that a manual spell can collapse. |
| Soulbinding | Soul harvest and expenditure | Soul expenditure transfers a selected curse to a nearby target. | Spend stored souls to command servants to focus a target. | Soul expenditure charges a void anchor; next manual spell releases it. |

### Heroic choices
- **Soulreaper**: Harvest capped souls from discipline reactions; spend them to transform the next manual spell.
- **Gravelord**: Assign one elite servant role and command it to carry a selected discipline effect.
- **Abysswalker**: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell.

### Combined paths (27)
| L20 | L40 | L60 | Interaction contract |
|---|---|---|---|
| Malediction | Hexbinder | Soulreaper | Alternate curses to bind an enemy; manual curse cast detonates the oldest. Heroic payoff: Harvest capped souls from discipline reactions; spend them to transform the next manual spell. |
| Malediction | Hexbinder | Gravelord | Alternate curses to bind an enemy; manual curse cast detonates the oldest. Heroic payoff: Assign one elite servant role and command it to carry a selected discipline effect. |
| Malediction | Hexbinder | Abysswalker | Alternate curses to bind an enemy; manual curse cast detonates the oldest. Heroic payoff: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell. |
| Malediction | Necromancer | Soulreaper | Cursed defeats empower one servant command. Heroic payoff: Harvest capped souls from discipline reactions; spend them to transform the next manual spell. |
| Malediction | Necromancer | Gravelord | Cursed defeats empower one servant command. Heroic payoff: Assign one elite servant role and command it to carry a selected discipline effect. |
| Malediction | Necromancer | Abysswalker | Cursed defeats empower one servant command. Heroic payoff: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell. |
| Malediction | Voidcaller | Soulreaper | Expired curses create a void seed consumed by Soul Bolt. Heroic payoff: Harvest capped souls from discipline reactions; spend them to transform the next manual spell. |
| Malediction | Voidcaller | Gravelord | Expired curses create a void seed consumed by Soul Bolt. Heroic payoff: Assign one elite servant role and command it to carry a selected discipline effect. |
| Malediction | Voidcaller | Abysswalker | Expired curses create a void seed consumed by Soul Bolt. Heroic payoff: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell. |
| Gravecraft | Hexbinder | Soulreaper | Servant attacks apply a minor curse; manual curse consumes it for a command. Heroic payoff: Harvest capped souls from discipline reactions; spend them to transform the next manual spell. |
| Gravecraft | Hexbinder | Gravelord | Servant attacks apply a minor curse; manual curse consumes it for a command. Heroic payoff: Assign one elite servant role and command it to carry a selected discipline effect. |
| Gravecraft | Hexbinder | Abysswalker | Servant attacks apply a minor curse; manual curse consumes it for a command. Heroic payoff: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell. |
| Gravecraft | Necromancer | Soulreaper | Consume remains to upgrade one servant temporarily, within summon cap. Heroic payoff: Harvest capped souls from discipline reactions; spend them to transform the next manual spell. |
| Gravecraft | Necromancer | Gravelord | Consume remains to upgrade one servant temporarily, within summon cap. Heroic payoff: Assign one elite servant role and command it to carry a selected discipline effect. |
| Gravecraft | Necromancer | Abysswalker | Consume remains to upgrade one servant temporarily, within summon cap. Heroic payoff: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell. |
| Gravecraft | Voidcaller | Soulreaper | Servant dismissal opens a brief void field that a manual spell can collapse. Heroic payoff: Harvest capped souls from discipline reactions; spend them to transform the next manual spell. |
| Gravecraft | Voidcaller | Gravelord | Servant dismissal opens a brief void field that a manual spell can collapse. Heroic payoff: Assign one elite servant role and command it to carry a selected discipline effect. |
| Gravecraft | Voidcaller | Abysswalker | Servant dismissal opens a brief void field that a manual spell can collapse. Heroic payoff: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell. |
| Soulbinding | Hexbinder | Soulreaper | Soul expenditure transfers a selected curse to a nearby target. Heroic payoff: Harvest capped souls from discipline reactions; spend them to transform the next manual spell. |
| Soulbinding | Hexbinder | Gravelord | Soul expenditure transfers a selected curse to a nearby target. Heroic payoff: Assign one elite servant role and command it to carry a selected discipline effect. |
| Soulbinding | Hexbinder | Abysswalker | Soul expenditure transfers a selected curse to a nearby target. Heroic payoff: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell. |
| Soulbinding | Necromancer | Soulreaper | Spend stored souls to command servants to focus a target. Heroic payoff: Harvest capped souls from discipline reactions; spend them to transform the next manual spell. |
| Soulbinding | Necromancer | Gravelord | Spend stored souls to command servants to focus a target. Heroic payoff: Assign one elite servant role and command it to carry a selected discipline effect. |
| Soulbinding | Necromancer | Abysswalker | Spend stored souls to command servants to focus a target. Heroic payoff: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell. |
| Soulbinding | Voidcaller | Soulreaper | Soul expenditure charges a void anchor; next manual spell releases it. Heroic payoff: Harvest capped souls from discipline reactions; spend them to transform the next manual spell. |
| Soulbinding | Voidcaller | Gravelord | Soul expenditure charges a void anchor; next manual spell releases it. Heroic payoff: Assign one elite servant role and command it to carry a selected discipline effect. |
| Soulbinding | Voidcaller | Abysswalker | Soul expenditure charges a void anchor; next manual spell releases it. Heroic payoff: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell. |

## Artificer — Mail, Charge
Proposed starter skill roles: Bolt Launcher, Deploy Construct, Catalyst Flask, Rune Plate, Overload.

| L20 discipline | Identity | Machinist | Alchemist | Runeforger |
|---|---|---|---|---|
| Ballistics | Projectile angles and ammunition | Manual shots designate targets for a construct's single synchronized volley. | A projectile striking a catalyst carries its reagent to the next target. | Shots passing through a rune gain one compatible trajectory modifier. |
| Chemistry | Reagents and reactions | Construct commands distribute one reagent to a designated area. | Combine two distinct reagents into a timed reaction; Overload detonates it. | A placed rune stores one reagent reaction and releases it on manual activation. |
| Runecraft | Placed runes and circuits | Connect two placed runes via a construct to route one pulse. | Reagents change the next rune pulse's element without copying its trigger. | Adjacent runes form a circuit; manual Overload sends one pulse along its route. |

### Heroic choices
- **Forge Architect**: Build a bounded network of constructs or rune anchors; manually command one routed effect.
- **Aetherforged**: Infuse one equipped active with a selected discipline modifier after a Charge spend.
- **Cataclysmist**: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload.

### Combined paths (27)
| L20 | L40 | L60 | Interaction contract |
|---|---|---|---|
| Ballistics | Machinist | Forge Architect | Manual shots designate targets for a construct's single synchronized volley. Heroic payoff: Build a bounded network of constructs or rune anchors; manually command one routed effect. |
| Ballistics | Machinist | Aetherforged | Manual shots designate targets for a construct's single synchronized volley. Heroic payoff: Infuse one equipped active with a selected discipline modifier after a Charge spend. |
| Ballistics | Machinist | Cataclysmist | Manual shots designate targets for a construct's single synchronized volley. Heroic payoff: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload. |
| Ballistics | Alchemist | Forge Architect | A projectile striking a catalyst carries its reagent to the next target. Heroic payoff: Build a bounded network of constructs or rune anchors; manually command one routed effect. |
| Ballistics | Alchemist | Aetherforged | A projectile striking a catalyst carries its reagent to the next target. Heroic payoff: Infuse one equipped active with a selected discipline modifier after a Charge spend. |
| Ballistics | Alchemist | Cataclysmist | A projectile striking a catalyst carries its reagent to the next target. Heroic payoff: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload. |
| Ballistics | Runeforger | Forge Architect | Shots passing through a rune gain one compatible trajectory modifier. Heroic payoff: Build a bounded network of constructs or rune anchors; manually command one routed effect. |
| Ballistics | Runeforger | Aetherforged | Shots passing through a rune gain one compatible trajectory modifier. Heroic payoff: Infuse one equipped active with a selected discipline modifier after a Charge spend. |
| Ballistics | Runeforger | Cataclysmist | Shots passing through a rune gain one compatible trajectory modifier. Heroic payoff: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload. |
| Chemistry | Machinist | Forge Architect | Construct commands distribute one reagent to a designated area. Heroic payoff: Build a bounded network of constructs or rune anchors; manually command one routed effect. |
| Chemistry | Machinist | Aetherforged | Construct commands distribute one reagent to a designated area. Heroic payoff: Infuse one equipped active with a selected discipline modifier after a Charge spend. |
| Chemistry | Machinist | Cataclysmist | Construct commands distribute one reagent to a designated area. Heroic payoff: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload. |
| Chemistry | Alchemist | Forge Architect | Combine two distinct reagents into a timed reaction; Overload detonates it. Heroic payoff: Build a bounded network of constructs or rune anchors; manually command one routed effect. |
| Chemistry | Alchemist | Aetherforged | Combine two distinct reagents into a timed reaction; Overload detonates it. Heroic payoff: Infuse one equipped active with a selected discipline modifier after a Charge spend. |
| Chemistry | Alchemist | Cataclysmist | Combine two distinct reagents into a timed reaction; Overload detonates it. Heroic payoff: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload. |
| Chemistry | Runeforger | Forge Architect | A placed rune stores one reagent reaction and releases it on manual activation. Heroic payoff: Build a bounded network of constructs or rune anchors; manually command one routed effect. |
| Chemistry | Runeforger | Aetherforged | A placed rune stores one reagent reaction and releases it on manual activation. Heroic payoff: Infuse one equipped active with a selected discipline modifier after a Charge spend. |
| Chemistry | Runeforger | Cataclysmist | A placed rune stores one reagent reaction and releases it on manual activation. Heroic payoff: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload. |
| Runecraft | Machinist | Forge Architect | Connect two placed runes via a construct to route one pulse. Heroic payoff: Build a bounded network of constructs or rune anchors; manually command one routed effect. |
| Runecraft | Machinist | Aetherforged | Connect two placed runes via a construct to route one pulse. Heroic payoff: Infuse one equipped active with a selected discipline modifier after a Charge spend. |
| Runecraft | Machinist | Cataclysmist | Connect two placed runes via a construct to route one pulse. Heroic payoff: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload. |
| Runecraft | Alchemist | Forge Architect | Reagents change the next rune pulse's element without copying its trigger. Heroic payoff: Build a bounded network of constructs or rune anchors; manually command one routed effect. |
| Runecraft | Alchemist | Aetherforged | Reagents change the next rune pulse's element without copying its trigger. Heroic payoff: Infuse one equipped active with a selected discipline modifier after a Charge spend. |
| Runecraft | Alchemist | Cataclysmist | Reagents change the next rune pulse's element without copying its trigger. Heroic payoff: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload. |
| Runecraft | Runeforger | Forge Architect | Adjacent runes form a circuit; manual Overload sends one pulse along its route. Heroic payoff: Build a bounded network of constructs or rune anchors; manually command one routed effect. |
| Runecraft | Runeforger | Aetherforged | Adjacent runes form a circuit; manual Overload sends one pulse along its route. Heroic payoff: Infuse one equipped active with a selected discipline modifier after a Charge spend. |
| Runecraft | Runeforger | Cataclysmist | Adjacent runes form a circuit; manual Overload sends one pulse along its route. Heroic payoff: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload. |

## Heroic tree draft structure
Each tree has 13 one-point nodes, 10 available points: entry (1), three two-node branches (6), three cross-branch bridges (3), two mutually exclusive capstones (2), one utility node (1). Entry unlocks branch roots; branch leaf requires root; bridges require two corresponding roots; capstones require six points already spent in tree and an appropriate leaf; utility requires entry. Cannot unlock both capstones. This is a proposed reusable topology, not final node effects; individual nodes must be authored per heroic identity and checked against all nine prior paths. No automatic free signature passive. Effects require learned node and relevant equipped skill. Respec policy TBD.

## Validation gates
Static: 8 bases, 24 L20 choices, 24 approved L40, 24 approved L60, 72 L20/L40 interactions, 216 distinct path IDs. Runtime NOT RUN: confirm skill IDs, resources, cooldown/target caps, boss fallbacks, save migration, multi-level XP, point ledger, 10-point spending cap, five-slot HUD, tooltip parity, combat and balance. Prototype Warrior/Mage first; never mark entire roster playable from design data.
