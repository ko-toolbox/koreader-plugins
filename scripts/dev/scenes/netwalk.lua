-- Produces netwalk.koplugin/images/netwalk.png (English; French with `fr`): a
-- 7x7 Medium network about 30 tiles powered, turned right from the centre
-- outwards, the outer tiles still scrambled.
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/netwalk.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua netwalk out.png 1080 1440 en
local scr, p = ...
p:saveSetting("grid_n", 7)
p:saveSetting("difficulty", "medium")
scr:onNewGame()
local b = scr.board
-- Cells by distance from the centre (ties in reading order).
local mid = (b.n + 1) / 2
local cells = {}
for r = 1, b.n do
    for c = 1, b.n do cells[#cells + 1] = { r, c, math.abs(r - mid) + math.abs(c - mid) } end
end
table.sort(cells, function(x, y)
    if x[3] ~= y[3] then return x[3] < y[3] end
    return x[1] * 100 + x[2] < y[1] * 100 + y[2]
end)
for _i, cell in ipairs(cells) do
    if b:countPowered() >= 30 then break end
    local r, c = cell[1], cell[2]
    for _k = 1, 3 do
        if b.tiles[r][c] == b.solution[r][c] then break end
        scr:onCellAction(r, c)
    end
end
