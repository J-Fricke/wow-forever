-- GearQuest Plus
--
-- A small bar beside GearQuest's spec picker:
--   [-] Lv 42 [+]  looks ahead: the hunt list as it will be at that level.
--                  Shift-click steps 5 levels; right-click the level returns
--                  to your own character. Uses GearQuest's own preview mode
--                  (the /gq level command), with your class and faction.
--   Sta+           switches to a copy of your spec (GearQuest's custom spec,
--                  named "<spec> +Sta") with Stamina weighted a little more
--                  (x1.5 by default, /gqp sta <1-3>), and back. The first
--                  switch scores the list once, as saving a custom spec does.

local PREFIX = "|cff66ccffGearQuest Plus|r "
local SUFFIX = " +Sta"
local NAME_LIMIT = 20

local GQ
local bar

-------------------------------------------------------------------------------
-- Look-ahead
-------------------------------------------------------------------------------
local function MaxLevel() return (GQ and GQ.MAX_PLAYER_LEVEL) or 60 end
local function Previewing() return GQ.IsPreviewEnabled and GQ:IsPreviewEnabled() end
local function ShownLevel() return (GQ.GetEffectiveLevel and GQ:GetEffectiveLevel()) or UnitLevel("player") end

local Update

local function PreviewLevel(level)
  level = math.max(1, math.min(MaxLevel(), level))
  if level == UnitLevel("player") then
    if Previewing() then GQ.Preview:SetEnabled(false) end
  else
    -- Your own class and faction at that level, then the level.
    if not Previewing() then GQ.Preview:ApplyCurrentCharacter() end
    local ok, err = GQ.Preview:SetLevel(level)
    if not ok and err then print(PREFIX .. err) end
  end
  if GQ.RefreshUI then GQ:RefreshUI() end
  Update()
end

local function BackToMe()
  if Previewing() then GQ.Preview:SetEnabled(false) end
  if GQ.RefreshUI then GQ:RefreshUI() end
  Update()
end

-------------------------------------------------------------------------------
-- Sta+ spec
-------------------------------------------------------------------------------
local function ClassFile() return GQ.GetEffectiveClass and GQ:GetEffectiveClass() end
local function SpecId() return GQ.GetEffectiveSpec and GQ:GetEffectiveSpec() end

-- The shipped spec under the current pick (a custom spec's base).
local function BaseSpec(classFile, specId)
  local rec = GQ.Custom and GQ.Custom:Get(classFile, specId)
  return rec and rec.base or specId, rec
end

local function IsStaSpec(rec)
  return rec and type(rec.name) == "string" and rec.name:sub(-#SUFFIX) == SUFFIX
end

local function StaName(classFile, base)
  local shipped = GQ.Custom:Shipped(classFile, base)
  local label = (shipped and shipped.label) or base
  return label:sub(1, NAME_LIMIT - #SUFFIX) .. SUFFIX
end

-- Sta+ is the spec's own weights with Stamina multiplied by db.staMult
-- (default 1.5: Beast Mastery 0.1 -> 0.15). Everything else stays GearQuest's.
-- /gqp sta <1-3> changes the multiplier; the next Sta+ click rescores.
local DEFAULT_MULT = 1.5

local function StaMult()
  local m = GearQuestPlusDB and tonumber(GearQuestPlusDB.staMult)
  return m or DEFAULT_MULT
end

local function StaOverrides(classFile, base)
  local shipped = GQ.Custom:Shipped(classFile, base)
  local w = shipped and shipped.weights or {}
  local sta = (w.sta or 0) * StaMult()
  return { sta = math.floor(sta * 1000 + 0.5) / 1000 }
end

local function SameOverrides(a, b)
  for k, v in pairs(a) do if b[k] ~= v then return false end end
  for k in pairs(b) do if a[k] == nil then return false end end
  return true
end

local building = false

local function UseSpec(classFile, specId)
  local ok, err = GQ.Spec:SetSelectedSpec(specId, classFile)
  if not ok and err then print(PREFIX .. err) end
  if GQ.Log and GQ.Log.UpdateSpecButton then GQ.Log:UpdateSpecButton() end
  Update()
end

local function ToggleSta()
  if building or not (GQ.Custom and GQ.Spec) then return end
  local classFile, specId = ClassFile(), SpecId()
  if not (classFile and specId) then return end
  local base, rec = BaseSpec(classFile, specId)
  if IsStaSpec(rec) then UseSpec(classFile, base) return end

  local name = StaName(classFile, base)
  local wanted = StaOverrides(classFile, base)
  local existing = GQ.Custom:FindByName(classFile, name)
  local existingRec = existing and GQ.Custom:Get(classFile, existing)
  if existingRec and SameOverrides(existingRec.overrides or {}, wanted) then
    UseSpec(classFile, existing)
    return
  end

  local id
  if existingRec then
    -- Made under earlier numbers: same spec, new numbers, scored again.
    existingRec.overrides = wanted
    id = existing
    if GQ.Custom._built then GQ.Custom._built[id] = nil end
    if GQ.Custom._failed then GQ.Custom._failed[id] = nil end
  else
    local store = GQ.Custom:Store()
    if not store then print(PREFIX .. "GearQuest's save isn't ready yet.") return end
    store[classFile] = store[classFile] or {}
    local list = store[classFile]
    local highest = 0
    for i = 1, #list do
      local n = tonumber((list[i].id or ""):match("^c:(%d+)$"))
      if n and n > highest then highest = n end
    end
    id = "c:" .. (highest + 1)
    list[#list + 1] = { id = id, name = name, base = base, overrides = wanted }
  end
  if GQ.Data and GQ.Data.EnsureClassLoaded and not (GQ.Data.IsClassExpanded and GQ.Data:IsClassExpanded(classFile)) then
    GQ.Data:EnsureClassLoaded(classFile)
  end
  building = true
  Update()
  GQ.Custom:StartBuild(classFile, id, function(ok, err)
    building = false
    if not ok then
      print(PREFIX .. "scoring " .. name .. " didn't finish" .. (err and (": " .. tostring(err)) or "."))
      Update()
      return
    end
    print(PREFIX .. "scored " .. name .. ". Sta+ switches between it and " .. (GQ.Custom:Shipped(classFile, base) or {}).label .. ".")
    UseSpec(classFile, id)
  end, true)
end

-------------------------------------------------------------------------------
-- The bar
-------------------------------------------------------------------------------
local function SmallButton(parent, text, w)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(w, 20)
  b:SetText(text)
  return b
end

Update = function()
  if not bar then return end
  local level, mine = ShownLevel(), UnitLevel("player")
  if Previewing() and level ~= mine then
    bar.level:SetText(("|cff00ff00Lv %d|r"):format(level))
  else
    bar.level:SetText(("Lv %d"):format(mine))
  end
  bar.minus:SetEnabled(level > 1)
  bar.plus:SetEnabled(level < MaxLevel())

  local classFile, specId = ClassFile(), SpecId()
  local _, rec = BaseSpec(classFile, specId)
  if building then
    bar.sta:SetText("Scoring...")
  elseif IsStaSpec(rec) then
    bar.sta:SetText("|cff00ff00Sta+|r")
  else
    bar.sta:SetText("Sta+")
  end
end

local function Tip(owner, lines)
  GameTooltip:SetOwner(owner, "ANCHOR_TOP")
  for i, line in ipairs(lines) do
    if i == 1 then GameTooltip:SetText(line, 1, 1, 1) else GameTooltip:AddLine(line, 0.8, 0.8, 0.8, true) end
  end
  GameTooltip:Show()
end

local function Build(control)
  bar = CreateFrame("Frame", nil, control)
  bar:SetSize(170, 20)
  bar:SetPoint("RIGHT", control, "LEFT", -10, 0)

  bar.sta = SmallButton(bar, "Sta+", 62)
  bar.sta:SetPoint("RIGHT", bar, "RIGHT", 0, 0)
  bar.sta:SetScript("OnClick", ToggleSta)
  bar.sta:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText("Stamina-weighted spec", 1, 1, 1)
    GameTooltip:AddLine(("Switches to a copy of your spec with Stamina x%s. Click again to switch back."):format(StaMult()), 0.8, 0.8, 0.8, true)
    GameTooltip:AddLine(" ")
    GameTooltip:AddDoubleLine("/gqp sta 2", "Stamina x2", 0.4, 0.8, 1, 0.8, 0.8, 0.8)
    GameTooltip:AddDoubleLine("/gqp sta 1.25", "Stamina x1.25", 0.4, 0.8, 1, 0.8, 0.8, 0.8)
    GameTooltip:AddLine("Any number from 1 to 3. Then click Sta+ off and on to rescore.", 0.6, 0.6, 0.6, true)
    GameTooltip:Show()
  end)
  bar.sta:SetScript("OnLeave", GameTooltip_Hide)

  bar.plus = SmallButton(bar, "+", 22)
  bar.plus:SetPoint("RIGHT", bar.sta, "LEFT", -8, 0)
  bar.level = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  bar.level:SetPoint("RIGHT", bar.plus, "LEFT", -4, 0)
  bar.level:SetWidth(44)
  bar.level:SetJustifyH("CENTER")
  bar.minus = SmallButton(bar, "-", 22)
  bar.minus:SetPoint("RIGHT", bar.level, "LEFT", -4, 0)

  local function Step(dir)
    local n = IsShiftKeyDown() and 5 or 1
    PreviewLevel(ShownLevel() + dir * n)
  end
  bar.minus:SetScript("OnClick", function() Step(-1) end)
  bar.plus:SetScript("OnClick", function() Step(1) end)

  -- Right-click the level (a button over it) to return to your character.
  local hit = CreateFrame("Button", nil, bar)
  hit:SetAllPoints(bar.level)
  hit:RegisterForClicks("RightButtonUp")
  hit:SetScript("OnClick", BackToMe)
  hit:SetScript("OnEnter", function(self)
    Tip(self, { "Look ahead", "+ / - shows the hunt list at another level (Shift: 5 levels). Right-click returns to your level." })
  end)
  hit:SetScript("OnLeave", GameTooltip_Hide)

  -- Slash commands and GearQuest's own buttons change these too.
  local t = 0
  bar:SetScript("OnUpdate", function(_, dt)
    t = t + dt
    if t >= 1 then t = 0; Update() end
  end)
  bar:SetScript("OnShow", Update)
  Update()
end

-- GearQuest builds its spec control when its window first opens.
local finder
local function Find()
  local control = _G.GearQuestLogSpecControl
  if not control then return end
  if finder then finder:Cancel(); finder = nil end
  Build(control)
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function()
  GQ = _G.GearQuest
  if not (GQ and GQ.Preview and GQ.Spec) then
    print(PREFIX .. "GearQuest's preview and spec parts weren't found; the bar stays off.")
    return
  end
  finder = C_Timer.NewTicker(1, Find)
  Find()
end)

SLASH_GEARQUESTPLUS1 = "/gqp"
SlashCmdList.GEARQUESTPLUS = function(msg)
  GearQuestPlusDB = GearQuestPlusDB or {}
  local n = tonumber((msg or ""):match("^%s*sta%s+([%d%.]+)"))
  if n and n >= 1 and n <= 3 then
    GearQuestPlusDB.staMult = n
    print(PREFIX .. ("Sta+ weighs Stamina x%s. Click Sta+ (off, then on) to rescore."):format(n))
  else
    print(PREFIX .. ("/gqp sta <1-3> sets how much more Sta+ weighs Stamina (now x%s)."):format(StaMult()))
  end
end
