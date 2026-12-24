local _, ns = ...

-- Estimation model. Inside combat the plague auras on enemies, the player's
-- stats and the damage meter are secret in 12.x, so nothing here reads them.
-- Inputs are (a) the player's own casts (UNIT_SPELLCAST_SUCCEEDED is plain for
-- "player") and (b) the plague spell descriptions, whose numbers are computed
-- live from the player's current stats and talents and are not annotated as
-- secret. Every input is checked for secrecy before use; if the description
-- turns secret or unreadable the estimate is switched off (fail closed).

local Model = {}
ns.Model = Model

local SPELL = {
  VIRULENT_PLAGUE = 191587,
  DREAD_PLAGUE = 1240996,
  BLIGHTFALL = 1271967,
  DARK_TRANSFORMATION = 1233448,
  OUTBREAK = 77575,
}
ns.SPELL = SPELL

-- Casts that extend both plagues (seconds). Several abilities exist under more
-- than one spell ID; all known variants are listed, the cast log shows which
-- one the client actually reports.
local EXTENSION_BY_SPELL = {
  [47541] = 1, -- Death Coil
  [445513] = 1, -- Death Coil (variant)
  [207317] = 1, -- Epidemic
  [1237172] = 1, -- Epidemic (variant)
  -- Forbidden Knowledge replaces Death Coil with Necrotic Coil and Epidemic
  -- with Graveyard; both run the same impact effects (SimC necrotic_coil_t /
  -- graveyard_t -> unholy_rp_impact_effects).
  [1242174] = 1, -- Necrotic Coil
  [383269] = 1, -- Graveyard
  -- Putrefy: only the button cast counts. Its single-target (1277016) and
  -- area (390220) parts are the same press and would count it up to three
  -- times; they are tracked for the log only (PUTREFY_LOG_ONLY).
  [1247378] = 3, -- Putrefy (Blightburst)
  [433895] = 3, -- Vampiric Strike (Infliction of Sorrow)
  [434422] = 3, -- Vampiric Strike (variant)
}

-- Scourge Strike and Vampiric Strike apply Virulent Plague to their target when
-- it is not ticking (SimC scourge_strike_base_t::impact). Putrefy with
-- Blightburst applies whichever plague is not ticking (Virulent Plague via its
-- area hit, Dread Plague via its single-target hit) and extends the ones that
-- are (SimC putrefy_damage_base_t::trigger_blightburst). Guides follow
-- Blightfall with Putrefy, so this re-applies the plagues Blightfall consumed.
local VIRULENT_PLAGUE_APPLIERS = {
  [55090] = true, -- Scourge Strike
  [433895] = true, -- Vampiric Strike
  [434422] = true, -- Vampiric Strike (variant)
  [1247378] = true, -- Putrefy (Blightburst)
}
local DREAD_PLAGUE_APPLIERS = {
  [1247378] = true, -- Putrefy (Blightburst)
}
-- Putrefy's sub-spells: logged to see what the client reports, never modelled.
local PUTREFY_LOG_ONLY = {
  [1277016] = true, -- Putrefy single target
  [390220] = true, -- Putrefy area
}

-- Eternal Agony (390268, part of Dark Transformation): every Death Coil and
-- Epidemic cast while DT is active extends it by 1 s (SimC applies it per
-- cast in unholy_rp_execute_effects, not per hit).
local DT_EXTENDERS = {
  [47541] = true, -- Death Coil
  [445513] = true, -- Death Coil (variant)
  [207317] = true, -- Epidemic
  [1237172] = true, -- Epidemic (variant)
  [1242174] = true, -- Necrotic Coil (Forbidden Knowledge)
  [383269] = true, -- Graveyard (Forbidden Knowledge)
}
local ETERNAL_AGONY_SECONDS = 1

-- Epidemic only makes sense with several plagued enemies. Its casts are plain
-- and therefore a reliable multi-target marker even when the nameplate count
-- misses enemies (training dummies, hidden nameplates).
local EPIDEMIC_SPELLS = { [207317] = true, [1237172] = true, [383269] = true } -- 383269: Graveyard

local SOUL_REAPER_SPELLS = { [343294] = true, [448229] = true }
local SOUL_REAPER_DEBUFF_SECONDS = 8
-- WoW 12.2 Unholy class set, 2 pieces (1322191): every Scourge Strike extends
-- the Soul Reaper debuff by 1.5 s, at most 6 times. Item set 2116; every raid
-- difficulty shares these item IDs. Nobody owns them before 12.2.
local SET_12_2_ITEMS = { [281773] = true, [281774] = true, [281775] = true, [281776] = true, [281778] = true }
local SET_12_2_SLOTS = { 1, 3, 5, 7, 10 } -- head, shoulder, chest, legs, hands
local SET_12_2_EXTENSION_SECONDS = 1.5
local SET_12_2_MAX_EXTENSIONS = 6
-- The set text names Scourge Strike only; whether Vampiric Strike counts too is
-- unconfirmed (PATCH_12_2_0.md).
local SET_12_2_EXTENDERS = { [55090] = true }
local DARK_TRANSFORMATION_COOLDOWN = 45
local DARK_TRANSFORMATION_DURATION = 15
-- SimC applies the Soul Reaper rule only with at most 3 enemies (or a boss)
-- and only with the Reaping talent (377514) and Soul Reaper talented.
local SOUL_REAPER_RULE_MAX_ENEMIES = 3
local REAPING_TALENT = 377514
local BLIGHTBURST_TALENT = 1254552
-- Soul Reaper debuff 1241521 effect #3: +20 % on Virulent/Dread Plague (Erupt).
local SOUL_REAPER_ERUPT_BONUS = 0.20
-- Share of the remaining plague damage that Blightfall deals. Hotfix
-- 2026-10-07: 100 % (was 200 %).
local BLIGHTFALL_REMAINING_SHARE = 1.0
Model.BLIGHTFALL_REMAINING_SHARE = BLIGHTFALL_REMAINING_SHARE

-- Returns true/false, or nil when the client offers no way to tell.
-- C_SpellBook.IsSpellKnown (12.x). The global IsPlayerSpell only exists in
-- Blizzard's deprecation fallbacks (CVar loadDeprecationFallbacks) and is the
-- last resort; without either the talent stays unknown (nil).
local function SpellKnownFunction()
  local spellBook = rawget(_G, "C_SpellBook")
  if type(spellBook) == "table" and type(spellBook.IsSpellKnown) == "function" then
    local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
    return function(spellID)
      return spellBook.IsSpellKnown(spellID, bank)
    end
  end
  local legacy = rawget(_G, "IsPlayerSpell")
  if type(legacy) == "function" then
    return legacy
  end
  return nil
end

local function IsSpellKnown(spellID)
  local check = SpellKnownFunction()
  if not check then
    return nil
  end
  local ok, known = pcall(check, spellID)
  if not ok or ns.IsSecret(known) then
    return nil
  end
  return known == true
end

function Model.HasReapingTalent()
  return IsSpellKnown(REAPING_TALENT)
end

-- Diagnostic only (self-test log): whether the client reports Blightburst as
-- known. Putrefy is modelled with Blightburst either way until logs show this
-- check is reliable.
function Model.HasBlightburstTalent()
  return IsSpellKnown(BLIGHTBURST_TALENT)
end

-- Plain return value of an API call, or nil when it fails or is secret.
local function PlainCall(fn, ...)
  if type(fn) ~= "function" then
    return nil
  end
  local ok, value = pcall(fn, ...)
  if not ok or ns.IsSecret(value) then
    return nil
  end
  return value
end

local function Field(object, key)
  if type(object) ~= "table" or ns.IsSecret(object) then
    return nil
  end
  return PlainCall(function()
    return object[key]
  end)
end

-- Scans the active talent loadout for a purchased node whose spell is
-- Blightfall, by spell ID or by localized name (the talent's own spell ID
-- may differ from the button spell). Returns true/false, or nil when the
-- loadout cannot be read (API missing, data not loaded yet, secret values).
local function ScanTalentsForBlightfall()
  local classTalents, traits = rawget(_G, "C_ClassTalents"), rawget(_G, "C_Traits")
  if type(classTalents) ~= "table" or type(traits) ~= "table" then
    return nil
  end
  local configID = PlainCall(classTalents.GetActiveConfigID)
  local config = configID and PlainCall(traits.GetConfigInfo, configID)
  local treeIDs = config and Field(config, "treeIDs")
  if type(treeIDs) ~= "table" or #treeIDs == 0 then
    return nil
  end
  local wantedName = C_Spell and PlainCall(C_Spell.GetSpellName, SPELL.BLIGHTFALL)
  local function Matches(spellID)
    if type(spellID) ~= "number" or spellID == 0 then
      return false
    end
    if spellID == SPELL.BLIGHTFALL then
      return true
    end
    return wantedName ~= nil and PlainCall(C_Spell.GetSpellName, spellID) == wantedName
  end
  local scanned = 0
  for _, treeID in ipairs(treeIDs) do
    local nodeIDs = PlainCall(traits.GetTreeNodes, treeID)
    for _, nodeID in ipairs(type(nodeIDs) == "table" and nodeIDs or {}) do
      local node = PlainCall(traits.GetNodeInfo, configID, nodeID)
      local rank = node and Field(node, "activeRank")
      local entry = node and Field(node, "activeEntry")
      local entryID = entry and Field(entry, "entryID")
      if type(rank) == "number" then
        scanned = scanned + 1
      end
      if type(rank) == "number" and rank > 0 and entryID then
        local entryInfo = PlainCall(traits.GetEntryInfo, configID, entryID)
        local definitionID = entryInfo and Field(entryInfo, "definitionID")
        local definition = definitionID and PlainCall(traits.GetDefinitionInfo, definitionID)
        if
          definition
          and (Matches(Field(definition, "spellID")) or Matches(Field(definition, "overriddenSpellID")))
        then
          return true
        end
      end
    end
  end
  -- No readable node at all means the loadout is not loaded, not "untalented".
  if scanned == 0 then
    return nil
  end
  return false
end

-- Blightfall is a 1-point Unholy talent. Returns true/false, or nil when the
-- client offers no way to tell (the caller then stays active: fail open).
-- The spellbook check is trusted only when it says "known": an override
-- spell may not be reported as known even when talented.
function Model.HasBlightfallTalent()
  if IsSpellKnown(SPELL.BLIGHTFALL) == true then
    return true
  end
  return ScanTalentsForBlightfall()
end
local SIGNAL_LEAD_SECONDS = 3 -- about two global cooldowns

ns.TRACKED_SPELLS = {}
for id in pairs(EXTENSION_BY_SPELL) do
  ns.TRACKED_SPELLS[id] = true
end
for id in pairs(SOUL_REAPER_SPELLS) do
  ns.TRACKED_SPELLS[id] = true
end
for id in pairs(VIRULENT_PLAGUE_APPLIERS) do
  ns.TRACKED_SPELLS[id] = true
end
for id in pairs(DREAD_PLAGUE_APPLIERS) do
  ns.TRACKED_SPELLS[id] = true
end
for id in pairs(PUTREFY_LOG_ONLY) do
  ns.TRACKED_SPELLS[id] = true
end
for _, id in pairs(SPELL) do
  ns.TRACKED_SPELLS[id] = true
end

local state = {
  ready = false,
  vpExpires = nil,
  dpExpires = nil,
  duration = nil, -- Virulent Plague
  dpDuration = nil, -- Dread Plague (own tooltip, may differ)
  vpTotal = nil,
  dpTotal = nil,
  tooltipStatus = "unknown",
  soulReaperEnds = nil,
  soulReaperExtensions = 0, -- of the current debuff (12.2 set)
  darkTransformationAt = nil,
  bossEncounter = false, -- between ENCOUNTER_START and ENCOUNTER_END
}
Model.state = state

-- Boss encounters (dungeon and raid bosses, set from ENCOUNTER_START /
-- ENCOUNTER_END) keep the Soul Reaper timing rule with adds, as in SimC.
function Model.SetBossEncounter(active)
  state.bossEncounter = active == true
end

-- Tooltip parsing -----------------------------------------------------------

local BIG_SUFFIXES = {
  { "^%s*[Mm]rd", 1e9 },
  { "^%s*[Bb]illion", 1e9 },
  { "^%s*[Mm]io", 1e6 },
  { "^%s*[Mm]illion", 1e6 },
}

local function TokenToNumber(token, following)
  for _, suffix in ipairs(BIG_SUFFIXES) do
    if following:find(suffix[1]) then
      local decimal = tonumber((token:gsub(",", ".")))
      return decimal and decimal * suffix[2] or nil
    end
  end
  return tonumber((token:gsub("[%.,]", "")))
end

-- Chinese descriptions can include a separate explosion on host death.
-- Only use damage in the sentence that gives the disease duration.
local FULLWIDTH = { "０", "１", "２", "３", "４", "５", "６", "７", "８", "９" }

local function NormalizeChineseText(text)
  text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    :gsub("|H.-|h(.-)|h", "%1"):gsub("|T.-|t", ""):gsub("|A.-|a", "")
    :gsub("，", ","):gsub("．", "."):gsub("％", "%%")
    :gsub(" ", " "):gsub(" ", " "):gsub(" ", " ")
  for i, digit in ipairs(FULLWIDTH) do text = text:gsub(digit, tostring(i - 1)) end
  return text
end

local function ChineseAmount(token)
  token = token:gsub("%s", "")
  if token:find(",", 1, true) then
    local integer, decimal = token:match("^([%d,]+)(%.?%d*)$")
    if not integer or integer:find(",,", 1, true) or integer:sub(-1) == "," then return nil end
    local groups = {}
    for group in integer:gmatch("[^,]+") do groups[#groups + 1] = group end
    if #groups < 2 or #groups[1] < 1 or #groups[1] > 3 then return nil end
    for i = 2, #groups do if #groups[i] ~= 3 then return nil end end
    token = table.concat(groups) .. decimal
  end
  local value = tonumber(token)
  if value and value > 0 and value <= 1e15 then return value end
end

-- Explicit total duration takes precedence over periodic tick intervals.
local function ChineseDuration(clause)
  local token = clause:match("在%s*([%d%.]+)%s*秒内")
    or clause:match("在接下来的%s*([%d%.]+)%s*秒内")
    or clause:match("持续%s*([%d%.]+)%s*秒")
    or clause:match("持续时间为%s*([%d%.]+)%s*秒")
  local value = token and tonumber(token)
  if value and value > 0 and value <= 3600 then return value end
end

local function ChineseInterval(clause)
  local token = clause:match("每隔%s*([%d%.]+)%s*秒") or clause:match("每%s*([%d%.]+)%s*秒")
  if token then return tonumber(token), true end
  if clause:find("每秒", 1, true) then return 1, true end
end

local CN_UNITS = { { "万亿", 1e12 }, { "亿", 1e8 }, { "万", 1e4 } }

local function DamageCandidates(clause)
  local candidates = {}
  for token, after in clause:gmatch("(%d[%d%., ]*)()") do
    local tail, multiplier = clause:sub(after), 1
    for _, unit in ipairs(CN_UNITS) do
      if tail:sub(1, #unit[1]) == unit[1] then
        tail, multiplier = tail:sub(#unit[1] + 1), unit[2]
        break
      end
    end
    -- A damage amount must be followed by damage text, not a host count,
    -- radius or percentage. Keep the search local to this number.
    local gap = tail:sub(1, 54):match("^(.-)伤害")
    if gap and not gap:find("[%d%%]") and not gap:find("秒", 1, true)
      and not gap:find("码", 1, true) and not gap:find("倍", 1, true)
      and not gap:find("个", 1, true) and not gap:find("名", 1, true) then
      local value = ChineseAmount(token)
      if value then candidates[#candidates + 1] = value * multiplier end
    end
  end
  return candidates
end

local function ParseChineseDescription(text)
  text = NormalizeChineseText(text)
  -- Chinese full stops/semicolons are complete UTF-8 delimiters, not Lua
  -- character classes (which would split individual multibyte characters).
  local clauses = text:gsub("。", "\n"):gsub("；", "\n")
  local total, seconds
  local durationFound = false
  for clause in clauses:gmatch("[^\n]+") do
    local duration = ChineseDuration(clause)
    if duration then
      durationFound = true
      local amounts = DamageCandidates(clause)
      if #amounts > 1 then return nil, nil, "cn-ambiguous-damage" end
      if #amounts == 1 then
        local interval, periodic = ChineseInterval(clause)
        if periodic and (not interval or interval <= 0 or interval > duration) then
          return nil, nil, "cn-invalid-interval"
        end
        if total then return nil, nil, "cn-ambiguous-duration" end
        total = periodic and amounts[1] * duration / interval or amounts[1]
        seconds = duration
      end
    end
  end
  if not total then return nil, nil, durationFound and "cn-no-damage" or "cn-no-duration" end
  return total, seconds, "ok"
end

-- Returns totalDamage, durationSeconds or nil plus a reason.
function Model.ParsePlagueDescription(text)
  if ns.IsSecret(text) then
    return nil, nil, "secret"
  end
  if type(text) ~= "string" or text == "" then
    return nil, nil, "empty"
  end

  -- The spell description follows the client, independently of the UI setting.
  if text:find("秒", 1, true) then
    return ParseChineseDescription(text)
  end

  local duration
  local durationStart
  for startPos, token, unit in text:gmatch("()(%d+[%.,]?%d*)%s*(%a+)") do
    local lowered = unit:lower()
    if lowered:find("^sek") or lowered:find("^sec") then
      duration = tonumber((token:gsub(",", ".")))
      durationStart = startPos
      break
    end
  end

  local best
  for startPos, token, endPos in text:gmatch("()(%d[%d%.,]*)()") do
    if startPos ~= durationStart then
      local value = TokenToNumber(token, text:sub(endPos, endPos + 12))
      if value and (not best or value > best) then
        best = value
      end
    end
  end

  if not duration or duration <= 0 then
    return nil, nil, "no-duration"
  end
  if not best or best <= 0 then
    return nil, nil, "no-damage"
  end
  return best, duration, "ok"
end

local function ReadDescription(spellID)
  if not (C_Spell and C_Spell.GetSpellDescription) then
    return nil
  end
  local ok, text = pcall(C_Spell.GetSpellDescription, spellID)
  if not ok then
    return nil
  end
  return text
end

-- Only retain successful, public descriptions. A failed read must clear
-- the estimate even if the previous sample was good.
local parsed = {}
local function ParseSample(id, text)
  if ns.IsSecret(text) then return nil, nil, "secret" end
  local previous = parsed[id]
  if previous and type(text) == "string" and text == previous.text then
    return previous.total, previous.duration, "ok"
  end
  local total, duration, reason = Model.ParsePlagueDescription(text)
  if reason == "ok" then
    parsed[id] = { text = text, total = total, duration = duration }
  end
  return total, duration, reason
end

-- Refreshes the live per-plague totals. Returns a log-ready table.
function Model.SampleTooltips()
  local vpText = ReadDescription(SPELL.VIRULENT_PLAGUE)
  local dpText = ReadDescription(SPELL.DREAD_PLAGUE)
  local vpTotal, vpDuration, vpReason = ParseSample(SPELL.VIRULENT_PLAGUE, vpText)
  local dpTotal, dpDuration, dpReason = ParseSample(SPELL.DREAD_PLAGUE, dpText)

  if vpReason == "ok" and dpReason == "ok" then
    state.vpTotal = vpTotal
    state.dpTotal = dpTotal
    state.duration = vpDuration
    state.dpDuration = dpDuration
    state.tooltipStatus = "ok"
  else
    state.vpTotal = nil
    state.dpTotal = nil
    state.tooltipStatus = vpReason ~= "ok" and vpReason or dpReason
  end

  return {
    vpTotal = vpTotal,
    dpTotal = dpTotal,
    vpDuration = vpDuration,
    dpDuration = dpDuration,
    vpReason = vpReason,
    dpReason = dpReason,
    -- Raw text only when readable, so a parsing problem can be fixed offline.
    vpText = (vpReason ~= "secret") and ns.Plain(vpText) or "SECRET",
    dpText = (dpReason ~= "secret") and ns.Plain(dpText) or "SECRET",
  }
end

-- Cast handling ---------------------------------------------------------------

local function Remaining(expires, now)
  if not expires then
    return 0
  end
  local left = expires - now
  return left > 0 and left or 0
end

-- Returns a short tag describing what the cast changed (for the log).
function Model.OnPlayerCast(spellID, now)
  if spellID == SPELL.OUTBREAK then
    state.vpExpires = now + (state.duration or 24)
    state.dpExpires = now + (state.dpDuration or state.duration or 24)
    return "plagues-applied"
  end
  if spellID == SPELL.DARK_TRANSFORMATION then
    state.ready = true
    state.darkTransformationAt = now
    state.dtEndsAt = now + DARK_TRANSFORMATION_DURATION
    state.epidemicInWindow = false
    state.nowReason = nil
    return "blightfall-ready"
  end
  if spellID == SPELL.BLIGHTFALL then
    state.ready = false
    state.nowReason = nil
    state.vpExpires = nil
    state.dpExpires = nil
    return "blightfall-consumed"
  end
  if SOUL_REAPER_SPELLS[spellID] then
    state.soulReaperEnds = now + SOUL_REAPER_DEBUFF_SECONDS
    state.soulReaperExtensions = 0
    return "soul-reaper-window"
  end
  -- Same order as the game: extensions only touch ticking plagues, then the
  -- strike applies a fresh Virulent Plague if none is ticking.
  local tags = {}
  if EPIDEMIC_SPELLS[spellID] and state.ready then
    -- Epidemic is only worth casting with several plagued enemies: treat the
    -- current Blightfall window as multi-target even if nameplates miss them.
    state.epidemicInWindow = true
  end
  if DT_EXTENDERS[spellID] and state.dtEndsAt and state.dtEndsAt > now then
    state.dtEndsAt = state.dtEndsAt + ETERNAL_AGONY_SECONDS
    table.insert(tags, "dt+" .. ETERNAL_AGONY_SECONDS)
  end
  if
    state.hasSet122
    and SET_12_2_EXTENDERS[spellID]
    and Remaining(state.soulReaperEnds, now) > 0
    and state.soulReaperExtensions < SET_12_2_MAX_EXTENSIONS
  then
    state.soulReaperEnds = state.soulReaperEnds + SET_12_2_EXTENSION_SECONDS
    state.soulReaperExtensions = state.soulReaperExtensions + 1
    table.insert(tags, "soul-reaper+" .. SET_12_2_EXTENSION_SECONDS)
  end
  -- Ticking state before this cast: a plague the cast applies is not also
  -- extended by it.
  local vpTicking = Remaining(state.vpExpires, now) > 0
  local dpTicking = Remaining(state.dpExpires, now) > 0
  local extension = EXTENSION_BY_SPELL[spellID]
  if extension then
    if vpTicking then
      state.vpExpires = state.vpExpires + extension
    end
    if dpTicking then
      state.dpExpires = state.dpExpires + extension
    end
    table.insert(tags, "extended+" .. extension)
  end
  if VIRULENT_PLAGUE_APPLIERS[spellID] and not vpTicking then
    state.vpExpires = now + (state.duration or 24)
    table.insert(tags, "vp-applied")
  end
  if DREAD_PLAGUE_APPLIERS[spellID] and not dpTicking then
    state.dpExpires = now + (state.dpDuration or state.duration or 24)
    table.insert(tags, "dp-applied")
  end
  return #tags > 0 and table.concat(tags, ",") or nil
end

-- True with at least two pieces of the 12.2 class set equipped. An unreadable
-- slot counts as not worn: the debuff then keeps its base duration.
local function HasSet122()
  local getItemID = rawget(_G, "GetInventoryItemID")
  if type(getItemID) ~= "function" then
    return false
  end
  local pieces = 0
  for _, slot in ipairs(SET_12_2_SLOTS) do
    local ok, itemID = pcall(getItemID, "player", slot)
    if ok and not ns.IsSecret(itemID) and itemID and SET_12_2_ITEMS[itemID] then
      pieces = pieces + 1
    end
  end
  return pieces >= 2
end

-- Talents and armor change only out of combat; refreshed on activation, spec
-- change and combat start. Returns the Reaping value for the log.
function Model.RefreshTalents()
  state.hasSet122 = HasSet122()
  state.hasReaping = Model.HasReapingTalent()
  return state.hasReaping
end

function Model.ResetCombatState()
  state.vpExpires = nil
  state.dpExpires = nil
  state.soulReaperEnds = nil
end

-- Calibration: integrates the tooltip damage rate over the time each plague
-- is modelled as ticking. After combat this is compared offline with the
-- damage meter's real plague tick damage (191587 / 1240996).
local calibration = {}
Model.calibration = calibration

function Model.ResetCalibration()
  calibration.vpUptime = 0
  calibration.dpUptime = 0
  calibration.vpExpected = 0
  calibration.dpExpected = 0
  calibration.maxEnemies = 0
  calibration.epidemicCasts = 0
  -- Post-combat Blightfall split (see Model.NoteEruptCast).
  calibration.strikeEruptExpected = 0
  calibration.strikeCasts = 0
  calibration.blightfallPredicted = 0
  calibration.blightfallCasts = 0
  calibration.missingPrediction = false
end

-- Blightfall shares its damage-meter rows (Virulent/Dread Plague Erupt,
-- 1241167 / 1241171) with the erupts of Scourge Strike, Vampiric Strike and
-- Putrefy (Blightburst). To split the post-combat total, each erupt is
-- modelled from the live tooltip:
--   Scourge Strike: 35 % + Scourging rank 2 (65 %) = 100 % of one tick
--   Vampiric Strike: same, x (1 + 75 % Infliction of Sorrow)
--   (SimC scourge_strike_base_t; values from the 12.1.0 spell data.)
--   Putrefy: 35 % of the damage of the next 3 s of each ticking plague
--   (Blightburst 1254552 effects #1 / #2, SimC trigger_blightburst).
local STRIKE_ERUPT_MULT = { [55090] = 1.0, [433895] = 1.75, [434422] = 1.75 }
local TICKS_PER_DURATION = 8
local PUTREFY_ERUPT = { [1247378] = true }
local BLIGHTBURST_SECONDS = 3
local BLIGHTBURST_SHARE = 0.35

function Model.NoteEruptCast(spellID, now)
  local mult = STRIKE_ERUPT_MULT[spellID]
  local putrefy = PUTREFY_ERUPT[spellID]
  if not (mult or putrefy) or state.tooltipStatus ~= "ok" then
    return
  end
  local dpDuration = state.dpDuration or state.duration
  local erupt = 0
  if Remaining(state.vpExpires, now) > 0 then
    erupt = erupt
      + state.vpTotal * Model.factors.vp
        * (putrefy and BLIGHTBURST_SHARE * BLIGHTBURST_SECONDS / state.duration or 1 / TICKS_PER_DURATION)
  end
  if Remaining(state.dpExpires, now) > 0 then
    erupt = erupt
      + state.dpTotal * Model.factors.vp
        * (putrefy and BLIGHTBURST_SHARE * BLIGHTBURST_SECONDS / dpDuration or 1 / TICKS_PER_DURATION)
  end
  calibration.strikeEruptExpected = calibration.strikeEruptExpected + erupt * (mult or 1)
  calibration.strikeCasts = calibration.strikeCasts + 1
end

-- prediction: the headline estimate shown when Blightfall was pressed.
function Model.NoteBlightfallCast(prediction)
  if prediction == nil then calibration.missingPrediction = true end
  calibration.blightfallCasts = calibration.blightfallCasts + 1
  calibration.blightfallPredicted = calibration.blightfallPredicted + (prediction or 0)
end

function Model.NoteCastForCalibration(spellID)
  if EPIDEMIC_SPELLS[spellID] then
    calibration.epidemicCasts = calibration.epidemicCasts + 1
  end
end

-- Learned ratio "real plague tick damage / tooltip expectation". The tooltip
-- misses target-side and proc multipliers; the damage meter (readable after
-- combat) supplies the truth. Persisted in SavedVariables.
local MIN_EXPECTED_FOR_LEARNING = 20000
local LEARN_RATE = 0.3

local factors = { vp = 1, dp = 1, samples = 0 }
Model.factors = factors

-- Bumped whenever the learning rules change, which drops factors that were
-- learned under the old rules (v1 learned from a multi-dummy fight that the
-- nameplate count saw as single-target).
local FACTORS_VERSION = 2
Model.FACTORS_VERSION = FACTORS_VERSION

-- Learned factors are clamped to 0.5 .. 10 (see Model.Learn); anything else in
-- the saved file (NaN, inf, wrong type) is damage and ignored.
local function IsFactor(value)
  return type(value) == "number" and value >= 0.5 and value <= 10
end

function Model.LoadFactors(saved)
  if type(saved) == "table" and saved.version == FACTORS_VERSION and IsFactor(saved.vp) and IsFactor(saved.dp) then
    local samples = saved.samples
    if type(samples) ~= "number" or samples ~= samples or samples < 0 or samples > 1e6 then
      samples = 0
    end
    factors.vp, factors.dp, factors.samples = saved.vp, saved.dp, math.floor(samples)
  end
end

-- snapshot: calibration copy taken at combat end. Returns a log table or nil.
function Model.Learn(snapshot, actualVP, actualDP)
  if snapshot.maxEnemies > 1 or (snapshot.epidemicCasts or 0) > 0 then
    return { skipped = "multi-target", maxEnemies = snapshot.maxEnemies, epidemicCasts = snapshot.epidemicCasts }
  end
  if not actualVP or not actualDP then
    return { skipped = "no-damage-meter-rows" }
  end
  if snapshot.vpExpected < MIN_EXPECTED_FOR_LEARNING or snapshot.dpExpected < MIN_EXPECTED_FOR_LEARNING then
    return { skipped = "too-little-uptime" }
  end
  local rawVP = math.min(math.max(actualVP / snapshot.vpExpected, 0.5), 10)
  local rawDP = math.min(math.max(actualDP / snapshot.dpExpected, 0.5), 10)
  if factors.samples == 0 then
    factors.vp, factors.dp = rawVP, rawDP
  else
    factors.vp = factors.vp + LEARN_RATE * (rawVP - factors.vp)
    factors.dp = factors.dp + LEARN_RATE * (rawDP - factors.dp)
  end
  factors.samples = factors.samples + 1
  return { rawVP = rawVP, rawDP = rawDP, vp = factors.vp, dp = factors.dp, samples = factors.samples }
end
Model.ResetCalibration()

function Model.Accumulate(elapsed, now)
  local dpDuration = state.dpDuration or state.duration
  if not state.duration or state.duration <= 0 or not dpDuration or dpDuration <= 0 then
    return
  end
  if Remaining(state.vpExpires, now) > 0 then
    calibration.vpUptime = calibration.vpUptime + elapsed
    if state.vpTotal then
      calibration.vpExpected = calibration.vpExpected + state.vpTotal / state.duration * elapsed
    end
  end
  if Remaining(state.dpExpires, now) > 0 then
    calibration.dpUptime = calibration.dpUptime + elapsed
    if state.dpTotal then
      calibration.dpExpected = calibration.dpExpected + state.dpTotal / dpDuration * elapsed
    end
  end
end

local nameplates, knownPlate, present = {}, {}, {}
local trackPlates, seeded = false, false
local enemyCache = {}
local emptyDiag = { plates = 0, attackableAlive = 0, secretReads = 0 }
for index = 1, 40 do
  local token = "nameplate" .. index
  nameplates[index], knownPlate[token] = token, true
end

-- Seed once after activation/world entry, then let the nameplate manager
-- maintain the list. Only the status of present units needs to be polled.
function Model.TrackNameplates(enabled)
  trackPlates, seeded = enabled, false
  enemyCache.at, enemyCache.count, enemyCache.diag = nil, nil, nil
end
function Model.NoteNameplate(token, added)
  if not trackPlates or not seeded then return end
  if ns.IsSecret(token) or type(token) ~= "string" then
    seeded = false
  elseif knownPlate[token] then
    present[token] = added or nil
  end
end

local function ReadNameplate(unit)
  local exists = UnitExists(unit)
  if ns.IsSecret(exists) then
    return nil
  end
  if not exists then
    return false
  end
  local attackable = UnitCanAttack("player", unit)
  local dead = UnitIsDead(unit)
  local inCombat = UnitAffectingCombat(unit)
  if ns.IsSecret(attackable) or ns.IsSecret(dead) or ns.IsSecret(inCombat) then
    return nil
  end
  return true, attackable and not dead, inCombat
end

-- Counts attackable, living enemies in combat that have a nameplate. This is
-- an upper bound for the number of Virulent Plague targets: which enemies
-- actually carry the plague is secret.
-- Second return value: diagnostics (plates found / attackable+alive / secret
-- reads) so the log shows why the count is what it is.
function Model.CountEngagedEnemies()
  local count, plates, attackableAlive, secretReads = 0, 0, 0, 0
  local full = not trackPlates or not seeded
  for _, unit in ipairs(nameplates) do
    if full or present[unit] then
      local ok, exists, eligible, inCombat = pcall(ReadNameplate, unit)
      if full and trackPlates then
        present[unit] = not ok or exists ~= false
      end
      if not ok or exists == nil then
        secretReads = secretReads + 1
      elseif exists then
        plates = plates + 1
        if eligible then
          attackableAlive = attackableAlive + 1
          if inCombat then
            count = count + 1
          end
        end
      end
    end
  end
  seeded = trackPlates
  return count, { plates = plates, attackableAlive = attackableAlive, secretReads = secretReads }
end

local ENEMY_SCAN_INTERVAL = 0.5

-- Snapshot of everything the display and the log need.
function Model.Evaluate(now, cachedOnly)
  local remVP = Remaining(state.vpExpires, now)
  local remDP = Remaining(state.dpExpires, now)
  local result = {
    ready = state.ready,
    remVP = remVP,
    remDP = remDP,
    tooltipStatus = state.tooltipStatus,
  }
  -- A cast snapshot can reuse the last count but still evaluates timers at now.
  if not cachedOnly and (not enemyCache.at or now - enemyCache.at >= ENEMY_SCAN_INTERVAL or now < enemyCache.at) then
    enemyCache.count, enemyCache.diag = Model.CountEngagedEnemies()
    enemyCache.at = now
  end
  result.enemies, result.enemyDiag = enemyCache.count or 0, enemyCache.diag or emptyDiag

  local dpDuration = state.dpDuration or state.duration
  if state.tooltipStatus == "ok" and state.duration and state.duration > 0 and dpDuration and dpDuration > 0 then
    -- Extensions push the remaining time past the base duration; those are
    -- real extra ticks, so the remaining time is not capped.
    -- Dread Plague uses the Virulent Plague factor: both are shadow DoTs with
    -- the same multipliers, and the learned DP factor is inflated because the
    -- model misses Dread Plague jumping to a new host (uptime underestimated).
    -- factors.dp is still learned and logged for offline analysis.
    local dpPart = state.dpTotal * factors.vp * remDP / dpDuration
    local vpPart = state.vpTotal * factors.vp * remVP / state.duration
    result.estimateSingle = BLIGHTFALL_REMAINING_SHARE * (dpPart + vpPart)
    local targets = math.max(result.enemies, remVP > 0 and 1 or 0)
    result.estimateAll = BLIGHTFALL_REMAINING_SHARE * (dpPart + vpPart * targets)

    -- Soul Reaper debuff (1241521, from Reaping): +20 % damage taken from
    -- both plague erupts, which is what Blightfall deals. It sits on the
    -- Soul Reaper target only, so it raises the single-target share once.
    local soulReaperActive = Remaining(state.soulReaperEnds, now) > 0
    if soulReaperActive and state.hasReaping ~= false then
      local bonus = result.estimateSingle * SOUL_REAPER_ERUPT_BONUS
      result.estimateSingle = result.estimateSingle + bonus
      result.estimateAll = result.estimateAll + bonus
      result.soulReaperBonus = true
    end
  end

  local soulReaperLeft = Remaining(state.soulReaperEnds, now)
  local dtReadyIn = state.darkTransformationAt
      and (state.darkTransformationAt + DARK_TRANSFORMATION_COOLDOWN - now)
    or nil
  result.soulReaperLeft = soulReaperLeft
  result.dtReadyIn = dtReadyIn

  local dtLeft = state.dtEndsAt and (state.dtEndsAt - now) or nil
  result.dtLeft = dtLeft
  -- Full window length including Eternal Agony extensions (for a progress bar).
  result.dtTotal = state.dtEndsAt and state.darkTransformationAt and (state.dtEndsAt - state.darkTransformationAt)
    or nil
  result.plagueDuration = state.duration
  result.dpDuration = dpDuration

  -- DT expiry remains a cue even when the player let both plagues expire.
  -- Early plague warnings cannot consume it. Core keeps the once-per-DT
  -- latch until the next DT cast.
  if state.ready and dtLeft and dtLeft <= SIGNAL_LEAD_SECONDS then
    result.cueSignal = "now-dt-ending"
    if state.nowReason == "now-plagues-expiring" or state.nowReason == "now-dt-ready"
      or (remVP <= 0 and remDP <= 0) then
      state.nowReason = "now-dt-ending"
    end
  end

  -- Once a "now" rule fires the signal latches until Blightfall is cast, so
  -- the cue cannot flicker back to "charging" (and is announced once).
  if not state.ready then
    result.signal = "idle"
  elseif result.cueSignal and state.nowReason == "now-dt-ending" then
    -- DT expiry wins over an earlier plague warning or missing plagues.
    result.signal = state.nowReason
  elseif remVP <= 0 and remDP <= 0 then
    result.signal = "no-plagues"
  elseif state.nowReason then
    result.signal = state.nowReason
  else
    local reason
    if
      soulReaperLeft > 0
      and soulReaperLeft <= SIGNAL_LEAD_SECONDS
      -- Soul Reaper must never announce an early Blightfall while DT runs.
      and dtLeft and dtLeft <= SIGNAL_LEAD_SECONDS
      -- SimC: (active_enemies <= 3 | raid_event.pull.has_boss). Epidemic in
      -- the window stands for "more than 3" (nameplate counts can miss
      -- enemies); a boss encounter keeps the rule with any number of adds.
      and (state.bossEncounter or (result.enemies <= SOUL_REAPER_RULE_MAX_ENEMIES and not state.epidemicInWindow))
      and state.hasReaping ~= false
    then
      reason = "now-soul-reaper"
    elseif dtLeft and dtLeft <= SIGNAL_LEAD_SECONDS then
      -- Covers the end of the DT window and every moment after it.
      reason = "now-dt-ending"
    elseif dtReadyIn and dtReadyIn <= SIGNAL_LEAD_SECONDS then
      reason = "now-dt-ready"
    elseif math.max(remVP, remDP) <= SIGNAL_LEAD_SECONDS then
      reason = "now-plagues-expiring"
    end
    if reason then
      state.nowReason = reason
      result.signal = reason
    else
      result.signal = "charging"
    end
  end
  -- A valid Soul Reaper signal shares the same cue latch as DT expiry.
  -- Keep the voice reason aligned with the display reason.
  if result.cueSignal and result.signal == "now-soul-reaper" and soulReaperLeft > 0 then
    result.cueSignal = result.signal
  end
  return result
end
