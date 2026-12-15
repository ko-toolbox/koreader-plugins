-- Produces detective.koplugin/images/detective.png: a Hard case (five of
-- each), the Who/Where grid half worked out, one wrong cross, and a hint
-- pointing at it.
-- 1080x1440 at 300 dpi (each language words the case its own way):
--   cd "$KOREADER_EMU" && RENDER_DPI=300 SEED=7 STATE_FILE=$REPO/scripts/dev/scenes/detective.lua \
--     ./luajit $REPO/scripts/dev/render_screen.lua detective out.png 1080 1440 en
local scr, p = ...
p:saveSetting("level", "hard")
scr.level = "hard"
scr:newCase()
local b = scr.board
local n = b.n
local function yesCol(r)
    for c = 1, n do if b:truth(1, r, c) then return c end end
end
-- Row 2 found: a dot, which crosses out the rest of its row and column.
b:cycle(1, 2, yesCol(2)); b:cycle(1, 2, yesCol(2))
-- Two more crosses that are right, then one that is wrong.
for _i, r in ipairs{ 1, 4 } do
    for c = 1, n do
        if b:getMark(1, r, c) == 0 and not b:truth(1, r, c) then b:cycle(1, r, c); break end
    end
end
b:cycle(1, 3, yesCol(3))
scr:onHint()
-- render_screen rebuilds the layout after the scene, which resets the status
-- line: keep the hint's message.
local msg = scr.status_text.text
local build = scr.buildLayout
function scr:buildLayout()
    build(self)
    self:updateStatus(msg)
end
