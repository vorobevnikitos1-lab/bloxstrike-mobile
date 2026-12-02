-- Shitaro movement V6: persistent toggles and jump-cycle strafe.
local url = "https://raw.githubusercontent.com/vorobevnikitos1-lab/bloxstrike-mobile/eb3b8471c3031d609bd63d4538aee6a70cfa5bfe/shitaro-movement-v6.lua"
local ok, source = pcall(game.HttpGet, game, url)
assert(ok and type(source) == "string" and #source > 0, "Shitaro V6: download failed: " .. tostring(source))
local run, err = loadstring(source, "@shitaro-movement-v6")
assert(run, "Shitaro V6: compile failed: " .. tostring(err))
return run()
