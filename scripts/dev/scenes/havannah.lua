-- Produces havannah.koplugin/images/havannah.png (English): a side-6 game
-- against the computer after 28 stones, Black (the player) to move.
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/havannah.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua havannah out.png 1080 1440 en
local scr, p = ...
local dir = scr.plugin.path .. "/"
local AI = package.loaded[dir .. "ai"] or assert(loadfile(dir .. "ai.lua"))()
p:saveSetting("size", 6)
p:saveSetting("players", 1)
scr:onNewGame()
local b = scr.board
-- Both sides: a fixed playout budget with no real time cap, so the game is
-- the same on any machine (with SEED=7).
local cfg = { playouts = 200, max_time = 1000, explore = 0.3 }
while b.status == "playing" and #b.history < 28 do
    b:playIndex(AI.chooseMove(b, cfg))
end
scr.board_widget:refresh(scr)
scr.plugin:saveState(scr:serializeState())
scr:updateStatus()
