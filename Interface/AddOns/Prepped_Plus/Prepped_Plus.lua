-- Prepped Plus
--
-- Prepped's slot panel beside the character sheet, made to sit beside the game
-- world while you grind:
--   * narrower (250 by default; /pplus <200-340> sets it)
--   * the item name in each row is colour-coded:
--       green   you're wearing it
--       red     its level is above yours (the level-60 items, while levelling)
--       yellow  a quest reward
--   * place names in the Source line are short: BD, Strat, Scholo, STV
-- Prepped itself is unchanged; this hooks its panel after each refresh.

local PREFIX = "|cff0cd29fPrepped Plus|r "
local P = _G.Prepped
if not (P and P.SlotPanelUI and P.SlotPanel and P.SlotPanelUI.refresh) then return end
local SPUI, SP = P.SlotPanelUI, P.SlotPanel

local DEFAULT_WIDTH, PAD = 250, 8
local LABEL_W = 60

-------------------------------------------------------------------------------
-- Short place names
-------------------------------------------------------------------------------
local SHORT = {
  ["Blackrock Depths"] = "BD", ["Lower Blackrock Spire"] = "LBS", ["Upper Blackrock Spire"] = "UBS",
  ["Blackrock Spire"] = "BS", ["Stratholme"] = "Strat", ["Scholomance"] = "Scholo", ["Dire Maul"] = "DM",
  ["Zul'Farrak"] = "ZF", ["Sunken Temple"] = "ST", ["Maraudon"] = "Mara", ["Uldaman"] = "Ulda",
  ["Scarlet Monastery"] = "SM", ["Razorfen Kraul"] = "RFK", ["Razorfen Downs"] = "RFD",
  ["Shadowfang Keep"] = "SFK", ["Wailing Caverns"] = "WC", ["Blackfathom Deeps"] = "BFD",
  ["Gnomeregan"] = "Gnomer", ["Deadmines"] = "Deadmines", ["Stormwind Stockade"] = "Stocks",
  ["Ragefire Chasm"] = "RFC", ["Molten Core"] = "MC", ["Onyxia's Lair"] = "Ony", ["Blackwing Lair"] = "BWL",
  ["Zul'Gurub"] = "ZG", ["Alterac Valley"] = "AV", ["Warsong Gulch"] = "WSG", ["Arathi Basin"] = "AB",
  ["Stranglethorn Vale"] = "STV", ["Eastern Plaguelands"] = "EPL", ["Western Plaguelands"] = "WPL",
  ["Burning Steppes"] = "Steppes", ["Searing Gorge"] = "Gorge", ["Hillsbrad Foothills"] = "Hillsbrad",
  ["Arathi Highlands"] = "Arathi", ["The Hinterlands"] = "Hinterlands", ["Dustwallow Marsh"] = "Dustwallow",
  ["Thousand Needles"] = "1K Needles", ["Redridge Mountains"] = "Redridge", ["Silverpine Forest"] = "Silverpine",
  ["Tirisfal Glades"] = "Tirisfal", ["Elwynn Forest"] = "Elwynn", ["Stormwind City"] = "SW",
  ["Orgrimmar"] = "Org", ["Thunder Bluff"] = "TB", ["Undercity"] = "UC", ["Ironforge"] = "IF",
  ["Darnassus"] = "Darn", ["Un'Goro Crater"] = "Un'Goro", ["Swamp of Sorrows"] = "Swamp",
  ["Blasted Lands"] = "Blasted", ["Alterac Mountains"] = "Alterac", ["Stonetalon Mountains"] = "Stonetalon",
}
-- Longest first, so "Upper Blackrock Spire" goes before "Blackrock Spire".
local ORDER = {}
for k in pairs(SHORT) do ORDER[#ORDER + 1] = k end
table.sort(ORDER, function(a, b) return #a > #b end)

local function Shorten(text)
  if type(text) ~= "string" then return text end
  for _, long in ipairs(ORDER) do
    if text:find(long, 1, true) then
      text = text:gsub(long:gsub("%p", "%%%0"), SHORT[long])
    end
  end
  return text
end

local sourceText = SP.sourceText
SP.sourceText = function(...) return Shorten(sourceText(...)) end

-------------------------------------------------------------------------------
-- Row colours
-------------------------------------------------------------------------------
local WEARING, TOO_HIGH, QUEST = { 0.4, 1, 0.4 }, { 1, 0.35, 0.35 }, { 1, 0.82, 0 }

local waiting = false
local function Colour(r)
  if not (r and r.bisID) then return nil end
  if r.isBis then return WEARING end
  local _, _, _, _, minLevel = C_Item.GetItemInfo(r.bisID)
  if not minLevel then
    waiting = true
    if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(r.bisID) end
  elseif minLevel > UnitLevel("player") then
    return TOO_HIGH
  end
  if type(r.source) == "string" and r.source:find("^Quest:") then return QUEST end
  return nil
end

local function KeyLines(tip)
  tip:AddLine(" ")
  tip:AddLine("|cff66ff66Green|r wearing  |cffff5959Red|r above your level  |cffffd100Yellow|r quest", 0.7, 0.7, 0.7)
  tip:Show()
end

-------------------------------------------------------------------------------
-- Width
-------------------------------------------------------------------------------
local function Width() return (PreppedPlusDB and PreppedPlusDB.width) or DEFAULT_WIDTH end

local shaped
local function Shape(panel)
  local w = Width()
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
  for _, row in ipairs(panel.rows or {}) do
    row:SetWidth(inner)
    row.label:SetWidth(LABEL_W)
    row.name:SetPoint("LEFT", LABEL_W + 6, 0)
    if not shaped then row:HookScript("OnEnter", function(self) if self.data and self.data.bisID then KeyLines(GameTooltip) end end) end
  end
  shaped = w
end

local inHook = false
hooksecurefunc(SPUI, "refresh", function()
  if inHook then return end
  local panel = _G.PreppedSlotPanel
  if not (panel and panel:IsShown() and panel.rows) then return end
  if shaped ~= Width() then
    Shape(panel)
    -- Lay the detail lines out again at the new width.
    inHook = true
    SPUI.refresh()
    inHook = false
  end
  waiting = false
  for _, row in ipairs(panel.rows) do
    local c = row:IsShown() and Colour(row.data)
    if c then row.name:SetTextColor(c[1], c[2], c[3]) end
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
  if n and n >= 200 and n <= 340 then
    PreppedPlusDB.width = math.floor(n + 0.5)
    print(PREFIX .. "slot panel width " .. PreppedPlusDB.width .. ".")
    local panel = _G.PreppedSlotPanel
    if panel and panel:IsShown() then SPUI.refresh() end
  else
    print(PREFIX .. "/pplus <200-340> sets the slot panel's width (now " .. Width() .. "; Prepped's own is 340).")
  end
end
