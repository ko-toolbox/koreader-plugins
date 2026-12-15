-- Produces tatami.koplugin/images/tatami.png (English): an 8x8 Medium
-- Tatami part-way through, the top two rows filled in, two cells carrying
-- pencil notes, one of them selected.
-- 1080x1440 at 300 dpi:
--   cd "$KOREADER_EMU" && RENDER_DPI=300 SEED=7 STATE_FILE=$REPO/scripts/dev/scenes/tatami.lua \
--     ./luajit $REPO/scripts/dev/render_screen.lua tatami out.png 1080 1440 en
local scr, p = ...
p:saveSetting("grid_n", 8)
p:saveSetting("difficulty", "medium")
scr:onNewGame()
local b = scr.board
-- The player has solved the top two rows (and a few cells below them).
local function fill(r, c)
    if not b:isGiven(r, c) then
        b:setSelection(r, c)
        scr:onDigit(b.solution[r][c])
    end
end
for r = 1, 2 do
    for c = 1, b.n do fill(r, c) end
end
fill(3, 5); fill(6, 2)
-- Two cells of row 4 are narrowed down to two candidates, in note mode:
-- the right digit and the next one.
scr:toggleNoteMode()
for _i, c in ipairs{ 1, 2 } do
    local v = b.solution[4][c]
    b:setSelection(4, c)
    scr:onDigit(math.min(v, b.N - 1)); scr:onDigit(math.min(v, b.N - 1) + 1)
end
scr:toggleNoteMode()
scr:onCellTap(4, 2)
