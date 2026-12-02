-- BloxStrike Mobile / Shitaro source port.
local url = "https://raw.githubusercontent.com/vorobevnikitos1-lab/bloxstrike-mobile/f582752d6e9e6a19a685b6017f872c59d6325abf/shitaro-mobile.lua"
local ok, source = pcall(game.HttpGet, game, url)
assert(ok and type(source) == "string" and #source > 0, "Shitaro: download failed: " .. tostring(source))
local run, err = loadstring(source, "@shitaro-mobile")
assert(run, "Shitaro: compile failed: " .. tostring(err))
return run()
