# BloxStrike Mobile — Shitaro M5

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/vorobevnikitos1-lab/bloxstrike-mobile/main/shitaro-menu-v5.lua"))()
```

This is the complete user-supplied Shitaro source with original attribution, all 83 module factories and its original GUI. Original feature groups include aim/silent aim, trigger, player/world visuals, movement, misc/combat, skins, settings and configurations. These are preserved features; current BloxStrike/Delta compatibility is not fully verified.

## MENU location and version

M5 creates MENU [5] directly in the original watermark constructor, alongside shitaro.lol in the FPS/ping bar. The visible watermark title is shitaro.lol M5. This full source is loaded directly; placement does not depend on scanning the GUI hierarchy or finding another script's global library.

The original watermark layout reserves room for the button. The clickable control is owned by the original ScreenGui and sits above the watermark's drag hitbox. It calls the original menu toggle, while the original GUI lifecycle owns its update and click connections. Closing the main window leaves the watermark control available while the watermark is shown.

Console startup marker: SHITARO MENU M5: starting. The visible M5 suffix distinguishes this published build from earlier code. The loader.lua, header.lua, watermark.lua and menu.lua entry points now forward to the pinned complete M5 source.

X hides the original main window; STOP and settings Unload remove the source's interfaces. ESP, boxes and highlight default to enabled. Source asset downloads and optional Shitaro configuration-sharing remain preserved.

## ESP and hidden players

The tracker uses game-specific character state, snapshots, spawn data, and visible/estimated states. It references workspace.Characters, ReplicatedStorage._PVS_CulledCharacters, Combatants, CharacterResolver and MovementV2. Estimated hidden-player positions can become stale, accumulate uncertainty or expire. Precise live coordinates for every player across the map are not guaranteed.

## Dependencies and verification

Requires the target BloxStrike client and executor APIs compatible with the original Drawing/DrawingImmediate, module require and hooks. Exact Delta API support is unverified. Missing game modules or updates can break individual features. Startup errors identify the failing module; runtime errors are displayed and logged.

Official Luau compilation passed. Local simulated tests passed for direct constructor placement, versioned button creation, layout, hitbox priority, hide/reopen, movement and lifecycle ownership. Earlier source-module tests covered the registry/cache, game teams, live-to-culled tracking, prediction, snapshots, death and bot resolution. These are simulated API checks, not in-game rendering verification.

The published full M5 raw URL returned HTTP 200 and matched the local compiled source exactly by SHA-256. Full in-game button visibility still requires user verification. If M5 is missing from the visible watermark after running this URL, provide the Delta console output to determine whether this build executed.
