-- Produces klotski.koplugin/images/klotski.png (English): the first Classic
-- level, a few moves into the solution, with a hint marking the next block
-- to move and where it goes.
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/klotski.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua klotski out.png 1080 1440 en
local scr, p = ...
p:saveSetting("difficulty", "classic")
scr:_startLevel("classic", 1)
scr:buildLayout()
-- Hints: a first tap marks the block, a second plays it. Three moves are
-- played, then the fourth is only marked.
for _i = 1, 3 do
    scr:onHint()
    scr:onHint()
end
scr:onHint()
-- render_screen.lua rebuilds the layout after the scene, which resets the
-- status line: keep the hint's message on it.
local build = scr.buildLayout
function scr:buildLayout()
    build(self)
    self:updateStatus(self:describeHintStep(nil, 1))
end
