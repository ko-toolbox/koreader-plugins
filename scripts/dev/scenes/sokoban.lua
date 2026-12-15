-- Produces sokoban.koplugin/images/sokoban.png (English): an Intermediate
-- level part-solved along its stored solution, then a hint asked: the box to
-- push next is marked, and the square it goes to. 1080x1440 at 300 dpi:
--   STATE_FILE=$PWD/scripts/dev/scenes/sokoban.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua sokoban out.png 1080 1440 en
local scr, p = ...
local BAND, INDEX, PUSHES = "intermediate", 43, 7
p:saveSetting("difficulty", BAND)
scr:_startLevel(BAND, INDEX)
scr:_relayout()
local b = scr.board
local DIRS = { u = { -1, 0 }, d = { 1, 0 }, l = { 0, -1 }, r = { 0, 1 } }
local sol = b.stored_solution
local i = 0
while b.pushes < PUSHES do
    i = i + 1
    local d = DIRS[sol:sub(i, i):lower()]
    scr:moveDir(d[1], d[2])
end
scr:onHint()
-- render_screen.lua rebuilds the layout after the scene, which resets the
-- status line: show the hint's message again after that rebuild.
local msg = scr:describeHintStep(nil, 1)
local build = scr.buildLayout
scr.buildLayout = function(self, ...)
    build(self, ...)
    self:updateStatus(msg)
end
