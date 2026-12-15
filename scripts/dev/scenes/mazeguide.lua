-- Produces mazeguide.koplugin/images/mazeguide.png (English; French with `fr`):
-- the guide's map of a Medium maze (game code of seed 7), with two pencil
-- marks where the guide thinks the explorer stands.
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/mazeguide.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua mazeguide out.png 1080 1440 en
local scr, p = ...
local dir = scr.plugin.path .. "/"
local Board = package.loaded[dir .. "board"] or assert(loadfile(dir .. "board.lua"))()
local Duo = require("duo")
local seed, level = 7, 2
p:saveSetting("level", level)
scr.board = Board.new{ seed = seed, level = level, role = "guide",
                       code = Duo.encode(seed, level, #Board.LEVELS) }
-- Pencil marks: the explorer's start and its first open neighbour.
local b, m = scr.board, scr.board.maze
local r, c = m.start[1], m.start[2]
b:toggleMark(r, c)
for _i, d in ipairs(Board.DIR_ORDER) do
    if not Board.wall(m, r, c, d) then
        b:toggleMark(r + Board.DIRS[d][1], c + Board.DIRS[d][2])
        break
    end
end
scr:save()
scr:rebuild()
