-- Produces tsumego.koplugin/images/tsumego.png (English): Medium problem
-- 12 of the bank, Black to kill, as it opens (a tall corner position that
-- fills the screen).
-- 1080x1440 at 300 dpi:
--   cd "$KOREADER_EMU" && RENDER_DPI=300 SEED=7 STATE_FILE=$REPO/scripts/dev/scenes/tsumego.lua \
--     ./luajit $REPO/scripts/dev/render_screen.lua tsumego out.png 1080 1440 en
local scr, p = ...
local dir = scr.plugin.path .. "/"
local key = dir .. "bank"
local Bank = package.loaded[key] or assert(loadfile(dir .. "bank.lua"))()
package.loaded[key] = Bank
p:saveSetting("level", 2)
scr.level = 2
scr:_goTo(Bank.list(2)[12])
