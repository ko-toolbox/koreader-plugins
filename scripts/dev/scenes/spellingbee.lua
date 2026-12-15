-- Produces spellingbee.koplugin/images/spellingbee.png (English): a puzzle
-- played up to the "Amazing" rank (a pangram, every other answer, one bonus
-- word) with a word being typed. English uses the ADEGHIN letters; French
-- keeps the puzzle that SEED=7 picks. 1080x1440 at 300 dpi:
--   STATE_FILE=$PWD/scripts/dev/scenes/spellingbee.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua spellingbee out.png 1080 1440 en
local scr = ...
local b = scr.board
if b.lang == "en" then
    b:setPuzzle("ADEGHIN")
    b:shuffle()
end
local function play(word)
    for k = 1, #word do scr:onLetter(word:sub(k, k)) end
    scr:onEnter()
end
local AMAZING = 8
play(b:getPangrams()[1])
for i, w in ipairs(b.answers) do
    if b:getRank() >= AMAZING then break end
    if i % 2 == 0 and not b.found_set[w] then play(w) end
end
local extra = {}
for w in pairs(b.extra_set) do extra[#extra + 1] = w end
table.sort(extra)
if extra[1] then play(extra[1]) end
-- The start of a missing long word typed, the centre letter among them.
for _i, w in ipairs(b:getMissing()) do
    if #w >= 7 and w:sub(1, 4):find(b.centre, 1, true) then
        for k = 1, 4 do scr:onLetter(w:sub(k, k)) end
        break
    end
end
scr:updateStatus()
