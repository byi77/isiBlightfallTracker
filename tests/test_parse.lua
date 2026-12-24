---@diagnostic disable: undefined-global, lowercase-global
-- Test script: runs outside WoW with standard Lua and stubs WoW globals.
local ns = {}
local function load(path) local chunk = assert(loadfile(path)); chunk("isiBlightfallTracker", ns) end
GetTime = function() return 0 end
load(arg[1] .. "/Log.lua"); load(arg[1] .. "/Model.lua")
local SECRET = {}
issecretvalue = function(value) return value == SECRET end
local cases = {
  {"一种传染性瘟疫，会扩散到附近所有敌人身上，在18秒内造成13,458点暗影伤害。", 13458, 18},
  {"一种恶性瘟疫，在18秒内造成31,780点暗影伤害。宿主死亡时会爆炸，对附近敌人造成11,611点暗影伤害，并感染其中一名敌人。一次只能施加于1个宿主。", 31780, 18},
  { "在24秒内造成12,345点暗影伤害。", 12345, 24 },
  { "感染目标，在 24 秒内造成 1.25万 点暗影伤害。", 12500, 24 },
  { "持续21秒，造成1.2亿点暗影伤害。", 120000000, 21 },
  { "在24秒内造成1.25万亿点暗影伤害。", 1250000000000, 24 },
  { "|cffff0000在12秒内造成1,234.5点暗影伤害。|r", 1234.5, 12 },
  { "每3秒造成100点暗影伤害，持续24秒。", 800, 24 },
  { "在24秒内每3秒造成100点暗影伤害。", 800, 24 },
  { "每秒造成100点暗影伤害，持续24秒。", 2400, 24 },
  { "每隔2.5秒造成100点暗影伤害，持续20秒。", 800, 20 },
  { "在24秒内造成2400点暗影伤害。每3秒对附近敌人造成20点伤害。", 2400, 24 },
  { "在24秒内造成100点暗影伤害。死亡时爆发造成99999点伤害。", 100, 24 },
  { "在24秒内造成1 234点暗影伤害。", 1234, 24 },
  { "在２４秒内造成１，２３４．５点暗影伤害。", 1234.5, 24 },
  { "|Ticon:12|t 在24秒内造成100点暗影伤害。", 100, 24 },
  { "持续时间为24秒，造成2400点暗影伤害。", 2400, 24 },
  { "在接下来的24秒内造成2400点暗影伤害。", 2400, 24 },
  {"Eine Krankheit, die sich auf alle Gegner in der Nähe ausbreitet und im Verlauf von 18 Sek. 12.610 Schattenschaden verursacht.", 12610, 18},
  {"Eine boshafte Seuche, die im Verlauf von 18 Sek. 48.168 Schattenschaden verursacht. Explodiert, fügt Gegnern in der Nähe 11.435 Schattenschaden zu und infiziert einen, wenn der Wirt stirbt. Kann nur auf 1 Wirt gleichzeitig angewandt werden.", 48168, 18},
  {"A disease that spreads to all nearby enemies and deals 12,610 Shadow damage over 18 sec.", 12610, 18},
  {"Deals 1,234,567 Shadow damage over 24 sec.", 1234567, 24},
  {"im Verlauf von 18 Sek. 1,25 Mio. Schattenschaden", 1250000, 18},
}
local fail = 0
for i, c in ipairs(cases) do
  local dmg, dur, why = ns.Model.ParsePlagueDescription(c[1])
  local ok = dmg == c[2] and dur == c[3]
  if not ok then fail = fail + 1 end
  print(ok and "PASS" or "FAIL", i, dmg, dur, why)
end
for _, c in ipairs({
  { SECRET, "secret" }, { "", "empty" },
  { "造成100点伤害。", "no-duration" },
  { "在24秒内造成100点暗影伤害，另造成200点伤害。", "cn-ambiguous-damage" },
  { "在24秒内造成100%攻击强度的伤害。", "cn-no-damage" },
  { "在24秒内对1个宿主造成暗影伤害。", "cn-no-damage" },
  { "在24秒内造成1,23点伤害。", "cn-no-damage" },
  { "在0秒内造成100点伤害。", "cn-no-duration" },
  { "在24秒内每0秒造成100点伤害。", "cn-invalid-interval" },
  { "持续24秒，造成100点伤害。持续12秒，造成200点伤害。", "cn-ambiguous-duration" },
}) do
  local dmg, dur, why = ns.Model.ParsePlagueDescription(c[1])
  local ok = dmg == nil and dur == nil and why == c[2]
  if not ok then fail = fail + 1 end
  print(ok and "PASS" or "FAIL", why, c[2])
end

-- A language override must not change how client spell data is parsed.
load(arg[1] .. "/Locale.lua")
ns.SetLanguage("enUS")
local descriptions = { [191587] = cases[1][1], [1240996] = cases[2][1] }
C_Spell = { GetSpellDescription = function(id) return descriptions[id] end }
local sample = ns.Model.SampleTooltips()
assert(sample.vpTotal == 13458 and sample.dpTotal == 31780)
assert(ns.Model.state.tooltipStatus == "ok" and ns.Model.state.duration == 18)
descriptions[1240996] = SECRET
sample = ns.Model.SampleTooltips()
assert(sample.dpReason == "secret" and sample.dpText == "SECRET")
assert(ns.Model.state.vpTotal == nil and ns.Model.state.dpTotal == nil)
os.exit(fail == 0 and 0 or 1)
