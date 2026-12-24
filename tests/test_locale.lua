---@diagnostic disable: undefined-global, lowercase-global
-- Test script: runs outside WoW with standard Lua and stubs WoW globals.
local ns = {}; GetLocale = function() return "deDE" end
assert(loadfile(arg[1] .. "/Locale.lua"))("x", ns)
local en, de = ns.LOCALE_TABLES.enUS, ns.LOCALE_TABLES.deDE
local fail = 0
local function holders(s) local t = {} for h in s:gmatch("%%[%d%.]*[sdf]") do t[#t + 1] = h end return table.concat(t, ",") end
for tag, translation in pairs(ns.LOCALE_TABLES) do
  for k, v in pairs(en) do
    if not translation[k] then print("missing key", tag, k); fail = fail + 1
    elseif holders(v) ~= holders(translation[k]) then print("placeholder mismatch", tag, k); fail = fail + 1 end
  end
  for k in pairs(translation) do if not en[k] then print("missing enUS key", k); fail = fail + 1 end end
end
GetLocale = function() return "zhCN" end
assert(ns.SetLanguage("auto") == "zhCN" and ns.L.SIGNAL_NOW == "吞病")
GetLocale = function() return "frFR" end
assert(ns.SetLanguage("auto") == "enUS")
-- A key missing in a translation falls back to English.
ns.LOCALE_TABLES.deDE.SECONDS_FMT = nil
ns.SetLanguage("deDE")
if ns.L.SECONDS_FMT ~= en.SECONDS_FMT then print("no English fallback"); fail = fail + 1 end
if ns.L.VALUE_READY ~= de.VALUE_READY then print("fallback hides the translation"); fail = fail + 1 end
print(fail == 0 and "locale tables consistent" or "locale FAIL"); os.exit(fail == 0 and 0 or 1)
