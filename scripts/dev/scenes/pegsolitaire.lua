-- Produces pegsolitaire.koplugin/images/pegsolitaire.png (English): the default
-- puzzle (full board) after 15 jumps of its stored solution, with the peg of
-- the next jump selected and its landing hole ringed. 1080x1440 at 300 dpi:
--   STATE_FILE=$PWD/scripts/dev/scenes/pegsolitaire.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua pegsolitaire out.png 1080 1440 en
local scr = ...
local b = scr.board
local geo, sol = b.geo, b.stored_solution
-- Played as taps: the peg, then the hole it lands in.
for k = 1, 15 do
    scr:onHoleTap(geo.A[sol[k]])
    scr:onHoleTap(geo.C[sol[k]])
end
scr:onHoleTap(geo.A[sol[16]])
