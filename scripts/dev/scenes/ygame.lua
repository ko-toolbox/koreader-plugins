-- Produces ygame.koplugin/images/ygame.png (English): a two-player game of Y
-- on the 11-row board, 36 stones down, Black to move, White's last stone
-- marked.
-- 1080x1440 at 300 dpi:
--   cd "$KOREADER_EMU" && RENDER_DPI=300 SEED=7 STATE_FILE=$REPO/scripts/dev/scenes/ygame.lua \
--     ./luajit $REPO/scripts/dev/render_screen.lua ygame out.png 1080 1440 en
local scr, p = ...
p:saveSetting("players", 2)
p:saveSetting("size", 11)
-- Fixed moves (row, cell in the row), Black and White alternating; the
-- last one is White's.
local BLACK = { { 1, 1 }, { 2, 2 }, { 4, 3 }, { 5, 1 }, { 5, 3 }, { 6, 3 }, { 6, 4 }, { 6, 5 }, { 7, 2 },
                { 8, 4 }, { 9, 7 }, { 9, 9 }, { 10, 4 }, { 10, 5 }, { 10, 9 }, { 11, 4 }, { 11, 7 }, { 11, 10 } }
local WHITE = { { 3, 2 }, { 3, 3 }, { 4, 4 }, { 5, 4 }, { 7, 4 }, { 7, 7 }, { 8, 7 }, { 9, 2 }, { 9, 3 },
                { 9, 4 }, { 10, 2 }, { 10, 6 }, { 10, 7 }, { 10, 8 }, { 11, 3 }, { 11, 5 }, { 11, 9 }, { 9, 8 } }
scr:onNewGame()
local b = scr.board
for i = 1, #BLACK do
    assert(b:play(BLACK[i][1], BLACK[i][2]) == "placed")
    assert(b:play(WHITE[i][1], WHITE[i][2]) == "placed")
end
scr.plugin:saveState(scr:serializeState())
scr.board_widget:refresh(scr)
scr:updateStatus()
