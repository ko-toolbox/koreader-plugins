-- Produces hex.koplugin/images/hex.png (English): a 9x9 game against the
-- computer after 12 stones, Black (the player) to move.
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/hex.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua hex out.png 1080 1440 en
local scr, p = ...
local dir = scr.plugin.path .. "/"
local AI = package.loaded[dir .. "ai"] or assert(loadfile(dir .. "ai.lua"))()
p:saveSetting("size", 9)
p:saveSetting("players", 1)
p:saveSetting("swap_rule", false)
scr:onNewGame()
local b = scr.board
-- Both sides: a fixed playout budget with no real time cap, so the game is
-- the same on any machine (with SEED=7).
local cfg = { playouts = 1500, max_time = 1000, bridges = true }
while b.status == "playing" and b:moveCount() < 12 do
    b:playIndex(AI.chooseMove(b, cfg).cell)
end
scr.board_widget:refresh(scr)
scr.plugin:saveState(scr:serializeState())
scr:updateStatus()
