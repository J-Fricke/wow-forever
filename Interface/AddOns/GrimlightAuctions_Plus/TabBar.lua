-- Grimlight Auctions Plus: TabBar
--
-- Problem: Grimlight Auctions (GA) moves Blizzard's Buy/Sell/Auctions tabs into
-- its left rail. LibAHTab (used by Auctionator and Disenchantry) anchors its tab
-- strip to the last native tab, so those tabs float in GA's content area. Their
-- pages also fill the whole AH frame and cover the rail, because GA only shifts
-- the native frames it knows about.
--
-- Fix, only while GA's rail is active:
--  * hide LibAHTab's floating tab strip
--  * show compact buttons in the footer (after the money display / CraftProfit
--    Scan) that click the real, hidden tabs
--  * anchor LibAHTab pages inside GA's content area, right of the rail
-- Nothing in GA is modified; everything is restored when GA's rail is inactive.

local PREFIX = "|cFF87CEEB[GA Plus]|r "

-- Short labels by LibAHTab tab id. Unknown tabs keep their own text.
local LABELS = {
  AuctionatorTabs_Shopping   = "Shop",
  AuctionatorTabs_Selling    = "Sell",
  AuctionatorTabs_Cancelling = "X",
  AuctionatorTabs_Auctionator = "Opt",
  Disenchantry               = "DE",
}

local BUTTON_H, BUTTON_PAD, BUTTON_GAP = 22, 14, 2

local container        -- holds our footer buttons
local buttons = {}     -- [i] = our button
local savedPoints = setmetatable({}, { __mode = "k" }) -- page frame -> original points
local applied = false  -- whether our layout is currently applied
local queued = false

local function TabLib()
  local lib = LibStub and LibStub("LibAHTab-1-0", true)
  local state = lib and lib.internalState
  if type(state) ~= "table" or type(state.Tabs) ~= "table" then return nil end
  return state
end

-- GA anchors the first native tab to its rail frame, which carries `usedHeight`.
local function GARail()
  local ah = AuctionHouseFrame
  local tab = ah and (ah.BuyTab or (ah.Tabs and ah.Tabs[1]))
  if not (tab and tab.GetNumPoints and tab:GetNumPoints() > 0) then return nil end
  local _, rail = tab:GetPoint(1)
  if type(rail) == "table" and rail ~= ah and rail.usedHeight and rail.IsShown and rail:IsShown() then
    return rail
  end
  return nil
end

local function TabID(state, tab)
  for id, t in pairs(state.usedIDs or {}) do
    if t == tab then return id end
  end
end

local function SavePoints(f)
  if savedPoints[f] then return end
  local pts = {}
  for i = 1, f:GetNumPoints() do pts[i] = { f:GetPoint(i) } end
  savedPoints[f] = pts
end

local function RestorePoints(f)
  local pts = savedPoints[f]
  if not pts then return end
  f:ClearAllPoints()
  for _, p in ipairs(pts) do f:SetPoint(unpack(p)) end
  savedPoints[f] = nil
end

-- GA's always-visible footer band ("Visit GrimlightDepot.com ... version · /ga").
-- GA stores it as `gaFooter` on its chrome frame, a child of AuctionHouseFrame.
local function GAFooter(ah)
  for _, child in ipairs({ ah:GetChildren() }) do
    local foot = rawget(child, "gaFooter")
    if type(foot) == "table" and foot.credit and foot.IsVisible and foot:IsVisible() then
      return foot
    end
  end
end

-- Flat buttons in the spirit of GA's theme.
local COLOR_BG     = { 0.10, 0.10, 0.12, 0.95 }
local COLOR_HOVER  = { 0.20, 0.20, 0.24, 1 }
local COLOR_ACTIVE = { 0.96, 0.55, 0.73, 0.35 } -- GA's pink (#f58cba), muted
local COLOR_BORDER = { 0.30, 0.30, 0.34, 1 }

local function Paint(b)
  local c = b.active and COLOR_ACTIVE or (b.hover and COLOR_HOVER or COLOR_BG)
  b.bg:SetColorTexture(unpack(c))
end

local function GetButton(i)
  local b = buttons[i]
  if b then return b end
  b = CreateFrame("Button", nil, container)
  b:SetHeight(BUTTON_H)
  local border = b:CreateTexture(nil, "BACKGROUND")
  border:SetAllPoints()
  border:SetColorTexture(unpack(COLOR_BORDER))
  b.bg = b:CreateTexture(nil, "BORDER")
  b.bg:SetPoint("TOPLEFT", 1, -1)
  b.bg:SetPoint("BOTTOMRIGHT", -1, 1)
  b:SetNormalFontObject("GameFontHighlightSmall")
  b:SetText(" ")
  b:SetScript("OnClick", function(self)
    if self.tab then self.tab:Click() end
  end)
  b:SetScript("OnEnter", function(self)
    self.hover = true; Paint(self)
    if not self.tab then return end
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:AddLine(self.tab.tabHeader or self.tab:GetText() or "")
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function(self)
    self.hover = false; Paint(self)
    GameTooltip:Hide()
  end)
  Paint(b)
  buttons[i] = b
  return b
end

local function Restore(state)
  if container then container:Hide() end
  if state then
    if state.rootFrame then state.rootFrame:Show() end
    for _, tab in ipairs(state.Tabs) do
      if tab.frameRef then RestorePoints(tab.frameRef) end
    end
  end
  applied = false
end

local function Update()
  queued = false
  local ah = AuctionHouseFrame
  if not (ah and ah:IsShown()) then return end
  local state = TabLib()
  local rail = GARail()
  if not (state and rail and #state.Tabs > 0) then
    if applied then Restore(state) end
    return
  end

  -- 1. Hide the floating LibAHTab strip (the real tabs stay clickable via Click()).
  if state.rootFrame then state.rootFrame:Hide() end

  -- 2. Footer buttons.
  if not container then
    container = CreateFrame("Frame", "GrimlightAuctionsPlusTabBar", ah)
    container:SetHeight(BUTTON_H)
  end
  container:SetFrameLevel(ah:GetFrameLevel() + 60) -- above GA's chrome (+40..+50)
  local x = 0
  for i, tab in ipairs(state.Tabs) do
    local b = GetButton(i)
    b.tab = tab
    local id = TabID(state, tab)
    b:SetText(LABELS[id] or tab:GetText() or id or "?")
    b:SetWidth(math.ceil(b:GetFontString():GetStringWidth()) + BUTTON_PAD)
    b:ClearAllPoints()
    b:SetPoint("LEFT", container, "LEFT", x, 0)
    x = x + b:GetWidth() + BUTTON_GAP
    b.active = tab.frameRef and tab.frameRef:IsShown() or false
    Paint(b)
    b:Show()
  end
  for i = #state.Tabs + 1, #buttons do buttons[i]:Hide() end
  container:SetWidth(math.max(1, x - BUTTON_GAP))
  container:ClearAllPoints()
  local foot = GAFooter(ah)
  if foot then
    container:SetPoint("LEFT", foot.credit, "RIGHT", 14, 0)
  else
    container:SetPoint("BOTTOMLEFT", rail, "BOTTOMLEFT", 10, -26)
  end
  container:Show()

  -- 3. Keep LibAHTab pages inside GA's content area, right of the rail.
  for _, tab in ipairs(state.Tabs) do
    local page = tab.frameRef
    if page then
      SavePoints(page)
      page:ClearAllPoints()
      page:SetPoint("TOPLEFT", rail, "TOPRIGHT", 4, 0)
      page:SetPoint("BOTTOMLEFT", rail, "BOTTOMRIGHT", 4, 0)
      page:SetPoint("RIGHT", ah, "RIGHT", -4, 0)
    end
  end

  applied = true
end

-- GA re-lays out on show/resize/display-mode changes, sometimes a frame later.
-- Run after it, twice, to be safe; this is cheap.
local function Queue()
  if queued then return end
  queued = true
  C_Timer.After(0, Update)
  C_Timer.After(0.2, Update)
end

local hooked = false
local function Hook()
  if hooked or not AuctionHouseFrame then return end
  hooked = true
  AuctionHouseFrame:HookScript("OnShow", Queue)
  AuctionHouseFrame:HookScript("OnSizeChanged", Queue)
  AuctionHouseFrame:HookScript("OnHide", function()
    if applied then Restore(TabLib()) end
  end)
  if AuctionHouseFrame.SetDisplayMode then
    hooksecurefunc(AuctionHouseFrame, "SetDisplayMode", Queue)
  end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("AUCTION_HOUSE_SHOW")
events:SetScript("OnEvent", function(_, event, name)
  if event == "ADDON_LOADED" and name ~= "Blizzard_AuctionHouseUI" then return end
  Hook()
  if event == "AUCTION_HOUSE_SHOW" then Queue() end
end)

-- The AH UI is load-on-demand; it may already be loaded if another addon forced it.
if AuctionHouseFrame then Hook() end

SLASH_GAPLUS1 = "/gaplus"
SlashCmdList["GAPLUS"] = function()
  local state, rail = TabLib(), GARail()
  print(PREFIX .. string.format("LibAHTab tabs: %d, GA rail: %s, layout applied: %s",
    state and #state.Tabs or 0, rail and "yes" or "no", tostring(applied)))
end
