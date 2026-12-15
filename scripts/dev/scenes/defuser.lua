-- Produces defuser.koplugin/images/defuser.png: the operator's machine at
-- Medium (four modules), module 1 already stopped, module 2 (wires) on show.
-- The seed is the first one whose module 2 holds five wires of at least four
-- different patterns.
-- 1080x1440 at 300 dpi:
--   cd "$KOREADER_EMU" && RENDER_DPI=300 SEED=7 STATE_FILE=$REPO/scripts/dev/scenes/defuser.lua \
--     ./luajit $REPO/scripts/dev/render_screen.lua defuser out.png 1080 1440 en
local scr, p = ...
local Board = package.loaded[scr.plugin.path .. "/board"]
local Duo = require("duo")
local LEVEL = 2
local function patterns(wires)
    local seen, n = {}, 0
    for _i, w in ipairs(wires) do
        if not seen[w] then seen[w] = true; n = n + 1 end
    end
    return n
end
local seed, b = 0
repeat
    seed = seed + 1
    b = Board.new{ seed = seed, level = LEVEL, role = "operator" }
    local m1, m2 = b.modules[1], b.modules[2]
until m1.type ~= "wires" and m2.type == "wires" and #m2.wires == 5 and patterns(m2.wires) >= 4
b.code = Duo.encode(seed, LEVEL, #Board.LEVELS)
b.solved[1] = true
p:saveSetting("level", LEVEL)
scr.board, scr.module = b, 2
scr:save()
