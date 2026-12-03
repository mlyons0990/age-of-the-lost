<!-- PROMPT-FIRST SOURCE INSPECTION -->
> **REQUIRED FIRST STEP:** Whenever an AOTL developer or AI agent is asked to "check GitHub", "review Drive", "inspect Blender/Godot", "check progress", or work on any AOTL task, FIRST read the project instructions and the relevant **copy-paste prompt in Section 34 of the [master blueprint](docs/production/2026-11-29/AOTL_COMPLETE_GAME_PRODUCTION_BLUEPRINT.md)**, plus its matching development section. Claude also reads CLAUDE.md. Select and note the prompt ID, goals, acceptance tests and permission/cost rules BEFORE browsing the codebase, branches, PRs, assets or tools. Limited reading of instruction files to locate the prompt is permitted. THEN inspect the requested sources and continue real work. Re-read the prompt at milestones, handoffs and task completion. Missing access: ask owner. Paid credits: obtain explicit approval for each exact charge.

# AOTL — Project-wide instructions for coding and art agents

## Owner-approved HUD and tooltip references

Before UI work or review under Blueprint Section 13 or Prompt 13, read the [approved HUD and tooltip references](docs/AOTL_APPROVED_UI_REFERENCES.md). Use them for both globe surrounds, the potion and skill bars, full HUD placement, and the common visual standard for spell and equipment tooltips.

Read [the owner's 2026-11-29 world/animation direction](docs/AOTL_TREE_OF_SAVIOR_WORLD_ANIMATION_DIRECTION_2026-11-29.md) before modifying the camera, zone design, environment art, locomotion, or combat animations.

**Target:** Tree of Savior-inspired painterly quarter-view 2.5D zones and expressive readable animation, while preserving AOTL's approved unique anime/painterly art, **fully articulated 3D Blender characters**, Crownsfall identity, ornate black-and-gold UI, and responsive ARPG combat. Do not recreate TOS proprietary assets or switch to flat sprite characters.

**Production rules:** Inspect local Desktop AOTL sources, GitHub, and the main Google Drive AOTL folder where authorized; choose a recoverable verified baseline. Work in reversible branches/worktrees and test in actual Godot/Blender. Do not replace stable assets or claim visual verification without real captures. Use existing project docs and approved references as authoritative.

**Strict costs:** Never spend Higgsfield credits or other paid-generation credits without explicit owner approval for **each exact charge**, including re-rolls. Estimates and budgets are not authorization.

Maintain clear checkpoints, QA records and source provenance.

## Mandatory full-production blueprint (2026-11-29)

Before proposing substantial world-zone, character-animation, combat, progression, UI, narrative, asset-production or release changes, read [AOTL Complete Game Production Blueprint](docs/production/2026-11-29/AOTL_COMPLETE_GAME_PRODUCTION_BLUEPRINT.md). It contains the step-by-step phases, dependency gates, subsystem checklist, and release acceptance criteria. The 2026-11-29 Tree of Savior design direction remains authoritative. The older 2026-11-21 blueprint is historical research; reconcile the actual current project instead of assuming its tests or recommendations are already implemented. No new rights to spend Higgsfield credits are granted.


## Claude Code and visual-prototype acceptance

Read sections 25–27 of the [production blueprint](docs/production/2026-11-29/AOTL_COMPLETE_GAME_PRODUCTION_BLUEPRINT.md) for mandatory in-engine ToS-inspired visual tests, a concrete first development slice, and the authorized Blender/Godot AI-agent workflow. Claude Code must read the root CLAUDE.md. No paid credits without explicit per-operation owner approval.


## Broad tool and asset permission (owner directive 2026-11-29)

**All developers and AI agents are authorized to use and obtain appropriate lawful, vetted, free or already licensed tools/assets for AOTL**, including Blender, Godot, Python/bpy, scripts, plugins, shader and animation tools, modeling, reference/prototyping resources and other helpful AI agents. Follow **Section 28** of the [complete production blueprint](docs/production/2026-11-29/AOTL_COMPLETE_GAME_PRODUCTION_BLUEPRINT.md). When an account, restricted file, admin install, elevated permission, external data-sharing permission, unclear license, paid product or credit spend is needed, **ask the owner for the precise permission**; do not bypass access or make charges. **No Higgsfield credit spending without explicit approval of each exact quoted job.** Continue safe free work in parallel. Maintain asset provenance, version pins, tests and rollback.


## Owner can authorize permission changes

If any AOTL agent needs new or expanded permissions (repository/branch access, local filesystem or Windows app access, Google Drive sharing, OAuth scopes, account connections, Blender/Godot installations, administrative rights, MCP tools or external services), **ask the owner**. The owner has explicitly stated they can review and approve permission changes needed to complete AOTL. Specify the exact permission, affected account/tool/resource, reason, scope, cost and risks; request the minimum necessary access. Wait for the owner to perform/approve the change and confirm access before proceeding. Never bypass restrictions, assume approval, disclose credentials or escalate permissions independently. Continue other safe work. Paid Higgsfield/AI credits still require separate approval for **each individual charge**.


## Comprehensive blueprint audit (2026-11-29)

The master blueprint now also includes **Sections 29–33**: canonical content/data contracts, asset acceptance/provenance, production-scale tracking, Windows release and recovery, full-game journey testing and an audit signoff checklist. New agents must read these sections before claiming a project, subsystem or release milestone complete. These additions do **not** grant extra paid-generation permissions or replace the existing 162-task checklist.


## Mandatory copy-paste agent prompts and continuous re-review

The production blueprint now contains **Section 34: 35 complete developer prompts (00–34)** and **Section 35: the continuous prompt maintenance protocol**. Each specialist agent must copy/read the matching prompt before executing a task, re-read it and its matching blueprint section at every meaningful progress checkpoint, change in approach, handoff, PR review and completion gate, and record prompt ID, blueprint version, source commit, actual test evidence, owner permission requests and next dependent prompt in updates. The executive agent uses Prompt 34 to coordinate milestones. If prompts must change, propose a reviewed change and synchronize GitHub/Drive; **never** remove AOTL art canon, source protection, permissions or per-operation Higgsfield credit approval rules.


## Mandatory continuation and no-overlap protocol (Section 37)

**PROMPT FIRST → PRIOR HANDOFF AND LATEST VERIFIED STATUS → CURRENT SOURCE/ACTIVE OWNERS → RESUME UNFINISHED WORK.** Every developer must read [Section 37](docs/production/2026-11-29/AOTL_COMPLETE_GAME_PRODUCTION_BLUEPRINT.md) before starting a new cycle or resuming AOTL. Check the last accepted phase, task/prompt IDs, real commit SHAs, prior agent handoff, open PRs, active assignments, asset ownership and file locks. **Continue where the previous agent left off; never duplicate an accepted phase or overlap a live development cycle.** Independent parallel work is allowed only with unique tasks and nonconflicting file/Blender asset ownership. One integrator approves merges. Preserve partial work and write an exact next-step handoff for the following agent. No paid credits without separate explicit approval for each exact charge.


## Mandatory Living World / temporal storytelling (Section 38)

Before environment, narrative, VFX/audio, performance, QA or release work, read the master blueprint §38 and P-LW-01 in addition to the relevant §34 prompt. Inspect current handoff, latest verified source and LW task ownership; resume the first unclaimed incomplete dependency. Crownsfall first; every playable scene must pass LW-GATE before completion. Use biome-appropriate motion, spatial audio, contextual reactions, varied temporal anomalies and seven-act emotional progression. Witness-only moments have no rewards, objectives or counters. Reverse rainfall is one optional example, not a mandatory effect. No paid credits without explicit approval. [Owner directive #84](https://github.com/mlyons0990/age-of-the-lost/issues/84); [live Drive blueprint](https://docs.google.com/document/d/17cyjf6AKcg7fyIgufVXiKeDiARGEg4hctWvIMhq4qus/edit).


## AI model and reasoning resource policy (Section 39)

Model and resource preflight: apply Section 39 and P-AI-01 before every assigned task; select eligible model/effort using task matrix, record actual setting, preserve usage and never authorize purchases. See task routing, Claude Code/Codex examples and cost safeguards in the [master blueprint](docs/production/2026-11-29/AOTL_COMPLETE_GAME_PRODUCTION_BLUEPRINT.md). Default medium for routine, high for complex, extra high for difficult architecture, max only bounded critical work. No paid fallback, plan upgrades, credits or limit resets without explicit owner approval.


## November 30 developer handoff (blueprint v2.1)

Read the handoff at the top of the master blueprint before beginning work. The 35 numbered prompts plus P-LW-01 and P-AI-01 are active. Resolve historical conflicts using current owner direction, actual verified source, and Sections 36–39. Crownsfall remains the first Living World integration zone; resume unowned unfinished work rather than restart. PR #85 is documentation-only pending integrator review; the live Drive blueprint remains available while the PR is open. No paid charges authorized.


## Executive developer directive — blueprint v2.2 (Section 40)

Executive audits and milestone handoffs must follow Section 40, including verified LFS, Phase 11 recovery, dated system gap reports and M1–M5 gates. No restart of accepted work. Read consolidated Prompt 34 before executive work, check #84/#59/#3 and current related PRs, preserve approved Phase 11 Citadel and verify actual local LFS/engine before claiming execution. Report subsystem readiness with source and real test evidence in docs/status/YYYY-MM-DD.md; preserve no-gem/five-active-skill canon. No paid usage or asset changes without owner approval. See [master blueprint](docs/production/2026-11-29/AOTL_COMPLETE_GAME_PRODUCTION_BLUEPRINT.md).


## Mandatory equipment-slot affix allocation (owner approved 2026-11-29)
All developers must read blueprint §10.1 and Prompt 10 before item, loot, crafting, economy, balance, or equipment tooltip work. Follow [ITEM-AFFIX-01 / #89](https://github.com/mlyons0990/age-of-the-lost/issues/89): weapons offense only (never resistances/defense), gloves offense, boots defense/mobility, armor and shields defensive, rings/amulets mixed, belt defensive/potion modifiers. Use the full canonical matrix and one shared versioned registry across all item creation and display paths; validate rolls and preserve saves. No unapproved exceptions or inventory redesign; no paid credits.


## Mandatory class advancement (CLASS-08)
Owner-approved 2026-11-29: replace 13 selectable base classes with eight: Warrior (plate/Rage), Mage (cloth/Mana), Rogue (leather/Energy), Druid (leather/Essence), Ranger (mail/Focus), Oathkeeper (plate/Conviction), Occultist (cloth/Soul Essence), Artificer (mail/Charge). Level 1 base, level 20 specialization, level 40 advanced class, level 60 heroic specialization, level 70 endgame. Target three choices at each advancement, independently combinable within base class where mechanically compatible; 216 theoretical paths if all choices available. Mage level 20 Fire/Frost/Arcane; level 40 Aethercaller/Chronomancer/Spellweaver; Rogue may evolve into Riftblade. All 24 level-40 and 24 level-60 names are approved in §11.1; mechanics remain working designs. Ten separate heroic points awarded at levels 61–70. Preserve five active slots, talent/gear identity, no gems, STR/DEX/VIT/INT/WIS/CHA. Repurpose legacy class concepts rather than delete existing IDs/assets/saves; archive legacy 13-class data and migrate only after explicit mapping and tests. Item database v0.2 is historical draft: rebind unique/set designs to base/L20/L40/L60 paths, retain stable item IDs and ordinary affix registry; level 70 gear supports cross-stage builds. Require transformative skill/resource/interaction effects and cumulative 2/3/5 set bonuses; no generic damage-only design. No paid credits. Implement Warrior/Mage first, then remaining classes incrementally. Verify unlock gates, choice compatibility, talent/skill interactions, respec policy, saves, UI and balance. No runtime implementation claimed.
Read blueprint §11.1 and Prompt 11. Tracking: https://github.com/mlyons0990/age-of-the-lost/issues/90


## Mandatory class and skill compendium (P-CLASS-01)
Read [Class & Skill Compendium Bible v1.0](docs/production/2026-11-29/AOTL_CLASS_SKILL_COMPENDIUM_V1.md) and its [structured registry](docs/production/2026-11-29/AOTL_CLASS_SKILL_COMPENDIUM_V1.json) before any class, skill, talent, combat effect, resource, class gear, spellbook or class UI work. Google mirror: https://docs.google.com/document/d/1Ep0o81ph6DyUQiJAABgbjOL37ZTbi74rKWZsZaORKzQ/edit. Follow §§11.1–11.3 and Prompt 11; approved canon is binding, new mechanics/tuning/IDs are design drafts. Preserve source IDs, five active slots, ten heroic points, no gems and save compatibility. Prototype Warrior/Mage first. No paid credits or invented test evidence.
