# Act 1 route follow-up

Task D1, Prompts 18 and 34, blueprint v2.2. Godot 4.6.3 on Linux. Codex GPT-6.2 Sol, effort not exposed. Review pending. Cost zero.

## Developer uploads reconciled

The tested gameplay branch still points to `1a0ec51`, with artwork pinned at `a44b5e6`. The separate design branch advanced to `c20dcda`, adding the approved elemental damage dictionary and progression, Lorecasting and item-design documents. The procedural loot branch advanced to `1f75b8e`, with combat text preview, class resource, damage, item affix and level-cap work. Drive now has updated production and class compendia and a new Lorecasting spell compendium. Preserve current quest/skill IDs when reconciling those changes. The Act 1 navigation tests use the gameplay branch and PRs #82/#86. The separate combat and design branches retain their own review scope.

## Finished checks

- The existing visibility pathfinder completed 322/322 Act 1 assertions, with enemy physics enabled and no errors or warnings. It took 943.04 seconds in this workspace.
- The initial optional native pathfinder completed the same assertions in 167.04 seconds. These runs were under different load and do not establish a controlled speed ratio.
- Across every authored Act 1 entrance to the collection zones, smoothing yielded two routes that failed the existing segment-clearance checks. The candidate retries through portal centres and validates the alternate path with the same checks. All 39 entrance-to-item checks now pass. The controller followed the formerly rejected 122-metre Kingsroad route.
- The post-fix campaign completed 322/322 assertions with enemy physics enabled, including all 15 recovery items and the finale. It logged one ObjectDB warning at shutdown. It accepted 82 and rejected 58 non-direct requests. A diagnostic run before the portal fallback found that 53 of 64 rejections had insufficient clearance at an endpoint, with 11 in an intermediate or destination connector. These are mixed player and enemy queries.
- The published candidate remains opt-in with `--painted-navigation-mesh`. Earlier candidate checks include 27 clean painted-zone bakes, 13 Crownsfall input checks and 4 of 4 queued artwork loads released during scene exit.

The campaign fixture uses assisted travel, attacks and turn-ins. A normal-input walkthrough and Living World acceptance remain outstanding. The source scan found Crownsfall environment art and portal effects but no shared Living World controller in the tested checkout. Issue #84 remains open. Continue that audit using the Crownsfall-first scope and established ownership rules.

## Reproduce

```sh
godot --headless --path game/crownsfall_lootslice --script tests/verify_painted_collection_routes.gd
godot --headless --path game/crownsfall_lootslice --script tests/verify_painted_route_motion.gd -- --painted-navigation-mesh --crownsfall-arrival
godot --headless --path game/crownsfall_lootslice --script tests/verify_act1_recovery_campaign.gd -- --act=1 --painted-navigation-mesh
```

Use PR #91 at runtime commit `c8aaa2a` with PR #82 applied for the combined result. Use fresh user data for each run.
