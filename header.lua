-- MENU beside the visible shitaro.lol watermark.
local url = "https://raw.githubusercontent.com/vorobevnikitos1-lab/bloxstrike-mobile/df62ce872059b1253ac72f940750a6f818b274fc/watermark.lua"
local ok, source = pcall(game.HttpGet, game, url)
assert(ok and type(source) == "string" and #source > 0, "Shitaro: download failed: " .. tostring(source))
local run, err = loadstring(source, "@shitaro-watermark")
assert(run, "Shitaro: compile failed: " .. tostring(err))
return run()
