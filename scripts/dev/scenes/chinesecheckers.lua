-- Produces chinesecheckers.koplugin/images/chinesecheckers.png: a star game
-- for four (you and three computers, Medium) after six rounds, your piece
-- selected with the holes it can reach marked. Every side plays the Medium
-- AI, which has no randomness.
-- 1080x1440 at 300 dpi:
--   cd "$KOREADER_EMU" && RENDER_DPI=300 SEED=7 STATE_FILE=$REPO/scripts/dev/scenes/chinesecheckers.lua \
--     ./luajit $REPO/scripts/dev/render_screen.lua chinesecheckers out.png 1080 1440 en
local scr, p = ...
local AI = package.loaded[scr.plugin.path .. "/ai"]
p:saveSetting("layout", "star")
p:saveSetting("players", 4)
scr.board = scr:newBoard()
local b = scr.board
for _ply = 1, 6 * b.players do
    local m = AI.chooseMove(b, "medium")
    b:move(m.from, m.to)
end
-- Select the player's piece that can reach the most holes.
local best, n_best = nil, 0
for cell, owner in pairs(b.holes) do
    if owner == b.turn then
        local n = 0
        for _to in pairs(b:destinations(cell)) do n = n + 1 end
        if n > n_best or (n == n_best and cell < best) then best, n_best = cell, n end
    end
end
scr:buildLayout()
scr:setSelection(best)
scr.board_widget:refresh(scr)
