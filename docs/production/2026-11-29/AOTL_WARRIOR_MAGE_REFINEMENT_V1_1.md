# AOTL Warrior & Mage refinement v1.1
Design delta for Class & Skill Compendium v1.0; source registry blob fddb0edd10e8d5eac88e5ffcf1f5af264c591203. Owner approved direction, all detailed numbers and talent effects are playtest seeds. Preserve five equipped skills, ten heroic points, existing IDs and approved class names. No runtime claims.

## Shared execution rules
All effects need learned nodes and actual equipped skills. Manual root cast may generate one reaction per source; secondary events cannot generate new reactions, resources, or recursively trigger items. Validate nav, targets, expiry, source attribution, death/unequip/respec/zone cleanup. Default cap 8 targets; split explicitly shared budgets, use stable ordered targets. Cooldowns start on commit; canceled cast before commit refunds reservation. Boss control uses poise, not instant kill or permanent immobilization. Rage max 100 baseline, overflow only with explicit node/set and capped at +30 pending test; no out-of-combat farming. No shield requirement for two-handed Ironclad path: Riposte opens a 0.35s active guard window, tuning seed. No new standalone active slot.

## Warrior

### Worldbreaker
- Faultline (entry): Heavy Strike or Earthsplitter spends up to 3 Impact, 1 earned per manual finisher hit; fracture deals 0.35 attack power per stack, once per target; 6s expiry. Prereq: none; 1 point.
- Driving Heel (a1): Charge crossing a fracture consumes it to strike along the remaining line. Prereq: entry; 1 point.
- Continental Split (a2): Earthsplitter creates two diverging fractures instead of one; divide original damage budget. Prereq: a1; 1 point.
- Aftershock (b1): Cleave striking a fracture discharges one capped ground pulse. Prereq: entry; 1 point.
- Shattered Ground (b2): Heavy Strike against a fracture moves its endpoint toward aim; no additional pulse. Prereq: b1; 1 point.
- Grounded Rhythm (c1): Alternating Cleave and Rend prepares one Impact even against a single boss; 4s cooldown. Prereq: entry; 1 point.
- Seismic Reserve (c2): Raise Impact cap to 4; stored stacks expire together after 8s. Prereq: c1; 1 point.
- Fault Walker (ab): Charge across a fracture restores 5 Rage once per 6s, only on actual hit. Prereq: a1,b1; 1 point.
- Deep Tremor (ac): Warcry shifts one nearby fracture toward marked enemies; no extra hit. Prereq: a1,c1; 1 point.
- Rift Pressure (bc): Rend applied by manual strike on fractured terrain gains one additional tick at existing coefficient. Prereq: b1,c1; 1 point.
- Stable Footing (util): Charge ends at last legal navigation point and retains unused Impact on failed movement. Prereq: entry; 1 point.
- Cataclysmic Axis (cap1): Earthsplitter consumes all Impact to produce a forward wave of 3 segments sharing a single damage budget. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Broken Circle (cap2): Heavy Strike consumes Impact to create a ring fracture around player; no segment overlap damage. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

### Ironclad
- Tempered Guard (entry): A timed guard absorbs incoming impact into 1 Guard charge, max 3, expiry 6s; Riposte spends charges for counter damage. Two-handed timed guard uses Vow-like guard window on Riposte, not passive block. Prereq: none; 1 point.
- Shield Memory (a1): Shield Bash releases one stored Guard charge as a short retaliation cone. Prereq: entry; 1 point.
- Steel Reversal (a2): Riposte spends remaining Guard charges to strike the original attacker; cap at 0.45 attack power per charge. Prereq: a1; 1 point.
- Hold the Line (b1): Warcry creates a 2s guard window against first incoming frontal strike; one charge per cast. Prereq: entry; 1 point.
- March of Iron (b2): Charge spends one Guard charge to intercept an incoming attack at endpoint, only while guard window active. Prereq: b1; 1 point.
- Measured Defense (c1): A successful timed guard gives 5 Rage, once per 4s. Prereq: entry; 1 point.
- Forged Resolve (c2): Guard charges last 8s instead of 6; no stacking additional guard windows. Prereq: c1; 1 point.
- Counter March (ab): Charge followed by Riposte moves counter origin to legal Charge endpoint. Prereq: a1,b1; 1 point.
- Unbroken Stance (ac): Cleave after a successful guard consumes one charge to stagger; boss poise only. Prereq: a1,c1; 1 point.
- Iron Challenge (bc): Warcry directs next eligible enemy attack toward player if AI permits; bosses unaffected. Prereq: b1,c1; 1 point.
- Guard Release (util): Cancel guard with dodge; preserve charges but lose remaining guard window. Prereq: entry; 1 point.
- Citadel Reversal (cap1): Riposte releases stored charges as expanding frontal counter; damage cap shared across targets. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Last Bastion (cap2): Shield Bash or two-handed Riposte spends charges to create a brief barrier and targeted counter; no damage-triggered charge recursion. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

### Bloodreaver
- Blood Debt (entry): Rend marks target once; Heavy Strike or Blood Hew consumes mark for 8 Rage; boss-safe; 4s per target. Prereq: none; 1 point.
- Unrestrained Fury (a1): Blood Debt gains may overflow Rage by 30 above normal cap; overflow decays 5/sec after 3s. Prereq: entry; 1 point.
- Bloodstorm (a2): Heavy Strike consumes up to 20 overflow Rage for a circular wave carrying one capped bleed tick. Prereq: a1; 1 point.
- Crimson Command (b1): Warcry on marked bleeding enemies triggers one remaining bleed tick, subtracting it from scheduled damage. Prereq: entry; 1 point.
- Red Procession (b2): Charge through a marked foe transfers one mark to nearest unmarked foe; original removed. Prereq: b1; 1 point.
- Scar Ledger (c1): Cleave hitting a bleeding target prepares Blood Debt on that target once per 4s. Prereq: entry; 1 point.
- Measured Hunger (c2): Blood Hew consuming mark adds 5 Rage within overflow cap, once per 6s. Prereq: c1; 1 point.
- Battle Hymn (ab): Rallying Cry applies Blood Debt to one legal bleeding enemy, shares Warcry cooldown group. Prereq: a1,b1; 1 point.
- Blood Price (ac): Rend can spend 10 overflow Rage before normal Rage to add one bleed tick, cap 1 per target/cast. Prereq: a1,c1; 1 point.
- Crimson Pursuit (bc): Charge hitting a marked target consumes mark to reduce next Blood Hew cost by 5; no free cast. Prereq: b1,c1; 1 point.
- Bloodletting (util): Out of combat, overflow decays normally; dodge never consumes or generates overflow. Prereq: entry; 1 point.
- Endless War (cap1): Warcry consumes marks on up to 5 enemies for 2 Rage each; overflow permitted within cap; set synergy uses shared per-cast budget. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Crimson Tide (cap2): Heavy Strike spends up to 30 overflow Rage to transfer remaining bleed damage to up to 3 targets, split not copied. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

## Mage

### Celestarch
- First Star (entry): Manual discipline reaction creates one celestial anchor at legal target location, expires 6s; next direct spell may release its payload at 35% coefficient. Prereq: none; 1 point.
- Orbital Path (a1): Arcane Orb passing an anchor bends toward aimed legal target once. Prereq: entry; 1 point.
- Starfall Geometry (a2): Meteor consumes anchor to split impact between target and anchor, same combined coefficient. Prereq: a1; 1 point.
- Radiant Conjunction (b1): Fireball detonates Fire anchor; Frostbolt launches Frost shard; Arcane Pulse connects Arcane anchor; one release. Prereq: entry; 1 point.
- Constellation Bridge (b2): Two distinct direct spells reposition the anchor to their midpoint if navigable. Prereq: b1; 1 point.
- Starlit Step (c1): Blink relocates anchor to previous legal position instead of duplicating it. Prereq: entry; 1 point.
- Celestial Shelter (c2): Barrier can consume anchor for a short shield, replacing its offensive payload. Prereq: c1; 1 point.
- Falling Star (ab): Ice Lance or Fireball through anchor changes trajectory once, not projectile count. Prereq: a1,b1; 1 point.
- Night Sky (ac): Glacial Ring moves anchor to ring center; no extension of freeze. Prereq: a1,c1; 1 point.
- Orbital Reserve (bc): Anchor expires after 8s; only one anchor may exist. Prereq: b1,c1; 1 point.
- Chart the Heavens (util): Hold targeting preview to display anchor radius and route; no combat modifier. Prereq: entry; 1 point.
- Supernova (cap1): Meteor or Arcane Orb collapses anchor into bounded area blast sharing original payload. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Astral Lattice (cap2): Next three distinct manually cast spells move one anchor in sequence; final cast releases it, no repeats. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

### Eonweaver
- Borrowed Time (entry): Bank 30% of one manual discipline reaction payload, subtract from original; expiry 6s; Fire stores burn, Frost shatter, Arcane charge-spend hit. Prereq: none; 1 point.
- Temporal Convergence (a1): Flame Lash, Ice Lance or Arcane Orb matching discipline releases banked payload on first legal hit. Prereq: entry; 1 point.
- The Final Second (a2): Meteor, Glacial Ring or Arcane Pulse matching discipline schedules banked release on impact, never suspends boss action. Prereq: a1; 1 point.
- Fractured Timeline (b1): Blink leaves one anchor at origin for 4s; next offensive manual cast releases stored payload there. Prereq: entry; 1 point.
- Double Exposure (b2): Anchor release hits at most 2 legal targets splitting banked payload. Prereq: b1; 1 point.
- Measured Seconds (c1): Manual release refunds 5 Mana once per 6s, not triggered copies. Prereq: entry; 1 point.
- Time Capsule (c2): Extend bank expiry to 8s; store one only. Prereq: c1; 1 point.
- Delayed Judgment (ab): Matching spender can release from anchor even after moving, if target within ordinary range of anchor. Prereq: a1,b1; 1 point.
- Temporal Shelter (ac): Barrier consumes bank to recover 10 Mana instead of damage; 8s cooldown. Prereq: a1,c1; 1 point.
- Stolen Moment (bc): Manual release lowers next Blink cooldown by 1s once per 8s, cannot reset it. Prereq: b1,c1; 1 point.
- Clear Timeline (util): Unequip, death, respec and zone transition clear bank and anchor, no delayed damage. Prereq: entry; 1 point.
- End of Time (cap1): Matching spender releases bank at chosen legal point after 1s, at most 5 targets sharing payload. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Second Dawn (cap2): After manual release, next distinct matching setup within 4s banks 40% instead of 30%; no second bank. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

### Archon
- Living Formula (entry): Two distinct manually cast offensive spell tags within 5s create one fusion; third compatible spell consumes it; no extra skill slot. Prereq: none; 1 point.
- Ember Script (a1): Fireball or Flame Lash fusion adds one short burn whose damage is taken from fusion budget. Prereq: entry; 1 point.
- Glacial Script (a2): Frostbolt or Ice Lance fusion adds chill and one shard; bosses receive poise only. Prereq: a1; 1 point.
- Arcane Script (b1): Arcane Pulse or Orb fusion redirects one projectile or area pulse toward aim. Prereq: entry; 1 point.
- Perfect Syntax (b2): A third distinct tag may select previous formula property via target context, not extra button. Prereq: b1; 1 point.
- Efficient Notation (c1): Successful fusion refunds 5 Mana once per 6s. Prereq: entry; 1 point.
- Persistent Glyph (c2): Formula expiry extends to 7s; only one formula stored. Prereq: c1; 1 point.
- Elemental Grammar (ab): Fire plus Frost formula consumes one burn tick for shatter payload, no double counting. Prereq: a1,b1; 1 point.
- Spatial Grammar (ac): Blink relocates next fused spell origin to previous position if range valid. Prereq: a1,c1; 1 point.
- Defensive Grammar (bc): Barrier consumes formula to grant short shield instead of damage. Prereq: b1,c1; 1 point.
- Unwritten Page (util): Invalid target does not consume formula; canceled casts obey standard commit policy. Prereq: entry; 1 point.
- Grand Equation (cap1): Third spell fuses one prior tag into a directional combined cast, capped 0.5 spell power added. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Prismatic Law (cap2): Third spell splits fusion payload into up to three elemental components; one damage budget, no recursive reactions. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

## 54 path loadouts and interaction checks
These are example five-slot loadouts, not mandatory builds; e.g. Vanguard without shield swaps Shield Bash for Cleave and uses timed Riposte guard. Mage Arcane uses Arcane Orb as spender. Every advanced adapter needs an explicit earlier-discipline setup; Weaponmaster Dreadknight without Rend may use proposed Cleave bleed talent. No silent missing skill dependencies. Generic heroic release examples remain conditional on actual learned nodes.
- Weaponmaster → Berserker → Worldbreaker: Cleave, Heavy Strike, Earthsplitter, Charge, Warcry. Alternate weapon attacks build momentum; spend it on a sweeping finisher. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture.
- Weaponmaster → Berserker → Ironclad: Cleave, Heavy Strike, Earthsplitter, Charge, Warcry. Alternate weapon attacks build momentum; spend it on a sweeping finisher. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
- Weaponmaster → Berserker → Bloodreaver: Cleave, Heavy Strike, Earthsplitter, Charge, Warcry. Alternate weapon attacks build momentum; spend it on a sweeping finisher. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
- Weaponmaster → Warlord → Worldbreaker: Cleave, Heavy Strike, Earthsplitter, Charge, Warcry. Weapon finishers extend Warcry effects on enemies struck. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture.
- Weaponmaster → Warlord → Ironclad: Cleave, Heavy Strike, Earthsplitter, Charge, Warcry. Weapon finishers extend Warcry effects on enemies struck. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
- Weaponmaster → Warlord → Bloodreaver: Cleave, Heavy Strike, Earthsplitter, Charge, Warcry. Weapon finishers extend Warcry effects on enemies struck. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
- Weaponmaster → Dreadknight → Worldbreaker: Cleave, Heavy Strike, Earthsplitter, Charge, Warcry. Heavy strikes consume bleed stacks to release a dark shockwave. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture.
- Weaponmaster → Dreadknight → Ironclad: Cleave, Heavy Strike, Earthsplitter, Charge, Warcry. Heavy strikes consume bleed stacks to release a dark shockwave. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
- Weaponmaster → Dreadknight → Bloodreaver: Cleave, Heavy Strike, Earthsplitter, Charge, Warcry. Heavy strikes consume bleed stacks to release a dark shockwave. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
- Vanguard → Berserker → Worldbreaker: Shield Bash, Riposte, Heavy Strike, Charge, Warcry. Successful blocks feed Rage for a counterattack instead of requiring damage taken. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture.
- Vanguard → Berserker → Ironclad: Shield Bash, Riposte, Heavy Strike, Charge, Warcry. Successful blocks feed Rage for a counterattack instead of requiring damage taken. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
- Vanguard → Berserker → Bloodreaver: Shield Bash, Riposte, Heavy Strike, Charge, Warcry. Successful blocks feed Rage for a counterattack instead of requiring damage taken. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
- Vanguard → Warlord → Worldbreaker: Shield Bash, Riposte, Heavy Strike, Charge, Warcry. Shield Bash spreads a short Warcry mark to nearby enemies. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture.
- Vanguard → Warlord → Ironclad: Shield Bash, Riposte, Heavy Strike, Charge, Warcry. Shield Bash spreads a short Warcry mark to nearby enemies. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
- Vanguard → Warlord → Bloodreaver: Shield Bash, Riposte, Heavy Strike, Charge, Warcry. Shield Bash spreads a short Warcry mark to nearby enemies. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
- Vanguard → Dreadknight → Worldbreaker: Shield Bash, Riposte, Heavy Strike, Charge, Warcry. Blocked attacks store a dark retaliation charge released by Shield Bash. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture.
- Vanguard → Dreadknight → Ironclad: Shield Bash, Riposte, Heavy Strike, Charge, Warcry. Blocked attacks store a dark retaliation charge released by Shield Bash. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
- Vanguard → Dreadknight → Bloodreaver: Shield Bash, Riposte, Heavy Strike, Charge, Warcry. Blocked attacks store a dark retaliation charge released by Shield Bash. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
- Fury → Berserker → Worldbreaker: Rend, Blood Hew, Heavy Strike, Warcry, Charge. Bleeding kills refund a portion of Rage spent on a finisher. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture.
- Fury → Berserker → Ironclad: Rend, Blood Hew, Heavy Strike, Warcry, Charge. Bleeding kills refund a portion of Rage spent on a finisher. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
- Fury → Berserker → Bloodreaver: Rend, Blood Hew, Heavy Strike, Warcry, Charge. Bleeding kills refund a portion of Rage spent on a finisher. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
- Fury → Warlord → Worldbreaker: Rend, Blood Hew, Heavy Strike, Warcry, Charge. Warcries trigger a controlled bleed tick on marked foes. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture.
- Fury → Warlord → Ironclad: Rend, Blood Hew, Heavy Strike, Warcry, Charge. Warcries trigger a controlled bleed tick on marked foes. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
- Fury → Warlord → Bloodreaver: Rend, Blood Hew, Heavy Strike, Warcry, Charge. Warcries trigger a controlled bleed tick on marked foes. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
- Fury → Dreadknight → Worldbreaker: Rend, Blood Hew, Heavy Strike, Warcry, Charge. Spend Rage to harvest bleeds into a pursuing spectral slash. Heroic payoff: Store impact from finishers; next heavy attack releases a directional fracture.
- Fury → Dreadknight → Ironclad: Rend, Blood Hew, Heavy Strike, Warcry, Charge. Spend Rage to harvest bleeds into a pursuing spectral slash. Heroic payoff: Convert blocked damage into capped counterattack charges; a heavy attack spends them.
- Fury → Dreadknight → Bloodreaver: Rend, Blood Hew, Heavy Strike, Warcry, Charge. Spend Rage to harvest bleeds into a pursuing spectral slash. Heroic payoff: Warcry or finisher consumes bleed marks to earn temporary capped Rage overflow.
- Fire → Aethercaller → Celestarch: Fireball, Flame Lash, Meteor, Blink, Barrier. Burning targets seed celestial sparks; the next Fire spell detonates them. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
- Fire → Aethercaller → Eonweaver: Fireball, Flame Lash, Meteor, Blink, Barrier. Burning targets seed celestial sparks; the next Fire spell detonates them. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
- Fire → Aethercaller → Archon: Fireball, Flame Lash, Meteor, Blink, Barrier. Burning targets seed celestial sparks; the next Fire spell detonates them. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.
- Fire → Chronomancer → Celestarch: Fireball, Flame Lash, Meteor, Blink, Barrier. Store a portion of burn damage in a timed echo; Fireball releases it. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
- Fire → Chronomancer → Eonweaver: Fireball, Flame Lash, Meteor, Blink, Barrier. Store a portion of burn damage in a timed echo; Fireball releases it. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
- Fire → Chronomancer → Archon: Fireball, Flame Lash, Meteor, Blink, Barrier. Store a portion of burn damage in a timed echo; Fireball releases it. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.
- Fire → Spellweaver → Celestarch: Fireball, Flame Lash, Meteor, Blink, Barrier. Alternate Fire spells to fuse a traveling flame and a detonation. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
- Fire → Spellweaver → Eonweaver: Fireball, Flame Lash, Meteor, Blink, Barrier. Alternate Fire spells to fuse a traveling flame and a detonation. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
- Fire → Spellweaver → Archon: Fireball, Flame Lash, Meteor, Blink, Barrier. Alternate Fire spells to fuse a traveling flame and a detonation. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.
- Frost → Aethercaller → Celestarch: Frostbolt, Ice Lance, Glacial Ring, Blink, Barrier. Shattering ice launches celestial shards toward chilled targets. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
- Frost → Aethercaller → Eonweaver: Frostbolt, Ice Lance, Glacial Ring, Blink, Barrier. Shattering ice launches celestial shards toward chilled targets. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
- Frost → Aethercaller → Archon: Frostbolt, Ice Lance, Glacial Ring, Blink, Barrier. Shattering ice launches celestial shards toward chilled targets. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.
- Frost → Chronomancer → Celestarch: Frostbolt, Ice Lance, Glacial Ring, Blink, Barrier. Delay shatter until a second Frost cast; release stored damage together. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
- Frost → Chronomancer → Eonweaver: Frostbolt, Ice Lance, Glacial Ring, Blink, Barrier. Delay shatter until a second Frost cast; release stored damage together. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
- Frost → Chronomancer → Archon: Frostbolt, Ice Lance, Glacial Ring, Blink, Barrier. Delay shatter until a second Frost cast; release stored damage together. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.
- Frost → Spellweaver → Celestarch: Frostbolt, Ice Lance, Glacial Ring, Blink, Barrier. Combine Frost casts to create a movable ice wall that shatters on impact. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
- Frost → Spellweaver → Eonweaver: Frostbolt, Ice Lance, Glacial Ring, Blink, Barrier. Combine Frost casts to create a movable ice wall that shatters on impact. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
- Frost → Spellweaver → Archon: Frostbolt, Ice Lance, Glacial Ring, Blink, Barrier. Combine Frost casts to create a movable ice wall that shatters on impact. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.
- Arcane → Aethercaller → Celestarch: Arcane Pulse, Arcane Orb, Fireball, Blink, Barrier. Arcane charge spend creates a constellation; the next spell connects its stars. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
- Arcane → Aethercaller → Eonweaver: Arcane Pulse, Arcane Orb, Fireball, Blink, Barrier. Arcane charge spend creates a constellation; the next spell connects its stars. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
- Arcane → Aethercaller → Archon: Arcane Pulse, Arcane Orb, Fireball, Blink, Barrier. Arcane charge spend creates a constellation; the next spell connects its stars. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.
- Arcane → Chronomancer → Celestarch: Arcane Pulse, Arcane Orb, Fireball, Blink, Barrier. Store the last charge-spending cast as a bounded delayed echo. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
- Arcane → Chronomancer → Eonweaver: Arcane Pulse, Arcane Orb, Fireball, Blink, Barrier. Store the last charge-spending cast as a bounded delayed echo. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
- Arcane → Chronomancer → Archon: Arcane Pulse, Arcane Orb, Fireball, Blink, Barrier. Store the last charge-spending cast as a bounded delayed echo. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.
- Arcane → Spellweaver → Celestarch: Arcane Pulse, Arcane Orb, Fireball, Blink, Barrier. Combine two distinct Arcane spell tags into a single augmented cast. Heroic payoff: Create a celestial anchor from discipline reactions; next cast routes a bounded secondary effect through it.
- Arcane → Spellweaver → Eonweaver: Arcane Pulse, Arcane Orb, Fireball, Blink, Barrier. Combine two distinct Arcane spell tags into a single augmented cast. Heroic payoff: Bank one discipline reaction and release it with a later direct cast; echoes cannot bank themselves.
- Arcane → Spellweaver → Archon: Arcane Pulse, Arcane Orb, Fireball, Blink, Barrier. Combine two distinct Arcane spell tags into a single augmented cast. Heroic payoff: Fuse two distinct manually cast skills; third cast inherits a selected compatible tag.

## Equipment synergies
- Heart of the Inferno: Fireball fires 8 radial projectiles with shared per-target hit budget, 15% more damage, burning kills explode for 5% enemy max HP; cap explosion at 2× spell power; no recursive kills.
- Vestments of the First Flame: 2/5 Distinct Fire spell burns coexist, max 3.; 3/5 Fireball consumes remaining burn damage from 3 distinct sources, capped per target.; 5/5 Combustion spreads a single capped burn payload to up to 3 enemies, split not copied; manual Fireball charge recovery once per 8s.
- Regalia of the Endless War: 2/5 Maximum Rage +50.; 3/5 Each point of current Rage grants 1% increased damage.; 5/5 Warcry grants eligible learned Warcry bonuses without extra cost, +2 Rage per enemy hit, temporary overcap +30; shared per-cast cap 5 targets; validate no infinite loop.
- Faultmaker: Earthsplitter consumes existing Impact to turn its fracture into a forward wedge; one damage budget, no duplicate trigger.
Set bonuses cumulative; use existing five-piece layout. No defensive weapon affixes. Exact item IDs and compatibility pending database migration.

## Verification and handoff
Static checks: 78 preserved unique node IDs, six trees, 54 path records, 12 legal ten-point allocations (one per capstone per tree). Not a runtime simulation; no combat tests performed. Next: bind exact skill IDs, explicit typed operations and unit tests for guard, bleed, temporal bank, damage conservation, expiry and gear triggers. Remaining eighteen heroic trees retain v1.0 pending refinement.
