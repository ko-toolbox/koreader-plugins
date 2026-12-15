-- Produces quickcalc.koplugin/images/quickcalc.png (English): the calculator
-- with the scientific keys shown, an expression being typed and its live
-- result. 1080x1440 at 300 dpi:
--   STATE_FILE=$PWD/scripts/dev/scenes/quickcalc.lua RENDER_DPI=300 SEED=7 \
--     scripts/dev/kolua.sh render_screen.lua quickcalc out.png 1080 1440 en
local scr = ...
if not scr.sci then scr:onCalcKey("sci") end
-- 1250 × (1 + 20%) − √(144
for _, k in ipairs({ "1", "2", "5", "0", "*", "(", "1", "+", "2", "0", "%", ")",
                     "-", "sqrt(", "1", "4", "4" }) do
    scr:onCalcKey(k)
end
