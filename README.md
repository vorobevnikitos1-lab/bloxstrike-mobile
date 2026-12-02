# BloxStrike Mobile v2

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/vorobevnikitos1-lab/bloxstrike-mobile/6b745ad63b7c077837a09f56979a4d555665daa7/loader.lua"))()
```

This URL pins v2 to its commit, avoiding cached copies of v1. The main branch loader.lua also contains v2.

## Controls

- ESP: outlines, names, distance in studs.
- AIM: camera aim toward the closest eligible part within the screen circle. Initially off.
- TEAM CHECK: exclude teammates by explicit team attributes or Roblox Team. Turn off to diagnose a shared lobby team.
- VISIBLE ONLY: raycast visibility check for aim.
- FOV: cycle screen radius.
- X and minus: hide menu; the BS button opens it again. Hiding keeps enabled functions running.
- UNLOAD / STOP: disconnect callbacks and remove the menu, labels and highlights.
- Drag the title to reposition; the panel scales to fit the viewport.

## Resolution and diagnostics

Uses Player.Character first, then world Models linked to an actual player by exact username/UserId, identity attributes or Player/Owner ObjectValues. Supports models without Humanoid and falls back from head to root/torso/PrimaryPart. Dead Humanoids and explicit dead/health attributes are rejected. Arbitrary unlinked world models are not treated as players.

The status shows player, model, eligible target and screen counts. DIAGNOSTICS shows a resolved model path, or the world model count and local Character path when resolution fails. Errors remain visible in the menu and console; aim failure disables aim without destroying the GUI.

Zero resolved models with players present means the game's custom model association still needs to be identified. Zero eligible targets with models present can indicate a shared lobby Team; try TEAM CHECK off. Camera logic in the game may still overwrite camera aim.

## Validation

Compiled using official Luau. Behavioral tests against a simulated Roblox API cover standard characters, UserId/name-linked custom models without Humanoid, aiming without a local Character, visibility/team filters, death, toggle state, hide/reopen, FOV, small viewport, error isolation, repeated execution and unload cleanup.

These are local simulated tests, not in-game verification. BloxStrike and Delta runtime compatibility remains unverified. No automatic firing.
