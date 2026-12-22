---@diagnostic disable: undefined-global, lowercase-global
-- Test script: runs outside WoW with standard Lua and stubs WoW globals.
-- "NOW" band in the window, and the error report in /ibt and in the window
-- with the log off (the default).
local dir, stub = arg[1], arg[2]
local now, printed = 1000, {}
issecretvalue = function() return false end
GetTime = function() return now end
date = os.date
GetBuildInfo = function() return "12.1.5", "1" end
UnitClass = function() return "x", "DEATHKNIGHT" end
UnitName = function() return "Tester" end
GetRealmName = function() return "Realm" end
GetLocale = function() return "enUS" end
GetSpecialization = function() return 3 end
GetSpecializationInfo = function() return 252 end
GetInstanceInfo = function() return "World", "none", 0, 0, 0, 0, false, 0 end
InCombatLockdown = function() return false end
UnitGUID = function() return "Player-1" end
UnitExists = function() return false end
C_Timer = { After = function() end }
C_Spell = { GetSpellDescription = function() return "10,000 Shadow damage over 18 sec." end }
SlashCmdList = {}
local out = print
print = function(text) printed[#printed + 1] = text end
dofile(stub)
local ns = {}
for _, file in ipairs({ "Locale.lua", "Log.lua", "Settings.lua", "Model.lua", "Sound.lua", "DkSupport.lua", "ActionButtonOverlay.lua", "DkAssist.lua", "Core.lua", "PlagueAuras.lua", "Options.lua" }) do
  assert(loadfile(dir .. "/" .. file))("isiBlightfallTracker", ns)
end
local driver, events
for _, fr in ipairs(STUB_FRAMES) do
  if fr.scripts.OnUpdate and not driver then driver = fr end
  if fr.scripts.OnEvent then events = fr end
end
local fail = 0
local function check(cond, msg) out((cond and "PASS " or "FAIL ") .. msg); if not cond then fail = fail + 1 end end
local function Fire(...) events.scripts.OnEvent(events, ...) end
local function Tick() now = now + 0.2; driver.scripts.OnUpdate(driver, 0.2) end
local function Find(text) for _, fs in ipairs(FONTS) do if fs.text == text then return fs end end end
local function Said(part) for _, line in ipairs(printed) do if line:find(part, 1, true) then return true end end return false end

Fire("PLAYER_LOGIN"); Fire("PLAYER_ENTERING_WORLD")
local evaluate, signal = ns.Model.Evaluate, nil
ns.Model.Evaluate = function(...)
  local result = evaluate(...)
  if signal then result.signal = signal end
  return result
end

Tick()
local line = Find("not ready")
check(line ~= nil and line.shown and Find("NOW") == nil, "idle: quiet line, no NOW")
signal = "now-plagues-expiring"; Tick()
local word, reason = Find("NOW"), Find("plagues ending")
check(word ~= nil and word.size == 16, "NOW is a 16 pt word")
check(reason ~= nil and not line.shown, "the reason stands next to it, the quiet line is hidden")
signal = "charging"; Tick()
check(line.shown and line.text == "charging ...", "after NOW the quiet line is back")

SlashCmdList.ISIBLIGHTFALL("")
check(not Said("error ("), "/ibt names no error while there is none")

-- A failing cast handler with the log off.
signal = nil
local onCast = ns.Model.OnPlayerCast
ns.Model.OnPlayerCast = function() error("injected cast fault") end
for _ = 1, 6 do Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 85948) end
ns.Model.OnPlayerCast = onCast
check(ns.disabledSites["OnEvent:UNIT_SPELLCAST_SUCCEEDED"] == true, "the failing handler is switched off")
check(not ns.Log.IsEnabled(), "the log is off")
Tick()
check(line.shown and line.text == "error: type /ibt", "the window points to /ibt instead of 'not ready'")
printed = {}
SlashCmdList.ISIBLIGHTFALL("")
check(Said("error (5x) in OnEvent:UNIT_SPELLCAST_SUCCEEDED") and Said("injected cast fault"), "/ibt names the error once, with its count")
check(Said("is switched off until the next /reload"), "/ibt names the part that is off")
signal = "now-dt-ending"; Tick()
check(not line.shown and Find("Transformation ends") ~= nil, "a real NOW still wins over the error text")

for i = 1, 9 do ns.Log.Add("error", { where = "x", message = "m" .. i }) end
check(#ns.Log.Errors() == 5 and ns.Log.Errors()[5].message == "m9", "only the last five errors are kept")
os.exit(fail == 0 and 0 or 1)
