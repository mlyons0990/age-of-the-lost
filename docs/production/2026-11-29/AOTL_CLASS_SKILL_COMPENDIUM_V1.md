# Age of the Lost — Class & Skill Compendium Bible
Version 1.0 | 2026-11-29 | Working design baseline; not production-balanced or runtime tested.

## 1. Authority and scope
Read AGENTS.md, CLAUDE.md if applicable, master blueprint §§10.1, 11, 11.1, 11.2, 13, 36–40, Prompts 10/11/13, issues #89/#90, and the current accepted engine source. Owner-approved eight bases, 24 advanced names, 24 heroic names, Mage Fire/Frost/Arcane, level gates, five equipped active slots, separate ten heroic points, no gems, and slot-affix rules are locked. Framework approved for iteration; new skill names, other level-20 names, all numerical seeds, proficiency, nodes and effects are working designs, subject to source reconciliation and testing. Do not rename canon, invent completed tests, overwrite existing IDs, or spend paid credits. Preserve actual assets and existing accepted spells; provisional IDs below are aliases until mapped to canonical runtime IDs. This document supersedes prior class design drafts for planning, not executable source.

## 2. Progression and spellbook
Level 1: five starter skills; L10/L15/L20/L30 proposed additional learned options as listed, never additional equipped buttons. L20 discipline sets a reaction family; L40 changes delivery or trigger; L60 unlocks one heroic tree. L61–70 grants one heroic point each (max ten); no point cost to select at L60. Each stage remains independently selectable within class unless a documented incompatibility is approved. All 216 paths are design targets, not guaranteed tested. Base talent budget, L20/L40 tree point economy and respec fees are not yet locked; stage talents below are candidate nodes, not a new award schedule. Equip learned actives out of combat under an approved policy; five slots only, commands/recasts share an existing slot. No automatic signature passive; reactions require an equipped skill, learned talent or eligible equipment. Use the approved attribute set STR/DEX/VIT/INT/WIS/CHA; armor family and resource per class. Proficiency is provisional. Proposed test values: primary resource max 100; Mana/Energy regenerate 8/12 per second, other resources start at 0 and build via explicitly defined events, decay/caps tuned later; out-of-combat recovery must prevent softlock. Generator awards once per cast, not per target, unless explicitly stated. Numbers in skills are prototype costs/gains and seconds, not final damage coefficients. For initial tests use direct builder 0.8× relevant attack/spell power, spender 1.6×, secondary proc 0.35×, damage-over-time total 0.6× over 4s; calibrate to actual engine and distinguish increased vs more. Movement distances and animation timing TBD from actual assets.

## 3. Combat event and data contracts
ClassDef: stable ID, display key, resource, armor, proficiency, skill IDs, stage choices. SkillDef: ID, unlock, tags, targeting, cost/gain, cooldown, charges, cast/commit/recovery timing, hit shape, coefficients, status, animation/VFX/SFX/icon/localization references and version. TalentDef: ID, stage, point cost, prereqs, ranks, exclusions, typed effect ops and eligible skill tags. PathDef: IDs for four stages, adapters, test cases. ItemEffectDef: source slot, trigger, filters, operation, stack policy, duration, cap, priority, origin flags. Cast order: validate actor/slot/target/resources/cooldown → reserve cost → animation commit → resolve direct hit → statuses → L20 reaction → L40 delivery → L60 learned payoff → eligible gear effects → update UI and ledger. Use immutable event IDs, parent/root cast, source/target, origin MANUAL/SECONDARY/SUMMON/ITEM, proc depth, deterministic sequence and seeded RNG. Secondary events cannot initiate new reactions by default; at most one payoff per source per root cast; draft cap 8 targets, 3 persistent devices/summons, one stored payload per effect, 6s expiry, 4s internal cooldown for triggered payoffs unless explicitly overridden and tested. Bosses convert hard control to poise/limited damage; no instant boss kill, no permanent freeze. Resource overflow must expire and cap; Warcry example is a design seed, not unlimited growth. Movement validates nav/collision and avoids unsafe teleports. Cleanup on death, unequip, respec, zone transition and save/load. No unknown skill/asset IDs silently accepted. Display actual resolved values using approved HUD/typography, not independent tooltip calculations.

## 4. Warrior
Plate | Rage | STR/VIT; DEX for precision. Proposed proficiency: swords, axes, maces, shields.
Combat loop: Build Rage through manual strikes or blocks; spend on deliberate finishers; no out-of-combat farming.
### Spellbook
Cleave [warrior.cleave] — L1; melee cone; resource generate 8 on first hit; cooldown 0.8s. physical sweep.
Shield Bash [warrior.shield_bash] — L1; short cone; shield required; resource generate 6 on hit; cooldown 5s. stagger; bosses receive poise damage.
Charge [warrior.charge] — L1; ground direction; resource 0; cooldown 8s. move to legal endpoint, strike once.
Warcry [warrior.warcry] — L1; self/nearby enemies; resource 0; cooldown 12s. mark foes and generate 2 Rage per foe, max 5.
Heavy Strike [warrior.heavy_strike] — L1; melee target; resource spend 25; cooldown 3s. heavy physical finisher.
Rend [warrior.rend] — L10; melee cone; resource spend 15; cooldown 4s. apply bleed.
Riposte [warrior.riposte] — L15; melee target; resource spend 10; cooldown 5s. counter after guard.
Earthsplitter [warrior.earthsplitter] — L20; line; resource spend 30; cooldown 8s. ground fracture.
Rallying Cry [warrior.rallying_cry] — L20; self; resource 0; cooldown 15s. short rally, shares Warcry group.
Blood Hew [warrior.blood_hew] — L30; melee; resource spend 20; cooldown 6s. consume one bleed for strike.
### Level 20 disciplines and candidate talents
Weaponmaster: Weapon sequences and heavy strikes.
• Discipline Initiation: Enable Momentum from alternating attacks on eligible manual equipped skills.
• Controlled Release: Consume Momentum from alternating attacks through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
Vanguard: Blocking and retaliation.
• Discipline Initiation: Enable Guard charge from blocks; timed guard fallback without shield on eligible manual equipped skills.
• Controlled Release: Consume Guard charge from blocks; timed guard fallback without shield through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
Fury: Rage generation and bleeding.
• Discipline Initiation: Enable Bleed marks from Rend or Cleave talent on eligible manual equipped skills.
• Controlled Release: Consume Bleed marks from Rend or Cleave talent through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
### Level 40 advanced classes: all nine interactions
Berserker
• Weaponmaster → Berserker: Alternate weapon attacks build momentum; spend it on a sweeping finisher.
• Vanguard → Berserker: Successful blocks feed Rage for a counterattack instead of requiring damage taken.
• Fury → Berserker: Bleeding kills refund a portion of Rage spent on a finisher.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
Warlord
• Weaponmaster → Warlord: Weapon finishers extend Warcry effects on enemies struck.
• Vanguard → Warlord: Shield Bash spreads a short Warcry mark to nearby enemies.
• Fury → Warlord: Warcries trigger a controlled bleed tick on marked foes.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
Dreadknight
• Weaponmaster → Dreadknight: Heavy strikes consume bleed stacks to release a dark shockwave.
• Vanguard → Dreadknight: Blocked attacks store a dark retaliation charge released by Shield Bash.
• Fury → Dreadknight: Spend Rage to harvest bleeds into a pursuing spectral slash.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
### Level 60 heroic trees
Worldbreaker — Store impact from finishers; next heavy attack releases a directional fracture.
• Awakening [entry]: Store impact from finishers; next heavy attack releases a directional fracture. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes impact fracture for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed impact fracture; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare impact fracture; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible impact fracture payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing impact fracture, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored impact fracture expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget impact fracture to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed impact fracture expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases impact fracture, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored impact fracture without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes impact fracture delivery into the heroic signature: Store impact from finishers; next heavy attack releases a directional fracture. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with impact fracture; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
Ironclad — Convert blocked damage into capped counterattack charges; a heavy attack spends them.
• Awakening [entry]: Convert blocked damage into capped counterattack charges; a heavy attack spends them. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes guard counter for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed guard counter; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare guard counter; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible guard counter payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing guard counter, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored guard counter expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget guard counter to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed guard counter expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases guard counter, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored guard counter without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes guard counter delivery into the heroic signature: Convert blocked damage into capped counterattack charges; a heavy attack spends them. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with guard counter; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
Bloodreaver — Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
• Awakening [entry]: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes rage overflow for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed rage overflow; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare rage overflow; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible rage overflow payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing rage overflow, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored rage overflow expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget rage overflow to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed rage overflow expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases rage overflow, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored rage overflow without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes rage overflow delivery into the heroic signature: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with rage overflow; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
### All 27 path combinations
Weaponmaster → Berserker → Worldbreaker: Alternate weapon attacks build momentum; spend it on a sweeping finisher. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture.
Weaponmaster → Berserker → Ironclad: Alternate weapon attacks build momentum; spend it on a sweeping finisher. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
Weaponmaster → Berserker → Bloodreaver: Alternate weapon attacks build momentum; spend it on a sweeping finisher. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
Weaponmaster → Warlord → Worldbreaker: Weapon finishers extend Warcry effects on enemies struck. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture.
Weaponmaster → Warlord → Ironclad: Weapon finishers extend Warcry effects on enemies struck. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
Weaponmaster → Warlord → Bloodreaver: Weapon finishers extend Warcry effects on enemies struck. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
Weaponmaster → Dreadknight → Worldbreaker: Heavy strikes consume bleed stacks to release a dark shockwave. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture.
Weaponmaster → Dreadknight → Ironclad: Heavy strikes consume bleed stacks to release a dark shockwave. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
Weaponmaster → Dreadknight → Bloodreaver: Heavy strikes consume bleed stacks to release a dark shockwave. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
Vanguard → Berserker → Worldbreaker: Successful blocks feed Rage for a counterattack instead of requiring damage taken. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture.
Vanguard → Berserker → Ironclad: Successful blocks feed Rage for a counterattack instead of requiring damage taken. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
Vanguard → Berserker → Bloodreaver: Successful blocks feed Rage for a counterattack instead of requiring damage taken. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
Vanguard → Warlord → Worldbreaker: Shield Bash spreads a short Warcry mark to nearby enemies. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture.
Vanguard → Warlord → Ironclad: Shield Bash spreads a short Warcry mark to nearby enemies. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
Vanguard → Warlord → Bloodreaver: Shield Bash spreads a short Warcry mark to nearby enemies. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
Vanguard → Dreadknight → Worldbreaker: Blocked attacks store a dark retaliation charge released by Shield Bash. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture.
Vanguard → Dreadknight → Ironclad: Blocked attacks store a dark retaliation charge released by Shield Bash. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
Vanguard → Dreadknight → Bloodreaver: Blocked attacks store a dark retaliation charge released by Shield Bash. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
Fury → Berserker → Worldbreaker: Bleeding kills refund a portion of Rage spent on a finisher. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture.
Fury → Berserker → Ironclad: Bleeding kills refund a portion of Rage spent on a finisher. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
Fury → Berserker → Bloodreaver: Bleeding kills refund a portion of Rage spent on a finisher. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
Fury → Warlord → Worldbreaker: Warcries trigger a controlled bleed tick on marked foes. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture.
Fury → Warlord → Ironclad: Warcries trigger a controlled bleed tick on marked foes. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
Fury → Warlord → Bloodreaver: Warcries trigger a controlled bleed tick on marked foes. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
Fury → Dreadknight → Worldbreaker: Spend Rage to harvest bleeds into a pursuing spectral slash. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture.
Fury → Dreadknight → Ironclad: Spend Rage to harvest bleeds into a pursuing spectral slash. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
Fury → Dreadknight → Bloodreaver: Spend Rage to harvest bleeds into a pursuing spectral slash. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
### Equipment integration and QA
One unique should alter a named skill or delivery, not merely increase damage; two-piece establishes mechanic, three-piece rewards it, five-piece changes its use. Prototype each earlier discipline with each advanced adapter and heroic payoff; check single-target, packs, boss fallback, low resource, movement, empty targets, unequip and save/load. Do not add defensive weapon affixes.

## 5. Mage
Cloth | Mana | INT/WIS; VIT secondary. Proposed proficiency: staff, wand, focus if approved.
Combat loop: Mana regenerates; alternating schools creates setup; spend on reaction spells.
### Spellbook
Fireball [mage.fireball] — L1; projectile; resource 12; cooldown 1s. fire hit and burn.
Frostbolt [mage.frostbolt] — L1; projectile; resource 10; cooldown 1s. chill and ice shard.
Arcane Pulse [mage.arcane_pulse] — L1; self area; resource 14; cooldown 3s. arcane hit and charge.
Blink [mage.blink] — L1; ground direction; resource 8; cooldown 8s. legal teleport.
Barrier [mage.barrier] — L1; self; resource 18; cooldown 12s. absorb damage.
Flame Lash [mage.flame_lash] — L10; line; resource 15; cooldown 4s. apply separate burn.
Ice Lance [mage.ice_lance] — L15; projectile; resource 12; cooldown 3s. shatter chilled targets.
Arcane Orb [mage.arcane_orb] — L20; ground target; resource 20; cooldown 6s. charge spender.
Meteor [mage.meteor] — L20; ground area; resource 30; cooldown 10s. delayed impact.
Glacial Ring [mage.glacial_ring] — L20; self area; resource 20; cooldown 8s. chill and shatter setup.
### Level 20 disciplines and candidate talents
Fire: Burning layers and detonations.
• Discipline Initiation: Enable distinct burn sources on eligible manual equipped skills.
• Controlled Release: Consume distinct burn sources through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
Frost: Chill, shards and shatter.
• Discipline Initiation: Enable ice shards on chilled targets on eligible manual equipped skills.
• Controlled Release: Consume ice shards on chilled targets through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
Arcane: Arcane charges and sequencing.
• Discipline Initiation: Enable arcane charges on eligible manual equipped skills.
• Controlled Release: Consume arcane charges through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
### Level 40 advanced classes: all nine interactions
Aethercaller
• Fire → Aethercaller: Burning targets seed celestial sparks; the next Fire spell detonates them.
• Frost → Aethercaller: Shattering ice launches celestial shards toward chilled targets.
• Arcane → Aethercaller: Arcane charge spend creates a constellation; the next spell connects its stars.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
Chronomancer
• Fire → Chronomancer: Store a portion of burn damage in a timed echo; Fireball releases it.
• Frost → Chronomancer: Delay shatter until a second Frost cast; release stored damage together.
• Arcane → Chronomancer: Store the last charge-spending cast as a bounded delayed echo.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
Spellweaver
• Fire → Spellweaver: Alternate Fire spells to fuse a traveling flame and a detonation.
• Frost → Spellweaver: Combine Frost casts to create a movable ice wall that shatters on impact.
• Arcane → Spellweaver: Combine two distinct Arcane spell tags into a single augmented cast.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
### Level 60 heroic trees
Celestarch — Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
• Awakening [entry]: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes celestial anchor for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed celestial anchor; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare celestial anchor; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible celestial anchor payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing celestial anchor, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored celestial anchor expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget celestial anchor to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed celestial anchor expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases celestial anchor, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored celestial anchor without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes celestial anchor delivery into the heroic signature: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with celestial anchor; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
Eonweaver — Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
• Awakening [entry]: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes banked echo for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed banked echo; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare banked echo; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible banked echo payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing banked echo, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored banked echo expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget banked echo to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed banked echo expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases banked echo, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored banked echo without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes banked echo delivery into the heroic signature: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with banked echo; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
Archon — Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.
• Awakening [entry]: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes fused spell tags for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed fused spell tags; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare fused spell tags; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible fused spell tags payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing fused spell tags, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored fused spell tags expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget fused spell tags to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed fused spell tags expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases fused spell tags, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored fused spell tags without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes fused spell tags delivery into the heroic signature: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with fused spell tags; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
### All 27 path combinations
Fire → Aethercaller → Celestarch: Burning targets seed celestial sparks; the next Fire spell detonates them. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
Fire → Aethercaller → Eonweaver: Burning targets seed celestial sparks; the next Fire spell detonates them. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
Fire → Aethercaller → Archon: Burning targets seed celestial sparks; the next Fire spell detonates them. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.
Fire → Chronomancer → Celestarch: Store a portion of burn damage in a timed echo; Fireball releases it. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
Fire → Chronomancer → Eonweaver: Store a portion of burn damage in a timed echo; Fireball releases it. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
Fire → Chronomancer → Archon: Store a portion of burn damage in a timed echo; Fireball releases it. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.
Fire → Spellweaver → Celestarch: Alternate Fire spells to fuse a traveling flame and a detonation. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
Fire → Spellweaver → Eonweaver: Alternate Fire spells to fuse a traveling flame and a detonation. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
Fire → Spellweaver → Archon: Alternate Fire spells to fuse a traveling flame and a detonation. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.
Frost → Aethercaller → Celestarch: Shattering ice launches celestial shards toward chilled targets. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
Frost → Aethercaller → Eonweaver: Shattering ice launches celestial shards toward chilled targets. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
Frost → Aethercaller → Archon: Shattering ice launches celestial shards toward chilled targets. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.
Frost → Chronomancer → Celestarch: Delay shatter until a second Frost cast; release stored damage together. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
Frost → Chronomancer → Eonweaver: Delay shatter until a second Frost cast; release stored damage together. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
Frost → Chronomancer → Archon: Delay shatter until a second Frost cast; release stored damage together. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.
Frost → Spellweaver → Celestarch: Combine Frost casts to create a movable ice wall that shatters on impact. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
Frost → Spellweaver → Eonweaver: Combine Frost casts to create a movable ice wall that shatters on impact. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
Frost → Spellweaver → Archon: Combine Frost casts to create a movable ice wall that shatters on impact. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.
Arcane → Aethercaller → Celestarch: Arcane charge spend creates a constellation; the next spell connects its stars. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
Arcane → Aethercaller → Eonweaver: Arcane charge spend creates a constellation; the next spell connects its stars. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
Arcane → Aethercaller → Archon: Arcane charge spend creates a constellation; the next spell connects its stars. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.
Arcane → Chronomancer → Celestarch: Store the last charge-spending cast as a bounded delayed echo. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
Arcane → Chronomancer → Eonweaver: Store the last charge-spending cast as a bounded delayed echo. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
Arcane → Chronomancer → Archon: Store the last charge-spending cast as a bounded delayed echo. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.
Arcane → Spellweaver → Celestarch: Combine two distinct Arcane spell tags into a single augmented cast. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
Arcane → Spellweaver → Eonweaver: Combine two distinct Arcane spell tags into a single augmented cast. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
Arcane → Spellweaver → Archon: Combine two distinct Arcane spell tags into a single augmented cast. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.
### Equipment integration and QA
One unique should alter a named skill or delivery, not merely increase damage; two-piece establishes mechanic, three-piece rewards it, five-piece changes its use. Prototype each earlier discipline with each advanced adapter and heroic payoff; check single-target, packs, boss fallback, low resource, movement, empty targets, unequip and save/load. Do not add defensive weapon affixes.

## 6. Rogue
Leather | Energy | DEX/STR; VIT secondary. Proposed proficiency: daggers, light swords.
Combat loop: Energy regenerates; mark, move, then spend on finishers.
### Spellbook
Quick Strike [rogue.quick_strike] — L1; melee; resource 5; cooldown 0.7s. mark or combo setup.
Poison Blade [rogue.poison_blade] — L1; melee; resource 12; cooldown 2s. poison stack.
Shadow Step [rogue.shadow_step] — L1; target/ground; resource 10; cooldown 8s. legal dash.
Fan of Knives [rogue.fan_of_knives] — L1; self area; resource 18; cooldown 4s. projectile fan.
Evasion [rogue.evasion] — L1; self; resource 0; cooldown 12s. timed avoidance.
Execution [rogue.execution] — L10; melee; resource 25; cooldown 6s. consume execution mark.
Tripwire [rogue.tripwire] — L15; ground; resource 15; cooldown 8s. armed trap.
Parry [rogue.parry] — L20; self; resource 8; cooldown 5s. timed counter window.
Rift Cut [rogue.rift_cut] — L20; line; resource 20; cooldown 6s. mobility finisher.
Toxic Flask [rogue.toxic_flask] — L20; ground; resource 18; cooldown 7s. poison area.
### Level 20 disciplines and candidate talents
Assassin: Execution marks.
• Discipline Initiation: Enable execution marks on eligible manual equipped skills.
• Controlled Release: Consume execution marks through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
Saboteur: Poison and traps.
• Discipline Initiation: Enable poison or trap tags on eligible manual equipped skills.
• Controlled Release: Consume poison or trap tags through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
Duelist: Parry and combo finishers.
• Discipline Initiation: Enable combo and timed parry on eligible manual equipped skills.
• Controlled Release: Consume combo and timed parry through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
### Level 40 advanced classes: all nine interactions
Riftblade
• Assassin → Riftblade: Marked targets open a short-lived rift; next dash strike exits beside them.
• Saboteur → Riftblade: Remote trap triggers open a rift to a second armed trap.
• Duelist → Riftblade: Parry opens a rift behind the attacker for a finisher.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
Nightblade
• Assassin → Nightblade: A marked target's defeat creates one shadow that attacks another mark.
• Saboteur → Nightblade: Shadow Step leaves a decoy that can trigger one trap.
• Duelist → Nightblade: A successful parry creates a shadow that mirrors the next finisher.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
Venomancer
• Assassin → Venomancer: Execution marks concentrate existing poison into a single burst.
• Saboteur → Venomancer: Traps spread one poison stack to targets hit by a manual strike.
• Duelist → Venomancer: Alternating combo attacks apply complementary toxins; finisher consumes them.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
### Level 60 heroic trees
Phantomblade — Manual finishers command one shadow echo from a saved position.
• Awakening [entry]: Manual finishers command one shadow echo from a saved position. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes shadow echo for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed shadow echo; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare shadow echo; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible shadow echo payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing shadow echo, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored shadow echo expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget shadow echo to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed shadow echo expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases shadow echo, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored shadow echo without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes shadow echo delivery into the heroic signature: Manual finishers command one shadow echo from a saved position. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with shadow echo; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
Deathwhisper — Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction.
• Awakening [entry]: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes execution transfer for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed execution transfer; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare execution transfer; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible execution transfer payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing execution transfer, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored execution transfer expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget execution transfer to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed execution transfer expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases execution transfer, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored execution transfer without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes execution transfer delivery into the heroic signature: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with execution transfer; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
Voidstrider — Place a return anchor on mobility use; recast via the same slot to return and strike along the path.
• Awakening [entry]: Place a return anchor on mobility use; recast via the same slot to return and strike along the path. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes return anchor for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed return anchor; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare return anchor; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible return anchor payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing return anchor, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored return anchor expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget return anchor to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed return anchor expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases return anchor, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored return anchor without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes return anchor delivery into the heroic signature: Place a return anchor on mobility use; recast via the same slot to return and strike along the path. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with return anchor; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
### All 27 path combinations
Assassin → Riftblade → Phantomblade: Marked targets open a short-lived rift; next dash strike exits beside them. Heroic payoff: Manual finishers command one shadow echo from a saved position.
Assassin → Riftblade → Deathwhisper: Marked targets open a short-lived rift; next dash strike exits beside them. Heroic payoff: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction.
Assassin → Riftblade → Voidstrider: Marked targets open a short-lived rift; next dash strike exits beside them. Heroic payoff: Place a return anchor on mobility use; recast via the same slot to return and strike along the path.
Assassin → Nightblade → Phantomblade: A marked target's defeat creates one shadow that attacks another mark. Heroic payoff: Manual finishers command one shadow echo from a saved position.
Assassin → Nightblade → Deathwhisper: A marked target's defeat creates one shadow that attacks another mark. Heroic payoff: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction.
Assassin → Nightblade → Voidstrider: A marked target's defeat creates one shadow that attacks another mark. Heroic payoff: Place a return anchor on mobility use; recast via the same slot to return and strike along the path.
Assassin → Venomancer → Phantomblade: Execution marks concentrate existing poison into a single burst. Heroic payoff: Manual finishers command one shadow echo from a saved position.
Assassin → Venomancer → Deathwhisper: Execution marks concentrate existing poison into a single burst. Heroic payoff: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction.
Assassin → Venomancer → Voidstrider: Execution marks concentrate existing poison into a single burst. Heroic payoff: Place a return anchor on mobility use; recast via the same slot to return and strike along the path.
Saboteur → Riftblade → Phantomblade: Remote trap triggers open a rift to a second armed trap. Heroic payoff: Manual finishers command one shadow echo from a saved position.
Saboteur → Riftblade → Deathwhisper: Remote trap triggers open a rift to a second armed trap. Heroic payoff: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction.
Saboteur → Riftblade → Voidstrider: Remote trap triggers open a rift to a second armed trap. Heroic payoff: Place a return anchor on mobility use; recast via the same slot to return and strike along the path.
Saboteur → Nightblade → Phantomblade: Shadow Step leaves a decoy that can trigger one trap. Heroic payoff: Manual finishers command one shadow echo from a saved position.
Saboteur → Nightblade → Deathwhisper: Shadow Step leaves a decoy that can trigger one trap. Heroic payoff: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction.
Saboteur → Nightblade → Voidstrider: Shadow Step leaves a decoy that can trigger one trap. Heroic payoff: Place a return anchor on mobility use; recast via the same slot to return and strike along the path.
Saboteur → Venomancer → Phantomblade: Traps spread one poison stack to targets hit by a manual strike. Heroic payoff: Manual finishers command one shadow echo from a saved position.
Saboteur → Venomancer → Deathwhisper: Traps spread one poison stack to targets hit by a manual strike. Heroic payoff: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction.
Saboteur → Venomancer → Voidstrider: Traps spread one poison stack to targets hit by a manual strike. Heroic payoff: Place a return anchor on mobility use; recast via the same slot to return and strike along the path.
Duelist → Riftblade → Phantomblade: Parry opens a rift behind the attacker for a finisher. Heroic payoff: Manual finishers command one shadow echo from a saved position.
Duelist → Riftblade → Deathwhisper: Parry opens a rift behind the attacker for a finisher. Heroic payoff: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction.
Duelist → Riftblade → Voidstrider: Parry opens a rift behind the attacker for a finisher. Heroic payoff: Place a return anchor on mobility use; recast via the same slot to return and strike along the path.
Duelist → Nightblade → Phantomblade: A successful parry creates a shadow that mirrors the next finisher. Heroic payoff: Manual finishers command one shadow echo from a saved position.
Duelist → Nightblade → Deathwhisper: A successful parry creates a shadow that mirrors the next finisher. Heroic payoff: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction.
Duelist → Nightblade → Voidstrider: A successful parry creates a shadow that mirrors the next finisher. Heroic payoff: Place a return anchor on mobility use; recast via the same slot to return and strike along the path.
Duelist → Venomancer → Phantomblade: Alternating combo attacks apply complementary toxins; finisher consumes them. Heroic payoff: Manual finishers command one shadow echo from a saved position.
Duelist → Venomancer → Deathwhisper: Alternating combo attacks apply complementary toxins; finisher consumes them. Heroic payoff: Execute a marked low-health enemy to transfer a bounded poison or mark payload; bosses use a capped damage reaction.
Duelist → Venomancer → Voidstrider: Alternating combo attacks apply complementary toxins; finisher consumes them. Heroic payoff: Place a return anchor on mobility use; recast via the same slot to return and strike along the path.
### Equipment integration and QA
One unique should alter a named skill or delivery, not merely increase damage; two-piece establishes mechanic, three-piece rewards it, five-piece changes its use. Prototype each earlier discipline with each advanced adapter and heroic payoff; check single-target, packs, boss fallback, low resource, movement, empty targets, unequip and save/load. Do not add defensive weapon affixes.

## 7. Druid
Leather | Essence | WIS/DEX; VIT secondary. Proposed proficiency: staff, primal weapons.
Combat loop: Build Essence via attacks and growth; spend on forms or reactions.
### Spellbook
Bramble Lash [druid.bramble_lash] — L1; line; resource generate 8 on hit; cooldown 1s. root setup.
Primal Strike [druid.primal_strike] — L1; melee; resource generate 8 on hit; cooldown 1s. primal combo.
Grove Seed [druid.grove_seed] — L1; ground; resource spend 15; cooldown 5s. plant seed.
Gust [druid.gust] — L1; cone; resource spend 10; cooldown 4s. push light enemies.
Renew [druid.renew] — L1; self; resource spend 20; cooldown 12s. healing over time.
Wild Shape [druid.wild_shape] — L10; self; resource spend 15; cooldown 10s. temporary stance; same slots.
Lightning Call [druid.lightning_call] — L15; ground; resource spend 20; cooldown 5s. lightning strike.
Bloom [druid.bloom] — L20; ground; resource spend 20; cooldown 6s. trigger seed.
Pounce [druid.pounce] — L20; ground; resource spend 15; cooldown 7s. primal movement.
Cyclone [druid.cyclone] — L20; ground; resource spend 25; cooldown 10s. moving storm.
### Level 20 disciplines and candidate talents
Verdant: Seeds, roots and growth.
• Discipline Initiation: Enable living seeds on eligible manual equipped skills.
• Controlled Release: Consume living seeds through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
Feral: Primal forms and combo attacks.
• Discipline Initiation: Enable primal combo on eligible manual equipped skills.
• Controlled Release: Consume primal combo through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
Tempest: Wind and lightning.
• Discipline Initiation: Enable wind/lightning charge on eligible manual equipped skills.
• Controlled Release: Consume wind/lightning charge through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
### Level 40 advanced classes: all nine interactions
Grove Warden
• Verdant → Grove Warden: Seeds mature into rooted sentries that repeat one growth reaction.
• Feral → Grove Warden: Primal strikes plant seeds that bloom on a finishing hit.
• Tempest → Grove Warden: Gust carries grove spores and roots enemies at the landing point.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
Primal Avatar
• Verdant → Primal Avatar: Transforming consumes a seed to add a root strike to the next melee attack.
• Feral → Primal Avatar: Alternate form attacks to build a temporary empowered form.
• Tempest → Primal Avatar: A storm cast charges the next form attack with lightning.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
Stormcaller
• Verdant → Stormcaller: Wind moves seed spores; lightning germinates one planted seed.
• Feral → Stormcaller: Primal finishing strikes discharge stored lightning along the attack path.
• Tempest → Stormcaller: Alternate wind and lightning to steer a persistent storm zone.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
### Level 60 heroic trees
Wildheart — Transform or stance-swap to carry one selected discipline effect into a primal strike.
• Awakening [entry]: Transform or stance-swap to carry one selected discipline effect into a primal strike. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes form carryover for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed form carryover; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare form carryover; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible form carryover payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing form carryover, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored form carryover expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget form carryover to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed form carryover expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases form carryover, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored form carryover without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes form carryover delivery into the heroic signature: Transform or stance-swap to carry one selected discipline effect into a primal strike. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with form carryover; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
Elderbloom — Create a living seed from a discipline reaction; manually trigger its bloom with an active skill.
• Awakening [entry]: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes living bloom for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed living bloom; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare living bloom; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible living bloom payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing living bloom, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored living bloom expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget living bloom to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed living bloom expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases living bloom, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored living bloom without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes living bloom delivery into the heroic signature: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with living bloom; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
Stormborn — Converge two distinct weather or discipline effects into a bounded moving storm.
• Awakening [entry]: Converge two distinct weather or discipline effects into a bounded moving storm. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes storm convergence for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed storm convergence; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare storm convergence; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible storm convergence payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing storm convergence, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored storm convergence expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget storm convergence to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed storm convergence expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases storm convergence, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored storm convergence without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes storm convergence delivery into the heroic signature: Converge two distinct weather or discipline effects into a bounded moving storm. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with storm convergence; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
### All 27 path combinations
Verdant → Grove Warden → Wildheart: Seeds mature into rooted sentries that repeat one growth reaction. Heroic payoff: Transform or stance-swap to carry one selected discipline effect into a primal strike.
Verdant → Grove Warden → Elderbloom: Seeds mature into rooted sentries that repeat one growth reaction. Heroic payoff: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill.
Verdant → Grove Warden → Stormborn: Seeds mature into rooted sentries that repeat one growth reaction. Heroic payoff: Converge two distinct weather or discipline effects into a bounded moving storm.
Verdant → Primal Avatar → Wildheart: Transforming consumes a seed to add a root strike to the next melee attack. Heroic payoff: Transform or stance-swap to carry one selected discipline effect into a primal strike.
Verdant → Primal Avatar → Elderbloom: Transforming consumes a seed to add a root strike to the next melee attack. Heroic payoff: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill.
Verdant → Primal Avatar → Stormborn: Transforming consumes a seed to add a root strike to the next melee attack. Heroic payoff: Converge two distinct weather or discipline effects into a bounded moving storm.
Verdant → Stormcaller → Wildheart: Wind moves seed spores; lightning germinates one planted seed. Heroic payoff: Transform or stance-swap to carry one selected discipline effect into a primal strike.
Verdant → Stormcaller → Elderbloom: Wind moves seed spores; lightning germinates one planted seed. Heroic payoff: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill.
Verdant → Stormcaller → Stormborn: Wind moves seed spores; lightning germinates one planted seed. Heroic payoff: Converge two distinct weather or discipline effects into a bounded moving storm.
Feral → Grove Warden → Wildheart: Primal strikes plant seeds that bloom on a finishing hit. Heroic payoff: Transform or stance-swap to carry one selected discipline effect into a primal strike.
Feral → Grove Warden → Elderbloom: Primal strikes plant seeds that bloom on a finishing hit. Heroic payoff: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill.
Feral → Grove Warden → Stormborn: Primal strikes plant seeds that bloom on a finishing hit. Heroic payoff: Converge two distinct weather or discipline effects into a bounded moving storm.
Feral → Primal Avatar → Wildheart: Alternate form attacks to build a temporary empowered form. Heroic payoff: Transform or stance-swap to carry one selected discipline effect into a primal strike.
Feral → Primal Avatar → Elderbloom: Alternate form attacks to build a temporary empowered form. Heroic payoff: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill.
Feral → Primal Avatar → Stormborn: Alternate form attacks to build a temporary empowered form. Heroic payoff: Converge two distinct weather or discipline effects into a bounded moving storm.
Feral → Stormcaller → Wildheart: Primal finishing strikes discharge stored lightning along the attack path. Heroic payoff: Transform or stance-swap to carry one selected discipline effect into a primal strike.
Feral → Stormcaller → Elderbloom: Primal finishing strikes discharge stored lightning along the attack path. Heroic payoff: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill.
Feral → Stormcaller → Stormborn: Primal finishing strikes discharge stored lightning along the attack path. Heroic payoff: Converge two distinct weather or discipline effects into a bounded moving storm.
Tempest → Grove Warden → Wildheart: Gust carries grove spores and roots enemies at the landing point. Heroic payoff: Transform or stance-swap to carry one selected discipline effect into a primal strike.
Tempest → Grove Warden → Elderbloom: Gust carries grove spores and roots enemies at the landing point. Heroic payoff: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill.
Tempest → Grove Warden → Stormborn: Gust carries grove spores and roots enemies at the landing point. Heroic payoff: Converge two distinct weather or discipline effects into a bounded moving storm.
Tempest → Primal Avatar → Wildheart: A storm cast charges the next form attack with lightning. Heroic payoff: Transform or stance-swap to carry one selected discipline effect into a primal strike.
Tempest → Primal Avatar → Elderbloom: A storm cast charges the next form attack with lightning. Heroic payoff: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill.
Tempest → Primal Avatar → Stormborn: A storm cast charges the next form attack with lightning. Heroic payoff: Converge two distinct weather or discipline effects into a bounded moving storm.
Tempest → Stormcaller → Wildheart: Alternate wind and lightning to steer a persistent storm zone. Heroic payoff: Transform or stance-swap to carry one selected discipline effect into a primal strike.
Tempest → Stormcaller → Elderbloom: Alternate wind and lightning to steer a persistent storm zone. Heroic payoff: Create a living seed from a discipline reaction; manually trigger its bloom with an active skill.
Tempest → Stormcaller → Stormborn: Alternate wind and lightning to steer a persistent storm zone. Heroic payoff: Converge two distinct weather or discipline effects into a bounded moving storm.
### Equipment integration and QA
One unique should alter a named skill or delivery, not merely increase damage; two-piece establishes mechanic, three-piece rewards it, five-piece changes its use. Prototype each earlier discipline with each advanced adapter and heroic payoff; check single-target, packs, boss fallback, low resource, movement, empty targets, unequip and save/load. Do not add defensive weapon affixes.

## 8. Ranger
Mail | Focus | DEX/WIS; VIT secondary. Proposed proficiency: bows, crossbows.
Combat loop: Build Focus through quick attacks; spend on precision, traps and commands.
### Spellbook
Aimed Shot [ranger.aimed_shot] — L1; projectile; resource spend 20; cooldown 3s. precision hit.
Quick Shot [ranger.quick_shot] — L1; projectile; resource generate 8 on hit; cooldown 0.8s. mark setup.
Snare [ranger.snare] — L1; ground; resource spend 15; cooldown 7s. arm trap.
Call Companion [ranger.call_companion] — L1; target/ground; resource spend 10; cooldown 8s. summon or command same slot.
Evade [ranger.evade] — L1; ground; resource 0; cooldown 8s. legal dodge.
Piercing Arrow [ranger.piercing_arrow] — L10; line; resource spend 25; cooldown 5s. consume precision mark.
Scatter Trap [ranger.scatter_trap] — L15; ground; resource spend 20; cooldown 9s. linked trap.
Pounce Command [ranger.pounce_command] — L20; target; resource spend 15; cooldown 6s. companion lunge.
Volley [ranger.volley] — L20; ground; resource spend 25; cooldown 8s. bounded arrow area.
Hunting Mark [ranger.hunting_mark] — L20; target; resource spend 10; cooldown 5s. track enemy.
### Level 20 disciplines and candidate talents
Marksman: Precision marks and ranged finishers.
• Discipline Initiation: Enable precision marks on eligible manual equipped skills.
• Controlled Release: Consume precision marks through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
Tracker: Traps and terrain control.
• Discipline Initiation: Enable trap marks on eligible manual equipped skills.
• Controlled Release: Consume trap marks through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
Beastkeeper: Companion commands.
• Discipline Initiation: Enable companion command marks on eligible manual equipped skills.
• Controlled Release: Consume companion command marks through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
### Level 40 advanced classes: all nine interactions
Deadeye
• Marksman → Deadeye: Consecutive precision hits expose a weak point for a piercing shot.
• Tracker → Deadeye: Shots into trap-marked targets ricochet toward an armed trap.
• Beastkeeper → Deadeye: Companion commands designate a target for a piercing follow-up shot.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
Beastmaster
• Marksman → Beastmaster: Companion attacks designate a weak point that your next aimed shot consumes.
• Tracker → Beastmaster: Companion commands move or trigger one armed trap.
• Beastkeeper → Beastmaster: Alternate companion and ranged attacks to unlock a coordinated pounce.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
Warden
• Marksman → Warden: A precision mark anchors a snare field at the target.
• Tracker → Warden: Overlapping traps form a bounded linked territory with a manual trigger.
• Beastkeeper → Warden: Companion patrols a designated snare zone and intercepts enemies entering it.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
### Level 60 heroic trees
Worldstalker — Track a target through manual attacks; consume the track with a piercing follow-up.
• Awakening [entry]: Track a target through manual attacks; consume the track with a piercing follow-up. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes piercing track for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed piercing track; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare piercing track; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible piercing track payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing piercing track, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored piercing track expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget piercing track to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed piercing track expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases piercing track, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored piercing track without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes piercing track delivery into the heroic signature: Track a target through manual attacks; consume the track with a piercing follow-up. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with piercing track; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
Primal Huntsman — Command the companion to mirror one compatible discipline action, with a shared cooldown.
• Awakening [entry]: Command the companion to mirror one compatible discipline action, with a shared cooldown. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes companion mirror for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed companion mirror; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare companion mirror; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible companion mirror payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing companion mirror, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored companion mirror expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget companion mirror to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed companion mirror expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases companion mirror, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored companion mirror without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes companion mirror delivery into the heroic signature: Command the companion to mirror one compatible discipline action, with a shared cooldown. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with companion mirror; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
Thornwarden — Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it.
• Awakening [entry]: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes ward zone for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed ward zone; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare ward zone; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible ward zone payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing ward zone, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored ward zone expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget ward zone to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed ward zone expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases ward zone, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored ward zone without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes ward zone delivery into the heroic signature: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with ward zone; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
### All 27 path combinations
Marksman → Deadeye → Worldstalker: Consecutive precision hits expose a weak point for a piercing shot. Heroic payoff: Track a target through manual attacks; consume the track with a piercing follow-up.
Marksman → Deadeye → Primal Huntsman: Consecutive precision hits expose a weak point for a piercing shot. Heroic payoff: Command the companion to mirror one compatible discipline action, with a shared cooldown.
Marksman → Deadeye → Thornwarden: Consecutive precision hits expose a weak point for a piercing shot. Heroic payoff: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it.
Marksman → Beastmaster → Worldstalker: Companion attacks designate a weak point that your next aimed shot consumes. Heroic payoff: Track a target through manual attacks; consume the track with a piercing follow-up.
Marksman → Beastmaster → Primal Huntsman: Companion attacks designate a weak point that your next aimed shot consumes. Heroic payoff: Command the companion to mirror one compatible discipline action, with a shared cooldown.
Marksman → Beastmaster → Thornwarden: Companion attacks designate a weak point that your next aimed shot consumes. Heroic payoff: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it.
Marksman → Warden → Worldstalker: A precision mark anchors a snare field at the target. Heroic payoff: Track a target through manual attacks; consume the track with a piercing follow-up.
Marksman → Warden → Primal Huntsman: A precision mark anchors a snare field at the target. Heroic payoff: Command the companion to mirror one compatible discipline action, with a shared cooldown.
Marksman → Warden → Thornwarden: A precision mark anchors a snare field at the target. Heroic payoff: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it.
Tracker → Deadeye → Worldstalker: Shots into trap-marked targets ricochet toward an armed trap. Heroic payoff: Track a target through manual attacks; consume the track with a piercing follow-up.
Tracker → Deadeye → Primal Huntsman: Shots into trap-marked targets ricochet toward an armed trap. Heroic payoff: Command the companion to mirror one compatible discipline action, with a shared cooldown.
Tracker → Deadeye → Thornwarden: Shots into trap-marked targets ricochet toward an armed trap. Heroic payoff: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it.
Tracker → Beastmaster → Worldstalker: Companion commands move or trigger one armed trap. Heroic payoff: Track a target through manual attacks; consume the track with a piercing follow-up.
Tracker → Beastmaster → Primal Huntsman: Companion commands move or trigger one armed trap. Heroic payoff: Command the companion to mirror one compatible discipline action, with a shared cooldown.
Tracker → Beastmaster → Thornwarden: Companion commands move or trigger one armed trap. Heroic payoff: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it.
Tracker → Warden → Worldstalker: Overlapping traps form a bounded linked territory with a manual trigger. Heroic payoff: Track a target through manual attacks; consume the track with a piercing follow-up.
Tracker → Warden → Primal Huntsman: Overlapping traps form a bounded linked territory with a manual trigger. Heroic payoff: Command the companion to mirror one compatible discipline action, with a shared cooldown.
Tracker → Warden → Thornwarden: Overlapping traps form a bounded linked territory with a manual trigger. Heroic payoff: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it.
Beastkeeper → Deadeye → Worldstalker: Companion commands designate a target for a piercing follow-up shot. Heroic payoff: Track a target through manual attacks; consume the track with a piercing follow-up.
Beastkeeper → Deadeye → Primal Huntsman: Companion commands designate a target for a piercing follow-up shot. Heroic payoff: Command the companion to mirror one compatible discipline action, with a shared cooldown.
Beastkeeper → Deadeye → Thornwarden: Companion commands designate a target for a piercing follow-up shot. Heroic payoff: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it.
Beastkeeper → Beastmaster → Worldstalker: Alternate companion and ranged attacks to unlock a coordinated pounce. Heroic payoff: Track a target through manual attacks; consume the track with a piercing follow-up.
Beastkeeper → Beastmaster → Primal Huntsman: Alternate companion and ranged attacks to unlock a coordinated pounce. Heroic payoff: Command the companion to mirror one compatible discipline action, with a shared cooldown.
Beastkeeper → Beastmaster → Thornwarden: Alternate companion and ranged attacks to unlock a coordinated pounce. Heroic payoff: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it.
Beastkeeper → Warden → Worldstalker: Companion patrols a designated snare zone and intercepts enemies entering it. Heroic payoff: Track a target through manual attacks; consume the track with a piercing follow-up.
Beastkeeper → Warden → Primal Huntsman: Companion patrols a designated snare zone and intercepts enemies entering it. Heroic payoff: Command the companion to mirror one compatible discipline action, with a shared cooldown.
Beastkeeper → Warden → Thornwarden: Companion patrols a designated snare zone and intercepts enemies entering it. Heroic payoff: Turn a selected mark, trap or companion location into a temporary ward zone; manually detonate it.
### Equipment integration and QA
One unique should alter a named skill or delivery, not merely increase damage; two-piece establishes mechanic, three-piece rewards it, five-piece changes its use. Prototype each earlier discipline with each advanced adapter and heroic payoff; check single-target, packs, boss fallback, low resource, movement, empty targets, unequip and save/load. Do not add defensive weapon affixes.

## 9. Oathkeeper
Plate | Conviction | STR/WIS; VIT secondary. Proposed proficiency: swords, maces, shields.
Combat loop: Build Conviction through radiant hits and timed protection; spend on judgment.
### Spellbook
Radiant Strike [oathkeeper.radiant_strike] — L1; melee; resource generate 8 on hit; cooldown 1s. radiant mark.
Consecrate [oathkeeper.consecrate] — L1; ground; resource spend 20; cooldown 8s. radiant zone.
Aegis [oathkeeper.aegis] — L1; self; resource spend 15; cooldown 12s. barrier.
Judgment [oathkeeper.judgment] — L1; target; resource spend 25; cooldown 5s. consume verdict.
Shield Charge [oathkeeper.shield_charge] — L1; ground; shield required; resource 0; cooldown 8s. movement hit.
Radiant Spear [oathkeeper.radiant_spear] — L10; line; resource spend 15; cooldown 4s. piercing radiant hit.
Sanctuary [oathkeeper.sanctuary] — L15; ground; resource spend 25; cooldown 14s. healing zone.
Vow of Steel [oathkeeper.vow_of_steel] — L20; self; resource 0; cooldown 8s. timed guard.
Condemn [oathkeeper.condemn] — L20; target; resource spend 30; cooldown 8s. verdict payoff.
Hallowed Step [oathkeeper.hallowed_step] — L20; ground; resource spend 10; cooldown 8s. move consecration.
### Level 20 disciplines and candidate talents
Retribution: Judgment marks and radiant strikes.
• Discipline Initiation: Enable judgment marks on eligible manual equipped skills.
• Controlled Release: Consume judgment marks through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
Bulwark: Blocks and protective counters.
• Discipline Initiation: Enable guard charges on eligible manual equipped skills.
• Controlled Release: Consume guard charges through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
Sanctuary: Consecration and restoration.
• Discipline Initiation: Enable consecrated zones on eligible manual equipped skills.
• Controlled Release: Consume consecrated zones through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
### Level 40 advanced classes: all nine interactions
Templar
• Retribution → Templar: Radiant strikes carry judgment into a consecrated lane.
• Bulwark → Templar: Blocks create a radiant charge for the next shield attack.
• Sanctuary → Templar: Consecration follows the next Shield Charge for a short duration.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
Inquisitor
• Retribution → Inquisitor: Apply escalating verdict marks; a manual finisher consumes them.
• Bulwark → Inquisitor: Retaliation applies a verdict mark to the attacker.
• Sanctuary → Inquisitor: Enemies entering consecration gain a verdict mark once.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
Fallen Oath
• Retribution → Fallen Oath: Spend a verdict mark to convert a radiant strike into a dark-radiant cleave.
• Bulwark → Fallen Oath: Sacrifice a portion of an active barrier to power a shield counter.
• Sanctuary → Fallen Oath: Consume a consecrated zone to create a temporary dark-radiant pulse.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
### Level 60 heroic trees
Dawnbreaker — Convert a manually triggered judgment or protection reaction into a directional radiant wave.
• Awakening [entry]: Convert a manually triggered judgment or protection reaction into a directional radiant wave. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes radiant wave for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed radiant wave; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare radiant wave; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible radiant wave payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing radiant wave, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored radiant wave expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget radiant wave to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed radiant wave expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases radiant wave, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored radiant wave without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes radiant wave delivery into the heroic signature: Convert a manually triggered judgment or protection reaction into a directional radiant wave. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with radiant wave; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
Eternal Sentinel — Store a capped portion of blocked or absorbed damage and release it with a manual counter.
• Awakening [entry]: Store a capped portion of blocked or absorbed damage and release it with a manual counter. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes stored retaliation for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed stored retaliation; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare stored retaliation; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible stored retaliation payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing stored retaliation, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored stored retaliation expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget stored retaliation to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed stored retaliation expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases stored retaliation, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored stored retaliation without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes stored retaliation delivery into the heroic signature: Store a capped portion of blocked or absorbed damage and release it with a manual counter. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with stored retaliation; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
Judicator — Combine two distinct discipline marks into a verdict; consume on a selected offensive skill.
• Awakening [entry]: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes combined verdict for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed combined verdict; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare combined verdict; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible combined verdict payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing combined verdict, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored combined verdict expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget combined verdict to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed combined verdict expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases combined verdict, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored combined verdict without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes combined verdict delivery into the heroic signature: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with combined verdict; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
### All 27 path combinations
Retribution → Templar → Dawnbreaker: Radiant strikes carry judgment into a consecrated lane. Heroic payoff: Convert a manually triggered judgment or protection reaction into a directional radiant wave.
Retribution → Templar → Eternal Sentinel: Radiant strikes carry judgment into a consecrated lane. Heroic payoff: Store a capped portion of blocked or absorbed damage and release it with a manual counter.
Retribution → Templar → Judicator: Radiant strikes carry judgment into a consecrated lane. Heroic payoff: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill.
Retribution → Inquisitor → Dawnbreaker: Apply escalating verdict marks; a manual finisher consumes them. Heroic payoff: Convert a manually triggered judgment or protection reaction into a directional radiant wave.
Retribution → Inquisitor → Eternal Sentinel: Apply escalating verdict marks; a manual finisher consumes them. Heroic payoff: Store a capped portion of blocked or absorbed damage and release it with a manual counter.
Retribution → Inquisitor → Judicator: Apply escalating verdict marks; a manual finisher consumes them. Heroic payoff: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill.
Retribution → Fallen Oath → Dawnbreaker: Spend a verdict mark to convert a radiant strike into a dark-radiant cleave. Heroic payoff: Convert a manually triggered judgment or protection reaction into a directional radiant wave.
Retribution → Fallen Oath → Eternal Sentinel: Spend a verdict mark to convert a radiant strike into a dark-radiant cleave. Heroic payoff: Store a capped portion of blocked or absorbed damage and release it with a manual counter.
Retribution → Fallen Oath → Judicator: Spend a verdict mark to convert a radiant strike into a dark-radiant cleave. Heroic payoff: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill.
Bulwark → Templar → Dawnbreaker: Blocks create a radiant charge for the next shield attack. Heroic payoff: Convert a manually triggered judgment or protection reaction into a directional radiant wave.
Bulwark → Templar → Eternal Sentinel: Blocks create a radiant charge for the next shield attack. Heroic payoff: Store a capped portion of blocked or absorbed damage and release it with a manual counter.
Bulwark → Templar → Judicator: Blocks create a radiant charge for the next shield attack. Heroic payoff: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill.
Bulwark → Inquisitor → Dawnbreaker: Retaliation applies a verdict mark to the attacker. Heroic payoff: Convert a manually triggered judgment or protection reaction into a directional radiant wave.
Bulwark → Inquisitor → Eternal Sentinel: Retaliation applies a verdict mark to the attacker. Heroic payoff: Store a capped portion of blocked or absorbed damage and release it with a manual counter.
Bulwark → Inquisitor → Judicator: Retaliation applies a verdict mark to the attacker. Heroic payoff: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill.
Bulwark → Fallen Oath → Dawnbreaker: Sacrifice a portion of an active barrier to power a shield counter. Heroic payoff: Convert a manually triggered judgment or protection reaction into a directional radiant wave.
Bulwark → Fallen Oath → Eternal Sentinel: Sacrifice a portion of an active barrier to power a shield counter. Heroic payoff: Store a capped portion of blocked or absorbed damage and release it with a manual counter.
Bulwark → Fallen Oath → Judicator: Sacrifice a portion of an active barrier to power a shield counter. Heroic payoff: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill.
Sanctuary → Templar → Dawnbreaker: Consecration follows the next Shield Charge for a short duration. Heroic payoff: Convert a manually triggered judgment or protection reaction into a directional radiant wave.
Sanctuary → Templar → Eternal Sentinel: Consecration follows the next Shield Charge for a short duration. Heroic payoff: Store a capped portion of blocked or absorbed damage and release it with a manual counter.
Sanctuary → Templar → Judicator: Consecration follows the next Shield Charge for a short duration. Heroic payoff: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill.
Sanctuary → Inquisitor → Dawnbreaker: Enemies entering consecration gain a verdict mark once. Heroic payoff: Convert a manually triggered judgment or protection reaction into a directional radiant wave.
Sanctuary → Inquisitor → Eternal Sentinel: Enemies entering consecration gain a verdict mark once. Heroic payoff: Store a capped portion of blocked or absorbed damage and release it with a manual counter.
Sanctuary → Inquisitor → Judicator: Enemies entering consecration gain a verdict mark once. Heroic payoff: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill.
Sanctuary → Fallen Oath → Dawnbreaker: Consume a consecrated zone to create a temporary dark-radiant pulse. Heroic payoff: Convert a manually triggered judgment or protection reaction into a directional radiant wave.
Sanctuary → Fallen Oath → Eternal Sentinel: Consume a consecrated zone to create a temporary dark-radiant pulse. Heroic payoff: Store a capped portion of blocked or absorbed damage and release it with a manual counter.
Sanctuary → Fallen Oath → Judicator: Consume a consecrated zone to create a temporary dark-radiant pulse. Heroic payoff: Combine two distinct discipline marks into a verdict; consume on a selected offensive skill.
### Equipment integration and QA
One unique should alter a named skill or delivery, not merely increase damage; two-piece establishes mechanic, three-piece rewards it, five-piece changes its use. Prototype each earlier discipline with each advanced adapter and heroic payoff; check single-target, packs, boss fallback, low resource, movement, empty targets, unequip and save/load. Do not add defensive weapon affixes.

## 10. Occultist
Cloth | Soul Essence | INT/WIS; VIT secondary. Proposed proficiency: staff, wand, ritual focus if approved.
Combat loop: Harvest Soul Essence on manual hits or bounded reactions; no corpse farming required.
### Spellbook
Soul Bolt [occultist.soul_bolt] — L1; projectile; resource generate 8 on hit; cooldown 1s. soul mark.
Curse [occultist.curse] — L1; target; resource spend 10; cooldown 3s. apply curse.
Raise Servant [occultist.raise_servant] — L1; ground; resource spend 20; cooldown 10s. summon or command.
Drain [occultist.drain] — L1; target channel; resource spend 10; cooldown 5s. bounded drain.
Void Step [occultist.void_step] — L1; ground; resource 0; cooldown 8s. legal teleport.
Wither [occultist.wither] — L10; target; resource spend 15; cooldown 4s. distinct curse.
Bone Lance [occultist.bone_lance] — L15; line; resource spend 20; cooldown 5s. remains reaction.
Soul Harvest [occultist.soul_harvest] — L20; area; resource 0; cooldown 10s. collect capped soul marks.
Grave Command [occultist.grave_command] — L20; target; resource spend 15; cooldown 6s. servant action.
Void Collapse [occultist.void_collapse] — L20; ground; resource spend 25; cooldown 8s. collapse anchor.
### Level 20 disciplines and candidate talents
Malediction: Curses and expiration effects.
• Discipline Initiation: Enable distinct curses on eligible manual equipped skills.
• Controlled Release: Consume distinct curses through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
Gravecraft: Undead commands and remains.
• Discipline Initiation: Enable servant/remains tags on eligible manual equipped skills.
• Controlled Release: Consume servant/remains tags through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
Soulbinding: Soul harvest and expenditure.
• Discipline Initiation: Enable soul marks on eligible manual equipped skills.
• Controlled Release: Consume soul marks through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
### Level 40 advanced classes: all nine interactions
Hexbinder
• Malediction → Hexbinder: Alternate curses to bind an enemy; manual curse cast detonates the oldest.
• Gravecraft → Hexbinder: Servant attacks apply a minor curse; manual curse consumes it for a command.
• Soulbinding → Hexbinder: Soul expenditure transfers a selected curse to a nearby target.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
Necromancer
• Malediction → Necromancer: Cursed defeats empower one servant command.
• Gravecraft → Necromancer: Consume remains to upgrade one servant temporarily, within summon cap.
• Soulbinding → Necromancer: Spend stored souls to command servants to focus a target.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
Voidcaller
• Malediction → Voidcaller: Expired curses create a void seed consumed by Soul Bolt.
• Gravecraft → Voidcaller: Servant dismissal opens a brief void field that a manual spell can collapse.
• Soulbinding → Voidcaller: Soul expenditure charges a void anchor; next manual spell releases it.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
### Level 60 heroic trees
Soulreaper — Harvest capped souls from discipline reactions; spend them to transform the next manual spell.
• Awakening [entry]: Harvest capped souls from discipline reactions; spend them to transform the next manual spell. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes soul infusion for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed soul infusion; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare soul infusion; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible soul infusion payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing soul infusion, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored soul infusion expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget soul infusion to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed soul infusion expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases soul infusion, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored soul infusion without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes soul infusion delivery into the heroic signature: Harvest capped souls from discipline reactions; spend them to transform the next manual spell. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with soul infusion; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
Gravelord — Assign one elite servant role and command it to carry a selected discipline effect.
• Awakening [entry]: Assign one elite servant role and command it to carry a selected discipline effect. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes elite servant for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed elite servant; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare elite servant; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible elite servant payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing elite servant, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored elite servant expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget elite servant to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed elite servant expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases elite servant, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored elite servant without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes elite servant delivery into the heroic signature: Assign one elite servant role and command it to carry a selected discipline effect. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with elite servant; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
Abysswalker — Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell.
• Awakening [entry]: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes void anchor for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed void anchor; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare void anchor; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible void anchor payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing void anchor, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored void anchor expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget void anchor to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed void anchor expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases void anchor, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored void anchor without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes void anchor delivery into the heroic signature: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with void anchor; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
### All 27 path combinations
Malediction → Hexbinder → Soulreaper: Alternate curses to bind an enemy; manual curse cast detonates the oldest. Heroic payoff: Harvest capped souls from discipline reactions; spend them to transform the next manual spell.
Malediction → Hexbinder → Gravelord: Alternate curses to bind an enemy; manual curse cast detonates the oldest. Heroic payoff: Assign one elite servant role and command it to carry a selected discipline effect.
Malediction → Hexbinder → Abysswalker: Alternate curses to bind an enemy; manual curse cast detonates the oldest. Heroic payoff: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell.
Malediction → Necromancer → Soulreaper: Cursed defeats empower one servant command. Heroic payoff: Harvest capped souls from discipline reactions; spend them to transform the next manual spell.
Malediction → Necromancer → Gravelord: Cursed defeats empower one servant command. Heroic payoff: Assign one elite servant role and command it to carry a selected discipline effect.
Malediction → Necromancer → Abysswalker: Cursed defeats empower one servant command. Heroic payoff: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell.
Malediction → Voidcaller → Soulreaper: Expired curses create a void seed consumed by Soul Bolt. Heroic payoff: Harvest capped souls from discipline reactions; spend them to transform the next manual spell.
Malediction → Voidcaller → Gravelord: Expired curses create a void seed consumed by Soul Bolt. Heroic payoff: Assign one elite servant role and command it to carry a selected discipline effect.
Malediction → Voidcaller → Abysswalker: Expired curses create a void seed consumed by Soul Bolt. Heroic payoff: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell.
Gravecraft → Hexbinder → Soulreaper: Servant attacks apply a minor curse; manual curse consumes it for a command. Heroic payoff: Harvest capped souls from discipline reactions; spend them to transform the next manual spell.
Gravecraft → Hexbinder → Gravelord: Servant attacks apply a minor curse; manual curse consumes it for a command. Heroic payoff: Assign one elite servant role and command it to carry a selected discipline effect.
Gravecraft → Hexbinder → Abysswalker: Servant attacks apply a minor curse; manual curse consumes it for a command. Heroic payoff: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell.
Gravecraft → Necromancer → Soulreaper: Consume remains to upgrade one servant temporarily, within summon cap. Heroic payoff: Harvest capped souls from discipline reactions; spend them to transform the next manual spell.
Gravecraft → Necromancer → Gravelord: Consume remains to upgrade one servant temporarily, within summon cap. Heroic payoff: Assign one elite servant role and command it to carry a selected discipline effect.
Gravecraft → Necromancer → Abysswalker: Consume remains to upgrade one servant temporarily, within summon cap. Heroic payoff: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell.
Gravecraft → Voidcaller → Soulreaper: Servant dismissal opens a brief void field that a manual spell can collapse. Heroic payoff: Harvest capped souls from discipline reactions; spend them to transform the next manual spell.
Gravecraft → Voidcaller → Gravelord: Servant dismissal opens a brief void field that a manual spell can collapse. Heroic payoff: Assign one elite servant role and command it to carry a selected discipline effect.
Gravecraft → Voidcaller → Abysswalker: Servant dismissal opens a brief void field that a manual spell can collapse. Heroic payoff: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell.
Soulbinding → Hexbinder → Soulreaper: Soul expenditure transfers a selected curse to a nearby target. Heroic payoff: Harvest capped souls from discipline reactions; spend them to transform the next manual spell.
Soulbinding → Hexbinder → Gravelord: Soul expenditure transfers a selected curse to a nearby target. Heroic payoff: Assign one elite servant role and command it to carry a selected discipline effect.
Soulbinding → Hexbinder → Abysswalker: Soul expenditure transfers a selected curse to a nearby target. Heroic payoff: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell.
Soulbinding → Necromancer → Soulreaper: Spend stored souls to command servants to focus a target. Heroic payoff: Harvest capped souls from discipline reactions; spend them to transform the next manual spell.
Soulbinding → Necromancer → Gravelord: Spend stored souls to command servants to focus a target. Heroic payoff: Assign one elite servant role and command it to carry a selected discipline effect.
Soulbinding → Necromancer → Abysswalker: Spend stored souls to command servants to focus a target. Heroic payoff: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell.
Soulbinding → Voidcaller → Soulreaper: Soul expenditure charges a void anchor; next manual spell releases it. Heroic payoff: Harvest capped souls from discipline reactions; spend them to transform the next manual spell.
Soulbinding → Voidcaller → Gravelord: Soul expenditure charges a void anchor; next manual spell releases it. Heroic payoff: Assign one elite servant role and command it to carry a selected discipline effect.
Soulbinding → Voidcaller → Abysswalker: Soul expenditure charges a void anchor; next manual spell releases it. Heroic payoff: Create a void anchor from a curse, servant or soul reaction; collapse it with a manual spell.
### Equipment integration and QA
One unique should alter a named skill or delivery, not merely increase damage; two-piece establishes mechanic, three-piece rewards it, five-piece changes its use. Prototype each earlier discipline with each advanced adapter and heroic payoff; check single-target, packs, boss fallback, low resource, movement, empty targets, unequip and save/load. Do not add defensive weapon affixes.

## 11. Artificer
Mail | Charge | INT/DEX; VIT secondary. Proposed proficiency: crossbows, launchers and tools pending proficiency review.
Combat loop: Generate Charge through manual bolts; spend on devices, reactions and Overload.
### Spellbook
Bolt Launcher [artificer.bolt_launcher] — L1; projectile; resource generate 8 on hit; cooldown 0.9s. ballistic setup.
Deploy Construct [artificer.deploy_construct] — L1; ground; resource spend 20; cooldown 10s. summon or command.
Catalyst Flask [artificer.catalyst_flask] — L1; ground; resource spend 15; cooldown 4s. reagent field.
Rune Plate [artificer.rune_plate] — L1; ground; resource spend 15; cooldown 6s. place rune.
Overload [artificer.overload] — L1; ground; resource spend 25; cooldown 8s. detonate stored reaction.
Ricochet Bolt [artificer.ricochet_bolt] — L10; projectile; resource spend 15; cooldown 4s. bounded bounce.
Volatile Flask [artificer.volatile_flask] — L15; ground; resource spend 20; cooldown 6s. second reagent.
Relay Beacon [artificer.relay_beacon] — L20; ground; resource spend 15; cooldown 8s. link device.
Reconfigure [artificer.reconfigure] — L20; target device; resource spend 10; cooldown 6s. change device mode.
Circuit Burst [artificer.circuit_burst] — L20; line; resource spend 25; cooldown 9s. route pulse.
### Level 20 disciplines and candidate talents
Ballistics: Projectile angles and ammunition.
• Discipline Initiation: Enable ballistic marks on eligible manual equipped skills.
• Controlled Release: Consume ballistic marks through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
Chemistry: Reagents and reactions.
• Discipline Initiation: Enable reagent pairs on eligible manual equipped skills.
• Controlled Release: Consume reagent pairs through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
Runecraft: Placed runes and circuits.
• Discipline Initiation: Enable rune circuits on eligible manual equipped skills.
• Controlled Release: Consume rune circuits through a compatible finisher; one reaction per cast.
• Versatile Setup: Allow a second distinct equipped skill to create the same discipline tag; shared caps.
### Level 40 advanced classes: all nine interactions
Machinist
• Ballistics → Machinist: Manual shots designate targets for a construct's single synchronized volley.
• Chemistry → Machinist: Construct commands distribute one reagent to a designated area.
• Runecraft → Machinist: Connect two placed runes via a construct to route one pulse.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
Alchemist
• Ballistics → Alchemist: A projectile striking a catalyst carries its reagent to the next target.
• Chemistry → Alchemist: Combine two distinct reagents into a timed reaction; Overload detonates it.
• Runecraft → Alchemist: Reagents change the next rune pulse's element without copying its trigger.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
Runeforger
• Ballistics → Runeforger: Shots passing through a rune gain one compatible trajectory modifier.
• Chemistry → Runeforger: A placed rune stores one reagent reaction and releases it on manual activation.
• Runecraft → Runeforger: Adjacent runes form a circuit; manual Overload sends one pulse along its route.
• Candidate talent Advanced Delivery: Enable the selected L20 adapter listed below.
• Candidate talent Precision Delivery: Choose a valid secondary target or legal position for the adapter; no added recursion.
• Candidate talent Economy of Motion: Once per adapter cooldown, successful manual delivery refunds 5 primary resource; no triggered refunds.
### Level 60 heroic trees
Forge Architect — Build a bounded network of constructs or rune anchors; manually command one routed effect.
• Awakening [entry]: Build a bounded network of constructs or rune anchors; manually command one routed effect. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes device network for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed device network; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare device network; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible device network payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing device network, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored device network expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget device network to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed device network expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases device network, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored device network without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes device network delivery into the heroic signature: Build a bounded network of constructs or rune anchors; manually command one routed effect. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with device network; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
Aetherforged — Infuse one equipped active with a selected discipline modifier after a Charge spend.
• Awakening [entry]: Infuse one equipped active with a selected discipline modifier after a Charge spend. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes skill infusion for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed skill infusion; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare skill infusion; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible skill infusion payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing skill infusion, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored skill infusion expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget skill infusion to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed skill infusion expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases skill infusion, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored skill infusion without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes skill infusion delivery into the heroic signature: Infuse one equipped active with a selected discipline modifier after a Charge spend. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with skill infusion; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
Cataclysmist — Store one reaction payload from distinct devices or reagents; manually detonate it with Overload.
• Awakening [entry]: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload. Prerequisites: none.
• Focused Initiation [a1]: A distinct manual setup skill primes stored reaction for 6s. Prerequisites: entry.
• Controlled Release [a2]: Manual finisher consumes the primed stored reaction; use a selected legal target, not automatic targeting. Prerequisites: a1.
• Second Discipline [b1]: Allow a second compatible equipped skill from the earlier discipline to prepare stored reaction; shared cap. Prerequisites: entry.
• Convergence [b2]: Two distinct earlier skill tags within 6s authorize one additional compatible stored reaction payload at 35% coefficient. Prerequisites: b1.
• Measured Rhythm [c1]: After manually releasing stored reaction, gain 5 primary resource once per 4s. Prerequisites: entry.
• Lasting Window [c2]: Extend stored stored reaction expiry by 2s, not the duration of hard control or summons. Prerequisites: c1.
• Crossroads [ab]: A manual release after both setup routes may retarget stored reaction to one additional legal target at 35% coefficient. Prerequisites: a1, b1.
• Tempered Release [ac]: If primed stored reaction expires, next manual setup within 3s recovers one preparation; no automatic cast. Prerequisites: a1, c1.
• Adaptive Cadence [bc]: When a second distinct equipped skill releases stored reaction, refund its preparation cost up to 5 resource once per 6s. Prerequisites: b1, c1.
• Clean Break [util]: Manual movement skill cancels stored stored reaction without triggering it; refund no resource. Prerequisites: entry.
• Mastered Form [cap1]: Manual finisher changes stored reaction delivery into the heroic signature: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload. Apply one payload only; no automatic repeat. Prerequisites: a2; 6 prior points; exclusive capstone.
• Unified Form [cap2]: After two distinct manual skill tags, next manual release combines one earlier-stage adapter with stored reaction; secondary portion cannot proc. Prerequisites: b2; 6 prior points; exclusive capstone.
### All 27 path combinations
Ballistics → Machinist → Forge Architect: Manual shots designate targets for a construct's single synchronized volley. Heroic payoff: Build a bounded network of constructs or rune anchors; manually command one routed effect.
Ballistics → Machinist → Aetherforged: Manual shots designate targets for a construct's single synchronized volley. Heroic payoff: Infuse one equipped active with a selected discipline modifier after a Charge spend.
Ballistics → Machinist → Cataclysmist: Manual shots designate targets for a construct's single synchronized volley. Heroic payoff: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload.
Ballistics → Alchemist → Forge Architect: A projectile striking a catalyst carries its reagent to the next target. Heroic payoff: Build a bounded network of constructs or rune anchors; manually command one routed effect.
Ballistics → Alchemist → Aetherforged: A projectile striking a catalyst carries its reagent to the next target. Heroic payoff: Infuse one equipped active with a selected discipline modifier after a Charge spend.
Ballistics → Alchemist → Cataclysmist: A projectile striking a catalyst carries its reagent to the next target. Heroic payoff: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload.
Ballistics → Runeforger → Forge Architect: Shots passing through a rune gain one compatible trajectory modifier. Heroic payoff: Build a bounded network of constructs or rune anchors; manually command one routed effect.
Ballistics → Runeforger → Aetherforged: Shots passing through a rune gain one compatible trajectory modifier. Heroic payoff: Infuse one equipped active with a selected discipline modifier after a Charge spend.
Ballistics → Runeforger → Cataclysmist: Shots passing through a rune gain one compatible trajectory modifier. Heroic payoff: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload.
Chemistry → Machinist → Forge Architect: Construct commands distribute one reagent to a designated area. Heroic payoff: Build a bounded network of constructs or rune anchors; manually command one routed effect.
Chemistry → Machinist → Aetherforged: Construct commands distribute one reagent to a designated area. Heroic payoff: Infuse one equipped active with a selected discipline modifier after a Charge spend.
Chemistry → Machinist → Cataclysmist: Construct commands distribute one reagent to a designated area. Heroic payoff: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload.
Chemistry → Alchemist → Forge Architect: Combine two distinct reagents into a timed reaction; Overload detonates it. Heroic payoff: Build a bounded network of constructs or rune anchors; manually command one routed effect.
Chemistry → Alchemist → Aetherforged: Combine two distinct reagents into a timed reaction; Overload detonates it. Heroic payoff: Infuse one equipped active with a selected discipline modifier after a Charge spend.
Chemistry → Alchemist → Cataclysmist: Combine two distinct reagents into a timed reaction; Overload detonates it. Heroic payoff: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload.
Chemistry → Runeforger → Forge Architect: A placed rune stores one reagent reaction and releases it on manual activation. Heroic payoff: Build a bounded network of constructs or rune anchors; manually command one routed effect.
Chemistry → Runeforger → Aetherforged: A placed rune stores one reagent reaction and releases it on manual activation. Heroic payoff: Infuse one equipped active with a selected discipline modifier after a Charge spend.
Chemistry → Runeforger → Cataclysmist: A placed rune stores one reagent reaction and releases it on manual activation. Heroic payoff: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload.
Runecraft → Machinist → Forge Architect: Connect two placed runes via a construct to route one pulse. Heroic payoff: Build a bounded network of constructs or rune anchors; manually command one routed effect.
Runecraft → Machinist → Aetherforged: Connect two placed runes via a construct to route one pulse. Heroic payoff: Infuse one equipped active with a selected discipline modifier after a Charge spend.
Runecraft → Machinist → Cataclysmist: Connect two placed runes via a construct to route one pulse. Heroic payoff: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload.
Runecraft → Alchemist → Forge Architect: Reagents change the next rune pulse's element without copying its trigger. Heroic payoff: Build a bounded network of constructs or rune anchors; manually command one routed effect.
Runecraft → Alchemist → Aetherforged: Reagents change the next rune pulse's element without copying its trigger. Heroic payoff: Infuse one equipped active with a selected discipline modifier after a Charge spend.
Runecraft → Alchemist → Cataclysmist: Reagents change the next rune pulse's element without copying its trigger. Heroic payoff: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload.
Runecraft → Runeforger → Forge Architect: Adjacent runes form a circuit; manual Overload sends one pulse along its route. Heroic payoff: Build a bounded network of constructs or rune anchors; manually command one routed effect.
Runecraft → Runeforger → Aetherforged: Adjacent runes form a circuit; manual Overload sends one pulse along its route. Heroic payoff: Infuse one equipped active with a selected discipline modifier after a Charge spend.
Runecraft → Runeforger → Cataclysmist: Adjacent runes form a circuit; manual Overload sends one pulse along its route. Heroic payoff: Store one reaction payload from distinct devices or reagents; manually detonate it with Overload.
### Equipment integration and QA
One unique should alter a named skill or delivery, not merely increase damage; two-piece establishes mechanic, three-piece rewards it, five-piece changes its use. Prototype each earlier discipline with each advanced adapter and heroic payoff; check single-target, packs, boss fallback, low resource, movement, empty targets, unequip and save/load. Do not add defensive weapon affixes.

## 12. Equipment and item database migration
Keep base equipment IDs and ordinary affix allocation from §10.1. Weapons offense only; gloves offense, boots defense/movement, armor/shields defense, rings/amulets mixed, belt defense/potions. Legacy v0.2 13-class items are historical; map only after reviewing actual IDs; quarantine unmapped class-specific rows, never delete silently. Keep L20/40/60/70 equipment useful across stages. Owner examples: Fireball fires radially, 15% more damage, killed burning enemies explode for 5% max health; cap target-health damage and prevent recursive explosions pending balance. Warrior set 2/5 +50 max Rage, 3/5 +1% increased damage/current Rage, 5/5 free Warcry bonuses and +2 Rage per enemy, overcap permitted; specify cap/expiry/target limits before implementation. Do not copy proprietary effects or assets. Use cumulative 2/3/5 bonuses, correct slot eligibility, versioned effect IDs, canonical skill IDs and tooltip parity.
## 13. Heroic tree rules and limitations
Each draft tree has 13 one-point nodes: entry, six branch nodes, three bridges, utility and two competing capstones. Exactly ten points at L70; capstones exclusive, require six prior points and matching leaf. All nodes have stable provisional IDs; DAG, no cross-tree spending, no passive applied merely for selecting a class, no sixth active. Templates intentionally share topology and several support patterns; individual node names and effects require class-specific refinement before release. Do not market them as 24 finished balanced trees. A 10-point legal allocation: entry, a1,a2,b1,b2,c1,c2,ab,util,cap1. Validate alternative cap2 route, refund dependency rules, tree swap cleanup and no double award.
## 14. Acceptance and developer workflow
Read Prompt 11 and this bible before source inspection; check active work and ownership, use reversible branch and reconcile existing IDs. First Warrior/Mage vertical slice: actual Godot import, unit tests for cast/resource/events, deterministic combat, all 9 adapters/class, 27 paths/class, heroic ledger and UI; then other classes incrementally. Test level 19/20,39/40,59/60,61/70 and multi-level gain; duplicate XP event; save/load/migration; invalid target, canceled cast, cooldown, depleted resource, no infinite recursion, boss immunity/poise, summon/nav lifecycle, visual hit timing, exact five slots, tooltip parity, performance under pack load. Report real commands/logs/captures and status per baseline SHA. No paid credits. No source integration or runtime execution in this document. Open decisions: ordinary talent economy, exact skill scaling, cooldown/cost tuning, verified skill aliases, armor/weapon proficiencies, respec policy, L20 names other than Mage, actual asset references, class-specific refinement of heroic nodes.
## 15. Copy-paste developer prompt (P-CLASS-01)
Read AGENTS.md, CLAUDE.md where applicable, master blueprint §§10.1/11/11.1/11.2/13/36–40, Prompts 10/11/13, this bible and machine-readable companion, issues #89/#90 and the latest verified handoff. Identify exact source SHA, active task owner, accepted source, skill/item IDs and engine version. Take one unowned class dependency; preserve prior approvals, five equipped active slots, no gems, canonical names and ten heroic points. Reconcile draft IDs with source before changing them. Implement one typed reaction adapter and tests, then extend only after real validation. Use free authorized tools only; no paid credits. Provide reversible PR, actual commands/results, real screenshots/GIF if relevant, gaps, dependencies and migration notes. Re-read at milestone/handoff. Do not claim a design is playable or balanced without execution evidence.
