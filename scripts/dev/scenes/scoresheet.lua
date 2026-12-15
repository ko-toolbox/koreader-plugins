-- Produces scoresheet.koplugin/images/scoresheet.png (English): a four-player
-- Tarot sheet after six deals, scored by the plugin's own Tarot rules.
-- 1080x1440 at 300 dpi:
--   STATE_FILE=$PWD/scripts/dev/scenes/scoresheet.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua scoresheet out.png 1080 1440 en
local scr, p = ...
local dir = scr.plugin.path .. "/"
local Tarot = package.loaded[dir .. "tarot"] or assert(loadfile(dir .. "tarot.lua"))()
local Sheet = package.loaded[dir .. "sheet"] or assert(loadfile(dir .. "sheet.lua"))()
p:saveSetting("count_tarot", 4)
scr:openSheet("tarot")
local s = scr:_sheet()
s.names = { "Alice", "Bob", "Chloe", "David" }
local deals = {
    { taker = 1, contract = "garde",      oudlers = 2, points = 62 },
    { taker = 2, contract = "garde_sans", oudlers = 3, points = 41 },
    { taker = 3, contract = "petite",     oudlers = 1, points = 47 },
    { taker = 4, contract = "garde",      oudlers = 2, points = 50, poignee = "simple" },
    { taker = 1, contract = "garde",      oudlers = 1, points = 58, petit = "attack" },
    { taker = 3, contract = "petite",     oudlers = 2, points = 45 },
}
for _i, d in ipairs(deals) do
    local deltas, det = Tarot.score(d, #s.names)
    d.diff = det.diff
    Sheet.addRound(s, deltas, d)
end
scr:_save()
scr:_redraw()
