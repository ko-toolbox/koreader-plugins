-- Produces whoami.koplugin/images/whoami.png (English): a turn in play for
-- four players, category "Famous paintings & sculptures", 3 cards found and
-- 1 passed, 0:43 left on the countdown.
-- 1080x1440 at 300 dpi:
--   cd "$KOREADER_EMU" && RENDER_DPI=300 SEED=7 STATE_FILE=$REPO/scripts/dev/scenes/whoami.lua \
--     ./luajit $REPO/scripts/dev/render_screen.lua whoami out.png 1080 1440 en
local scr, p = ...
local names = { "Alice", "Bob", "Chloé", "David" }
p:saveSetting("players", names)
p:saveSetting("categories", "art")
scr.names, scr.selected = names, scr:_loadSelection()
scr:onNewGame()
scr:onReady()
scr:_beginPlay()
local g = scr.game
-- The card on screen after four answers is the deck's 5th: swap in the
-- first short title after it, so the card fits on one or two lines.
for i = 5, #g.deck do
    if #g.deck[i].word <= 12 then
        g.deck[5], g.deck[i] = g.deck[i], g.deck[5]
        break
    end
end
-- The game's own calls, not onAnswer(): that one debounces on the clock.
g:found(); g:found(); g:pass(); g:found()
-- 17 s of the 60 s countdown gone: the clock is moved back and one tick
-- shows it (as in quiz.lua).
scr._clock._start_at = scr._clock._start_at - 17
scr:_onTick(scr._tick_gen)
scr:_stopTicks()
scr:_redraw()
