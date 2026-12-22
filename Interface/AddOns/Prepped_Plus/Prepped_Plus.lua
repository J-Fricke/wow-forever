-- Prepped Plus
--
-- Prepped's slot panel beside the character sheet, cut down to a list you can
-- keep open while grinding, one row per slot:
--   H: Lionheart Helm
--   N: Mark of Fordring
-- The slot as one or two letters, then the target item's full name.
--   * the bar at the row's left edge ranks the upgrades against each other, in
--     item rarity colours: orange the biggest, then purple, blue, green, white;
--     dark grey no upgrade (you wear it, or as good). Below 60 Prepped shows
--     no gain, so the upgrade is the target's score less the worn item's.
--   * the panel is as wide as the longest name, never cutting one
--     (/pplus <160-340> sets the narrowest it goes)
--   * the name's colour says where it comes from:
--       green   you're wearing it
--       blue    a reputation reward
--       yellow  a quest reward
--       orange  tradable: the Auction House (bind on equip, or a tradable craft)
--       white   a drop or vendor that binds on pickup
--   * an item above your level shows its level in red before the name
--   * under the list, a one-line key for the bar colours, then one for the names
--   * gone: the % column, Prepped's legend and data lines, the selected slot's
--     detail (Worn / BiS / Upgrade / Source) and Equip best (/prep equip)
-- Hover a row for the item; right-click still picks.
-- Prepped itself is unchanged; this hooks its panel after each refresh.

local PREFIX = "|cff0cd29fPrepped Plus|r "
local P = _G.Prepped
if not (P and P.SlotPanelUI and P.SlotPanelUI.refresh) then return end
local SPUI = P.SlotPanelUI

local DEFAULT_MIN, MAX_WIDTH, PAD, ROW_H, TITLE_H = 160, 420, 8, 18, 22
local CODE_LEFT, CODE_W = 8, 28 -- just past the row's colour strip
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

-- How much a row's target adds over what you wear. At 60, Prepped's readiness
-- gain. Below 60 Prepped shows no gain, so it's the target's score less the
-- worn item's, from the same level-60 scoring Prepped ranks the targets with.
local function Upgrade(r, inv)
  if not (r and r.bisID) or r.isBis or r.simTie then return 0 end
  if r.gain then return r.gain end
  local view = P.Core and P.Core.view
  local sd = view and view.slotData
  if not (sd and sd.bis) then return 0 end
  local target
  for _, b in pairs(sd.bis) do
    if type(b) == "table" and b.id == r.bisID then target = b break end
  end
  if not (target and target.points) then return 0 end
  local w = sd.worn and sd.worn[inv]
  local worn = (w and not w.unread and w.points) or 0
  return math.max(target.points - worn, 0)
end

-- Rarity colours, biggest upgrade first; grey for none.
local RANKS = { { 1, 0.5, 0 }, { 0.64, 0.21, 0.93 }, { 0, 0.44, 0.87 }, { 0.12, 1, 0 }, { 1, 1, 1 } }
local POOR = { 0.3, 0.3, 0.3 }

-- { [row] = colour }: the rows with an upgrade, biggest first, split into five
-- even bands (orange, purple, blue, green, white).
local function BarColours(rows)
  local list, out = {}, {}
  for _, row in ipairs(rows) do
    local up = row:IsShown() and Upgrade(row.data, row.inv) or 0
    if up > 0 then list[#list + 1] = { row = row, up = up } else out[row] = POOR end
  end
  table.sort(list, function(x, y) return x.up > y.up end)
  for i, e in ipairs(list) do
    out[e.row] = RANKS[math.min(#RANKS, math.floor((i - 1) * #RANKS / #list) + 1)]
  end
  return out
end

local BAR_LEGEND = "Upgrade: |cffff8000biggest|r |cffa335ee>|r |cff0070dd>|r |cff1eff00>|r |cffffffffsmallest|r  |cff4d4d4dnone|r"
local LEGEND = "|cff66ff66wearing|r  |cff66bfffrep|r  |cffffd100quest|r  |cffff9933AH|r  drop"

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
    row.label:SetWordWrap(false)
    row.label:SetText((CODE[row.inv] or "?") .. ":")
    row.label:SetTextColor(0.7, 0.7, 0.7)
    row.right:SetParent(parking)
    row.name:SetPoint("LEFT", NAME_LEFT, 0)
    row.name:SetPoint("RIGHT", row, "RIGHT", -2, 0)
  end
  panel.ppBars = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  panel.ppBars:SetTextColor(0.7, 0.7, 0.7)
  panel.ppBars:SetJustifyH("LEFT")
  panel.ppBars:SetText(BAR_LEGEND)
  panel.ppLegend = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  panel.ppLegend:SetTextColor(1, 1, 1)
  panel.ppLegend:SetJustifyH("LEFT")
  panel.ppLegend:SetText(LEGEND)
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
  local bars = BarColours(panel.rows)
  for _, row in ipairs(panel.rows) do
    if row:IsShown() then
      any = true
      local r = row.data
      local c, high = Look(r)
      if c then row.name:SetTextColor(c[1], c[2], c[3]) end
      local b = bars[row] or POOR
      row.strip:SetColorTexture(b[1], b[2], b[3], 1)
      if high then row.name:SetText("|cffff5959" .. high .. "|r " .. (row.name:GetText() or "")) end
      row:ClearAllPoints()
      row:SetPoint("TOPLEFT", PAD, y)
      y = y - ROW_H
      w = math.max(w, NAME_LEFT + Measure(row.name) + 4 + 2 * PAD)
    end
  end
  if any then w = math.max(w, Measure(panel.ppLegend) + 2 * PAD, Measure(panel.ppBars) + 2 * PAD) end
  w = math.min(math.ceil(w), MAX_WIDTH)
  panel:SetWidth(w)
  for _, row in ipairs(panel.rows) do row:SetWidth(w - 2 * PAD) end
  if panel.note then panel.note:SetWidth(w - 2 * PAD) end
  panel.ppLegend:SetShown(any)
  panel.ppBars:SetShown(any)
  if any then
    panel.ppBars:ClearAllPoints()
    panel.ppBars:SetPoint("TOPLEFT", PAD, y - 4)
    y = y - 4 - (panel.ppBars:GetStringHeight() or 12)
    panel.ppLegend:ClearAllPoints()
    panel.ppLegend:SetPoint("TOPLEFT", PAD, y - 2)
    y = y - 2 - (panel.ppLegend:GetStringHeight() or 12)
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
  if (msg or ""):lower():match("^%s*bars") then
    -- Each row's upgrade figures, to check the bar colours.
    local panel = _G.PreppedSlotPanel
    if not (panel and panel.rows) then print(PREFIX .. "open the character sheet first.") return end
    for _, row in ipairs(panel.rows) do
      local r = row:IsShown() and row.data
      if r then
        print(("%s %s: gain %s, share %s, sim share %s -> %.3f"):format(CODE[row.inv] or "?", tostring(r.bisName),
          tostring(r.gain), tostring(r.pct), tostring(r.simShare), Upgrade(r, row.inv)))
      end
    end
    return
  end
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
