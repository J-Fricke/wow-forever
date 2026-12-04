-- Grimlight Auctions Plus: Bridge
--
-- One scanner for every addon. Grimlight Auctions (GA) scans the AH on its own;
-- many other addons (CraftProfit, Disenchantry, GatherWise, KeepOrToss,
-- Syndicator, ...) read prices through Auctionator's API. After each complete
-- GA scan, this copies GA's prices into Auctionator's price database, so all of
-- them use GA's data and Auctionator's Full Scan is never needed.
--
-- Also: a chat warning when the AH is closed before GA finished a scan.
--
-- Reads GA's saved data (documented in GA's Data/Store.lua) and never writes
-- to it. Writes to Auctionator only through Database:SetPrice, the same call
-- Auctionator's own scans use.

local PREFIX = "|cff0cd29fGrimlight Plus|r "
local FEED_MAX_AGE = 2 * 3600 -- don't feed scans older than this as "current"
local FEED_PER_FRAME = 300
local WARN_THROTTLE = 300

local function Print(msg) print(PREFIX .. msg) end

local function FormatAge(sec)
  if sec < 60 then return "under a minute" end
  if sec < 3600 then return string.format("%dm", math.floor(sec / 60)) end
  if sec < 86400 then return string.format("%dh %dm", math.floor(sec / 3600), math.floor(sec % 3600 / 60)) end
  return string.format("%dd", math.floor(sec / 86400))
end

local function Now() return GetServerTime and GetServerTime() or time() end

---------------------------------------------------------------------------
-- Reading GA's data
---------------------------------------------------------------------------

local function GASettings()
  local db = rawget(_G, "GrimlightAuctionsDB")
  return type(db) == "table" and type(db.settings) == "table" and db.settings or {}
end

-- The market to use: the player's faction AH with the newest complete scan,
-- else the newest non-quarantined market. Returns market, id or nil, reason.
local function CurrentMarket()
  local db = rawget(_G, "GrimlightAuctionsDB")
  if type(db) ~= "table" or type(db.markets) ~= "table" then
    return nil, "Grimlight Auctions data not found"
  end
  local faction = UnitFactionGroup and UnitFactionGroup("player")
  local best, bestId, bestAt, any, anyId, anyAt
  for id, m in pairs(db.markets) do
    local d = type(m) == "table" and m.descriptor
    local at = type(m) == "table" and m.lastCompleteAt
    if type(d) == "table" and type(at) == "number" and d.class ~= "quarantine" then
      if d.class == "faction" and d.faction == faction and (not bestAt or at > bestAt) then
        best, bestId, bestAt = m, id, at
      end
      if not anyAt or at > anyAt then any, anyId, anyAt = m, id, at end
    end
  end
  if best then return best, bestId end
  if any then return any, anyId end
  return nil, "no complete Grimlight scan yet"
end

-- Shape check for the parts we read. A GA update that changes them disables
-- the feed instead of feeding bad prices.
local function ValidSnapshot(s)
  if type(s) ~= "table" or s.complete ~= true or type(s.completedAt) ~= "number"
    or type(s.items) ~= "table" then
    return false
  end
  for key, rec in pairs(s.items) do
    if type(key) == "number" then
      return type(rec) == "table" and type(rec[1]) == "number"
    end
  end
  return true -- empty market
end

---------------------------------------------------------------------------
-- Feed GA -> Auctionator
---------------------------------------------------------------------------

local feeding = nil -- running feed job
local warnedShape = false

local function AuctionatorDB()
  local a = rawget(_G, "Auctionator")
  local db = type(a) == "table" and a.Database
  if type(db) == "table" and type(db.SetPrice) == "function" then return db end
end

local function Feed(m, id, quiet)
  local adb = AuctionatorDB()
  if not adb or feeding then return end
  local s = m.latest
  if not ValidSnapshot(s) then
    if not warnedShape then
      warnedShape = true
      Print("Grimlight's saved data looks different than expected (GA update?). Price feed disabled.")
    end
    return
  end
  if Now() - s.completedAt > FEED_MAX_AGE then return end
  GrimlightAuctionsPlusDB.fed = GrimlightAuctionsPlusDB.fed or {}
  if GrimlightAuctionsPlusDB.fed[id] == s.completedAt then return end

  local keys = {}
  for key, rec in pairs(s.items) do
    if type(key) == "number" and type(rec) == "table" and type(rec[1]) == "number" and rec[1] > 0 then
      keys[#keys + 1] = key
    end
  end
  local index, items, completedAt = 1, s.items, s.completedAt
  feeding = C_Timer.NewTicker(0, function(ticker)
    for i = index, math.min(index + FEED_PER_FRAME - 1, #keys) do
      local rec = items[keys[i]]
      local qty = type(rec[2]) == "number" and rec[2] or nil
      pcall(adb.SetPrice, adb, tostring(keys[i]), rec[1], qty)
    end
    index = index + FEED_PER_FRAME
    if index > #keys then
      ticker:Cancel()
      feeding = nil
      GrimlightAuctionsPlusDB.fed[id] = completedAt
      if not quiet then
        Print(string.format("Grimlight scan complete: Auctionator updated (%d prices).", #keys))
      end
    end
  end)
end

local function CheckFeed(quiet)
  local m, id = CurrentMarket()
  if m then Feed(m, id, quiet) end
end

---------------------------------------------------------------------------
-- Close warning
---------------------------------------------------------------------------

local openAt, lastWarn = nil, 0
local watcher -- ticker while the AH is open

local function OnOpen()
  openAt = Now()
  if watcher then watcher:Cancel() end
  -- GA commits a scan a while after the AH opens; check for it periodically.
  watcher = C_Timer.NewTicker(5, function() CheckFeed(false) end)
end

local function OnClose()
  if watcher then watcher:Cancel(); watcher = nil end
  local opened = openAt
  openAt = nil
  if not opened then return end
  local settings = GASettings()
  if settings.autoScan == false then return end
  local m = CurrentMarket()
  local last = m and m.lastCompleteAt
  local now = Now()
  if last and last >= opened then CheckFeed(false); return end -- scanned this visit
  local cooldown = settings.cooldownSec or 600
  if last and now - last < cooldown then return end -- recent enough; GA wouldn't rescan
  if now - lastWarn < WARN_THROTTLE then return end
  lastWarn = now
  Print(last
    and string.format("AH closed before Grimlight finished a scan (last complete scan %s ago). Wait for the green light next time.", FormatAge(now - last))
    or "AH closed before Grimlight finished its first scan. Wait for the green light next time.")
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("AUCTION_HOUSE_SHOW")
events:RegisterEvent("AUCTION_HOUSE_CLOSED")
events:SetScript("OnEvent", function(_, event, name)
  if event == "ADDON_LOADED" then
    if name == "GrimlightAuctions_Plus" then
      GrimlightAuctionsPlusDB = GrimlightAuctionsPlusDB or {}
    end
  elseif event == "PLAYER_LOGIN" then
    -- Catch up on a scan that finished just before logout/reload.
    C_Timer.After(5, function() CheckFeed(true) end)
  elseif event == "AUCTION_HOUSE_SHOW" then
    OnOpen()
  elseif event == "AUCTION_HOUSE_CLOSED" then
    OnClose()
  end
end)

-- Status for /gaplus
GrimlightAuctionsPlus_BridgeStatus = function()
  local m, why = CurrentMarket()
  if not m then return "Bridge: " .. why end
  local s = m.latest
  local fed = GrimlightAuctionsPlusDB and GrimlightAuctionsPlusDB.fed or {}
  local fedThis = false
  for _, at in pairs(fed) do if s and at == s.completedAt then fedThis = true end end
  return string.format("Bridge: last GA scan %s ago, %s, Auctionator %s",
    FormatAge(Now() - (m.lastCompleteAt or 0)),
    fedThis and "sent to Auctionator" or "not sent yet",
    AuctionatorDB() and "found" or "not loaded")
end
