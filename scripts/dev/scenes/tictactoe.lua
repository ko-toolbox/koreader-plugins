-- Produces tictactoe.koplugin/images/tictactoe.png (English README screenshot):
-- an ultimate game in progress against the computer, one small board won by
-- each side, X (the player) to move in a framed board.
-- cd "$KOREADER_EMU" && SEED=7 STATE_FILE=$REPO/scripts/dev/scenes/tictactoe.lua \
--   ./luajit $REPO/scripts/dev/render_screen.lua tictactoe out.png 758 1024 en
local scr, p = ...
p:saveSetting("players", 1)
p:saveSetting("player_num", 1)
p:saveSetting("difficulty", "hard")
scr.board:load({ version = 1, kind = "ultimate", moves = {
    41, 42, 50, 45, 79, 63, 80, 66, 26, 67, 31, 30, 19, 5, 43, 57,
    27, 76, 32, 39, 23, 15, 49, 28 } })
scr:repaint()
