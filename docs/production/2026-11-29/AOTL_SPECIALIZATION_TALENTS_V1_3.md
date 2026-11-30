# AOTL specialization talent refinement v1.3
Design delta for v1.0–1.2. All numbers, proposed L20 names, skill aliases and ordinary point budget remain provisional. No new runtime IDs authorized. Each stage has three named candidate talents; these are not full ordinary talent trees or award schedules. Five equipped actives, no gems, ten heroic points and approved stage names preserved. All effects require learned talents, equipped skills and valid manual root events; secondary events cannot generate resources or recurse. Shared target cap 8, one payload/source/root, expiry and lifecycle cleanup; boss control uses poise. Earlier stage payload must be carried into advanced adapter without replacing discipline. Any missing skill must be exposed as an equip requirement or resolved via a documented adapter; no extra slot.

## Warrior

### L20 Weaponmaster
- Steel Sequence: Cleave, Charge or Heavy Strike alternating hits grant Momentum, max 3 for 6s. Skill aliases: warrior.cleave, warrior.charge, warrior.heavy_strike.
- Crosscut: Heavy Strike consumes 2 Momentum to widen its cone; shared damage budget. Skill aliases: warrior.heavy_strike.
- Edge of Battle: Earthsplitter spends remaining Momentum to lengthen fracture, not duplicate hits. Skill aliases: warrior.earthsplitter.

### L20 Vanguard
- Guarded Opening: Riposte opens timed guard; successful block grants one Guard charge, max 3. Skill aliases: warrior.riposte.
- Shield Counter: Shield Bash spends one Guard charge for frontal retaliation; two-handed Riposte substitutes. Skill aliases: warrior.shield_bash, warrior.riposte.
- Hold Fast: Warcry primes a brief guard window; only first actual incoming hit qualifies. Skill aliases: warrior.warcry.

### L20 Fury
- Open Wound: Rend applies one bleed mark, max 1 per source per target. Skill aliases: warrior.rend.
- Blood Payment: Blood Hew consumes one bleed tick to restore 8 Rage; once per cast. Skill aliases: warrior.blood_hew.
- Battle Fever: Cleave hitting bleeding target earns 4 Rage once per 4s. Skill aliases: warrior.cleave.

### L40 Berserker
- Rage Break: Heavy Strike spends Momentum or guard charge or bleed mark for a sweeping finisher. Skill aliases: warrior.heavy_strike.
- Surging Charge: Charge after valid reaction moves next finisher origin to endpoint. Skill aliases: warrior.charge.
- Frenzy Rhythm: Manual finisher consuming discipline payload refunds 5 Rage once per 6s. Skill aliases: warrior.heavy_strike.

### L40 Warlord
- Commanding Voice: Warcry consumes eligible discipline payload to mark up to 5 foes. Skill aliases: warrior.warcry.
- Battle Standard: Rallying Cry shares Warcry cooldown and refreshes one existing mark, no new hit. Skill aliases: warrior.rallying_cry.
- Marching Orders: Cleave or Heavy Strike moves one Warcry mark to legal target. Skill aliases: warrior.cleave, warrior.heavy_strike.

### L40 Dreadknight
- Dread Edge: Heavy Strike consumes Momentum, guard or bleed for dark shockwave; no mandatory bleed on Weaponmaster. Skill aliases: warrior.heavy_strike.
- Spectral Counter: Riposte or Blood Hew directs stored dark payload at first legal hit. Skill aliases: warrior.riposte, warrior.blood_hew.
- Grave Advance: Charge relocates stored payload to legal endpoint, no copy. Skill aliases: warrior.charge.

## Mage

### L20 Fire
- Kindling: Fireball and Flame Lash apply independent burns, max 2 sources. Skill aliases: mage.fireball, mage.flame_lash.
- Flashover: Fireball consumes one Flame Lash burn tick for immediate damage. Skill aliases: mage.fireball, mage.flame_lash.
- Falling Ember: Meteor consumes one remaining burn tick per target, max 5 targets. Skill aliases: mage.meteor.

### L20 Frost
- Crystalline Wound: Frostbolt adds shard on chilled target, max 3, expiry 6s. Skill aliases: mage.frostbolt.
- Shatterpoint: Ice Lance consumes shards for capped secondary hit; boss poise instead of freeze. Skill aliases: mage.ice_lance.
- Winter Ring: Glacial Ring places one shard per target and chills, no repeated per-tick shard. Skill aliases: mage.glacial_ring.

### L20 Arcane
- Arcane Circuit: Arcane Pulse builds one charge per cast hit, max 3, expiry 6s. Skill aliases: mage.arcane_pulse.
- Orbital Discharge: Arcane Orb spends up to 3 charges to change projectile into ground pulse; shared damage. Skill aliases: mage.arcane_orb.
- Phase Reserve: Blink preserves existing charge expiry for 2s, once per 8s. Skill aliases: mage.blink.

### L40 Aethercaller
- Star Seed: Fireball, Frostbolt or Arcane Pulse creates one star from matching discipline reaction. Skill aliases: mage.fireball, mage.frostbolt, mage.arcane_pulse.
- Orbit Release: Meteor, Ice Lance or Arcane Orb consumes star for redirected secondary effect. Skill aliases: mage.meteor, mage.ice_lance, mage.arcane_orb.
- Star Passage: Blink relocates star to origin, one star only. Skill aliases: mage.blink.

### L40 Chronomancer
- Deferred Moment: Bank 25% of matching burn, shatter or arcane charge payload; subtract from original, expiry 6s. Skill aliases: mage.fireball, mage.ice_lance, mage.arcane_orb.
- Time Release: Next distinct matching manual spell releases bank; no second bank. Skill aliases: mage.flame_lash, mage.frostbolt, mage.arcane_pulse.
- Temporal Escape: Blink moves bank release origin to previous legal point. Skill aliases: mage.blink.

### L40 Spellweaver
- Paired Formula: Two distinct same-discipline spells prepare one fusion for 5s. Skill aliases: mage.fireball, mage.flame_lash, mage.frostbolt, mage.ice_lance, mage.arcane_pulse, mage.arcane_orb.
- Woven Delivery: Next matching spender gains fused trajectory or area property, budget shared. Skill aliases: mage.meteor, mage.glacial_ring, mage.arcane_orb.
- Protective Weave: Barrier consumes prepared fusion for shield instead of damage. Skill aliases: mage.barrier.

## Rogue

### L20 Assassin
- Marked Opening: Quick Strike applies execution mark for 6s. Skill aliases: rogue.quick_strike.
- Clean Finish: Execution consumes mark for capped hit; no boss instant kill. Skill aliases: rogue.execution.
- Silent Approach: Shadow Step to marked target moves next strike origin, no free strike. Skill aliases: rogue.shadow_step.

### L20 Saboteur
- Tripwire Rig: Tripwire arms one trap; first trigger applies trap mark. Skill aliases: rogue.tripwire.
- Toxic Payload: Toxic Flask on armed trap loads one poison tick, expended at trigger. Skill aliases: rogue.toxic_flask, rogue.tripwire.
- Remote Signal: Fan of Knives hitting armed trap triggers it once, shared cooldown. Skill aliases: rogue.fan_of_knives, rogue.tripwire.

### L20 Duelist
- Read the Blade: Parry success grants one combo token, max 2. Skill aliases: rogue.parry.
- Rippling Cut: Quick Strike followed by Rift Cut consumes token for directional follow-up. Skill aliases: rogue.quick_strike, rogue.rift_cut.
- Counter Finish: Execution consumes remaining token for focused strike; no automatic counter. Skill aliases: rogue.execution.

### L40 Riftblade
- Rift Opening: Execution, Tripwire activation or Parry success stores legal rift endpoint. Skill aliases: rogue.execution, rogue.tripwire, rogue.parry.
- Rift Passage: Shadow Step or Rift Cut consumes endpoint for legal dash strike. Skill aliases: rogue.shadow_step, rogue.rift_cut.
- Rift Return: Evasion clears unused endpoint; no free dash or extra charge. Skill aliases: rogue.evasion.

### L40 Nightblade
- Shade Record: Execution hit, Tripwire activation or Parry success records one shadow, including boss hits. Skill aliases: rogue.execution, rogue.tripwire, rogue.parry.
- Shade Command: Quick Strike or Fan of Knives commands shadow to mirror once. Skill aliases: rogue.quick_strike, rogue.fan_of_knives.
- Shade Shift: Shadow Step relocates shadow to original legal point. Skill aliases: rogue.shadow_step.

### L40 Venomancer
- Toxic Conversion: Execution mark, trap mark or parry token supplies one poison payload. Skill aliases: rogue.execution, rogue.tripwire, rogue.parry.
- Venom Release: Poison Blade or Toxic Flask releases stored poison; same damage budget. Skill aliases: rogue.poison_blade, rogue.toxic_flask.
- Poison Fan: Fan of Knives spreads remaining poison tick across up to 3 targets. Skill aliases: rogue.fan_of_knives.

## Druid

### L20 Verdant
- Seedkeeper: Grove Seed plants one seed, max 2. Skill aliases: druid.grove_seed.
- Root Communion: Bramble Lash through seed redirects root effect toward aim. Skill aliases: druid.bramble_lash, druid.grove_seed.
- Bloom Cycle: Bloom consumes seed for growth burst; one damage budget. Skill aliases: druid.bloom.

### L20 Feral
- Primal Rhythm: Wild Shape lets alternating Primal Strike and Pounce build combo, max 3. Skill aliases: druid.wild_shape, druid.primal_strike, druid.pounce.
- Rending Form: Primal Strike spends combo for claw arc. Skill aliases: druid.primal_strike.
- Predator Landing: Pounce spends one combo to apply brief slow at landing. Skill aliases: druid.pounce.

### L20 Tempest
- Wind Circuit: Gust applies wind tag, Lightning Call consumes it for charge. Skill aliases: druid.gust, druid.lightning_call.
- Storm Channel: Cyclone uses charge to move toward aim, one active zone. Skill aliases: druid.cyclone.
- Thunder Return: Lightning Call inside Cyclone directs a single bounded pulse. Skill aliases: druid.lightning_call, druid.cyclone.

### L40 Grove Warden
- Living Ground: Grove Seed, Primal Strike or Gust plants one seed after matching reaction. Skill aliases: druid.grove_seed, druid.primal_strike, druid.gust.
- Root Command: Bloom or Bramble Lash consumes seed for root pulse. Skill aliases: druid.bloom, druid.bramble_lash.
- Grove Renewal: Renew consumes seed to heal instead of damage. Skill aliases: druid.renew.

### L40 Primal Avatar
- Form Memory: Wild Shape stores selected seed, combo or storm payload. Skill aliases: druid.wild_shape.
- Avatar Claw: Primal Strike consumes stored payload for shaped strike. Skill aliases: druid.primal_strike.
- Avatar Leap: Pounce moves stored release to legal landing; no duplicate. Skill aliases: druid.pounce.

### L40 Stormcaller
- Storm Charge: Grove Seed bloom, Primal Strike finisher or Gust/Lightning Call reaction stores charge. Skill aliases: druid.bloom, druid.primal_strike, druid.gust, druid.lightning_call.
- Storm Route: Cyclone or Lightning Call consumes charge for moving storm or line strike. Skill aliases: druid.cyclone, druid.lightning_call.
- Wind Shift: Gust redirects one active storm, no additional tick. Skill aliases: druid.gust.

## Ranger

### L20 Marksman
- Weak Point: Quick Shot and Hunting Mark apply precision mark, one per target. Skill aliases: ranger.quick_shot, ranger.hunting_mark.
- Needle Shot: Aimed Shot consumes mark to pierce one additional target, split budget. Skill aliases: ranger.aimed_shot.
- Line Hunter: Piercing Arrow consumes remaining mark to extend line, no duplicate hits. Skill aliases: ranger.piercing_arrow.

### L20 Tracker
- Trail Trap: Snare applies trap mark on first hit. Skill aliases: ranger.snare.
- Linked Ground: Scatter Trap placed near Snare links them, max two devices. Skill aliases: ranger.scatter_trap, ranger.snare.
- Trail Volley: Volley manually triggers one linked trap at targeted point. Skill aliases: ranger.volley.

### L20 Beastkeeper
- Command Mark: Call Companion command marks target for coordinated follow-up. Skill aliases: ranger.call_companion.
- Paired Hunt: Aimed Shot at command mark primes one Pounce Command payload. Skill aliases: ranger.aimed_shot, ranger.pounce_command.
- Recall: Evade recalls companion to legal endpoint without attack. Skill aliases: ranger.evade, ranger.call_companion.

### L40 Deadeye
- Precision Relay: Aimed Shot consumes precision, trap or companion mark for piercing follow-up. Skill aliases: ranger.aimed_shot.
- Far Line: Piercing Arrow redirects payload along aim, one extra legal target split. Skill aliases: ranger.piercing_arrow.
- Hunter Step: Evade shifts next aimed shot origin to legal endpoint. Skill aliases: ranger.evade.

### L40 Beastmaster
- Shared Prey: Call Companion command consumes precision, trap or command mark to prime one mirror. Skill aliases: ranger.call_companion.
- Coordinated Pounce: Pounce Command releases stored payload at marked target. Skill aliases: ranger.pounce_command.
- Pack Recall: Evade recalls companion, clears invalid command target. Skill aliases: ranger.evade.

### L40 Warden
- Territory Mark: Snare consumes precision, trap or companion mark to create linked territory. Skill aliases: ranger.snare.
- Warden Volley: Volley triggers one stored territory reaction at selected point. Skill aliases: ranger.volley.
- Patrol Order: Call Companion commands one intercept in territory; no automatic chain. Skill aliases: ranger.call_companion.

## Oathkeeper

### L20 Retribution
- Radiant Witness: Radiant Strike adds judgment mark, max 2. Skill aliases: oathkeeper.radiant_strike.
- Sentence: Judgment consumes mark to direct radiant hit. Skill aliases: oathkeeper.judgment.
- Condemning Light: Condemn spends both marks for line cleave, split damage. Skill aliases: oathkeeper.condemn.

### L20 Bulwark
- Sacred Guard: Aegis or Vow of Steel actual absorption earns charge, max 3. Skill aliases: oathkeeper.aegis, oathkeeper.vow_of_steel.
- Shield Answer: Shield Charge spends one charge to counter at endpoint. Skill aliases: oathkeeper.shield_charge.
- Protective Verdict: Judgment spends charge for retaliation; works without shield. Skill aliases: oathkeeper.judgment.

### L20 Sanctuary
- Hallowed Earth: Consecrate places one zone; first enemy entry marks target. Skill aliases: oathkeeper.consecrate.
- Mercy Field: Sanctuary overlaps zone to heal instead of second damage pulse. Skill aliases: oathkeeper.sanctuary, oathkeeper.consecrate.
- Pilgrim Step: Hallowed Step moves zone once to legal endpoint. Skill aliases: oathkeeper.hallowed_step.

### L40 Templar
- Consecrated Charge: Radiant Strike, Aegis guard or Consecrate stores radiant charge from discipline reaction. Skill aliases: oathkeeper.radiant_strike, oathkeeper.aegis, oathkeeper.consecrate.
- Radiant Advance: Radiant Spear or Shield Charge delivers charge as line or endpoint hit. Skill aliases: oathkeeper.radiant_spear, oathkeeper.shield_charge.
- Hallowed Trail: Hallowed Step moves consecrated lane to legal endpoint. Skill aliases: oathkeeper.hallowed_step.

### L40 Inquisitor
- Verdict Evidence: Judgment marks, successful guard or consecrated entry supplies one verdict component. Skill aliases: oathkeeper.judgment, oathkeeper.vow_of_steel, oathkeeper.consecrate.
- Sentence of Light: Condemn consumes components for directed hit, max 2. Skill aliases: oathkeeper.condemn.
- Witness Spear: Radiant Spear transfers one component to first legal target. Skill aliases: oathkeeper.radiant_spear.

### L40 Fallen Oath
- Broken Vow: Radiant Strike consumes judgment mark, barrier charge or zone payload for dark-radiant conversion. Skill aliases: oathkeeper.radiant_strike.
- Sacrifice: Judgment consumes existing barrier amount or zone budget for capped hit; no health cost implied. Skill aliases: oathkeeper.judgment.
- Dark Pilgrim: Hallowed Step relocates stored pulse to legal endpoint. Skill aliases: oathkeeper.hallowed_step.

## Occultist

### L20 Malediction
- Two Seals: Curse and Wither coexist as separate curse tags, max 2. Skill aliases: occultist.curse, occultist.wither.
- Broken Seal: Soul Bolt consumes one remaining curse tick for direct hit. Skill aliases: occultist.soul_bolt.
- Lingering Hex: Drain transfers one curse tick to first legal target, no copy. Skill aliases: occultist.drain.

### L20 Gravecraft
- Grave Sign: Raise Servant command marks target for remains payload; bosses supply mark without corpse. Skill aliases: occultist.raise_servant.
- Bone Tribute: Bone Lance consumes one remains mark for line hit. Skill aliases: occultist.bone_lance.
- Command the Dead: Grave Command spends mark to empower existing servant's next manual command. Skill aliases: occultist.grave_command.

### L20 Soulbinding
- Soul Ledger: Soul Bolt applies one soul mark per manual hit. Skill aliases: occultist.soul_bolt.
- Harvest Debt: Soul Harvest consumes up to 3 marks for capped resource gain. Skill aliases: occultist.soul_harvest.
- Soul Release: Drain or Void Collapse spends Soul Essence to consume one mark for typed payload. Skill aliases: occultist.drain, occultist.void_collapse.

### L40 Hexbinder
- Hex Seal: Curse after curse reaction, servant command or soul spend stores one curse payload. Skill aliases: occultist.curse.
- Hex Burst: Soul Bolt consumes stored payload, subtract original remaining tick. Skill aliases: occultist.soul_bolt.
- Hex Transfer: Wither transfers one stored tick to new target, no copy. Skill aliases: occultist.wither.

### L40 Necromancer
- Grave Tribute: Raise Servant command consumes curse, remains or soul mark to empower one existing servant. Skill aliases: occultist.raise_servant.
- Legion Order: Grave Command releases payload from servant location. Skill aliases: occultist.grave_command.
- Bone Signal: Bone Lance directs next command toward first legal hit. Skill aliases: occultist.bone_lance.

### L40 Voidcaller
- Void Seed: Curse expiration (next manual Curse), servant dismissal or Soul Harvest primes one anchor. Skill aliases: occultist.curse, occultist.raise_servant, occultist.soul_harvest.
- Collapse: Void Collapse or Soul Bolt releases anchor at legal point. Skill aliases: occultist.void_collapse, occultist.soul_bolt.
- Void Passage: Void Step relocates anchor to original legal point. Skill aliases: occultist.void_step.

## Artificer

### L20 Ballistics
- Trajectory Mark: Bolt Launcher marks first legal hit for modified shot. Skill aliases: artificer.bolt_launcher.
- Ricochet Geometry: Ricochet Bolt consumes mark for one bounce, split budget. Skill aliases: artificer.ricochet_bolt.
- Coordinated Fire: Deploy Construct command targets marked enemy once, no automatic volley. Skill aliases: artificer.deploy_construct.

### L20 Chemistry
- Reagent Pair: Catalyst Flask and Volatile Flask supply distinct reagents, max two. Skill aliases: artificer.catalyst_flask, artificer.volatile_flask.
- Controlled Reaction: Overload consumes pair for single area payload. Skill aliases: artificer.overload.
- Field Mix: Rune Plate stores one reagent until manual activation, not duplicated. Skill aliases: artificer.rune_plate.

### L20 Runecraft
- Circuit Node: Rune Plate creates one node, max 3 across devices. Skill aliases: artificer.rune_plate.
- Relay Link: Relay Beacon connects two legal nodes, no loops. Skill aliases: artificer.relay_beacon.
- Circuit Closure: Circuit Burst routes one pulse across links, shared damage budget. Skill aliases: artificer.circuit_burst.

### L40 Machinist
- Machine Link: Deploy Construct command stores ballistic, reagent or rune payload. Skill aliases: artificer.deploy_construct.
- Command Pulse: Overload releases stored payload through construct, one pulse. Skill aliases: artificer.overload.
- Relay Order: Relay Beacon redirects pulse to legal linked node. Skill aliases: artificer.relay_beacon.

### L40 Alchemist
- Catalytic Charge: Catalyst Flask stores ballistic, reagent or rune payload as one reaction. Skill aliases: artificer.catalyst_flask.
- Compound Release: Volatile Flask or Overload detonates reaction at legal point. Skill aliases: artificer.volatile_flask, artificer.overload.
- Reagent Routing: Bolt Launcher carries reaction to first legal target, no copy. Skill aliases: artificer.bolt_launcher.

### L40 Runeforger
- Rune Imprint: Rune Plate stores ballistic, reagent or circuit payload. Skill aliases: artificer.rune_plate.
- Rune Discharge: Circuit Burst or Overload releases stored payload along legal links. Skill aliases: artificer.circuit_burst, artificer.overload.
- Reforge: Reconfigure changes stored delivery mode, no additional charge. Skill aliases: artificer.reconfigure.

## Integration and next gate
Use existing 72 adapter interactions and 216 path records from v1.0; v1.1/v1.2 heroic refinements override old node descriptions. This delta supplies named candidate talents, not a guarantee of path compatibility. Explicitly validate primary setup and release against actual equipped skills; check overlapping banks (Chronomancer/Eonweaver), guard charges (Vanguard/Ironclad), and summons/device caps. Advanced entry must be executable with one matching discipline payload. Example loadouts in earlier deltas may require swaps. No runtime tests. Next: per-path dependency matrix, resource/event test fixtures, item database expansion after class design review. P-CLASS-01 and Prompt 11 remain required.
