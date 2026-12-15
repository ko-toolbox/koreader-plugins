-- Produces navalduel.koplugin/images/navalduel.png (English; French with
-- `fr`): a 10x10 battle under way, "My shots" grid: a few misses, a hit, and
-- a two-cell ship sunk with the water around it marked.
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/navalduel.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua navalduel out.png 1080 1440 en
local scr, p = ...
local b = scr.board
b:startPlay()
-- The opponent's first shots at my fleet (whatever they hit).
for _i, rc in ipairs{ { 4, 4 }, { 7, 2 }, { 1, 8 } } do b:receive(rc[1], rc[2]) end
-- My shots, as the opponent answered them.
for _i, s in ipairs{
    { 3, 3, "miss" }, { 2, 9, "miss" }, { 6, 7, "hit" }, { 6, 8, "sunk" },
    { 9, 4, "hit" }, { 8, 1, "miss" }, { 1, 5, "miss" },
} do
    b:record(s[1], s[2], s[3])
end
scr.view = "shots"
p:saveSetting("view", "shots")
scr:save()
scr:rebuild()
