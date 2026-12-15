-- Produces anagram.koplugin/images/anagram.png: a six-letter word with two
-- answer rows, the first found, the second half typed.
-- 1080x1440 at 300 dpi (en or fr, each language draws from its own list):
--   cd "$KOREADER_EMU" && RENDER_DPI=300 SEED=7 STATE_FILE=$REPO/scripts/dev/scenes/anagram.lua \
--     ./luajit $REPO/scripts/dev/render_screen.lua anagram out.png 1080 1440 en
local scr, p = ...
-- board.lua seeds math.random from the clock when it loads: seed it again.
math.randomseed(7)
p:saveSetting("length", "6")
local b = scr.board
b.length = "6"
-- Draw until the letters make at least two words (two answer rows).
local tries = 0
repeat
    b:newGame(); tries = tries + 1
until #b.targets >= 2 or tries > 500
assert(#b.targets >= 2, "no six-letter word with two anagrams drawn")
-- Tap the scrambled letters spelling `word`, stopping after `n` of them.
local function type_word(word, n)
    for k = 1, n do
        local ch = word:sub(k, k)
        for i, slot in ipairs(b.scrambled) do
            if not slot.used and slot.letter == ch then b:tapLetter(i); break end
        end
    end
end
type_word(b.targets[1], #b.targets[1])
b:submit()
type_word(b.targets[2], 3)
scr:buildLayout()
