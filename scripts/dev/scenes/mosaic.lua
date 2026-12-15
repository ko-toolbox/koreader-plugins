-- Produces mosaic.koplugin/images/mosaic.png (English; French with `fr`): the
-- default 10x10 Medium puzzle partly solved (the first deductions the hint
-- finds), then a first Hint tap pointing at the next cell.
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/mosaic.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua mosaic out.png 1080 1440 en
local scr = ...
local b = scr.board
for _i = 1, 60 do
    local step = b:findHint()
    if not step or step.kind ~= "fill" then break end
    b:setCell(step.r, step.c, step.value)
end
scr:afterMove()
scr:onHint()
-- render_screen rebuilds the layout after the scene, which resets the
-- status line: keep the hint's message.
local msg = scr.status_text.text
local build = scr.buildLayout
scr.buildLayout = function(s)
    build(s)
    s:updateStatus(msg)
end
