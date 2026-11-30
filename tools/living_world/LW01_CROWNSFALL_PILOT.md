# Act 1 Living World pilot

P-LW-01 and Prompt 18, blueprint v2.2. Task LW-01 Crownsfall lifecycle pilot. Codex GPT-6.2 Sol, effort unavailable. Integrator review pending. Checked current GitHub gameplay and artwork revisions and recent Drive uploads. Issue #84 was open and unassigned. Zero spend.

The optional `--living-world-preview` flag loads a zone profile and binds a small mist emitter to the authored Citadel Falls map landmark. The game scene owns the controller. Changing zones frees prior emitters. Distance, quality, and reduced-motion controls limit particle emission. The profile references existing world coordinates and the particles use an original procedural radial gradient.

Review base: PR #86 at `93853d00c20227066c6226c7fa5e6084d938bb89`. Local QA combined that base with the PR #82 quest and UI fixes and pinned art `a44b5e6`. Gameplay and navigation source files retain the existing behavior. The game scene wiring, new profile, controller and test are on the pilot branch.

## Evidence

- Godot 4.6.3 on Linux, isolated user data. Final opt-in lifecycle test passed 9/9. Nearby and distant emission, quality limits, reduced motion, off mode, removal on travel, single recreation on return and opening quest state all checked. The first run logged a shutdown ObjectDB warning. The repeat logged no warning or error.
- Crownsfall input fixture passed 13/13 with the preview enabled and 13/13 with the default configuration. Includes movement, dodge, inventory, map, and Mira's real dialogue input.
- Headless results cover runtime behavior. Placement, depth and readability in rendered output are pending visual review.

## Remaining to complete Act 1

The pilot is the first Crownsfall effect. Quality and reduced motion are script controls in this preview. The settings panel, water masks and flow, lanterns, ambience audio and volume, contextual reactions, representative captures, performance comparison, and scene acceptance still need work. Review the Crownsfall effect at gameplay zoom before rolling profiles out to other Act 1 zones. The assisted campaign and input checks leave a normal-input Act 1 walkthrough to complete.

Run the pilot regression with:

```sh
godot --headless --path game/crownsfall_lootslice --script tests/verify_living_world_preview.gd -- --living-world-preview
```
