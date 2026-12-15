-- Produces codewords.koplugin/images/codewords.png: one turn played by each
-- team (two agents and a bystander, then one agent and an enemy agent), the
-- first team back to play with a new clue.
-- 1080x1440 at 300 dpi (each language deals from its own word packs):
--   cd "$KOREADER_EMU" && RENDER_DPI=300 SEED=7 STATE_FILE=$REPO/scripts/dev/scenes/codewords.lua \
--     ./luajit $REPO/scripts/dev/render_screen.lua codewords out.png 1080 1440 en
local scr, p = ...
local b = scr.board
-- First unrevealed card of `role`.
local function card(role)
    for i, c in ipairs(b.cards) do
        if c.role == role and not c.revealed then return i end
    end
end
local first, second = b.turn, b.turn == "red" and "blue" or "red"
b:setClue("x", 2)
scr:onCardTap(card(first))
scr:onCardTap(card(first))
scr:onCardTap(card("neutral"))   -- bystander: the turn passes
b:setClue("x", 1)
scr:onCardTap(card(second))
scr:onCardTap(card(first))       -- enemy agent: the turn comes back
b:setClue(p:getSetting("lang") == "fr" and "océan" or "ocean", 2)
scr.message = nil
scr:_save()
