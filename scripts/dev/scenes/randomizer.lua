-- Produces randomizer.koplugin/images/randomizer.png (English): the Teams tab,
-- a ten-name family list split into three teams (fixed split, no RNG).
-- 1080x1440 at 300 dpi:
--   STATE_FILE=$PWD/scripts/dev/scenes/randomizer.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua randomizer out.png 1080 1440 en
local scr, p = ...
local list = p:getSetting("lang") == "fr" and "Famille" or "Family"
scr.lists = { { name = list, items = { "Alice", "Bob", "Chloe", "David", "Emma",
                                       "Felix", "Grace", "Hugo", "Iris", "Jack" } } }
scr.list_i = 1
scr:_saveLists()
scr.st.tab = "teams"
scr.st.nteams = 3
scr.st.teams = { list = list, teams = {
    { "Alice", "Hugo", "Bob", "Iris" },
    { "Emma", "Chloe", "Felix" },
    { "Jack", "Grace", "David" },
} }
scr:_save()
scr:_redraw()
