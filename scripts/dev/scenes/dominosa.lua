-- Produces dominosa.koplugin/images/dominosa.png (English): a hard 7x8 grid
-- (0 to 6) part-solved: the top rows' dominoes placed, two dominoes showing
-- the same pair, a "no domino here" barrier and a cell waiting for its partner.
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/dominosa.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua dominosa out.png 1080 1440 en
local scr, p = ...
p:saveSetting("max_digit", 6)
p:saveSetting("difficulty", "hard")
scr:onNewGame()
local b = scr.board
-- Solution dominoes, row by row, until 12 are down.
local placed = 0
for id = 1, b.rows * b.cols do
    local q = b.solution[id]
    if placed < 12 and q and not b.partner[id] and not b.partner[q] then
        b:toggleDomino(id, q)
        placed = placed + 1
    end
end
-- One wrong domino lower down repeats a pair already placed (both show dark
-- in the grid and the pair table).
local used = {}
for a, q in pairs(b.partner) do used[b:pairOf(a, q)] = true end
local wrong
for r = 4, b.rows - 1 do
    for c = 1, b.cols - 1 do
        local a, q = b:cellId(r, c), b:cellId(r, c + 1)
        if not wrong and b.solution[a] ~= q and used[b:pairOf(a, q)] then wrong = { a, q } end
    end
end
if wrong then b:toggleDomino(wrong[1], wrong[2]) end
-- A barrier near the bottom-right corner.
b:toggleBarrier(b:cellId(b.rows, b.cols - 1), b:cellId(b.rows, b.cols))
scr:afterMove(true)
-- Select the bottom-left cell, as if about to place its domino.
b.selected = b:cellId(b.rows, 1)
scr:refreshBoard()
