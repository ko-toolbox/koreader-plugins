-- Produces chesspuzzles.koplugin/images/chesspuzzles.png: an adaptive puzzle
-- with both hint levels used, the piece to move and its square marked.
-- 1080x1440 at 300 dpi:
--   cd "$KOREADER_EMU" && RENDER_DPI=300 SEED=7 STATE_FILE=$REPO/scripts/dev/scenes/chesspuzzles.lua \
--     ./luajit $REPO/scripts/dev/render_screen.lua chesspuzzles out.png 1080 1440 en
local scr = ...
scr:onHint() -- marks the piece
scr:onHint() -- and the square it goes to
-- render_screen rebuilds the layout after the scene, which resets the status
-- line: keep the hint's message.
local msg = scr.status_text.text
local build = scr.buildLayout
function scr:buildLayout()
    build(self)
    self:updateStatus(msg)
end
