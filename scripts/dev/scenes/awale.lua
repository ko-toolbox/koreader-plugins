-- Produces awale.koplugin/images/awale.png: a game against the AI (Medium)
-- after a few moves on each side, some seeds captured, the player to move.
-- Both sides play the board's search at a fixed depth with a frozen clock,
-- so the moves are the same on every run.
-- 1080x1440 at 300 dpi:
--   cd "$KOREADER_EMU" && RENDER_DPI=300 SEED=7 STATE_FILE=$REPO/scripts/dev/scenes/awale.lua \
--     ./luajit $REPO/scripts/dev/render_screen.lua awale out.png 1080 1440 en
local scr = ...
local b = scr.board
local Board = getmetatable(b)
local opts = {
    level = { depth = 3, budget = 1, noise = 0 },
    rng = function() return 0.5 end,
    clock = function() return 0 end,
}
for _ply = 1, 10 do
    local p = b.turn
    local m = Board.chooseMove(b.pits, p, b.stores[p], b.stores[3 - p], opts)
    b:play(m)
end
scr.board_widget:refresh()
scr:updateStatus()
