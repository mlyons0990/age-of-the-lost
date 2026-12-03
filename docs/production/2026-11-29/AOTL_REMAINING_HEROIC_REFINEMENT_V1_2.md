# AOTL remaining heroic class refinement v1.2
Design delta; supersedes generic nodes in v1.0 for Rogue, Druid, Ranger, Oathkeeper, Occultist and Artificer. Warrior/Mage v1.1 retained. All mechanics/numbers provisional; no new approved names, no runtime claims. Read P-CLASS-01. Learned nodes and equipped skills required, five slots, 10 heroic points. Manual root cast only; secondary effects cannot recursively proc or generate resource. Max 8 targets default; one payload per root; expiry, target legality, boss poise fallback, death/zone/respec cleanup. All damage ratios and cooldowns playtest seeds.

## Rogue

### Phantomblade
- Shadow Covenant (entry): Execution or Rift Cut records a shadow at the cast origin for 5s; next manual finisher commands it to mirror at 35% attack power; one shadow. Prereq: none; 1 point.
- Twin Fang (a1): Quick Strike shifts the shadow toward its marked target once. Prereq: entry; 1 point.
- Crossed Blades (a2): Fan of Knives commands shadow to fire a second fan, split mirror damage across targets. Prereq: a1; 1 point.
- Silent Crossing (b1): Shadow Step relocates shadow to previous location, replacing original. Prereq: entry; 1 point.
- False Opening (b2): Evasion during shadow lifetime lets next Parry command a mirror counter. Prereq: b1; 1 point.
- Night Tether (c1): Tripwire trigger directs the next manual shadow command to the trap origin. Prereq: entry; 1 point.
- Perfect Decoy (c2): Shadow remains for 7s, cannot be targeted or draw aggro. Prereq: c1; 1 point.
- Black Thread (ab): Poison Blade marks a target for shadow delivery; mirror carries one poison tick from its own damage budget. Prereq: a1,b1; 1 point.
- Afterimage (ac): Rift Cut through shadow consumes it to move mirror origin along the legal path. Prereq: a1,c1; 1 point.
- Measured Strike (bc): Manual mirror command refunds 5 Energy once per 6s. Prereq: b1,c1; 1 point.
- Unseen Exit (util): Invalid shadow destination uses original legal cast origin; no duplicate. Prereq: entry; 1 point.
- Twin Execution (cap1): Execution and shadow strike from opposite sides, sharing mirror budget; no boss execute. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Spectral Fan (cap2): Fan of Knives consumes shadow to create a crossfire from two origins, shared damage cap. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

### Deathwhisper
- Final Mark (entry): Quick Strike or Poison Blade applies one Death Mark; Execution consumes it, executes normal foes below 8% health; bosses take capped bonus hit. Prereq: none; 1 point.
- Toxic Verdict (a1): Poison Blade adds one transferable toxin tick to marked target. Prereq: entry; 1 point.
- Quietus (a2): Execution on marked kill transfers one remaining toxin payload to nearest valid target. Prereq: a1; 1 point.
- Hidden Sentence (b1): Tripwire marks its first target, one mark per trap. Prereq: entry; 1 point.
- Mercyless Trap (b2): Toxic Flask consumes mark to deliver its remaining poison payload in area, split. Prereq: b1; 1 point.
- Patient Hunter (c1): Parry success marks attacker; once per 4s. Prereq: entry; 1 point.
- Last Breath (c2): Death Mark lasts 8s rather than 5s. Prereq: c1; 1 point.
- Fading Footsteps (ab): Shadow Step to marked target refunds 5 Energy once per 6s. Prereq: a1,b1; 1 point.
- Venom Seal (ac): Fan of Knives transfers one existing toxin tick to up to 2 marked targets, split. Prereq: a1,c1; 1 point.
- Final Witness (bc): Rift Cut hitting marked boss consumes mark for 0.35 attack power instead of execute. Prereq: b1,c1; 1 point.
- Clean Hands (util): Death Mark cleanup on target death, no automatic chain. Prereq: entry; 1 point.
- Silent Epidemic (cap1): Manual Execution consumes mark and distributes remaining poison to up to 3 enemies; no recursive kills. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Single Sentence (cap2): Execution consumes all remaining poison on one marked enemy as capped hit; no AoE. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

### Voidstrider
- Return Point (entry): Shadow Step or Rift Cut leaves one legal origin anchor for 4s; same slot recast returns and strikes once along validated path. Prereq: none; 1 point.
- Rift Needle (a1): Quick Strike through return path applies one execution mark. Prereq: entry; 1 point.
- Dimensional Cut (a2): Rift Cut return leaves one short line hit at 35% attack power. Prereq: a1; 1 point.
- Ghost Circuit (b1): Tripwire within anchor radius can be relocated to origin by manual recast, not duplicated. Prereq: entry; 1 point.
- Between Worlds (b2): Return after Evasion preserves unused dodge charge only if original dodge not spent. Prereq: b1; 1 point.
- Poison Corridor (c1): Poison Blade before return adds one toxin tick to return hit, budgeted. Prereq: entry; 1 point.
- Stable Rift (c2): Anchor lasts 6s; one anchor only. Prereq: c1; 1 point.
- Ambush Gate (ab): Execution on anchor-marked target allows return to original position after commit. Prereq: a1,b1; 1 point.
- Rift Trap (ac): Fan of Knives crossing anchor triggers one armed trap if equipped, shared trap cooldown. Prereq: a1,c1; 1 point.
- Counter Portal (bc): Parry on return endpoint refunds 5 Energy once per 6s. Prereq: b1,c1; 1 point.
- Safe Passage (util): No anchor across blocked terrain or zone boundaries; invalid return consumes no charge before commit. Prereq: entry; 1 point.
- Severed Space (cap1): Rift Cut return draws two line segments sharing original hit budget. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Homeward Blade (cap2): Shadow Step return targets one marked enemy along legal route, then returns to anchor without extra hits. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

## Druid

### Wildheart
- Primal Memory (entry): Wild Shape stores one discipline payload from seed, primal combo or storm; next Primal Strike spends it at 35% power. Prereq: none; 1 point.
- Claw of Thorns (a1): Bramble Lash before shift carries one root tick into Primal Strike. Prereq: entry; 1 point.
- Rending Pounce (a2): Pounce consumes stored payload at legal landing point, no extra auto attack. Prereq: a1; 1 point.
- Stormhide (b1): Gust before shift stores one lightning-ready charge. Prereq: entry; 1 point.
- Thunder Claw (b2): Lightning Call after Primal Strike discharges stored charge as line hit. Prereq: b1; 1 point.
- Living Hide (c1): Renew consumes stored payload to heal instead of damage. Prereq: entry; 1 point.
- Predator Rhythm (c2): Alternating manual Primal Strike and Pounce restores 5 Essence once per 6s. Prereq: c1; 1 point.
- Rooted Beast (ab): Grove Seed consumed by Wild Shape places one seed at origin, not duplicate. Prereq: a1,b1; 1 point.
- Storm Leap (ac): Pounce through Cyclone moves its center once. Prereq: a1,c1; 1 point.
- Flexible Form (bc): Wild Shape recast exits form without adding skill slots; retains unused payload until expiry. Prereq: b1,c1; 1 point.
- Natural Limits (util): Form ends on death or zone change; no persistent model swap across saves. Prereq: entry; 1 point.
- Ancient Predator (cap1): Pounce consumes memory for directional claw wave, split budget. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Primal Communion (cap2): Primal Strike spends stored seed or storm effect as local area reaction, one target hit per cast. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

### Elderbloom
- Living Seed (entry): Manual discipline reaction plants one living seed for 8s; Bloom or Bramble Lash consumes it; max 2. Prereq: none; 1 point.
- Thorn Nursery (a1): Bramble Lash hitting seed shifts its growth toward target. Prereq: entry; 1 point.
- Crown of Roots (a2): Bloom creates a short root zone from consumed seed; boss poise. Prereq: a1; 1 point.
- Wild Pollination (b1): Gust moves a seed to legal target position. Prereq: entry; 1 point.
- Storm Germination (b2): Lightning Call consumes seed for a single lightning bloom. Prereq: b1; 1 point.
- Restorative Sap (c1): Renew consumes seed for healing instead of damage. Prereq: entry; 1 point.
- Ancient Soil (c2): Seed lasts 10s; max remains 2. Prereq: c1; 1 point.
- Predator's Garden (ab): Primal Strike against seeded target activates one seed, no automatic summon. Prereq: a1,b1; 1 point.
- Windborne Grove (ac): Cyclone carries one seed along path, releasing only on manual Bloom. Prereq: a1,c1; 1 point.
- Seasonal Return (bc): Manual Bloom restores 5 Essence once per 6s. Prereq: b1,c1; 1 point.
- Dormant Seed (util): Seeds expire without damage if no manual release. Prereq: entry; 1 point.
- Forest Awakening (cap1): Bloom consumes up to 2 seeds in overlapping areas, shared per-target cap. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Heartwood (cap2): Renew consumes one seed to create a short protective growth zone instead of offensive bloom. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

### Stormborn
- Storm Convergence (entry): Two distinct manual wind, lightning or discipline effects create one storm for 5s; Cyclone or Lightning Call releases it. Prereq: none; 1 point.
- Gale Thread (a1): Gust redirects storm toward aim once per cast. Prereq: entry; 1 point.
- Thunderhead (a2): Lightning Call concentrates storm into one line hit. Prereq: a1; 1 point.
- Rain of Seeds (b1): Grove Seed inside storm adds one seed payload, no new seed on secondary hit. Prereq: entry; 1 point.
- Primal Thunder (b2): Primal Strike consumes storm charge to deliver lightning at melee range. Prereq: b1; 1 point.
- Sheltering Wind (c1): Renew consumes storm charge to create short barrier. Prereq: entry; 1 point.
- Atmospheric Pressure (c2): Storm duration 7s; one active storm. Prereq: c1; 1 point.
- Rooted Tempest (ab): Bramble Lash redirects storm to rooted target, no extra immobilize. Prereq: a1,b1; 1 point.
- Eye of the Storm (ac): Pounce through storm shifts center to legal landing. Prereq: a1,c1; 1 point.
- Storm Cycle (bc): Manual release refunds 5 Essence once per 6s. Prereq: b1,c1; 1 point.
- Calm Horizon (util): Storm clears on zone exit; no offscreen persistent damage. Prereq: entry; 1 point.
- Tempest Crown (cap1): Cyclone releases storm as moving area with one damage budget across ticks. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Skybreak (cap2): Lightning Call collapses storm into focused impact at legal point. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

## Ranger

### Worldstalker
- Hunter's Trail (entry): Quick Shot or Hunting Mark applies track for 6s; Aimed Shot or Piercing Arrow consumes track for 35% attack power follow-up. Prereq: none; 1 point.
- Long Sight (a1): Aimed Shot through track increases legal targeting range by 15% seed. Prereq: entry; 1 point.
- Piercing Trail (a2): Piercing Arrow passes through tracked target once to second legal target, split follow-up. Prereq: a1; 1 point.
- Trap Survey (b1): Snare first hit applies track. Prereq: entry; 1 point.
- Marked Territory (b2): Scatter Trap moves track to first unmarked enemy entering field. Prereq: b1; 1 point.
- Companion Scout (c1): Manual Call Companion command marks its legal target. Prereq: entry; 1 point.
- Measured Breath (c2): Manual track spend restores 5 Focus once per 6s. Prereq: c1; 1 point.
- Trail Volley (ab): Volley consumes track at target center for bounded area follow-up. Prereq: a1,b1; 1 point.
- Predator's Angle (ac): Evade repositions next tracked shot origin to legal endpoint. Prereq: a1,c1; 1 point.
- Guided Pounce (bc): Pounce Command consumes track for companion follow-up instead of projectile. Prereq: b1,c1; 1 point.
- Lost Trail (util): Track expires on target death without auto-transfer. Prereq: entry; 1 point.
- Far Horizon (cap1): Piercing Arrow consumes track for directional line, shared budget. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Unerring Pursuit (cap2): Aimed Shot consumes track for single-target follow-up; no extra crit roll. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

### Primal Huntsman
- Bonded Command (entry): Manual companion command stores one earlier discipline action; next compatible manual shot commands one mirror at 35% power. Prereq: none; 1 point.
- Synchronized Aim (a1): Aimed Shot directs companion to tracked target. Prereq: entry; 1 point.
- Twin Hunt (a2): Pounce Command and Piercing Arrow share target; companion mirror does not grant Focus. Prereq: a1; 1 point.
- Trap Keeper (b1): Call Companion command relocates one Snare to legal point. Prereq: entry; 1 point.
- Coordinated Ambush (b2): Scatter Trap first manual trigger primes companion mirror. Prereq: b1; 1 point.
- Swift Bond (c1): Evade commands companion to follow legal player endpoint, no attack. Prereq: entry; 1 point.
- Hunter's Rhythm (c2): Manual mirror release refunds 5 Focus once per 6s. Prereq: c1; 1 point.
- Pack Signal (ab): Hunting Mark stores track as companion payload. Prereq: a1,b1; 1 point.
- Arrow Partner (ac): Volley directs companion mirror to center, shared damage. Prereq: a1,c1; 1 point.
- Guarded Retreat (bc): Quick Shot after Evade calls companion back without additional cast. Prereq: b1,c1; 1 point.
- Loyal Return (util): Companion despawns on zone transition and restores via valid summon command. Prereq: entry; 1 point.
- Alpha Pounce (cap1): Pounce Command consumes stored payload for area pounce; no extra summon. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Twin Arrows (cap2): Aimed Shot consumes payload for synchronized single-target shot. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

### Thornwarden
- Living Territory (entry): Manual mark, trap or companion command places one ward zone for 6s; Volley or manual Snare activation releases it. Prereq: none; 1 point.
- Bramble Snare (a1): Snare inside ward adds one capped root tick, boss poise. Prereq: entry; 1 point.
- Thorn Volley (a2): Volley consumes ward to release radial arrow pattern, split budget. Prereq: a1; 1 point.
- Hunting Ground (b1): Hunting Mark centers ward on legal target location. Prereq: entry; 1 point.
- Companion Patrol (b2): Call Companion commands patrol within ward; one intercept per command. Prereq: b1; 1 point.
- Safe Retreat (c1): Evade shifts ward center to legal origin. Prereq: entry; 1 point.
- Territory Reserve (c2): Ward lasts 8s; one zone only. Prereq: c1; 1 point.
- Piercing Boundary (ab): Piercing Arrow crossing ward consumes one stored payload. Prereq: a1,b1; 1 point.
- Linked Traps (ac): Scatter Trap moves ward to next armed trap, no duplicate trigger. Prereq: a1,c1; 1 point.
- Patient Keeper (bc): Manual ward release refunds 5 Focus once per 6s. Prereq: b1,c1; 1 point.
- Fading Thorns (util): Ward expiration deals no automatic damage. Prereq: entry; 1 point.
- Wild Bastion (cap1): Snare consumes ward for persistent control field, damage split across ticks. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Briar Burst (cap2): Volley collapses ward into targeted burst. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

## Oathkeeper

### Dawnbreaker
- Dawn Charge (entry): Manual judgment or guard reaction stores one radiant charge for 6s; Radiant Strike or Spear releases wave at 35% power. Prereq: none; 1 point.
- Light Path (a1): Radiant Spear directs wave along aim. Prereq: entry; 1 point.
- Sunrise (a2): Radiant Strike releases charge as short cone. Prereq: a1; 1 point.
- Sacred Passage (b1): Shield Charge relocates wave origin to legal endpoint. Prereq: entry; 1 point.
- Hallowed Road (b2): Consecrate shifts wave along zone axis. Prereq: b1; 1 point.
- Merciful Dawn (c1): Sanctuary spends charge on healing instead of damage. Prereq: entry; 1 point.
- Faithful Rhythm (c2): Manual wave refunds 5 Conviction once per 6s. Prereq: c1; 1 point.
- Judgment Light (ab): Judgment consumes verdict to prime one radiant charge. Prereq: a1,b1; 1 point.
- Shielded Sun (ac): Aegis absorbs charge as barrier rather than attack. Prereq: a1,c1; 1 point.
- Condemnation (bc): Condemn spends charge at target, one hit. Prereq: b1,c1; 1 point.
- Fading Radiance (util): Charge expires without damage. Prereq: entry; 1 point.
- Solar Cleave (cap1): Radiant Strike releases circular wave, shared budget. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- First Light (cap2): Radiant Spear releases long directional wave, no extra hit on overlapping targets. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

### Eternal Sentinel
- Sanctified Guard (entry): Aegis or Vow of Steel stores 1 charge from actual absorbed hit, max 3, 6s; manual Judgment or Radiant Strike spends charge. Prereq: none; 1 point.
- Shield Memory (a1): Shield Charge spends one charge for counter at endpoint. Prereq: entry; 1 point.
- Retaliatory Light (a2): Radiant Strike spends all charges for capped cone counter. Prereq: a1; 1 point.
- Sacred Ground (b1): Consecrate grants one timed guard window per cast. Prereq: entry; 1 point.
- Measured Shelter (b2): Sanctuary consumes one charge to heal, not attack. Prereq: b1; 1 point.
- Steel Vow (c1): Vow of Steel success restores 5 Conviction once per 6s. Prereq: entry; 1 point.
- Lasting Oath (c2): Stored charges last 8s. Prereq: c1; 1 point.
- Judging Shield (ab): Judgment directs counter to marked target. Prereq: a1,b1; 1 point.
- Hallowed Return (ac): Hallowed Step shifts guard position to legal endpoint. Prereq: a1,c1; 1 point.
- Faith in Steel (bc): Aegis consumes charge for barrier, cannot generate charge from same barrier payload. Prereq: b1,c1; 1 point.
- Guard Break (util): Dodge cancels active guard without deleting stored charges. Prereq: entry; 1 point.
- Eternal Rampart (cap1): Judgment spends charges to form short protective zone and capped hit. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Unyielding Light (cap2): Radiant Strike spends charges for single-target counter. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

### Judicator
- Final Verdict (entry): Two distinct manual judgment or protection tags form verdict for 6s; Judgment or Condemn consumes it. Prereq: none; 1 point.
- Witness Mark (a1): Radiant Strike applies one verdict component. Prereq: entry; 1 point.
- Sentence (a2): Condemn consumes verdict for 0.5 attack power targeted hit; no execute boss. Prereq: a1; 1 point.
- Sacred Evidence (b1): Consecrate supplies second component once per cast. Prereq: entry; 1 point.
- Guarded Testimony (b2): Vow of Steel successful guard supplies component. Prereq: b1; 1 point.
- Mercy Clause (c1): Sanctuary spends verdict for healing instead of damage. Prereq: entry; 1 point.
- Order of Faith (c2): Manual verdict spend refunds 5 Conviction once per 6s. Prereq: c1; 1 point.
- Spear of Law (ab): Radiant Spear carries component to first legal target. Prereq: a1,b1; 1 point.
- Hallowed Witness (ac): Hallowed Step moves consecration component to endpoint. Prereq: a1,c1; 1 point.
- Aegis Seal (bc): Aegis absorption supplies component once per cast. Prereq: b1,c1; 1 point.
- Fair Trial (util): Verdict expires without automatic sentence. Prereq: entry; 1 point.
- Final Judgment (cap1): Condemn spends verdict in area, split budget. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Absolute Law (cap2): Judgment spends verdict on one target, no recursive marks. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

## Occultist

### Soulreaper
- Soul Vessel (entry): Manual curse, servant command or soul spend stores one capped soul payload for 6s; Soul Bolt or Drain spends it. Prereq: none; 1 point.
- Soul Needle (a1): Soul Bolt directs stored payload to first hit. Prereq: entry; 1 point.
- Reaping Arc (a2): Bone Lance spends payload in line, split budget. Prereq: a1; 1 point.
- Cursed Harvest (b1): Wither expiration primes vessel only after next manual Curse. Prereq: entry; 1 point.
- Grave Tribute (b2): Manual Grave Command directs one stored payload from servant location. Prereq: b1; 1 point.
- Life Exchange (c1): Drain spends payload for capped heal instead of damage. Prereq: entry; 1 point.
- Measured Harvest (c2): Manual release restores 5 Soul Essence once per 6s. Prereq: c1; 1 point.
- Soul Reserve (ab): Vessel lasts 8s; one stored payload. Prereq: a1,b1; 1 point.
- Void Passage (ac): Void Step relocates release origin to prior legal point. Prereq: a1,c1; 1 point.
- Harvest Seal (bc): Soul Harvest primes vessel from up to 3 marks, no extra resource. Prereq: b1,c1; 1 point.
- Empty Vessel (util): Death/zone clears vessel. Prereq: entry; 1 point.
- Final Harvest (cap1): Soul Bolt releases payload in cone, shared cap. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Soul Crucible (cap2): Drain converts payload into bounded single-target channel ticks. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

### Gravelord
- Elite Servant (entry): Raise Servant or Grave Command selects one existing servant to carry one discipline payload; next manual command releases it. Prereq: none; 1 point.
- Bone Guard (a1): Raise Servant command positions elite at legal point. Prereq: entry; 1 point.
- Grave Lunge (a2): Grave Command releases payload as line strike. Prereq: a1; 1 point.
- Cursed Banner (b1): Curse on elite target supplies one curse tick. Prereq: entry; 1 point.
- Withered Legion (b2): Wither stores a single curse payload in elite, not duplicate. Prereq: b1; 1 point.
- Grave Renewal (c1): Drain spends payload to heal elite instead of damage. Prereq: entry; 1 point.
- Command Rhythm (c2): Manual release refunds 5 Soul Essence once per 6s. Prereq: c1; 1 point.
- Soul Tribute (ab): Soul Harvest primes elite from capped marks. Prereq: a1,b1; 1 point.
- Bone Messenger (ac): Bone Lance directs elite command at hit target. Prereq: a1,c1; 1 point.
- Void Escort (bc): Void Step relocates elite only to legal follow point. Prereq: b1,c1; 1 point.
- Finite Legion (util): Elite replaces one servant; summon cap unchanged. Prereq: entry; 1 point.
- Grave Marshal (cap1): Grave Command releases area strike from elite, shared budget. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Death's Champion (cap2): Grave Command releases focused single-target strike from elite. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

### Abysswalker
- Void Anchor (entry): Manual curse, servant dismissal or soul expenditure creates one legal void anchor for 6s; Void Collapse or Soul Bolt spends it. Prereq: none; 1 point.
- Hollow Path (a1): Soul Bolt through anchor bends once toward aim. Prereq: entry; 1 point.
- Abyssal Rupture (a2): Void Collapse spends anchor at target location. Prereq: a1; 1 point.
- Cursed Horizon (b1): Curse transfers one existing curse tick into anchor. Prereq: entry; 1 point.
- Withering Space (b2): Wither moves anchor toward target once. Prereq: b1; 1 point.
- Void Shelter (c1): Void Step consumes anchor for legal movement instead of damage. Prereq: entry; 1 point.
- Dark Economy (c2): Manual collapse refunds 5 Soul Essence once per 6s. Prereq: c1; 1 point.
- Grave Rift (ab): Raise Servant dismissal stores one bounded payload, no on-death recursion. Prereq: a1,b1; 1 point.
- Bone Horizon (ac): Bone Lance directs anchor release along line. Prereq: a1,c1; 1 point.
- Soul Gate (bc): Soul Harvest primes anchor from capped marks. Prereq: b1,c1; 1 point.
- Closed Rift (util): Anchor expires without automatic damage. Prereq: entry; 1 point.
- Event Horizon (cap1): Void Collapse consumes anchor for brief bounded area damage; boss poise. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Null Lance (cap2): Soul Bolt spends anchor for focused line hit. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

## Artificer

### Forge Architect
- Assembly Network (entry): Manual device or reagent reaction links up to 3 placed nodes; Overload routes one payload along legal links. Prereq: none; 1 point.
- Relay Circuit (a1): Relay Beacon redirects one pulse between connected devices. Prereq: entry; 1 point.
- Master Blueprint (a2): Circuit Burst consumes network payload along ordered line, shared cap. Prereq: a1; 1 point.
- Ballistic Link (b1): Bolt Launcher hit designates network endpoint. Prereq: entry; 1 point.
- Chemical Relay (b2): Catalyst Flask supplies one reagent payload to network. Prereq: b1; 1 point.
- Field Repair (c1): Reconfigure replaces one device mode without duplication. Prereq: entry; 1 point.
- Efficient Assembly (c2): Manual routed release refunds 5 Charge once per 6s. Prereq: c1; 1 point.
- Rune Junction (ab): Rune Plate connects one existing node within range. Prereq: a1,b1; 1 point.
- Mobile Workshop (ac): Deploy Construct commands movement of one node, validates links. Prereq: a1,c1; 1 point.
- Signal Bounce (bc): Ricochet Bolt directs one routed pulse toward marked target. Prereq: b1,c1; 1 point.
- Safe Shutdown (util): Unlinked devices expire without automatic attack. Prereq: entry; 1 point.
- Grand Circuit (cap1): Overload releases one pulse through three nodes, split budget. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Focused Array (cap2): Circuit Burst converges all network payload on one target. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

### Aetherforged
- Infusion Core (entry): Manual Charge spend primes one compatible active with discipline modifier for 6s; next distinct manual cast consumes it. Prereq: none; 1 point.
- Ballistic Infusion (a1): Bolt Launcher gains one trajectory change. Prereq: entry; 1 point.
- Arcane Ammunition (a2): Ricochet Bolt consumes infusion for one bounded bounce. Prereq: a1; 1 point.
- Catalytic Infusion (b1): Catalyst Flask carries one stored reagent reaction. Prereq: entry; 1 point.
- Rune Infusion (b2): Rune Plate stores modifier until manual activation. Prereq: b1; 1 point.
- Adaptive Tool (c1): Reconfigure changes infusion recipient once, no extra cast. Prereq: entry; 1 point.
- Energy Recovery (c2): Manual infusion spend refunds 5 Charge once per 6s. Prereq: c1; 1 point.
- Construct Infusion (ab): Deploy Construct command consumes infusion for one volley. Prereq: a1,b1; 1 point.
- Relay Infusion (ac): Relay Beacon relocates infusion release origin. Prereq: a1,c1; 1 point.
- Volatile Infusion (bc): Volatile Flask consumes modifier for split area hit. Prereq: b1,c1; 1 point.
- Insulated Core (util): Invalid recipient preserves infusion before commit. Prereq: entry; 1 point.
- Perfect Instrument (cap1): Overload fuses one discipline modifier into direct cast, capped 0.5 power. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Arcane Machine (cap2): Circuit Burst consumes infusion to route one altered pulse across legal devices. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

### Cataclysmist
- Reaction Chamber (entry): Two distinct manual device or reagent actions store one reaction for 6s; Overload detonates it. Prereq: none; 1 point.
- Catalyst Mix (a1): Catalyst Flask adds first reagent tag. Prereq: entry; 1 point.
- Volatile Cascade (a2): Volatile Flask releases stored reaction at legal point, split budget. Prereq: a1; 1 point.
- Ballistic Trigger (b1): Bolt Launcher manually detonates one prepared device. Prereq: entry; 1 point.
- Rune Detonator (b2): Rune Plate stores reaction at device origin. Prereq: b1; 1 point.
- Controlled Blast (c1): Reconfigure swaps detonation shape from circle to cone before commit. Prereq: entry; 1 point.
- Reaction Recovery (c2): Manual detonation refunds 5 Charge once per 6s. Prereq: c1; 1 point.
- Relay Blast (ab): Relay Beacon moves reaction origin to connected device. Prereq: a1,b1; 1 point.
- Construct Trigger (ac): Deploy Construct command releases payload once, no autonomous trigger. Prereq: a1,c1; 1 point.
- Ricochet Fuse (bc): Ricochet Bolt redirects reaction to first legal target. Prereq: b1,c1; 1 point.
- Safety Valve (util): Expiry or unequip clears reaction, no auto detonation. Prereq: entry; 1 point.
- Grand Cataclysm (cap1): Overload consumes reaction in three timed pulses, shared per-target budget. Prereq: a2; 1 point; 6 prior points; exclusive capstone.
- Critical Mass (cap2): Overload concentrates reaction in one impact, no secondary chain. Prereq: b2; 1 point; 6 prior points; exclusive capstone.

## Example five-slot loadouts
Assassin: Quick Strike, Execution, Shadow Step, Poison Blade, Evasion
Saboteur: Tripwire, Toxic Flask, Shadow Step, Fan of Knives, Quick Strike
Duelist: Parry, Quick Strike, Rift Cut, Execution, Evasion
Verdant: Bramble Lash, Grove Seed, Bloom, Wild Shape, Renew
Feral: Primal Strike, Wild Shape, Pounce, Grove Seed, Renew
Tempest: Gust, Lightning Call, Cyclone, Wild Shape, Primal Strike
Marksman: Quick Shot, Aimed Shot, Piercing Arrow, Hunting Mark, Call Companion
Tracker: Snare, Scatter Trap, Volley, Quick Shot, Call Companion
Beastkeeper: Call Companion, Pounce Command, Aimed Shot, Hunting Mark, Snare
Retribution: Radiant Strike, Judgment, Condemn, Aegis, Consecrate
Bulwark: Aegis, Vow of Steel, Judgment, Radiant Strike, Shield Charge
Sanctuary: Consecrate, Sanctuary, Hallowed Step, Judgment, Aegis
Malediction: Curse, Wither, Soul Bolt, Raise Servant, Void Step
Gravecraft: Raise Servant, Grave Command, Bone Lance, Soul Bolt, Curse
Soulbinding: Soul Bolt, Soul Harvest, Drain, Void Collapse, Raise Servant
Ballistics: Bolt Launcher, Ricochet Bolt, Deploy Construct, Rune Plate, Overload
Chemistry: Catalyst Flask, Volatile Flask, Deploy Construct, Rune Plate, Overload
Runecraft: Rune Plate, Relay Beacon, Circuit Burst, Deploy Construct, Overload
These discipline-based examples are starting points, not proof that every heroic node or advanced adapter is reachable. Swap skills within five slots to support the selected node; missing prerequisites must be resolved through explicit compatible skill adapters and tests, never silently granting an extra button. In particular, Druid form-dependent builds need Wild Shape, Ranger companion builds need Call Companion, and Occultist Gravelord needs Raise Servant. Remaining work: per-path exact trigger checks, L20/L40 bespoke talents, skill ID reconciliation, runtime and balance.
