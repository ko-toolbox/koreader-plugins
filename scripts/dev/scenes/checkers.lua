-- Produces checkers.koplugin/images/checkers.png: a game against the AI
-- (Medium) after ten turns, Black to move with a piece selected and its
-- target squares marked. Both sides play the engine with no noise and a
-- budget it never reaches, so the moves are the same on every run.
-- 1080x1440 at 300 dpi:
--   cd "$KOREADER_EMU" && RENDER_DPI=300 SEED=7 STATE_FILE=$REPO/scripts/dev/scenes/checkers.lua \
--     ./luajit $REPO/scripts/dev/render_screen.lua checkers out.png 1080 1440 en
local scr = ...
local AI = package.loaded[scr.plugin.path .. "/checkersai"]
local g = scr.game
for _turn = 1, 10 do
    local side = g:whose_turn()
    local d = side == 1 and 4 or 3
    repeat -- a multi-jump is several moves of the same turn
        local m = AI.best_move(g, d, 100, { depth = d, budget = 100, noise = 0 })
        if not m then break end
        g:move(m[1], m[2])
    until not g:is_mid_jump() or g:whose_turn() ~= side
end
local moves = g:get_possible_moves()
scr.selected = moves[#moves][1]
scr.board_widget:refresh()
scr:updateStatus()
