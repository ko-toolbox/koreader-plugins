-- Produces mysteryface.koplugin/images/mysteryface.png (English; French with
-- `fr`): Player 1's 24-face gallery (game code of seed 7) after one yes/no
-- question, the faces it rules out turned down.
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/mysteryface.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua mysteryface out.png 1080 1440 en
local scr, p = ...
local dir = scr.plugin.path .. "/"
local Board = package.loaded[dir .. "board"] or assert(loadfile(dir .. "board.lua"))()
local Duo = require("duo")
local seed, variant = 7, 2
p:saveSetting("variant", variant)
local b = Board.new{ seed = seed, variant = variant, role = 1,
                     code = Duo.encode(seed, variant, #Board.VARIANTS) }
scr.board = b
-- The question ("Glasses?", "A hat?", ...) that rules out closest to 6 faces.
local questions = {
    function(f) return f.glasses end,
    function(f) return f.hat ~= "none" end,
    function(f) return f.earrings end,
    function(f) return f.hair == "long" end,
    function(f) return f.hair == "short" end,
}
local best, best_n
for _i, q in ipairs(questions) do
    local n = 0
    for _j, f in ipairs(b.faces) do
        if q(f) ~= q(b.faces[b.theirs]) then n = n + 1 end
    end
    if not best or math.abs(n - 6) < math.abs(best_n - 6) then best, best_n = q, n end
end
for i, f in ipairs(b.faces) do
    if best(f) ~= best(b.faces[b.theirs]) then b:toggle(i) end
end
scr:save()
scr:rebuild()
