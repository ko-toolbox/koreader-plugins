-- Produces signpost.koplugin/images/signpost.png (English): a 6x6 Medium grid
-- with nine links made (two chains tied to given numbers, two floating ones
-- labelled with letters) and a cell selected, its reachable cells outlined.
-- 1080x1440 at 300 dpi:
--   STATE_FILE=$PWD/scripts/dev/scenes/signpost.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua signpost out.png 1080 1440 en
local scr, p = ...
p:saveSetting("grid_n", 6)
p:saveSetting("difficulty", "medium")
scr:onNewGame()
local b = scr.board
-- The solution path, from the cell nothing leads to.
local into = {}
for a = 1, b.N do into[b.sol_succ[a]] = true end
local path, cell = {}, nil
for c = 1, b.N do if not into[c] then cell = c end end
while cell and cell ~= 0 do
    path[#path + 1] = cell
    cell = b.sol_succ[cell]
end
-- Links i -> i+1 along the path (SEED=7: 1, 4, 26 are givens; 13-15 and
-- 29-30 are free and show letters).
for _i, i in ipairs({ 1, 2, 3, 13, 14, 23, 24, 25, 29 }) do
    assert(b:linkCells(path[i], path[i + 1]))
end
b:setSelection(b:rcOf(path[19]))
p:saveState(b:serialize())
scr:_updateUndoButton()
scr.board_widget:refresh()
scr:updateStatus()
