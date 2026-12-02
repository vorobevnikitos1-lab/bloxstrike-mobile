-- Full Shitaro M5; MENU is built by the watermark constructor.
local url = "https://raw.githubusercontent.com/vorobevnikitos1-lab/bloxstrike-mobile/a0409d991d85e7cfeb5bc418c4a34848ca2b5172/shitaro-menu-v5.lua"
local ok, source = pcall(game.HttpGet, game, url)
assert(ok and type(source) == "string" and #source > 0, "Shitaro M5: download failed: " .. tostring(source))
local run, err = loadstring(source, "@shitaro-menu-v5")
assert(run, "Shitaro M5: compile failed: " .. tostring(err))
return run()
