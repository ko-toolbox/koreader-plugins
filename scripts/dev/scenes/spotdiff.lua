-- Produces spotdiff.koplugin/images/spotdiff.png (English): a Medium game seen
-- from grid A, one mistake and three differences found (a fixed game seed, as
-- if both readers had joined with the same code). 1080x1440 at 300 dpi:
--   STATE_FILE=$PWD/scripts/dev/scenes/spotdiff.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua spotdiff out.png 1080 1440 en
local scr = ...
local dir = scr.plugin.path .. "/"
local Board = package.loaded[dir .. "board"] or assert(loadfile(dir .. "board.lua"))()
scr.board = Board.new{ seed = 4821, level = 2, role = "a", code = 4821 }
scr:save()
scr:rebuild()
local b = scr.board
-- Differences in reading order, and a cell of row 4 that is not one.
local diffs, same = {}, nil
for r = 1, b.n do
    for c = 1, b.n do
        if b.diff[r][c] then diffs[#diffs + 1] = { r, c }
        elseif not same and r == 4 then same = { r, c } end
    end
end
scr:onCellTapped(same[1], same[2])
for _i, i in ipairs({ 1, 4, 6 }) do scr:onCellTapped(diffs[i][1], diffs[i][2]) end
