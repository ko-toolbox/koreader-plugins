-- Produces stealthsubs.koplugin/images/stealthsubs.png (English): a 10x10 sea
-- (fixed game seed, as if both readers had joined with the same code), a few
-- turns in, on the Opponent view: the enemy surfaced in the bottom-left
-- quarter, then moved east, and the cells it can be in are shaded.
-- 1080x1440 at 300 dpi:
--   STATE_FILE=$PWD/scripts/dev/scenes/stealthsubs.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua stealthsubs out.png 1080 1440 en
local scr = ...
local dir = scr.plugin.path .. "/"
local Board = package.loaded[dir .. "board"] or assert(loadfile(dir .. "board.lua"))()
local b = Board.new{ seed = 3517, variant = 2, code = 3517 }
scr.board = b
-- My submarine hides in the first water cell of the top-right quarter.
local placed
for r = 2, 4 do
    for c = 7, 9 do
        if not placed and Board.isWater(b.sea, r, c) then
            b:place(r, c)
            placed = true
        end
    end
end
-- Turns: theirs announced, mine played (each move of mine that fits).
local mine = { "s", "w" }
for i, d in ipairs({ "e", "e" }) do
    b:theyMove(d)
    if b:canMove(mine[i]) then b:move(mine[i]) end
end
b:theySurface(3)
b:theyMove("e")
scr.view = "them"
scr:save()
scr:rebuild()
