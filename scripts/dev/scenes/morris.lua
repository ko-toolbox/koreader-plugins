-- Produces morris.koplugin/images/morris.png (English; French with `fr`):
-- against the AI (Medium), all 18 pieces placed without a mill, White to
-- move with one piece selected and its targets marked.
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/morris.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua morris out.png 1080 1440 en
local scr = ...
local b = scr.board
-- Placing phase: random placements (math.random, seeded by SEED) that close
-- no mill, so no piece is taken.
while b.hand[1] + b.hand[2] > 0 do
    local quiet = {}
    for _i, mv in ipairs(b:legalMoves()) do
        if not mv.rem and not b:inMill(mv.to) then
            b.cells[mv.to] = b.turn
            if not b:inMill(mv.to) then quiet[#quiet + 1] = mv end
            b.cells[mv.to] = 0
        end
    end
    b:play(quiet[math.random(#quiet)])
end
-- White picks the first piece that can move.
for pt = 1, #b.cells do
    if b.cells[pt] == 1 and #b:targetsFrom(pt) > 0 then
        scr:onPointTap(pt)
        break
    end
end
scr.plugin:saveState(scr:serializeState())
scr:updateStatus()
