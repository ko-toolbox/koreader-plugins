-- Produces heyawake.koplugin/images/heyawake.png (English): a medium 8x8
-- puzzle with its top five rows worked out: shaded cells, and dots on the
-- cells next to them (which cannot be shaded).
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/heyawake.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua heyawake out.png 1080 1440 en
local scr, p = ...
p:saveSetting("grid_n", 8)
p:saveSetting("difficulty", "medium")
scr:onNewGame()
local b = scr.board
local B = getmetatable(b)
local n = b.n
local function shaded(r, c)
    return r >= 1 and r <= n and c >= 1 and c <= n and b.solution[r][c]
end
for r = 1, 5 do
    for c = 1, n do
        if shaded(r, c) then
            b:setCellState(r, c, B.STATE_BLACK)
        elseif shaded(r - 1, c) or shaded(r + 1, c) or shaded(r, c - 1) or shaded(r, c + 1) then
            b:setCellState(r, c, B.STATE_WHITE_DOT)
        end
    end
end
scr.plugin:saveState(b:serialize())
scr:_updateUndoButton()
scr.board_widget:refresh()
scr:updateStatus()
scr:refreshActionBar()
