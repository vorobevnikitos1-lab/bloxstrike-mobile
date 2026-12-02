# BloxStrike Mobile — movement V6

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/vorobevnikitos1-lab/bloxstrike-mobile/main/shitaro-movement-v6.lua"))()
```

Full Shitaro source with original attribution and all 83 module factories. The M5 GUI, watermark and MENU [5] placement are preserved. Startup console marker: SHITARO MOVEMENT V6: starting.

## Movement controls

Open misc → movement.

- bhop (toggle): enable once. Hold the normal jump button to repeat jumps on landing; release it to stop requesting more jumps. The feature remains enabled.
- auto strafe (jump): enable once. A jump press starts air steering for that jump cycle; releasing the jump button does not stop steering mid-air. Landing clears the cycle, so simply falling from a ledge without a new jump press does not activate it.
- strafe strength: 0–100%, default 100. Zero preserves joystick input.
- These two feature bindings are Toggle-only, including imported profiles. Their context menu offers only Toggle. Other controls retain their original modes.

Air steering keeps a stable side, responds to joystick/camera turns, normalizes wish input, and includes a small forward component based on planar speed. Ground movement and non-walking movement modes are preserved. Jump detection uses both the game's JumpInputDown and the original command's jump bit. No direct velocity/WalkSpeed overrides are added.

## Processing optimizations

The movement handler returns immediately when all movement helpers are disabled. The new strafe math avoids temporary Vector3 allocations and no longer flips side on alternating server ticks. It adds no GUI scans, render callbacks, raycasts or extra simulation steps. Existing anti-aim and command-sample hooks remain in the original input path. These are computational changes, not a measured FPS improvement.

## Validation

Official Luau compilation passed. Local tests execute the actual patched SampleInput wrapper against a simulated game API, covering disabled fast path, persistent feature state, touch-field/command jump input, landing/air edges, tap-to-landing steering, stable side, zero strength, ground/non-walking preservation and unload restoration. Published raw source returned HTTP 200 and matched the local compiled file exactly by SHA-256.

In-game jump timing, speed gain and FPS in the user's BloxStrike/Delta setup have not been measured. Final movement speed remains dependent on the game's simulation.

## Other preserved features

Original aim/silent aim, trigger, player/world visuals, misc/combat, skins, configuration and source asset downloads remain. Exact executor API and current game-module compatibility is not fully verified. Hidden-player tracking uses live and estimated positions; estimates can become stale, accumulate uncertainty or expire.

The native MENU [5] button remains beside the shitaro.lol M5 watermark. X hides the main window; STOP/settings Unload invoke cleanup. The M5 label identifies the preserved GUI, while the console marker identifies movement V6. The four short loader entry points forward to a pinned V6 commit. Earlier full builds remain in the repository.
