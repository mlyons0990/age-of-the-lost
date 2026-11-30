# Act 1 painted navigation candidate

Task D1 and the continuation of PR #86. Prompts 18 and 34, blueprint v2.2. Codex GPT-6.2 Sol. Reasoning setting unavailable. GitHub and accessible AOTL Drive folders checked for new developer uploads. Gameplay runtime `80c5cf3`, developer QA checkpoint `1a0ec51`, art pin `a44b5e6`. Draft runtime change stacked on PR #86 at `93853d0` and tested locally with the PR #82 recovery and UI changes. Godot 4.6.3 Linux. Cost zero.

Painted zones can bake a navigation mesh from their current walkable and blocked polygons, then delegate route searches to Godot. Use `--painted-navigation-mesh` to opt in. The candidate checks every returned segment with the existing game clearance function and rejects partial paths that cannot reach the requested point. Kit zones still use the existing kit grid. Very close baked vertices caused Godot edge warnings in Highward Steps and Mossbarrow Crypts. The candidate merges vertices within 0.0005 m and drops faces collapsed by that merge. Source outlines and assets retain their current contents.

| Test | Actual result |
|---|---|
| Assisted campaign, enemy physics enabled | All 322 checks pass in 167.04 seconds. Recovered all 15 collection items, reached the Citadel finale, and confirmed 28 Act 1 world-map zones. Zero logged errors. One ObjectDB warning at shutdown. |
| Bakes | All 27 painted Act 1 zones build with zero errors or warnings in the standalone test. Whisperwood uses the kit grid. Measured bakes ranged from 0.5 to 42.9 ms. |
| Collection routes | 15/15 paths reach pickup range through segments that meet the existing clearance rules. Search plus validation ranged from 2.3 to 59.9 ms in this fixture. |
| Kingsroad movement | A 21-corner route was issued in about 26 ms. The actual controller followed an 84 m detour and reached the goal without leaving walkable ground. The test places the hero at an authored arrival, issues a ground movement command, and pauses enemy physics for this route scenario. |
| Crownsfall input | 13/13 pass with the opt-in. Includes mouse movement, dodge, inventory and Tab map, plus Mira's dialogue turn-in. |
| Artwork teardown | 4/4 queued loads released when the game scene was freed. |

Timing measurements describe this workspace and these runs. The campaign uses assisted travel, forced attacks and scripted turn-ins. The native candidate accepted 67 of 136 non-direct route requests and rejected 69. The counts include enemy requests. These results do not establish that every rejected request was a reachable route. Check those requests and the shutdown warning before default activation, then perform a normal player walkthrough and Living World review.

## Run the candidate

Use the project at the draft runtime commit with PR #82 applied. Give each run fresh user data.

```sh
godot --headless --path game/crownsfall_lootslice --script tests/verify_act1_recovery_campaign.gd -- --act=1 --painted-navigation-mesh
godot --headless --path game/crownsfall_lootslice --script tests/verify_painted_nav_bakes.gd
godot --headless --path game/crownsfall_lootslice --script tests/verify_painted_collection_routes.gd
godot --headless --path game/crownsfall_lootslice --script tests/verify_painted_route_motion.gd -- --painted-navigation-mesh
```

An instrumented local run separates endpoint clearance failures from interior segment failures and explicitly frees the game scene to diagnose the shutdown report. Its results belong to a follow-up.
