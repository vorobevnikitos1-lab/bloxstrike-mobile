-- Persistent mobile launcher for the preserved Shitaro source.
local url = "https://raw.githubusercontent.com/vorobevnikitos1-lab/bloxstrike-mobile/512454dcca7267f83baa52ade51398ba4bb992b2/menu.lua"
local ok, source = pcall(game.HttpGet, game, url)
assert(ok and type(source) == "string" and #source > 0, "Shitaro: download failed: " .. tostring(source))
local run, err = loadstring(source, "@shitaro-menu")
assert(run, "Shitaro: compile failed: " .. tostring(err))
return run()
