-- Produces farkle.koplugin/images/farkle.png (English): you against two
-- computers after a few rounds, mid-turn: one die already set aside, two
-- scoring dice selected before rolling on or banking.
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/farkle.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua farkle out.png 1080 1440 en
local scr, p = ...
local dir = scr.plugin.path .. "/"
local AI = package.loaded[dir .. "ai"] or assert(loadfile(dir .. "ai.lua"))()
p:saveSetting("players", 1)
p:saveSetting("computers", 2)
scr:onNewGame()
local b = scr.board
-- Everyone (you too) plays Medium turns for three rounds. Then, on your
-- turn: roll, keep the engine's pick, roll the rest and select the engine's
-- next pick. A farkle on the way passes the turn and play goes on.
local turns = 0
while true do
    if b.current == 1 and turns >= 3 * #b.players and b:roll() ~= "farkle" then
        b:setSelection(AI.decide(b, "medium").select)
        if b:roll() ~= "farkle" then
            b:setSelection(AI.decide(b, "medium").select)
            break
        end
    elseif b.current ~= 1 or turns < 3 * #b.players then
        AI.playTurn(b, "medium")
    end
    turns = turns + 1
end
scr:save()
scr:_redraw()
