-- Produces converter.koplugin/images/converter.png: Cooking, granulated sugar,
-- 0.75 US cup in grams, with the table of every kitchen unit.
-- 1080x1440 at 300 dpi:
--   cd "$KOREADER_EMU" && RENDER_DPI=300 SEED=7 STATE_FILE=$REPO/scripts/dev/scenes/converter.lua \
--     ./luajit $REPO/scripts/dev/render_screen.lua converter out.png 1080 1440 en
local scr = ...
scr.state.cat = "cooking"
scr.state.ingredient = "sugar"
scr.state.sel.cooking = { from = "cupus", to = "g", input = "0.75" }
