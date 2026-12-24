---@diagnostic disable: undefined-global, lowercase-global
-- Test script: runs outside WoW with standard Lua and stubs WoW globals.
-- Chinese texts and amounts need the Chinese font in a larger size.
local FRIZ, ARKAI = "Fonts\\FRIZQT__.TTF", "Fonts\\ARKai_T.ttf"
local client, wan = "deDE", false
GetLocale = function() return client end
local ns = { Settings = { Get = function() return wan end } }
assert(loadfile(arg[1] .. "/Locale.lua"))("x", ns)

local fail = 0
local function check(name, wantPath, wantSize, ...)
  local path, size = ns.FontFor(...)
  local ok = path == wantPath and size == wantSize
  if not ok then fail = fail + 1 end
  print(ok and "PASS" or "FAIL", name, path, size)
end

check("German client is unchanged", FRIZ, 9, FRIZ, 9)
wan = true
check("wan amount on a German client", ARKAI, 11, FRIZ, 9, true)
check("wan leaves German labels alone", FRIZ, 9, FRIZ, 9)
wan = false
ns.SetLanguage("zhCN")
check("Chinese texts on a German client", ARKAI, 11, FRIZ, 9)
check("large texts keep their size", ARKAI, 32, FRIZ, 32)
client = "zhCN"
ns.SetLanguage("auto")
check("Chinese client", ARKAI, 11, ARKAI, 9)
ns.SetLanguage("enUS")
check("Chinese client with English texts", ARKAI, 11, ARKAI, 9)
os.exit(fail == 0 and 0 or 1)
