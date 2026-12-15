-- Produces stopwatch.koplugin/images/stopwatch.png (English): the Timers tab
-- with five kitchen timers (running, done, paused, ready). The plugin's clock
-- is frozen at 17:03:33 local time, so the times shown never depend on when
-- or where the render runs. 1080x1440 at 300 dpi:
--   STATE_FILE=$PWD/scripts/dev/scenes/stopwatch.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua stopwatch out.png 1080 1440 en
local scr, p = ...
local dir = scr.plugin.path:gsub("/?$", "/")
local Clock = package.loaded[dir .. "clock"] or assert(loadfile(dir .. "clock.lua"))()
local NOW = os.time{ year = 2026, month = 12, day = 15, hour = 17, min = 3, sec = 33 }
Clock.now = function() return NOW end
local fr = p:getSetting("lang") == "fr"
local m = scr.model
local function timer(name, minutes) return m:addTimer(name, minutes * 60) end
local pasta = timer(fr and "Pâtes" or "Pasta", 10)
pasta:start(NOW - 153)                                  -- 7:27 left
local tea = timer(fr and "Thé" or "Tea", 4)
tea.state, tea.remaining, tea.done_at = "done", 0, NOW - 153
local oven = timer(fr and "Four" or "Oven", 45)
oven:start(NOW - 600)
oven:pause(NOW)                                         -- 35:00 left
timer(scr:nextTimerName(300), 5)
local laundry = timer(fr and "Lessive" or "Laundry", 100)
laundry:start(NOW - 630)                                -- 1:29:30 left
p:saveSetting("mode", "timers")
scr.mode = "timers"
scr:commit()
