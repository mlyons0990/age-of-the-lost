# AOTL developer handoff (resume point)

Written 2026-11-29 by an AI assistant using GitHub and Drive connectors only. No game code was changed, no tests were run, no Godot/Blender session was available.

## Resume here
Prompt-first (Section 36): read AGENTS.md, CLAUDE.md if Claude, Prompt 27 and Prompt 34, P-LW-01, P-AI-01, Sections 36-39 and docs/production/2026-11-29/PROMPT_27_1_AMENDMENT.md. Record the preflight record, then start the earliest unowned item in docs/AOTL_AGENT_TASKS.md (currently D0).

## Verified facts
- main head: 6748a3973b4a993562c23aefd06eeba7eb0c8f00 at time of writing.
- Amendment branch: docs/prompt-27-1-amendment (PR #88, draft).
- Drive contains the blueprint v2.1, the Tree of Savior direction doc, and Act 1 recovery zips (Baseline_Verification, Regression_Source_PENDING, Quest_Recovery_Engine_Results, Recovery_UI_Followup, Engine_Preparation, Quest_Guard) plus the PENDING quest-drop regression .gd. Their contents were NOT opened.

## Not verified (do not assume)
- Whether any test suite passes on the current commit.
- Which branch/PR is the newest playable line (issue #59 says recover the approved Phase 11 Citadel first).
- Local Desktop sources, Blender/Godot installs, Git LFS state, Higgsfield project contents.

## Needed from the owner
- Review PR #88, designate the integrator, merge PR #85.
- Provide local Windows/Blender/Godot access to agents that run locally (exact folder paths and tool installs).
- Fix the Drive blueprint handoff header date (says 2026-11-30; authoring date 2026-11-29) and sync GitHub/Drive after merge.

## Paid operations
None approved. ZERO SPEND.

## Next single step
D0: choose recoverable baseline per issue #59; create immutable snapshot and integration branch; run existing headless suites; launch game; publish the four baseline docs from Section 1.
