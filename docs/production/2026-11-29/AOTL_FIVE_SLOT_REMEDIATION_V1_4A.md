# AOTL targeted five-slot remediation v1.4a
Proposed path-specific contextual adapters; not yet approved or implemented. Preserve v1.4 baseline audit. All three modified core-presence constraints pass with five equipped skills; this is conditional on implementing the proposed adapter, not proof of runtime compatibility.

## ranger.tracker.beastmaster.worldstalker
Loadout: Aimed Shot, Quick Shot, Snare, Call Companion, Scatter Trap.
When a companion is active and a coordinated pounce is primed, manual Call Companion recast consumes the payload and commands the pounce; same cooldown group as Pounce Command, no independent extra charge.
Acceptance tests: valid manual cast consumes exactly one payload; shared cooldown prevents duplicate activation; invalid target does not commit; secondary hit cannot trigger another command; death/zone/respec clears payload; missing required equipped skill disables adapter.

## ranger.beastkeeper.warden.worldstalker
Loadout: Aimed Shot, Quick Shot, Snare, Call Companion, Pounce Command.
Aimed Shot on a marked target in a prepared territory consumes the territory payload once on manual hit; shares territory activation cooldown with Volley and cannot recursively activate traps.
Acceptance tests: valid manual cast consumes exactly one payload; shared cooldown prevents duplicate activation; invalid target does not commit; secondary hit cannot trigger another command; death/zone/respec clears payload; missing required equipped skill disables adapter.

## occultist.soulbinding.hexbinder.gravelord
Loadout: Soul Bolt, Curse, Raise Servant, Drain, Soul Harvest.
Manual Raise Servant recast while elite servant exists issues its stored command instead of summoning; shares command cooldown with Grave Command; invalid target preserves payload before commit.
Acceptance tests: valid manual cast consumes exactly one payload; shared cooldown prevents duplicate activation; invalid target does not commit; secondary hit cannot trigger another command; death/zone/respec clears payload; missing required equipped skill disables adapter.
