-- Produces norinori.koplugin/images/norinori.png (English; French with `fr`):
-- an 8x8 Medium puzzle with rows 1-4 shaded as solved and a few cells of
-- rows 1-5 dotted as empty.
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/norinori.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua norinori out.png 1080 1440 en
local scr, p = ...
p:saveSetting("grid_n", 8)
p:saveSetting("difficulty", "medium")
scr:onNewGame()
local b = scr.board
local SHADE, DOT = 1, 2
local dots = 0
for r = 1, 5 do
    for c = 1, b.n do
        if r <= 4 and b.solution[r][c] == 1 then
            b:setMark(r, c, SHADE)
        elseif b.solution[r][c] ~= 1 and (r + c) % 3 == 0 and dots < 7 then
            b:setMark(r, c, DOT)
            dots = dots + 1
        end
    end
end
scr:_afterMove()
