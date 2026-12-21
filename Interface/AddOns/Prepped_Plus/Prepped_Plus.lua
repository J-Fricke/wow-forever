-- Prepped Plus
--
-- Prepped's slot panel beside the character sheet, cut down to a list you can
-- keep open while grinding, one row per slot:
--   H: Lionheart Helm
--   N: Mark of Fordring
-- The slot as one or two letters, then the target item's full name.
--   * the bar at the row's left edge shows how big the upgrade is, in item
--     rarity colours: orange 50%+ better than what you wear, purple 30%+,
--     blue 15%+, green 5%+, white under 5%, grey none (you wear it, or as good)
--   * the panel is as wide as the longest name, never cutting one
--     (/pplus <160-340> sets the narrowest it goes)
--   * the name's colour says where it comes from:
--       green   you're wearing it
--       blue    a reputation reward
--       yellow  a quest reward
--       orange  tradable: the Auction House (bind on equip, or a tradable craft)
--       white   a drop or vendor that binds on pickup
--   * an item above your level shows its level in red before the name
--   * gone: the % column, the legend and data lines, the selected slot's detail
--     (Worn / BiS / Upgrade / Source) and the Equip best button (/prep equip)
-- Hover a row for the item and the colour key; right-click still picks.
-- Prepped itself is unchanged; this hooks its panel after each refresh.

local PREFIX = "|cff0cd29fPrepped Plus|r "
local P = _G.Prepped
if not (P and P.SlotPanelUI and P.SlotPanelUI.refresh) then return end
local SPUI = P.SlotPanelUI

local DEFAULT_MIN, MAX_WIDTH, PAD, ROW_H, TITLE_H = 160, 420, 8, 18, 22
local CODE_LEFT, CODE_W = 8, 22 -- just past the row's colour strip
local NAME_LEFT = CODE_LEFT + CODE_W
-- Slot codes by inventory slot.
local CODE = { [1] = "H", [2] = "N", [3] = "S", [15] = "B", [5] = "C", [9] = "Wr", [10] = "Ha", [6] = "Wa",
  [7] = "L", [8] = "F", [11] = "R1", [12] = "R2", [13] = "T1", [14] = "T2", [16] = "MH", [17] = "OH", [18] = "Ra" }

-------------------------------------------------------------------------------
-- Colours
-------------------------------------------------------------------------------
local WEARING, REP, QUEST, AH = { 0.4, 1, 0.4 }, { 0.4, 0.75, 1 }, { 1, 0.82, 0 }, { 1, 0.6, 0.2 }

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

-- Name colour (nil: Prepped's own), and the item's level when it's above yours.
local function Look(r)
  if not (r and r.bisID) then return nil, nil end
  local minLevel, bindType = Info(r.bisID)
  local high = minLevel ~= nil and minLevel > UnitLevel("player") and minLevel or nil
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

-- The upgrade: how much better the target is than what you wear, 0 to 1.
-- Prepped's share (sim or weights) is what you wear as a part of the target.
local RARITY = { -- { at least, r, g, b }, biggest first
  { 0.50, 1, 0.5, 0 }, { 0.30, 0.64, 0.21, 0.93 }, { 0.15, 0, 0.44, 0.87 },
  { 0.05, 0.12, 1, 0 }, { 0.0001, 1, 1, 1 },
}
local POOR = { 0.62, 0.62, 0.62 }
local function BarColour(r)
  if not (r and r.bisID) or r.isBis then return POOR end
  local share = r.simShare or r.pct
  if not share then return POOR end
  local up = 1 - share
  for _, t in ipairs(RARITY) do
    if up >= t[1] then return { t[2], t[3], t[4] } end
  end
  return POOR
end

local function KeyLines(tip)
  tip:AddLine(" ")
  tip:AddLine("|cff66ff66wearing|r  |cff66bfffrep|r  |cffffd100quest|r  |cffff9933AH|r  white: drop", 0.7, 0.7, 0.7)
  tip:AddLine("|cffff5959Red number|r: the item's level, above yours", 0.7, 0.7, 0.7)
  tip:AddLine("Bar: upgrade size |cffff800050%+|r |cffa335ee30%+|r |cff0070dd15%+|r |cff1eff005%+|r |cffffffffless|r |cff9d9d9dnone|r", 0.7, 0.7, 0.7)
  tip:Show()
end

-------------------------------------------------------------------------------
-- Cutting the panel down
-------------------------------------------------------------------------------
local MinWidth = function() return (PreppedPlusDB and PreppedPlusDB.minWidth) or DEFAULT_MIN end

local function Measure(fs)
  if fs.GetUnboundedStringWidth then return fs:GetUnboundedStringWidth() end
  return fs:GetStringWidth()
end

-- Prepped shows and places these on every refresh; parked in a hidden frame
-- they stay out of sight whatever it does.
local parking = CreateFrame("Frame")
parking:Hide()

local cut, height, sizing = false, nil, false
local function Cut(panel)
  if cut then return end
  cut = true
  for _, part in ipairs({ panel.badge, panel.legend, panel.provenance, panel.equip }) do
    if part then part:SetParent(parking) end
  end
  for _, fs in ipairs(panel.detail or {}) do fs:SetParent(parking) end
  for _, row in ipairs(panel.rows) do
    row.strip:SetWidth(5)
    row.label:ClearAllPoints()
    row.label:SetPoint("LEFT", CODE_LEFT, 0)
    row.label:SetWidth(CODE_W)
    row.label:SetText((CODE[row.inv] or "?") .. ":")
    row.label:SetTextColor(0.7, 0.7, 0.7)
    row.right:SetParent(parking)
    row.name:SetPoint("LEFT", NAME_LEFT, 0)
    row.name:SetPoint("RIGHT", row, "RIGHT", -2, 0)
    row:HookScript("OnEnter", function(self) if self.data and self.data.bisID then KeyLines(GameTooltip) end end)
  end
  panel.title:SetPoint("RIGHT", panel, "RIGHT", -PAD, 0)
  panel.title:SetWordWrap(false)
  -- Prepped sizes the panel for its detail lines when a slot is hovered; keep ours.
  hooksecurefunc(panel, "SetHeight", function(self)
    if sizing or not height then return end
    sizing = true
    self:SetHeight(height)
    sizing = false
  end)
end

local function Layout(panel)
  waiting = false
  panel.title:SetText("Prepped")
  local y, w, any = -PAD - TITLE_H, MinWidth(), false
  for _, row in ipairs(panel.rows) do
    if row:IsShown() then
      any = true
      local r = row.data
      local c, high = Look(r)
      if c then row.name:SetTextColor(c[1], c[2], c[3]) end
      local b = BarColour(r)
      row.strip:SetColorTexture(b[1], b[2], b[3], 1)
      if high then row.name:SetText("|cffff5959" .. high .. "|r " .. (row.name:GetText() or "")) end
      row:ClearAllPoints()
      row:SetPoint("TOPLEFT", PAD, y)
      y = y - ROW_H
      w = math.max(w, NAME_LEFT + Measure(row.name) + 4 + 2 * PAD)
    end
  end
  w = math.min(math.ceil(w), MAX_WIDTH)
  panel:SetWidth(w)
  for _, row in ipairs(panel.rows) do row:SetWidth(w - 2 * PAD) end
  if panel.note then panel.note:SetWidth(w - 2 * PAD) end
  if any then
    height = -y + PAD
  else
    height = nil -- Prepped's own note ("no target...") sizes the panel
    return
  end
  sizing = true
  panel:SetHeight(height)
  sizing = false
end

hooksecurefunc(SPUI, "refresh", function()
  local panel = _G.PreppedSlotPanel
  if not (panel and panel:IsShown() and panel.rows) then return end
  Cut(panel)
  Layout(panel)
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
