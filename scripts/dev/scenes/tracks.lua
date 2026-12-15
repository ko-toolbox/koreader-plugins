-- Produces tracks.koplugin/images/tracks.png (English): an 8x8 Medium Train
-- Tracks part-way through, the line laid from the entrance A for ten
-- cells, two cells marked "no track", the end of the line selected.
-- 1080x1440 at 300 dpi:
--   cd "$KOREADER_EMU" && RENDER_DPI=300 SEED=7 STATE_FILE=$REPO/scripts/dev/scenes/tracks.lua \
--     ./luajit $REPO/scripts/dev/render_screen.lua tracks out.png 1080 1440 en
local scr, p = ...
p:saveSetting("grid_n", 8)
p:saveSetting("difficulty", "medium")
scr:onNewGame()
local b = scr.board
local DIRS = { { -1, 0, 1 }, { 0, 1, 2 }, { 1, 0, 4 }, { 0, -1, 8 } } -- N E S W: dr, dc, bit
local OPP = { [1] = 4, [2] = 8, [4] = 1, [8] = 2 }
local function has(m, bit) return math.floor(m / bit) % 2 == 1 end
-- Follow the solution from the entrance (west side of row entry_r, column 1).
local STEPS = 10
local r, c, from = b.entry_r, 1, 8
for _i = 1, STEPS do
    local m = b.solution[r][c]
    local out
    for _j, d in ipairs(DIRS) do
        if d[3] ~= from and has(m, d[3]) then out = d end
    end
    if not out then break end
    local r2, c2 = r + out[1], c + out[2]
    if r2 < 1 or r2 > b.n or c2 < 1 or c2 > b.n then break end
    if not b:pieceMask(r, c) or not has(b:pieceMask(r, c), out[3]) then
        b:toggleEdge(r, c, r2, c2)
    end
    r, c, from = r2, c2, OPP[out[3]]
end
b:setSelection(r, c)
-- Two cells of the top row ruled out.
local marked = 0
for cc = b.n, 1, -1 do
    if marked < 2 and b.solution[1][cc] == 0 and b:pieceMask(1, cc) == 0 then
        b:toggleMark(1, cc); marked = marked + 1
    end
end
scr.plugin:saveState(b:serialize())
scr:_updateUndoButton()
scr.board_widget:refresh(scr)
scr:updateStatus()
