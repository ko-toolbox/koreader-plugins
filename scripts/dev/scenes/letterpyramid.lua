-- Produces letterpyramid.koplugin/images/letterpyramid.png (English): a
-- medium diamond with its first two words found and the third being typed
-- (its first two letters taken from the tiles). Each language plays its own
-- word list.
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/letterpyramid.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua letterpyramid out.png 1080 1440 en
local scr, p = ...
p:saveSetting("mode", "diamond")
p:saveSetting("level", "medium")
scr:onNewGame()
local b = scr.board
-- Row 1 is given: fill rows 2 and 3 with their answers.
for i = 2, 3 do
    b:select(i)
    b:_fill(i, b:solution(i))
end
-- Row 4: the answer's first two letters, tapped from the tiles.
b:select(4)
local word = b:solution(4)
local tiles = b:tilesFor(4)
for k = 1, 2 do
    local want = word:sub(k, k)
    for t, tile in ipairs(tiles) do
        if tile.letter == want and not b:usedTiles()[t] then
            b:tapTile(t)
            break
        end
    end
end
scr:_save()
scr.board_widget:refresh(scr)
scr:updateStatus()
