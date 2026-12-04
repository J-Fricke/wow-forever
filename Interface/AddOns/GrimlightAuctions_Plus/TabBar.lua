-- Grimlight Auctions Plus: TabBar
--
-- Problem: Grimlight Auctions (GA) moves Blizzard's Buy/Sell/Auctions tabs into
-- its left rail and only knows about those three. Other addons' AH tabs then
-- float in GA's content area and their pages cover the rail:
--  * LibAHTab tabs (Auctionator, Disenchantry) anchor to the last native tab
--  * extra native-style tabs appended to AuctionHouseFrame.Tabs (CraftShuffle)
--
-- Fix, only while GA's rail is active:
--  * hide those floating tabs
--  * show compact buttons in GA's footer band that click the real, hidden tabs
--  * anchor their pages inside GA's content area, right of the rail
--  * hide GA's "Browse market" heading while one of those pages is open
-- Nothing in GA is modified; everything is restored when GA's rail is inactive.

local PREFIX = "|cff0cd29fGrimlight Plus|r "

-- Short labels by tab id (LibAHTab id, or the native tab's original text).
-- Unknown tabs keep their own text.
local LABELS = {
  AuctionatorTabs_Shopping    = "Shop",
  AuctionatorTabs_Selling     = "Sell",
  AuctionatorTabs_Cancelling  = "X",
  AuctionatorTabs_Auctionator = "Opt",
  Disenchantry                = "DE",
  Shuffle                     = "Shuffle",
}

local NATIVE_COUNT = 3 -- Buy, Sell, Auctions: GA owns these
local BUTTON_H, BUTTON_PAD, BUTTON_GAP = 22, 14, 2

local container        -- holds our footer buttons
local buttons = {}     -- [i] = our button
local saved = setmetatable({}, { __mode = "k" }) -- frame -> original state
local applied = false  -- whether our layout is currently applied
local queued = false
local browseHooked = false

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

-- GA's chrome frame: child of AuctionHouseFrame holding `gaFooter` and `browse`.
local function GAChrome(ah)
  for _, child in ipairs({ ah:GetChildren() }) do
    local foot = rawget(child, "gaFooter")
    if type(foot) == "table" and foot.credit and rawget(child, "browse") then
      return child
    end
  end
end

-- Every non-GA tab: { tab = button, page = frame, id = string, kind = "lib"|"native" }
local function ExtraTabs(ah)
  local out = {}
  local state = TabLib()
  if state then
    local ids = {}
    for id, t in pairs(state.usedIDs or {}) do ids[t] = id end
    for _, tab in ipairs(state.Tabs) do
      out[#out + 1] = { tab = tab, page = tab.frameRef, id = ids[tab], kind = "lib" }
    end
  end
  if type(ah.Tabs) == "table" then
    local owned = {}
    for i = 1, NATIVE_COUNT do if ah.Tabs[i] then owned[ah.Tabs[i]] = true end end
    for _, key in ipairs({ "BuyTab", "SellTab", "AuctionsTab" }) do
      if ah[key] then owned[ah[key]] = true end
    end
    for _, tab in ipairs(ah.Tabs) do
      if not owned[tab] then
        -- Display-mode tabs name their page frame(s) as AuctionHouseFrame keys.
        local mode = tab.displayMode
        local page = type(mode) == "table" and type(mode[1]) == "string" and ah[mode[1]] or nil
        local e = saved[tab]
        local id = (e and e.text) or tab:GetText()
        out[#out + 1] = { tab = tab, page = page, id = id, kind = "native" }
      end
    end
  end
  return out
end

local function Save(f)
  if saved[f] then return end
  local pts = {}
  for i = 1, f:GetNumPoints() do pts[i] = { f:GetPoint(i) } end
  saved[f] = {
    points = pts,
    alpha = f:GetAlpha(),
    mouse = f.IsMouseEnabled and f:IsMouseEnabled(),
    text = f.GetText and f:GetText() or nil,
  }
end

local function RestorePoints(f)
  local s = saved[f]
  if not s then return end
  f:ClearAllPoints()
  for _, p in ipairs(s.points) do f:SetPoint(unpack(p)) end
end

local function RestoreAll(f)
  local s = saved[f]
  if not s then return end
  RestorePoints(f)
  f:SetAlpha(s.alpha)
  if s.mouse ~= nil and f.EnableMouse then f:EnableMouse(s.mouse) end
  saved[f] = nil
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
    GameTooltip:AddLine(self.tab.tabHeader or self.fullText or "")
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

local function AnyExtraPageShown()
  local ah = AuctionHouseFrame
  if not (applied and ah) then return false end
  for _, e in ipairs(ExtraTabs(ah)) do
    if e.page and e.page:IsShown() then return true end
  end
  return false
end

local function Restore()
  local ah = AuctionHouseFrame
  if container then container:Hide() end
  local state = TabLib()
  if state and state.rootFrame then state.rootFrame:Show() end
  if ah then
    for _, e in ipairs(ExtraTabs(ah)) do
      if e.kind == "native" then RestoreAll(e.tab) end
      if e.page then RestoreAll(e.page) end
    end
  end
  applied = false
end

local function Update()
  queued = false
  local ah = AuctionHouseFrame
  if not (ah and ah:IsShown()) then return end
  local rail = GARail()
  local extras = rail and ExtraTabs(ah) or {}
  if #extras == 0 then
    if applied then Restore() end
    return
  end
  applied = true

  -- 1. Hide the floating tabs. They stay clickable through Click().
  local state = TabLib()
  if state and state.rootFrame then state.rootFrame:Hide() end
  for _, e in ipairs(extras) do
    if e.kind == "native" then
      Save(e.tab)
      e.tab:SetAlpha(0)
      e.tab:EnableMouse(false)
    end
  end

  -- 2. Footer buttons.
  if not container then
    container = CreateFrame("Frame", "GrimlightAuctionsPlusTabBar", ah)
    container:SetHeight(BUTTON_H)
  end
  container:SetFrameLevel(ah:GetFrameLevel() + 60) -- above GA's chrome (+40..+50)
  local anyShown = false
  local x = 0
  for i, e in ipairs(extras) do
    local b = GetButton(i)
    b.tab = e.tab
    b.fullText = e.id
    b:SetText(LABELS[e.id] or e.id or "?")
    b:SetWidth(math.ceil(b:GetFontString():GetStringWidth()) + BUTTON_PAD)
    b:ClearAllPoints()
    b:SetPoint("LEFT", container, "LEFT", x, 0)
    x = x + b:GetWidth() + BUTTON_GAP
    b.active = e.page and e.page:IsShown() or false
    if b.active then anyShown = true end
    Paint(b)
    b:Show()
  end
  for i = #extras + 1, #buttons do buttons[i]:Hide() end
  container:SetWidth(math.max(1, x - BUTTON_GAP))
  container:ClearAllPoints()
  local chrome = GAChrome(ah)
  if chrome and chrome.gaFooter:IsVisible() then
    container:SetPoint("LEFT", chrome.gaFooter.credit, "RIGHT", 14, 0)
  else
    container:SetPoint("BOTTOMLEFT", rail, "BOTTOMLEFT", 10, -26)
  end
  container:Show()

  -- 3. Keep their pages inside GA's content area, right of the rail.
  for _, e in ipairs(extras) do
    local page = e.page
    if page then
      Save(page)
      page:ClearAllPoints()
      page:SetPoint("TOPLEFT", rail, "TOPRIGHT", 4, 0)
      page:SetPoint("BOTTOMLEFT", rail, "BOTTOMRIGHT", 4, 0)
      page:SetPoint("RIGHT", ah, "RIGHT", -4, 0)
    end
  end

  -- 4. GA shows "Browse market" whenever Blizzard still thinks Buy is selected,
  --    which LibAHTab never clears. Hide it while one of our pages is open.
  local browse = chrome and rawget(chrome, "browse")
  if browse then
    if anyShown then browse:Hide() end
    if not browseHooked then
      browseHooked = true
      browse:HookScript("OnShow", function(self)
        if AnyExtraPageShown() then self:Hide() end
      end)
    end
  end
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
    if applied then Restore() end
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
  if GrimlightAuctionsPlus_BridgeStatus then print(PREFIX .. GrimlightAuctionsPlus_BridgeStatus()) end
  local ah = AuctionHouseFrame
  if not ah then print(PREFIX .. "Tabs: open the auction house to check."); return end
  local names = {}
  for _, e in ipairs(ExtraTabs(ah)) do
    names[#names + 1] = string.format("%s(%s%s)", tostring(e.id), e.kind, e.page and "" or ", no page")
  end
  print(PREFIX .. string.format("GA rail: %s, applied: %s, tabs: %s",
    GARail() and "yes" or "no", tostring(applied), #names > 0 and table.concat(names, ", ") or "none"))
end
