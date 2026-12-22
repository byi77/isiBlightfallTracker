---@diagnostic disable: undefined-global, lowercase-global
-- Test script: runs outside WoW with standard Lua and stubs WoW globals.
local ns = {}; GetLocale = function() return "deDE" end
assert(loadfile(arg[1] .. "/Locale.lua"))("x", ns)
local en, de = ns.LOCALE_TABLES.enUS, ns.LOCALE_TABLES.deDE
local fail = 0
local function holders(s) local t = {} for h in s:gmatch("%%[%d%.]*[sdf]") do t[#t + 1] = h end return table.concat(t, ",") end
for k, v in pairs(en) do
  if not de[k] then print("missing deDE key", k); fail = fail + 1
  elseif holders(v) ~= holders(de[k]) then print("placeholder mismatch", k, holders(v), holders(de[k])); fail = fail + 1 end
end
for k in pairs(de) do if not en[k] then print("missing enUS key", k); fail = fail + 1 end end
-- A key missing in a translation falls back to English.
ns.LOCALE_TABLES.deDE.SECONDS_FMT = nil
ns.SetLanguage("deDE")
if ns.L.SECONDS_FMT ~= en.SECONDS_FMT then print("no English fallback"); fail = fail + 1 end
if ns.L.VALUE_READY ~= de.VALUE_READY then print("fallback hides the translation"); fail = fail + 1 end
print(fail == 0 and "locale tables consistent" or "locale FAIL"); os.exit(fail == 0 and 0 or 1)
