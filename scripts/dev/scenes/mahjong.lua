-- Produces mahjong.koplugin/images/mahjong.png (English; French with `fr`): the
-- Temple deal of SEED=7 with its top-left tile selected (shown black).
-- 1080x1440 at 300 dpi, from the repo root:
--   STATE_FILE=$PWD/scripts/dev/scenes/mahjong.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua mahjong out.png 1080 1440 en
local scr = ...
scr:onTileTap(1)
