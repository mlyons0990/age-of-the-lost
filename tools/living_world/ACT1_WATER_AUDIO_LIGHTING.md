# Act 1 water, audio and lighting

P-LW-01 and Prompts 05/18, production blueprint v2.2. Tasks LW-02, LW-03 and the positional water portion of LW-05. Codex GPT-6.2 Sol, effort unavailable. Continued PR #93. Gameplay `1a0ec51` and artwork `a44b5e6`. Tested with the PR #82 quest/UI fixes and PR #86 lifecycle changes. Cost zero.

## Authored sources

- Crownsfall has four water masks across Citadel Falls, the garden cascade and two fountain basins. Twelve bounded effect roots include the existing falls mist, four plaza lamps, two gate sconces and a quay lantern.
- Sunken Chapel has a bridge cascade, a flooded basin, four lamps and the altar brazier. The basin retains intentional silence, with positional audio at the visible bridge cascade.
- The original synth generates distinct looping waterfall and fountain sounds. The listener gets native positional attenuation and a smooth gain fade. The game releases the voices with the zone.
- Water effects use local triangulated artwork coordinates. The light halo sits over the painted bulb. A small elevated light affects nearby 3D actors. Light energy varies gently and holds steady with reduced motion. Low quality retains the halo and skips actor lights.
- Options → Game exposes ambience volume, off/low/medium/high quality and reduced environmental motion in preview mode. Options use the existing settings store.

## Evidence and remaining scope

- Combined runtime suite passed 22/22 on Godot 4.6.3, including water, saved settings, audio start/fade/stop, light response, scene cleanup, the Sunken Chapel profile and return to Crownsfall. Zero logged warnings or errors.
- The existing lifecycle suite passed 9/9 with an ObjectDB warning at exit. The Crownsfall input and dialogue suite passed 13/13.
- Four viewpoints have 1920×1080 captures with effects off, on, and at a later rendered frame. The player stands at walkable authored locations. Mesa llvmpipe logged compatibility warnings for VSync and an existing HUD MSAA setting. The audio device was set to Dummy for captures. The archived WAVs are the generated source loops, and headless checks verify placement, gain and lifecycle.
- The effects are scoped to two Act 1 zones. Full visual signoff, representative hardware profiling, perceptual listening, the remaining Act 1 environments, and the Living World release gate remain pending.

## Run

Start Godot with `-- --living-world-preview`, open Crownsfall, and use Options → Game. To verify from the project directory:

```sh
godot --headless --path . --script tests/verify_act1_ambience.gd -- --living-world-preview
godot --path . --resolution 1920x1080 --script tests/capture_act1_ambience.gd -- --living-world-preview --out=/absolute/capture/folder
godot --path . --resolution 1920x1080 --script tests/capture_act1_ambience.gd -- --living-world-preview --chapel --out=/absolute/capture/folder
```
