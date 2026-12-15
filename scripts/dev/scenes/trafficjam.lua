-- Produces trafficjam.koplugin/images/trafficjam.png (English): Intermediate
-- level 300 (a crowded car park with a wall block), the vehicle in the
-- bottom-left corner selected, no move made yet.
-- 1080x1440 at 300 dpi:
--   cd "$KOREADER_EMU" && RENDER_DPI=300 SEED=7 STATE_FILE=$REPO/scripts/dev/scenes/trafficjam.lua \
--     ./luajit $REPO/scripts/dev/render_screen.lua trafficjam out.png 1080 1440 en
local scr, p = ...
p:saveSetting("difficulty", "intermediate")
scr:_startLevel("intermediate", 300)
local b = scr.board
b:select(b:vehicleAt(4, 1))
scr:_save()
scr:buildLayout()
