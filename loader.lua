-- MENU remains beside the original Shitaro title.
local url = "https://raw.githubusercontent.com/vorobevnikitos1-lab/bloxstrike-mobile/ee7b15c549eff633babc177ffb8a29aa88acc934/header.lua"
local ok, source = pcall(game.HttpGet, game, url)
assert(ok and type(source) == "string" and #source > 0, "Shitaro: download failed: " .. tostring(source))
local run, err = loadstring(source, "@shitaro-header")
assert(run, "Shitaro: compile failed: " .. tostring(err))
return run()
