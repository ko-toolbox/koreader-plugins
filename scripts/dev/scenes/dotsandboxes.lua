-- Produces dotsandboxes.koplugin/images/dotsandboxes.png (English): a hard
-- 6x6 game against the computer, mid-game, a few boxes taken by each side,
-- Black (the player) to move.
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/dotsandboxes.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua dotsandboxes out.png 1080 1440 en
local scr, p = ...
local dir = scr.plugin.path .. "/"
local AI = package.loaded[dir .. "ai"] or assert(loadfile(dir .. "ai.lua"))()
p:saveSetting("size", 6)
p:saveSetting("difficulty", "hard")
p:saveSetting("players", 1)
scr:onNewGame()
local b = scr.board
-- Both sides play the Medium engine until eight boxes are taken (Black
-- ahead, or eleven), on Black's turn.
local BLACK = 1
local function done()
    local s = b.score
    return b.turn == BLACK and s[1] + s[2] >= 8 and (s[1] > s[2] or s[1] + s[2] >= 11)
end
while b.status == "playing" and not done() do
    b:play(AI.chooseMove(b, "medium"))
end
scr.board_widget:refresh(scr)
scr.plugin:saveState(scr:serializeState())
scr:updateStatus()
