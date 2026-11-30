# AOTL spellbook and ordinary talent expansion v1.5
Working design delta, not runtime implementation. Source v1.0 and v1.3; retain v1.1–1.4a. New learned skills are provisional aliases and require actual source reconciliation. Five equipped active slots, ten heroic points and approved names remain binding. Proposed L15/30/40 unlocks are test seeds. Ordinary talent award schedule is deliberately not assigned: owner has not approved ordinary point economy. All nodes below cost one candidate point, prerequisites are design graph only. No paid credits.

## Combat contract
Use per-root event ledger; validate equipped skill, learned node, weapon, target, resource and cooldown before commit. A canceled precommit cast refunds reservation; committed miss spends cost unless explicit rule. Secondary effects cannot award resources or recurse. One reaction per source/root, default max 8 targets, device/summon cap 3 unless lower class cap, shared cooldown group for aliases. Alias substitution is explicit and local to the declared role, not wholesale copy of every talent. Damage: proposed direct baseline = coefficient × relevant power; apply additive increased modifiers, then multiplicative more modifiers, then mitigation; crit once per root hit unless explicit exception. Transferred/split payload subtracts from origin; no damage duplication. Healing/absorb have separate coefficient and caps; no self-damage resource farming. Status source key=(owner,skill,status,target); refresh own source unless explicit distinct-stack rule. Boss hard control converts to poise. Expiry uses monotonic simulation time; clear transient state on death/zone/respec/unequip. Actual engine formulas must be reconciled and tested.

## Warrior
### Additional learned skills
- Whirlwind (L30, spend 25, 5s, self area): Rotate weapon in one committed sweep, max 8 targets; may substitute Cleave as Momentum setup, not a free follow-up.
- Brace (L15, 0, 8s, self): Open 0.5s active guard, one guarded hit grants 6 Rage; two-handed compatible, shares Riposte guard group.
- Sundering Blow (L40, spend 30, 7s, melee line): Spend one existing discipline payload to split armor briefly; boss mitigation reduction capped; Heavy Strike delivery alias.
- Blood March (L40, spend 15, 9s, direction): Advance through legal path, apply one bleed tick on first target; Charge movement alias, no added Rage.
### Base talent candidates
- Steel Flow: Cleave after Charge generates Momentum once per root; no triggered gain. Prerequisites: none.
- Shield Discipline: Brace shares Riposte guard window; cannot stack guard windows. Prerequisites: none.
- Rage Economy: Heavy Strike refunds 5 Rage only on a manual discipline release once per 6s. Prerequisites: none.
- Battle Position: Charge updates finisher origin to legal endpoint. Prerequisites: warrior.base.steel_flow.
- Steady Hand: Rend duration extends by 1s without extra ticks. Prerequisites: warrior.base.shield_discipline.
- Measured Fury: Blood Hew consumes one bleed tick before applying its direct hit; no double counting. Prerequisites: warrior.base.rage_economy.

## Mage
### Additional learned skills
- Ember Nova (L30, 22, 6s, self area): Release circular fire hit and one burn source; Flame Lash setup alternative, not extra burn stack.
- Frozen Step (L30, 12, 9s, ground): Blink to legal endpoint leaving one chill patch; Blink cooldown group shared.
- Arcane Lance (L40, 20, 5s, line): Consume Arcane charges for piercing line, Arcane Orb delivery alias, same charge spend budget.
- Spell Ward (L40, 18, 12s, self): Absorb damage; optional learned fusion/anchor payload converts into shield instead of damage; Barrier cooldown group.
### Base talent candidates
- Elemental Focus: Fireball or Frostbolt applies its status only once per root hit. Prerequisites: none.
- Mana Rhythm: Alternating two distinct manual spells refunds 5 Mana once per 6s. Prerequisites: none.
- Phase Control: Blink clears invalid stored release positions, retains valid payload until expiry. Prerequisites: none.
- Spell Geometry: Arcane Orb may use line or ground targeting through existing aim context. Prerequisites: mage.base.elemental_focus.
- Guarded Casting: Barrier prevents one eligible interruption while shield remains; no invulnerability. Prerequisites: mage.base.mana_rhythm.
- Elemental Conservation: A transferred burn or shard subtracts its payload from the source. Prerequisites: mage.base.phase_control.

## Rogue
### Additional learned skills
- Smoke Veil (L15, 10, 10s, self area): Brief obscuration with boss aggro unchanged; no automatic avoidance; Evasion utility alternative.
- Venom Dart (L30, 12, 3s, projectile): Applies one poison source; Poison Blade delivery alternative.
- Blade Flurry (L30, 20, 6s, cone): Three visual strikes share one committed hit budget, Quick Strike setup alternative only once.
- Rift Snare (L40, 18, 8s, ground): Arm one trap; Tripwire setup alias and shared trap cap.
### Base talent candidates
- Quick Hands: Quick Strike can prime one mark per root. Prerequisites: none.
- Escape Route: Shadow Step saves legal origin; no additional recast unless learned. Prerequisites: none.
- Toxin Control: Poison Blade refreshes own poison without stacking duplicate source. Prerequisites: none.
- Patient Counter: Parry grants one token from real incoming attack. Prerequisites: rogue.base.quick_hands.
- Trap Discipline: Tripwire replacement clears old trap payload. Prerequisites: rogue.base.escape_route.
- Finisher Rhythm: Execution manual mark spend refunds 5 Energy once per 6s. Prerequisites: rogue.base.toxin_control.

## Druid
### Additional learned skills
- Barkskin (L15, spend 15, 12s, self): Short absorb shield; no new free seed, Renew defensive alternative.
- Thorn Surge (L30, spend 20, 6s, line): Consume one seed for thorn line; Bloom release alias.
- Storm Leap (L40, spend 20, 8s, ground): Legal jump and gust hit, Pounce movement alias, no free form.
- Moonlit Grove (L40, spend 25, 10s, ground): Place one seed-bearing area, Grove Seed cap shared; no automatic bloom.
### Base talent candidates
- Seed Steward: Grove Seed replacement removes oldest seed without bloom. Prerequisites: none.
- Primal Step: Pounce obeys navigation in all forms. Prerequisites: none.
- Living Rhythm: Bloom manual seed spend refunds 5 Essence once per 6s. Prerequisites: none.
- Weather Hand: Gust moves one existing storm or seed, never duplicates. Prerequisites: druid.base.seed_steward.
- Form Memory: Wild Shape preserves equipped slots and clears expired payloads. Prerequisites: druid.base.primal_step.
- Renewing Roots: Renew may consume one seed to heal instead of damage. Prerequisites: druid.base.living_rhythm.

## Ranger
### Additional learned skills
- Split Arrow (L30, spend 20, 5s, projectile fan): One precision payload split across arrows; Aimed Shot delivery alias.
- Recall Companion (L15, 0, 8s, self): Manual return command, no attack; Call Companion recall mode shares cooldown.
- Briar Mine (L30, spend 20, 9s, ground): One armed trap applying trap mark; Snare alias and cap shared.
- Horizon Shot (L40, spend 30, 8s, line): Consume one precision mark for long line, Piercing Arrow delivery alias.
### Base talent candidates
- Clear Sight: Aimed Shot consumes one precision mark before follow-up. Prerequisites: none.
- Fieldcraft: Snare replacement removes oldest trap without triggering. Prerequisites: none.
- Companion Bond: Call Companion targets one legal enemy, not automatic chain. Prerequisites: none.
- Trail Rhythm: Manual mark spend refunds 5 Focus once per 6s. Prerequisites: ranger.base.clear_sight.
- Mobile Archer: Evade repositions next shot only through learned adapter. Prerequisites: ranger.base.fieldcraft.
- Measured Volley: Volley splits one secondary budget across targets. Prerequisites: ranger.base.companion_bond.

## Oathkeeper
### Additional learned skills
- Radiant Ward (L15, spend 15, 12s, self): Timed barrier, Aegis guard alias; no resource from self damage.
- Sacred Rush (L30, spend 10, 8s, ground): Legal advance carrying radiant charge; shieldless movement alternative to Shield Charge.
- Oathfire (L40, spend 25, 7s, cone): Consume verdict or radiant payload into cone; Judgment delivery alias.
- Merciful Light (L30, spend 20, 12s, ground): Heal bounded area, Sanctuary healing alias; no extra consecration.
### Base talent candidates
- Steadfast: Aegis absorbs actual incoming damage only. Prerequisites: none.
- Radiant Seal: Radiant Strike applies one judgment mark per root. Prerequisites: none.
- Hallowed Ground: Consecrate replacement clears old zone. Prerequisites: none.
- Pilgrim's Path: Hallowed Step validates endpoint before moving zone. Prerequisites: oathkeeper.base.steadfast.
- Conviction Rhythm: Manual verdict spend refunds 5 Conviction once per 6s. Prerequisites: oathkeeper.base.radiant_seal.
- Merciful Vow: Sanctuary consumes optional protection payload for healing instead of damage. Prerequisites: oathkeeper.base.hallowed_ground.

## Occultist
### Additional learned skills
- Soul Chain (L30, spend 15, 5s, line): Transfer one curse tick or soul mark to first legal target; no copied damage.
- Bone Ward (L15, spend 15, 12s, self): Temporary absorb shield, not a summon.
- Grave Gate (L40, spend 20, 8s, ground): Manual command teleports existing servant to legal point, Grave Command alias with shared cooldown.
- Void Needle (L40, spend 20, 6s, projectile): Collapse one stored anchor on first legal hit, Void Collapse alias.
### Base talent candidates
- Bound Soul: Soul Bolt applies one soul mark per manual root. Prerequisites: none.
- Cursed Ledger: Curse refreshes own source, no duplicate tick. Prerequisites: none.
- Grave Discipline: Raise Servant recast commands existing servant instead of duplicating. Prerequisites: none.
- Soul Rhythm: Manual soul payload spend refunds 5 Soul Essence once per 6s. Prerequisites: occultist.base.bound_soul.
- Void Footing: Void Step cannot cross blocked geometry. Prerequisites: occultist.base.cursed_ledger.
- Finite Harvest: Soul Harvest consumes at most three distinct eligible marks. Prerequisites: occultist.base.grave_discipline.

## Artificer
### Additional learned skills
- Emergency Plating (L15, spend 15, 12s, self): Short barrier, no construct slot used.
- Shrapnel Bolt (L30, spend 15, 5s, cone): One ballistic hit split into fragments; Ricochet Bolt delivery alias.
- Catalyst Mine (L30, spend 20, 9s, ground): One armed reagent device; Volatile Flask setup alias; shared device cap.
- Pulse Turret (L40, spend 25, 10s, ground): Deploy or manually command existing construct; Deploy Construct alias; cap unchanged.
### Base talent candidates
- Calibrated Shot: Bolt Launcher marks first eligible hit only. Prerequisites: none.
- Device Steward: Deploy Construct replacement clears old payload. Prerequisites: none.
- Reagent Ledger: Catalyst Flask and Volatile Flask provide distinct tags only. Prerequisites: none.
- Circuit Safety: Relay Beacon rejects cyclic links. Prerequisites: artificer.base.calibrated_shot.
- Charge Rhythm: Manual reaction spend refunds 5 Charge once per 6s. Prerequisites: artificer.base.device_steward.
- Controlled Output: Overload distributes one payload across targets, no recursive detonation. Prerequisites: artificer.base.reagent_ledger.

## Expanded ordinary specialization graphs
Each of 48 specializations retains its three bespoke v1.3 nodes and adds four candidate support/shape nodes. Focus and Reach mutually exclusive; if original delivery has no damage payload these choices are inapplicable until a specific alternative is authored. Shared support templates are intentionally provisional, not final unique effects.

### Warrior L20 Weaponmaster
- Weaponmaster Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: warrior.20.weaponmaster.entry.
- Weaponmaster Focus: Manual Crosscut delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: warrior.20.weaponmaster.delivery.
- Weaponmaster Reach: Manual Crosscut delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: warrior.20.weaponmaster.delivery.
- Weaponmaster Cadence: After manual Edge of Battle releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: warrior.20.weaponmaster.bridge.

### Warrior L20 Vanguard
- Vanguard Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: warrior.20.vanguard.entry.
- Vanguard Focus: Manual Shield Counter delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: warrior.20.vanguard.delivery.
- Vanguard Reach: Manual Shield Counter delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: warrior.20.vanguard.delivery.
- Vanguard Cadence: After manual Hold Fast releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: warrior.20.vanguard.bridge.

### Warrior L20 Fury
- Fury Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: warrior.20.fury.entry.
- Fury Focus: Manual Blood Payment delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: warrior.20.fury.delivery.
- Fury Reach: Manual Blood Payment delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: warrior.20.fury.delivery.
- Fury Cadence: After manual Battle Fever releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: warrior.20.fury.bridge.

### Warrior L40 Berserker
- Berserker Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: warrior.40.berserker.entry.
- Berserker Focus: Manual Surging Charge delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: warrior.40.berserker.delivery.
- Berserker Reach: Manual Surging Charge delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: warrior.40.berserker.delivery.
- Berserker Cadence: After manual Frenzy Rhythm releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: warrior.40.berserker.bridge.

### Warrior L40 Warlord
- Warlord Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: warrior.40.warlord.entry.
- Warlord Focus: Manual Battle Standard delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: warrior.40.warlord.delivery.
- Warlord Reach: Manual Battle Standard delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: warrior.40.warlord.delivery.
- Warlord Cadence: After manual Marching Orders releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: warrior.40.warlord.bridge.

### Warrior L40 Dreadknight
- Dreadknight Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: warrior.40.dreadknight.entry.
- Dreadknight Focus: Manual Spectral Counter delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: warrior.40.dreadknight.delivery.
- Dreadknight Reach: Manual Spectral Counter delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: warrior.40.dreadknight.delivery.
- Dreadknight Cadence: After manual Grave Advance releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: warrior.40.dreadknight.bridge.

### Mage L20 Fire
- Fire Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: mage.20.fire.entry.
- Fire Focus: Manual Flashover delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: mage.20.fire.delivery.
- Fire Reach: Manual Flashover delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: mage.20.fire.delivery.
- Fire Cadence: After manual Falling Ember releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: mage.20.fire.bridge.

### Mage L20 Frost
- Frost Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: mage.20.frost.entry.
- Frost Focus: Manual Shatterpoint delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: mage.20.frost.delivery.
- Frost Reach: Manual Shatterpoint delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: mage.20.frost.delivery.
- Frost Cadence: After manual Winter Ring releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: mage.20.frost.bridge.

### Mage L20 Arcane
- Arcane Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: mage.20.arcane.entry.
- Arcane Focus: Manual Orbital Discharge delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: mage.20.arcane.delivery.
- Arcane Reach: Manual Orbital Discharge delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: mage.20.arcane.delivery.
- Arcane Cadence: After manual Phase Reserve releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: mage.20.arcane.bridge.

### Mage L40 Aethercaller
- Aethercaller Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: mage.40.aethercaller.entry.
- Aethercaller Focus: Manual Orbit Release delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: mage.40.aethercaller.delivery.
- Aethercaller Reach: Manual Orbit Release delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: mage.40.aethercaller.delivery.
- Aethercaller Cadence: After manual Star Passage releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: mage.40.aethercaller.bridge.

### Mage L40 Chronomancer
- Chronomancer Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: mage.40.chronomancer.entry.
- Chronomancer Focus: Manual Time Release delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: mage.40.chronomancer.delivery.
- Chronomancer Reach: Manual Time Release delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: mage.40.chronomancer.delivery.
- Chronomancer Cadence: After manual Temporal Escape releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: mage.40.chronomancer.bridge.

### Mage L40 Spellweaver
- Spellweaver Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: mage.40.spellweaver.entry.
- Spellweaver Focus: Manual Woven Delivery delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: mage.40.spellweaver.delivery.
- Spellweaver Reach: Manual Woven Delivery delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: mage.40.spellweaver.delivery.
- Spellweaver Cadence: After manual Protective Weave releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: mage.40.spellweaver.bridge.

### Rogue L20 Assassin
- Assassin Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: rogue.20.assassin.entry.
- Assassin Focus: Manual Clean Finish delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: rogue.20.assassin.delivery.
- Assassin Reach: Manual Clean Finish delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: rogue.20.assassin.delivery.
- Assassin Cadence: After manual Silent Approach releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: rogue.20.assassin.bridge.

### Rogue L20 Saboteur
- Saboteur Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: rogue.20.saboteur.entry.
- Saboteur Focus: Manual Toxic Payload delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: rogue.20.saboteur.delivery.
- Saboteur Reach: Manual Toxic Payload delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: rogue.20.saboteur.delivery.
- Saboteur Cadence: After manual Remote Signal releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: rogue.20.saboteur.bridge.

### Rogue L20 Duelist
- Duelist Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: rogue.20.duelist.entry.
- Duelist Focus: Manual Rippling Cut delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: rogue.20.duelist.delivery.
- Duelist Reach: Manual Rippling Cut delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: rogue.20.duelist.delivery.
- Duelist Cadence: After manual Counter Finish releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: rogue.20.duelist.bridge.

### Rogue L40 Riftblade
- Riftblade Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: rogue.40.riftblade.entry.
- Riftblade Focus: Manual Rift Passage delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: rogue.40.riftblade.delivery.
- Riftblade Reach: Manual Rift Passage delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: rogue.40.riftblade.delivery.
- Riftblade Cadence: After manual Rift Return releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: rogue.40.riftblade.bridge.

### Rogue L40 Nightblade
- Nightblade Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: rogue.40.nightblade.entry.
- Nightblade Focus: Manual Shade Command delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: rogue.40.nightblade.delivery.
- Nightblade Reach: Manual Shade Command delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: rogue.40.nightblade.delivery.
- Nightblade Cadence: After manual Shade Shift releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: rogue.40.nightblade.bridge.

### Rogue L40 Venomancer
- Venomancer Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: rogue.40.venomancer.entry.
- Venomancer Focus: Manual Venom Release delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: rogue.40.venomancer.delivery.
- Venomancer Reach: Manual Venom Release delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: rogue.40.venomancer.delivery.
- Venomancer Cadence: After manual Poison Fan releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: rogue.40.venomancer.bridge.

### Druid L20 Verdant
- Verdant Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: druid.20.verdant.entry.
- Verdant Focus: Manual Root Communion delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: druid.20.verdant.delivery.
- Verdant Reach: Manual Root Communion delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: druid.20.verdant.delivery.
- Verdant Cadence: After manual Bloom Cycle releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: druid.20.verdant.bridge.

### Druid L20 Feral
- Feral Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: druid.20.feral.entry.
- Feral Focus: Manual Rending Form delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: druid.20.feral.delivery.
- Feral Reach: Manual Rending Form delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: druid.20.feral.delivery.
- Feral Cadence: After manual Predator Landing releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: druid.20.feral.bridge.

### Druid L20 Tempest
- Tempest Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: druid.20.tempest.entry.
- Tempest Focus: Manual Storm Channel delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: druid.20.tempest.delivery.
- Tempest Reach: Manual Storm Channel delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: druid.20.tempest.delivery.
- Tempest Cadence: After manual Thunder Return releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: druid.20.tempest.bridge.

### Druid L40 Grove Warden
- Grove Warden Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: druid.40.grove_warden.entry.
- Grove Warden Focus: Manual Root Command delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: druid.40.grove_warden.delivery.
- Grove Warden Reach: Manual Root Command delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: druid.40.grove_warden.delivery.
- Grove Warden Cadence: After manual Grove Renewal releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: druid.40.grove_warden.bridge.

### Druid L40 Primal Avatar
- Primal Avatar Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: druid.40.primal_avatar.entry.
- Primal Avatar Focus: Manual Avatar Claw delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: druid.40.primal_avatar.delivery.
- Primal Avatar Reach: Manual Avatar Claw delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: druid.40.primal_avatar.delivery.
- Primal Avatar Cadence: After manual Avatar Leap releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: druid.40.primal_avatar.bridge.

### Druid L40 Stormcaller
- Stormcaller Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: druid.40.stormcaller.entry.
- Stormcaller Focus: Manual Storm Route delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: druid.40.stormcaller.delivery.
- Stormcaller Reach: Manual Storm Route delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: druid.40.stormcaller.delivery.
- Stormcaller Cadence: After manual Wind Shift releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: druid.40.stormcaller.bridge.

### Ranger L20 Marksman
- Marksman Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: ranger.20.marksman.entry.
- Marksman Focus: Manual Needle Shot delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: ranger.20.marksman.delivery.
- Marksman Reach: Manual Needle Shot delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: ranger.20.marksman.delivery.
- Marksman Cadence: After manual Line Hunter releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: ranger.20.marksman.bridge.

### Ranger L20 Tracker
- Tracker Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: ranger.20.tracker.entry.
- Tracker Focus: Manual Linked Ground delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: ranger.20.tracker.delivery.
- Tracker Reach: Manual Linked Ground delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: ranger.20.tracker.delivery.
- Tracker Cadence: After manual Trail Volley releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: ranger.20.tracker.bridge.

### Ranger L20 Beastkeeper
- Beastkeeper Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: ranger.20.beastkeeper.entry.
- Beastkeeper Focus: Manual Paired Hunt delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: ranger.20.beastkeeper.delivery.
- Beastkeeper Reach: Manual Paired Hunt delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: ranger.20.beastkeeper.delivery.
- Beastkeeper Cadence: After manual Recall releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: ranger.20.beastkeeper.bridge.

### Ranger L40 Deadeye
- Deadeye Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: ranger.40.deadeye.entry.
- Deadeye Focus: Manual Far Line delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: ranger.40.deadeye.delivery.
- Deadeye Reach: Manual Far Line delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: ranger.40.deadeye.delivery.
- Deadeye Cadence: After manual Hunter Step releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: ranger.40.deadeye.bridge.

### Ranger L40 Beastmaster
- Beastmaster Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: ranger.40.beastmaster.entry.
- Beastmaster Focus: Manual Coordinated Pounce delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: ranger.40.beastmaster.delivery.
- Beastmaster Reach: Manual Coordinated Pounce delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: ranger.40.beastmaster.delivery.
- Beastmaster Cadence: After manual Pack Recall releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: ranger.40.beastmaster.bridge.

### Ranger L40 Warden
- Warden Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: ranger.40.warden.entry.
- Warden Focus: Manual Warden Volley delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: ranger.40.warden.delivery.
- Warden Reach: Manual Warden Volley delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: ranger.40.warden.delivery.
- Warden Cadence: After manual Patrol Order releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: ranger.40.warden.bridge.

### Oathkeeper L20 Retribution
- Retribution Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: oathkeeper.20.retribution.entry.
- Retribution Focus: Manual Sentence delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: oathkeeper.20.retribution.delivery.
- Retribution Reach: Manual Sentence delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: oathkeeper.20.retribution.delivery.
- Retribution Cadence: After manual Condemning Light releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: oathkeeper.20.retribution.bridge.

### Oathkeeper L20 Bulwark
- Bulwark Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: oathkeeper.20.bulwark.entry.
- Bulwark Focus: Manual Shield Answer delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: oathkeeper.20.bulwark.delivery.
- Bulwark Reach: Manual Shield Answer delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: oathkeeper.20.bulwark.delivery.
- Bulwark Cadence: After manual Protective Verdict releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: oathkeeper.20.bulwark.bridge.

### Oathkeeper L20 Sanctuary
- Sanctuary Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: oathkeeper.20.sanctuary.entry.
- Sanctuary Focus: Manual Mercy Field delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: oathkeeper.20.sanctuary.delivery.
- Sanctuary Reach: Manual Mercy Field delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: oathkeeper.20.sanctuary.delivery.
- Sanctuary Cadence: After manual Pilgrim Step releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: oathkeeper.20.sanctuary.bridge.

### Oathkeeper L40 Templar
- Templar Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: oathkeeper.40.templar.entry.
- Templar Focus: Manual Radiant Advance delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: oathkeeper.40.templar.delivery.
- Templar Reach: Manual Radiant Advance delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: oathkeeper.40.templar.delivery.
- Templar Cadence: After manual Hallowed Trail releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: oathkeeper.40.templar.bridge.

### Oathkeeper L40 Inquisitor
- Inquisitor Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: oathkeeper.40.inquisitor.entry.
- Inquisitor Focus: Manual Sentence of Light delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: oathkeeper.40.inquisitor.delivery.
- Inquisitor Reach: Manual Sentence of Light delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: oathkeeper.40.inquisitor.delivery.
- Inquisitor Cadence: After manual Witness Spear releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: oathkeeper.40.inquisitor.bridge.

### Oathkeeper L40 Fallen Oath
- Fallen Oath Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: oathkeeper.40.fallen_oath.entry.
- Fallen Oath Focus: Manual Sacrifice delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: oathkeeper.40.fallen_oath.delivery.
- Fallen Oath Reach: Manual Sacrifice delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: oathkeeper.40.fallen_oath.delivery.
- Fallen Oath Cadence: After manual Dark Pilgrim releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: oathkeeper.40.fallen_oath.bridge.

### Occultist L20 Malediction
- Malediction Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: occultist.20.malediction.entry.
- Malediction Focus: Manual Broken Seal delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: occultist.20.malediction.delivery.
- Malediction Reach: Manual Broken Seal delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: occultist.20.malediction.delivery.
- Malediction Cadence: After manual Lingering Hex releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: occultist.20.malediction.bridge.

### Occultist L20 Gravecraft
- Gravecraft Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: occultist.20.gravecraft.entry.
- Gravecraft Focus: Manual Bone Tribute delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: occultist.20.gravecraft.delivery.
- Gravecraft Reach: Manual Bone Tribute delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: occultist.20.gravecraft.delivery.
- Gravecraft Cadence: After manual Command the Dead releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: occultist.20.gravecraft.bridge.

### Occultist L20 Soulbinding
- Soulbinding Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: occultist.20.soulbinding.entry.
- Soulbinding Focus: Manual Harvest Debt delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: occultist.20.soulbinding.delivery.
- Soulbinding Reach: Manual Harvest Debt delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: occultist.20.soulbinding.delivery.
- Soulbinding Cadence: After manual Soul Release releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: occultist.20.soulbinding.bridge.

### Occultist L40 Hexbinder
- Hexbinder Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: occultist.40.hexbinder.entry.
- Hexbinder Focus: Manual Hex Burst delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: occultist.40.hexbinder.delivery.
- Hexbinder Reach: Manual Hex Burst delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: occultist.40.hexbinder.delivery.
- Hexbinder Cadence: After manual Hex Transfer releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: occultist.40.hexbinder.bridge.

### Occultist L40 Necromancer
- Necromancer Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: occultist.40.necromancer.entry.
- Necromancer Focus: Manual Legion Order delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: occultist.40.necromancer.delivery.
- Necromancer Reach: Manual Legion Order delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: occultist.40.necromancer.delivery.
- Necromancer Cadence: After manual Bone Signal releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: occultist.40.necromancer.bridge.

### Occultist L40 Voidcaller
- Voidcaller Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: occultist.40.voidcaller.entry.
- Voidcaller Focus: Manual Collapse delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: occultist.40.voidcaller.delivery.
- Voidcaller Reach: Manual Collapse delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: occultist.40.voidcaller.delivery.
- Voidcaller Cadence: After manual Void Passage releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: occultist.40.voidcaller.bridge.

### Artificer L20 Ballistics
- Ballistics Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: artificer.20.ballistics.entry.
- Ballistics Focus: Manual Ricochet Geometry delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: artificer.20.ballistics.delivery.
- Ballistics Reach: Manual Ricochet Geometry delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: artificer.20.ballistics.delivery.
- Ballistics Cadence: After manual Coordinated Fire releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: artificer.20.ballistics.bridge.

### Artificer L20 Chemistry
- Chemistry Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: artificer.20.chemistry.entry.
- Chemistry Focus: Manual Controlled Reaction delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: artificer.20.chemistry.delivery.
- Chemistry Reach: Manual Controlled Reaction delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: artificer.20.chemistry.delivery.
- Chemistry Cadence: After manual Field Mix releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: artificer.20.chemistry.bridge.

### Artificer L20 Runecraft
- Runecraft Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: artificer.20.runecraft.entry.
- Runecraft Focus: Manual Relay Link delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: artificer.20.runecraft.delivery.
- Runecraft Reach: Manual Relay Link delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: artificer.20.runecraft.delivery.
- Runecraft Cadence: After manual Circuit Closure releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: artificer.20.runecraft.bridge.

### Artificer L40 Machinist
- Machinist Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: artificer.40.machinist.entry.
- Machinist Focus: Manual Command Pulse delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: artificer.40.machinist.delivery.
- Machinist Reach: Manual Command Pulse delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: artificer.40.machinist.delivery.
- Machinist Cadence: After manual Relay Order releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: artificer.40.machinist.bridge.

### Artificer L40 Alchemist
- Alchemist Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: artificer.40.alchemist.entry.
- Alchemist Focus: Manual Compound Release delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: artificer.40.alchemist.delivery.
- Alchemist Reach: Manual Compound Release delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: artificer.40.alchemist.delivery.
- Alchemist Cadence: After manual Reagent Routing releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: artificer.40.alchemist.bridge.

### Artificer L40 Runeforger
- Runeforger Reserve: Extend the existing discipline or advanced payload expiry by 2s, maximum 8s; do not extend crowd control or summoned entity duration. Prereq: artificer.40.runeforger.entry.
- Runeforger Focus: Manual Rune Discharge delivery concentrates its existing secondary budget on first legal target; no added hit or new proc. Prereq: artificer.40.runeforger.delivery.
- Runeforger Reach: Manual Rune Discharge delivery distributes its existing secondary budget across up to three legal targets; no per-target duplication. Prereq: artificer.40.runeforger.delivery.
- Runeforger Cadence: After manual Reforge releases a payload, refund up to 5 primary resource once per 8s, shared ordinary talent refund group; no refund on free casts. Prereq: artificer.40.runeforger.bridge.

## Verification and next steps
112 total provisional skills (32 added); 48 base talent candidates; 336 ordinary specialization candidates (192 added); 312 existing heroic candidates; 696 combined talent candidates. Static unique IDs, prerequisite references and cycle checks passed. No ordinary point budget, numerical tuning, alias compatibility, exact path event tests or Godot execution verified. Next: replace shared support templates with identity-specific variants, test actual resource and damage conservation, and begin item compendium migration without deleting legacy IDs.
