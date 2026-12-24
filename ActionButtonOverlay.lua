local _, ns = ...
local Overlay = {}
ns.ActionButtonOverlay = Overlay

-- Only inspect known action bars. A cooldown-viewer icon is not an action.
local names = {}
local function add(name, native)
  names[#names + 1] = { name = name, source = native and "native" or "addon" }
end
for i = 1, 12 do
  for _, prefix in ipairs({ "Action", "MultiBarBottomLeft", "MultiBarBottomRight",
    "MultiBarRight", "MultiBarLeft", "MultiBar5", "MultiBar6", "MultiBar7" }) do
    add(prefix .. "Button" .. i, true)
  end
  for bar = 1, 10 do
    add("ElvUI_Bar" .. bar .. "Button" .. i)
    if bar <= 8 then
      local id = bar == 1 and "main" or "bar" .. bar
      add("YUI_YActionBar_Action_" .. id .. "_Button" .. i)
    end
  end
end
for i = 1, 180 do
  add("BT4Button" .. i)
  add("EABButton" .. i)
  if i <= 168 then add("DominosActionButton" .. i) end
end

local function number(v)
  if not ns.IsSecret(v) and type(v) == "number" and v > 0 then return v end
end
local function read(button, method, ...)
  if type(method) == "function" then
    local ok, v = pcall(method, button, ...)
    if ok then return number(v) end
  end
end

function Overlay.GetActionSpellID(button)
  if ns.IsSecret(button) or type(button) ~= "table" then return nil end
  local id = read(button, button.GetSpellId) or read(button, button.GetSpellID)
  if id then return id end
  local slot = read(button, button.GetAction) or read(button, button.GetAttribute, "action")
    or number(ns.ReadDkField(button, "_state_action")) or number(ns.ReadDkField(button, "action"))
  if not slot or type(GetActionInfo) ~= "function" then return nil end
  local ok, kind, action, sub = pcall(GetActionInfo, slot)
  if not ok or ns.IsSecret(kind) or not number(action) or ns.IsSecret(sub) then return end
  if kind == "spell" or (kind == "macro" and sub == "spell") then return action end
  if kind == "macro" and type(GetMacroSpell) == "function" then
    local found, first, second = pcall(GetMacroSpell, action)
    if found then return number(first) or number(second) end
  end
end

local function available(button, rendering)
  if type(button.IsForbidden) == "function" then
    local forbidden = button:IsForbidden()
    if ns.IsSecret(forbidden) or forbidden then return false end
  end
  if type(button.IsVisible) ~= "function" then return false end
  local shown = button:IsVisible()
  if ns.IsSecret(shown) or (rendering and not shown) then return false end
  -- Retail YActionBar leaves the native buttons shown at alpha zero.
  -- A cross there would be invisible, so skip the button. Test at display
  -- time so a bar that fades in for combat can still be prepared earlier.
  if rendering then
    local getAlpha = button.GetEffectiveAlpha or button.GetAlpha
    if type(getAlpha) == "function" then
      local alpha = getAlpha(button)
      if ns.IsSecret(alpha) or type(alpha) ~= "number" or alpha <= 0.01 then return false end
    end
  end
  if type(button.GetSize) ~= "function" then return false end
  local w, h = button:GetSize()
  return number(w) and number(h) and w > 1 and h > 1
end

local function key(id)
  -- Soul Reaper may be resolved to its override on the action bar.
  if id == 448229 then return 343294 end
  return id
end

-- Child of the button, so it hides and fades with its bar. Never hook or
-- write the secure button.
local created, prepared = {}, nil
local function AttachCross(overlay)
  if overlay._ibtActionCrossH then
    return
  end
  local h = overlay:CreateTexture(nil, "OVERLAY")
  h:SetColorTexture(1, 0, 0, 0.88)
  overlay._ibtActionCrossH = h
  local v = overlay:CreateTexture(nil, "OVERLAY")
  v:SetColorTexture(1, 0, 0, 0.88)
  overlay._ibtActionCrossV = v
end

local function UpdateCross(overlay)
  local h = overlay._ibtActionCrossH
  local v = overlay._ibtActionCrossV
  if not h or not v then
    return
  end
  h:ClearAllPoints()
  h:SetPoint("LEFT", overlay, "LEFT", 0, 0)
  h:SetPoint("RIGHT", overlay, "RIGHT", 0, 0)
  v:ClearAllPoints()
  v:SetPoint("TOP", overlay, "TOP", 0, 0)
  v:SetPoint("BOTTOM", overlay, "BOTTOM", 0, 0)
  local width, height = overlay:GetSize()
  h:SetHeight(math.max(2, (tonumber(height) or 0) * 0.24))
  v:SetWidth(math.max(2, (tonumber(width) or 0) * 0.24))
end

local function makeCross(button)
  local overlay = CreateFrame("Frame", nil, button)
  overlay:Hide()
  if overlay.EnableMouse then overlay:EnableMouse(false) end
  overlay:SetFrameStrata("HIGH")
  overlay:SetAllPoints(button)
  if type(button.GetFrameLevel) == "function" and type(overlay.SetFrameLevel) == "function" then
    local level = number(button:GetFrameLevel())
    if level then overlay:SetFrameLevel(level + 10) end
  end
  AttachCross(overlay)
  UpdateCross(overlay)
  return overlay
end

local function inspect(button, info, soul, putrefy)
  if not available(button) then return end
  local id = key(Overlay.GetActionSpellID(button))
  if (soul and id == 343294) or (putrefy and id == 1247378) then
    local frame = created[button] or makeCross(button)
    created[button] = frame
    prepared[#prepared + 1] = { button = button, id = id, source = info.source }
  end
end

function Overlay.Prepare()
  -- In combat only the first run (after a mid-fight reload).
  if prepared and InCombatLockdown and InCombatLockdown() then return end
  prepared = {}
  local soul = ns.Settings.Get("vipDkSoulReaperWarningEnabled")
  local putrefy = ns.Settings.Get("vipDkPutrefyWarningEnabled")
  if not (soul or putrefy) then return end
  local mode = ns.Settings.Get("crossBars")
  for _, info in ipairs(names) do
    if mode == "auto" or mode == info.source then
      local button = rawget(_G, info.name)
      if type(button) == "table" and not ns.IsSecret(button) then
        pcall(inspect, button, info, soul, putrefy)
      end
    end
  end
end

function Overlay.CreateCrossOverlay(button)
  return created[button]
end

local function matches(button, getID, expected)
  if not available(button, true) then return false end
  local id = getID(button)
  return not ns.IsSecret(id) and key(id) == expected
end
-- Prefer the first visible custom button in stable discovery order. Fallback
-- is per spell so a custom Soul Reaper does not suppress a native Putrefy.
local function pick(getID, id)
  local mode = ns.Settings.Get("crossBars")
  if not prepared then
    Overlay.Prepare()
    if not prepared then return end
  end
  local fallback
  for _, info in ipairs(prepared) do
    if info.id == id and (mode == "auto" or mode == info.source) then
      local ok, match = pcall(matches, info.button, getID, id)
      if ok and match then
        if info.source == "addon" or mode == "native" then return info end
        fallback = fallback or info
      end
    end
  end
  return fallback
end

function Overlay.ScanButtonsForSpellID(getID, id)
  local info = pick(getID, key(id))
  return info and { info.button } or {}
end

function Overlay.ScanButtonsForSpellIDs(getID, ids)
  local buttons, seen = {}, {}
  if type(ids) ~= "table" then return buttons end
  for id, enabled in pairs(ids) do
    if enabled == true and not seen[key(id)] then
      local info = pick(getID, key(id))
      if info then buttons[#buttons + 1] = info.button end
      seen[key(id)] = true
    end
  end
  return buttons
end
