-- Produces lightsout.koplugin/images/lightsout.png (English; French with `fr`):
-- a 7x7 Medium board, two presses of the optimal plan already played.
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/lightsout.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua lightsout out.png 1080 1440 en
local scr, p = ...
p:saveSetting("grid_n", 7)
p:saveSetting("difficulty", "medium")
scr:onNewGame()
-- Press the first two cells of the optimal plan, in reading order.
local pressed = 0
local plan = scr.board:getPlan()
for r = 1, scr.board.rows do
    for c = 1, scr.board.cols do
        if pressed < 2 and plan[r][c] then
            scr:onCellAction(r, c)
            pressed = pressed + 1
        end
    end
end
