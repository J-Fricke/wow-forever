-- Prepped Plus
--
-- Prepped's slot panel beside the character sheet, made to sit beside the game
-- world while you grind:
--   * as narrow as the item names allow: the panel fits the longest name shown,
--     never cutting one (/pplus <160-340> sets the narrowest it goes)
--   * the item name's colour says where it comes from:
--       green   you're wearing it
--       blue    a reputation reward
--       yellow  a quest reward
--       orange  tradable: the Auction House (bind on equip, or a tradable craft)
--       white   a drop or vendor that binds on pickup
--   * the slot name turns red when the item's level is above yours
--   * Source lines leave out the zone or dungeon, to stay short
-- Prepped itself is unchanged; this hooks its panel after each refresh.

local PREFIX = "|cff0cd29fPrepped Plus|r "
local P = _G.Prepped
if not (P and P.SlotPanelUI and P.SlotPanel and P.SlotPanelUI.refresh) then return end
local SPUI, SP = P.SlotPanelUI, P.SlotPanel

local FONT = "Fonts\\FRIZQT__.TTF"
local DEFAULT_MIN, MAX_WIDTH, PAD = 200, 420, 8
local LABEL_W = 50

-------------------------------------------------------------------------------
-- Source lines without the place
-------------------------------------------------------------------------------
local sourceText = SP.sourceText
SP.sourceText = function(src, ...)
  if type(src) == "table" and src.zone then
    local copy = {}
    for k, v in pairs(src) do copy[k] = v end
    copy.zone = nil
    src = copy
  end
  return sourceText(src, ...)
end

-------------------------------------------------------------------------------
-- Colours
-------------------------------------------------------------------------------
local WEARING, REP, QUEST, AH = { 0.4, 1, 0.4 }, { 0.4, 0.75, 1 }, { 1, 0.82, 0 }, { 1, 0.6, 0.2 }
local LABEL, LABEL_HIGH = { 0.85, 0.85, 0.85 }, { 1, 0.35, 0.35 }

local waiting = false
local function Info(id)
  local _, _, _, _, minLevel, _, _, _, _, _, _, _, _, bindType = C_Item.GetItemInfo(id)
  if not minLevel then
    waiting = true
    if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
  end
  return minLevel, bindType
end

local function RepTagged(id)
  local d = P.Core and P.Core.data and P.Core.data()
  return d and d.repTagged and d.repTagged[id]
end

-- Name colour (nil: Prepped's own) and whether the item's level is above yours.
local function Look(r)
  if not (r and r.bisID) then return nil, false end
  local minLevel, bindType = Info(r.bisID)
  local high = minLevel ~= nil and minLevel > UnitLevel("player")
  if r.isBis then return WEARING, high end
  local src = type(r.source) == "string" and r.source or ""
  if RepTagged(r.bisID) or src:find("reputation", 1, true) or src:find(", Honored", 1, true)
    or src:find(", Revered", 1, true) or src:find(", Exalted", 1, true) or src:find(", Friendly", 1, true) then
    return REP, high
  end
  if src:find("Quest:", 1, true) then return QUEST, high end
  if bindType == 2 or src:find("Auction House", 1, true) then return AH, high end
  return nil, high
end

local function KeyLines(tip)
  tip:AddLine(" ")
  tip:AddLine("|cff66ff66wearing|r  |cff66bfffrep|r  |cffffd100quest|r  |cffff9933AH|r  white: drop", 0.7, 0.7, 0.7)
  tip:AddLine("|cffff5959Red slot name|r: above your level", 0.7, 0.7, 0.7)
  tip:Show()
end

-------------------------------------------------------------------------------
-- Width: the longest row, no narrower than the minimum
-------------------------------------------------------------------------------
local function MinWidth() return (PreppedPlusDB and PreppedPlusDB.minWidth) or DEFAULT_MIN end

local function Measure(fs)
  if fs.GetUnboundedStringWidth then return fs:GetUnboundedStringWidth() end
  return fs:GetStringWidth()
end

local function Wanted(panel)
  local w = MinWidth()
  for _, row in ipairs(panel.rows) do
    if row:IsShown() then
      local need = LABEL_W + 6 + Measure(row.name) + 6 + Measure(row.right) + 2 + 2 * PAD
      if need > w then w = need end
    end
  end
  return math.min(math.ceil(w), MAX_WIDTH)
end

local hooked, shaped = false, nil
local function Shape(panel, w)
  local inner = w - 2 * PAD
  panel:SetWidth(w)
  if panel.title and panel.badge then
    panel.title:SetPoint("RIGHT", panel.badge, "LEFT", -6, 0)
    panel.title:SetWordWrap(false)
  end
  if panel.legend then panel.legend:SetWidth(inner); panel.legend.text:SetWidth(inner) end
  if panel.provenance then panel.provenance:SetWidth(inner) end
  if panel.note then panel.note:SetWidth(inner) end
  for _, fs in ipairs(panel.detail or {}) do fs:SetWidth(inner) end
  for _, row in ipairs(panel.rows) do
    row:SetWidth(inner)
    if not hooked then
      row.label:SetFont(FONT, 10, "")
      row.label:SetWidth(LABEL_W)
      row.name:SetPoint("LEFT", LABEL_W + 6, 0)
      row:HookScript("OnEnter", function(self) if self.data and self.data.bisID then KeyLines(GameTooltip) end end)
    end
  end
  hooked, shaped = true, w
end

local inHook = false
hooksecurefunc(SPUI, "refresh", function()
  if inHook then return end
  local panel = _G.PreppedSlotPanel
  if not (panel and panel:IsShown() and panel.rows) then return end
  if not hooked then Shape(panel, panel:GetWidth()) end
  waiting = false
  for _, row in ipairs(panel.rows) do
    if row:IsShown() then
      local c, high = Look(row.data)
      if c then row.name:SetTextColor(c[1], c[2], c[3]) end
      local l = high and LABEL_HIGH or LABEL
      row.label:SetTextColor(l[1], l[2], l[3])
    end
  end
  local w = Wanted(panel)
  if w ~= shaped then
    Shape(panel, w)
    -- Lay the detail lines out again at the new width.
    inHook = true
    SPUI.refresh()
    inHook = false
  end
end)

local pending = false
local ev = CreateFrame("Frame")
ev:RegisterEvent("GET_ITEM_INFO_RECEIVED")
ev:RegisterEvent("PLAYER_LEVEL_UP")
ev:SetScript("OnEvent", function(_, event)
  if event == "GET_ITEM_INFO_RECEIVED" and not waiting then return end
  -- Item info arrives in bursts: one refresh after it settles.
  if pending then return end
  pending = true
  C_Timer.After(0.3, function()
    pending = false
    local panel = _G.PreppedSlotPanel
    if panel and panel:IsShown() then SPUI.refresh() end
  end)
end)

SLASH_PREPPEDPLUS1 = "/pplus"
SlashCmdList.PREPPEDPLUS = function(msg)
  PreppedPlusDB = PreppedPlusDB or {}
  local n = tonumber(msg)
  if n and n >= 160 and n <= 340 then
    PreppedPlusDB.minWidth = math.floor(n + 0.5)
    print(PREFIX .. "slot panel at least " .. PreppedPlusDB.minWidth .. " wide; it widens to fit the longest item name.")
    local panel = _G.PreppedSlotPanel
    if panel and panel:IsShown() then SPUI.refresh() end
  else
    print(PREFIX .. "/pplus <160-340> sets the slot panel's narrowest width (now " .. MinWidth()
      .. "); it widens to fit the longest item name.")
  end
end
