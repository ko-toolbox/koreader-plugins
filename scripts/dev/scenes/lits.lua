-- Produces lits.koplugin/images/lits.png (English; French with `fr`): an 8x8
-- Medium puzzle with its top half solved (every shaded cell of rows 1-4).
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/lits.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua lits out.png 1080 1440 en
local scr, p = ...
p:saveSetting("grid_n", 8)
p:saveSetting("difficulty", "medium")
scr:onNewGame()
local b = scr.board
for r = 1, 4 do
    for c = 1, b.n do
        if b.solution[r][c] == 1 then scr:onCellAction(r, c) end
    end
end
