-- Produces liarsdice.koplugin/images/liarsdice.png (English): Alice against
-- five computers, her turn to bid after the computers' opening bids, her
-- dice shown and the smallest legal raise preselected.
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/liarsdice.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua liarsdice out.png 1080 1440 en
local scr, p = ...
p:saveSetting("humans", 1)
p:saveSetting("bots", 5)
p:saveSetting("player_names", { "Alice" })
scr:onNewGame()
local b = scr.board
-- Play the computers' bids (no delay) until Alice faces a bid made after at
-- least three others this round. A call ends the round: start the next one.
for _i = 1, 200 do
    if b.phase == "reveal" then
        scr:onNextRound()
    elseif b.players[b.current].ai then
        scr:cancelScheduled()
        scr._bot_step = nil
        scr:_botMove()
    elseif b.bid and #b.history >= 4 then
        break
    else
        scr:onBid() -- Alice: the preselected smallest raise
    end
end
scr:cancelScheduled()
scr._bot_step = nil
