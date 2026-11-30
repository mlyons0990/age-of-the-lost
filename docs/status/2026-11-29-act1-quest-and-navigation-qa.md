# Act 1 quest and navigation verification

Task D1, Prompts 18 and 34, production blueprint v2.2. Codex GPT-6.2 Sol, reasoning effort unavailable in the runtime. Integrator review pending. Checked the gameplay and art repositories and recent uploads in the accessible AOTL Drive folders. No newer upload changed this test baseline. No credits spent.

## Test build

Godot 4.6.3 on Linux. Gameplay runtime from `80c5cf3` with the pinned artwork `a44b5e6`. The branch at `1a0ec51` adds developer QA screenshots and test options that leave the gameplay runtime intact. The initial combined checkout uses the recovery and UI changes from PR #82 and the lazy visibility links from the original PR #86. The later local checkout adds the two fixes from PR #86 through `93853d0`. The runs use fresh user-data directories and imported assets.

## Evidence

| Check | Result |
|---|---|
| Quest-state campaign with enemy physics disabled | 322/322 assertions pass before and after the artwork cleanup change. Includes normal quest unlocks, all 15 reconstructed collection items, Lorecasting, the finale and 28 world map zones. The earlier run records a shutdown warning. The rerun with both PR #86 fixes has no warnings or errors. |
| Kingsroad recovery on combined checkout | 13/13 checks pass with no errors or warnings in this run. The recovery test includes ConfigFile save/reload and duplicate pickup prevention. |
| Crownsfall input events | 13/13 checks pass. The real scene receives click-to-move, Space dodge, I inventory and Tab overlay inputs. Clicking Mira and her response unlocks Kingsroad and grants the expected reward. The dialogue fixture places the player within talk range before sending the click. |
| Failed chase search | Original requests 20 paths in 20 physics ticks. Fixed requests one, retries when the existing cooldown expires and resumes immediately when a direct route opens. All four checks pass on the candidate. |
| Pending artwork loads on scene exit | Original releases 0/4 requests. Candidate releases 4/4 with a clean targeted run. The same drain runs before rebuilding zone artwork. A broader verbose probe still reports an ObjectDB warning. |

The campaign fixture uses assisted travel, attacks and quest turn-ins. The optional `--disable-enemy-physics` switch preserves an independent quest-state check while the default fixture continues to exercise enemy AI. Combat pacing, interactive pathfinding latency, a normal player walkthrough, character animation captures and Living World acceptance remain open. PRs #82 and #86 remain drafts.

## Reproduce

Set fresh writable `XDG_DATA_HOME`, `XDG_CONFIG_HOME` and `XDG_CACHE_HOME` when running on the Linux workspace.

```sh
godot --headless --path game/crownsfall_lootslice --script tests/verify_act1_recovery_campaign.gd -- --act=1 --disable-enemy-physics
godot --headless --path game/crownsfall_lootslice --script tests/verify_crownsfall_inputs.gd
godot --headless --path game/crownsfall_lootslice --script tests/verify_tile_request_cleanup.gd
python tools/act1_navigation/chase_retry/prepare.py game/crownsfall_lootslice/scripts/game/monster.gd /tmp/aotl-chase
godot --headless --path /tmp/aotl-chase --script test.gd
```

The next diagnostic is an AI-enabled run with the updated PR #86. Profile failed and successful route calls on painted zones if it still stalls. Keep the Citadel recovery, HUD art, and class refinement work on their assigned branches.

The earlier run with enemy physics active timed out after 900 seconds with 145 passing assertions and zero logged assertion failures. The updated run started with the chase retry and artwork cleanup changes in PR #86. Its result remains pending.

[Verified Drive QA bundle](https://drive.google.com/file/d/11u9TgwVBKbwBa7F5LY6vL9uYAo5nq8yO/view)
