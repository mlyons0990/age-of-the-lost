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


## Prompt 27 revision 27.1 and developer ledgers (proposed amendment, PR #88)

Read [PROMPT_27_1_AMENDMENT.md](docs/production/2026-11-29/PROMPT_27_1_AMENDMENT.md): it adds the D0-D4 dependency order (issue #59 baseline gate first, then the Act 1 quest-drop regression, Living World LW-01 to LW-04, Sprint A, Sprint B, then owner visual sign-off), PASS / FAIL / NOT RUN labels, and per-prompt addenda. It only adds to existing rules and does not replace any of them. Current state and resume point live in [docs/AUTONOMOUS_DEVELOPMENT_STATUS.md](docs/AUTONOMOUS_DEVELOPMENT_STATUS.md), [docs/AOTL_AGENT_TASKS.md](docs/AOTL_AGENT_TASKS.md), [docs/AOTL_DEV_HANDOFF.md](docs/AOTL_DEV_HANDOFF.md) and [docs/AOTL_ASSET_OWNERSHIP.md](docs/AOTL_ASSET_OWNERSHIP.md). Update them at every checkpoint. No paid credits without per-charge owner approval.
