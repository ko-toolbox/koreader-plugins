-- Produces magnets.koplugin/images/magnets.png (English; French with `fr`): an
-- 8x8 Medium puzzle with 15 of its 32 dominoes placed (magnets and blanks).
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/magnets.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua magnets out.png 1080 1440 en
local scr, p = ...
p:saveSetting("grid_n", 8)
p:saveSetting("difficulty", "medium")
-- Not onNewGame(): it reseeds from the clock.
scr:_generate()
local b = scr.board
-- Every other domino from the solution, up to 15.
local placed = 0
for d = 1, #b.dominoes, 2 do
    if placed == 15 then break end
    b:setDomino(d, b.solution[d])
    placed = placed + 1
end
scr:buildLayout()
