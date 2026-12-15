-- Produces aquarium.koplugin/images/aquarium.png: an 8x8 Medium puzzle with
-- about three tanks in four filled to their solution level and a few dry cells
-- marked with a dot.
-- 1080x1440 at 300 dpi:
--   cd "$KOREADER_EMU" && RENDER_DPI=300 SEED=7 STATE_FILE=$REPO/scripts/dev/scenes/aquarium.lua \
--     ./luajit $REPO/scripts/dev/render_screen.lua aquarium out.png 1080 1440 en
local scr = ...
local b = scr.board
local n = b.n
local done, dots = {}, 0
for r = 1, n do
    for c = 1, n do
        local t = b.region[r][c]
        if b.solution[r][c] and not done[t] then
            done[t] = true
            if t % 4 ~= 0 then b:flood(r, c) end -- the top solution row of the tank
        elseif not b.solution[r][c] and b.cells[r][c] == 0 and (r * 3 + c) % 11 == 0 and dots < 4 then
            b:toggleDot(r, c); dots = dots + 1
        end
    end
end
scr:_afterMove()
