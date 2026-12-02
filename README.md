# BloxStrike Mobile — Shitaro source port

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/vorobevnikitos1-lab/bloxstrike-mobile/main/watermark.lua"))()
```

The full user-provided shitaro.txt has been ported with original attribution, all 83 module factories, the module loader, and original GUI. Original feature groups include aim/silent aim, trigger, player/world visuals, movement, misc/combat, skins, settings and configurations. These are source-preserved features, not an assertion that every feature works in the current game/executor.

## Mobile changes

- MENU is attached to the visible shitaro.lol watermark in the FPS/ping stats bar, matching the user's screenshot. It is not attached to the hidden main-window title.
- The watermark layout reserves space after the title, so the button does not cover statistics. The clickable control is a direct child of the original ScreenGui above the watermark's drag hitbox.
- Hiding the main menu does not hide this button. If the watermark itself is disabled, an already-positioned button retains its last position. Unload removes the button and its reserved space.
- It reuses the running source and removes the previous header/PlayerGui helpers. If no source is running, it loads the pinned source first.
- Local simulated tests cover exact watermark lookup, layout space, hitbox priority, open/close, movement, retention, rerun and cleanup. Actual phone visibility remains unverified.

- SH MENU toggles the original menu; X in its header hides it.
- STOP invokes the original lifecycle cleanup and removes the added controls.
- The original mobile launcher and settings Unload are retained.
- GUI host and cloneref have fallbacks where available APIs permit.
- ESP master, boxes and highlight default to enabled. Tracker retains its original enabled default.
- Startup errors show the failing module and traceback in a selectable on-screen dialog. Frame errors are shown below the mobile toolbar and logged with a bounded deduplication cache.
- The previous BloxStrikeMobileTools GUI is unloaded before startup.

## ESP and hidden players

The preserved tracker uses game-specific character state, snapshots, spawn data, and visible/estimated states. It references workspace.Characters, ReplicatedStorage._PVS_CulledCharacters, the Combatants registry, and the game's CharacterResolver and MovementV2 modules. Estimated hidden-player positions can become stale, accumulate uncertainty or expire. This does not guarantee precise live coordinates for every player over the entire map.

## Setup and dependencies

Run in the target BloxStrike client using an executor compatible with the original source's Drawing/DrawingImmediate, module require and hook APIs. Exact Delta API support is unverified. Missing game modules or a game update may disable or break individual features. The source retains its external asset downloads and optional Shitaro configuration-sharing API; the loader's executable payload is pinned to the reviewed GitHub commit.

## Verification

Official Luau compilation passed for the full port and loader. Local simulated tests passed for the original module registry/cache, named module errors, team filtering, live-to-culled tracking, prediction, snapshot updates, death, bot resolution in live/culled folders, and the added mobile open/hide/stop controls. Tests do not execute networking, gameplay hooks or the original full GUI in a real client.

Published payload was fetched anonymously with HTTP 200 and matched the local file exactly by SHA-256: 449940148E607099FAF56CF46A71CF2E59B851AE7B1D5AE179C8289BC1130845.

Full in-game execution in BloxStrike/Delta has not been verified. If an error appears, provide the complete displayed module/error text.

The earlier v2 implementation remains available in repository history.
