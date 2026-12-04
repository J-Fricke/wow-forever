-- Gold Ledger
--
-- Answers "what actually makes me gold?" for a bank alt:
--  * Ledger: records AH sales, expiries, cancels and won auctions as you take
--    them from the mailbox (works with Blizzard's Open All and Postal).
--  * Price history: after each Auctionator scan, stores one price per day for
--    every item in the ledger and on the watch list.
--  * Reports: per item sold / expired / sell-through / net gold, and "deals"
--    where a watched item is listed well under its recent median.
--
-- Read-only helper: it never buys, posts or clicks anything for you.

local ADDON = ...
local PREFIX = "|cFFFFD100[Gold Ledger]|r "
local CALLER = "GoldLedger"
local HISTORY_DAYS = 30
local DEAL_RATIO = 0.7   -- "deal" = current price under 70% of median
local MIN_DAYS = 3       -- days of history needed before judging a deal

local DB

local function Print(msg) DEFAULT_CHAT_FRAME:AddMessage(PREFIX .. msg) end

local function Money(c)
  c = math.floor((c or 0) + 0.5)
  local neg = c < 0
  if neg then c = -c end
  local g, s, cp = math.floor(c / 10000), math.floor(c / 100) % 100, c % 100
  local out
  if g > 0 then out = string.format("%dg %02ds", g, s)
  elseif s > 0 then out = string.format("%ds %02dc", s, cp)
  else out = string.format("%dc", cp) end
  return (neg and "-" or "") .. out
end

local function Today() return date("%Y-%m-%d") end

-- Turn a Blizzard format string like "Auction expired: %s" into a pattern.
local function SubjectPattern(fmt)
  if type(fmt) ~= "string" then return nil end
  local p = fmt:gsub("%%s", "\001")                      -- mark the item slot
  p = p:gsub("([%%%^%$%(%)%.%[%]%*%+%-%?])", "%%%1")      -- escape magic chars
  p = p:gsub("\001", "(.+)")
  return "^" .. p .. "$"
end

local PAT_SOLD    = SubjectPattern(AUCTION_SOLD_MAIL_SUBJECT)
local PAT_EXPIRED = SubjectPattern(AUCTION_EXPIRED_MAIL_SUBJECT)
local PAT_REMOVED = SubjectPattern(AUCTION_REMOVED_MAIL_SUBJECT)
local PAT_WON     = SubjectPattern(AUCTION_WON_MAIL_SUBJECT)

-- "Wool Cloth (20)" -> "Wool Cloth", 20
local function SplitCount(name)
  if not name then return nil, 1 end
  local base, n = name:match("^(.-)%s*%((%d+)%)$")
  if base then return base, tonumber(n) end
  return name, 1
end

local function Item(name)
  local it = DB.items[name]
  if not it then
    it = { sold = 0, units = 0, cut = 0, net = 0,
           expired = 0, cancelled = 0, bought = 0, spent = 0, prices = {} }
    DB.items[name] = it
  end
  if not it.id then
    local _, link = GetItemInfo(name)
    local id = link and tonumber(link:match("item:(%d+)"))
    if id then it.id = id end
  end
  return it
end

local function Log(kind, name, amount, count)
  table.insert(DB.log, { t = time(), k = kind, n = name, a = amount, c = count })
  while #DB.log > 2000 do table.remove(DB.log, 1) end
end

---------------------------------------------------------------------------
-- Mail ledger
---------------------------------------------------------------------------

local function Invoice(i)
  if not GetInboxInvoiceInfo then return nil end
  local invoiceType, itemName, _, bid, buyout, deposit, consignment, _, _, count =
    GetInboxInvoiceInfo(i)
  if not invoiceType then return nil end
  return { type = invoiceType, item = itemName, bid = bid or 0, buyout = buyout or 0,
           deposit = deposit or 0, cut = consignment or 0, count = count }
end

-- Called just before the real mail function takes money/items from mail i.
local function RecordMail(i, takingMoney)
  local _, _, _, subject, money, _, _, hasItem = GetInboxHeaderInfo(i)
  if not subject then return end
  local inv = Invoice(i)

  if takingMoney then
    if not money or money <= 0 then return end -- already taken
    local name = (inv and inv.type == "seller" and inv.item)
      or (PAT_SOLD and subject:match(PAT_SOLD))
    if not name then return end
    local base, n = SplitCount(name)
    if inv and inv.count and inv.count > 0 then n = inv.count end
    local it = Item(base)
    it.sold = it.sold + 1
    it.units = it.units + n
    it.net = it.net + money
    it.cut = it.cut + (inv and inv.cut or 0)
    it.lastSold = time()
    Log("sold", base, money, n)
    return
  end

  if not hasItem then return end -- item already taken
  local name = PAT_EXPIRED and subject:match(PAT_EXPIRED)
  if name then
    local base, n = SplitCount(name)
    Item(base).expired = Item(base).expired + 1
    Log("expired", base, 0, n)
    return
  end
  name = PAT_REMOVED and subject:match(PAT_REMOVED)
  if name then
    local base, n = SplitCount(name)
    Item(base).cancelled = Item(base).cancelled + 1
    Log("cancelled", base, 0, n)
    return
  end
  if (inv and inv.type == "buyer") or (PAT_WON and subject:match(PAT_WON)) then
    local base, n = SplitCount((inv and inv.item) or subject:match(PAT_WON))
    if inv and inv.count and inv.count > 0 then n = inv.count end
    local price = inv and (inv.bid > 0 and inv.bid or inv.buyout) or 0
    local it = Item(base)
    it.bought = it.bought + n
    it.spent = it.spent + price
    Log("bought", base, price, n)
  end
end

local function Wrap(globalName, takingMoney)
  local orig = _G[globalName]
  if type(orig) ~= "function" then return end
  _G[globalName] = function(i, ...)
    if DB then pcall(RecordMail, i, takingMoney) end
    return orig(i, ...)
  end
end

local function HookMail()
  Wrap("TakeInboxMoney", true)
  Wrap("TakeInboxItem", false)
  -- AutoLootMailItem takes money and items in one go.
  local orig = AutoLootMailItem
  if type(orig) == "function" then
    AutoLootMailItem = function(i, ...)
      if DB then
        pcall(RecordMail, i, true)
        pcall(RecordMail, i, false)
      end
      return orig(i, ...)
    end
  end
end

---------------------------------------------------------------------------
-- Price history (from Auctionator)
---------------------------------------------------------------------------

local function AuctionatorPrice(id)
  local api = Auctionator and Auctionator.API and Auctionator.API.v1
  if not (api and api.GetAuctionPriceByItemID and id) then return nil end
  local ok, price = pcall(api.GetAuctionPriceByItemID, CALLER, id)
  if ok and type(price) == "number" and price > 0 then return price end
end

local function Prune(prices)
  local cutoff = date("%Y-%m-%d", time() - HISTORY_DAYS * 86400)
  for day in pairs(prices) do
    if day < cutoff then prices[day] = nil end
  end
end

local function Snapshot()
  local day, n = Today(), 0
  for name in pairs(DB.watch) do Item(name) end
  for _, it in pairs(DB.items) do
    local p = AuctionatorPrice(it.id)
    if p then
      it.prices[day] = p
      it.current = p
      Prune(it.prices)
      n = n + 1
    end
  end
  return n
end

local function Median(prices, skipDay)
  local list = {}
  for day, p in pairs(prices) do
    if day ~= skipDay then list[#list + 1] = p end
  end
  if #list == 0 then return nil, 0 end
  table.sort(list)
  local m = #list
  local mid = (m % 2 == 1) and list[(m + 1) / 2] or (list[m / 2] + list[m / 2 + 1]) / 2
  return mid, m
end

---------------------------------------------------------------------------
-- Reports
---------------------------------------------------------------------------

local function Report(limit)
  local rows = {}
  for name, it in pairs(DB.items) do
    if it.sold > 0 or it.expired > 0 or it.cancelled > 0 or it.bought > 0 then
      rows[#rows + 1] = { name = name, it = it }
    end
  end
  if #rows == 0 then
    Print("No sales or expiries logged yet. Take your AH mail and check back.")
    return
  end
  table.sort(rows, function(a, b) return (a.it.net - a.it.spent) > (b.it.net - b.it.spent) end)
  Print(string.format("Top %d by net gold (sales after cut, minus AH buys):", math.min(limit, #rows)))
  for i = 1, math.min(limit, #rows) do
    local name, it = rows[i].name, rows[i].it
    local tries = it.sold + it.expired + it.cancelled
    local through = tries > 0 and math.floor(100 * it.sold / tries + 0.5) or 0
    local med = Median(it.prices)
    local priceTxt = it.current and (" | now " .. Money(it.current) ..
      (med and (" vs med " .. Money(med)) or "")) or ""
    DEFAULT_CHAT_FRAME:AddMessage(string.format(
      "  %s: sold %d (%d units), expired %d, cancelled %d, sell-through %d%% | net %s%s%s",
      name, it.sold, it.units, it.expired, it.cancelled, through,
      Money(it.net - it.spent),
      it.bought > 0 and (" (spent " .. Money(it.spent) .. ")") or "",
      priceTxt))
  end
end

local function Deals()
  local today, found = Today(), 0
  for name in pairs(DB.watch) do
    local it = Item(name)
    local med, days = Median(it.prices, today)
    if it.current and med and days >= MIN_DAYS and it.current < med * DEAL_RATIO then
      found = found + 1
      Print(string.format("%s: %s now vs %s median (%d%%) over %d days",
        name, Money(it.current), Money(med), math.floor(100 * it.current / med), days))
    end
  end
  if found == 0 then
    Print(string.format("No deals: nothing on the watch list is under %d%% of its median "
      .. "(needs %d+ days of scans).", DEAL_RATIO * 100, MIN_DAYS))
  end
end

local function ItemNameFrom(arg)
  arg = arg and strtrim(arg) or ""
  if arg == "" then return nil end
  local linkName = arg:match("|h%[(.-)%]|h")
  return linkName or arg
end

local HELP = {
  "/gl  - top items by net gold, with sell-through",
  "/gl all  - every logged item",
  "/gl deals  - watched items listed far under their median",
  "/gl watch <item>  - add an item (shift-click a link or type the name)",
  "/gl unwatch <item>  - remove an item",
  "/gl list  - show the watch list",
  "/gl scan  - save today's prices now (also runs after Auctionator scans)",
  "/gl reset  - wipe the ledger (keeps the watch list)",
}

SLASH_GOLDLEDGER1 = "/gl"
SLASH_GOLDLEDGER2 = "/goldledger"
SlashCmdList.GOLDLEDGER = function(msg)
  if not DB then return end
  local cmd, rest = (msg or ""):match("^%s*(%S*)%s*(.-)%s*$")
  cmd = (cmd or ""):lower()
  if cmd == "" then Report(15)
  elseif cmd == "all" then Report(1000)
  elseif cmd == "deals" then Deals()
  elseif cmd == "watch" then
    local name = ItemNameFrom(rest)
    if not name then Print("Usage: /gl watch <item>") return end
    DB.watch[name] = true
    Item(name)
    Print("Watching " .. name .. ".")
  elseif cmd == "unwatch" then
    local name = ItemNameFrom(rest)
    if name and DB.watch[name] then DB.watch[name] = nil Print("Stopped watching " .. name .. ".")
    else Print("Not on the watch list.") end
  elseif cmd == "list" then
    local names = {}
    for name in pairs(DB.watch) do names[#names + 1] = name end
    table.sort(names)
    Print(#names > 0 and ("Watching: " .. table.concat(names, ", ")) or "Watch list is empty.")
  elseif cmd == "scan" then
    if not (Auctionator and Auctionator.API) then Print("Auctionator not loaded.") return end
    Print(string.format("Saved today's price for %d items.", Snapshot()))
  elseif cmd == "reset" then
    DB.items, DB.log = {}, {}
    Print("Ledger wiped. Watch list kept.")
  else
    for _, line in ipairs(HELP) do Print(line) end
  end
end

---------------------------------------------------------------------------
-- Startup
---------------------------------------------------------------------------

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("AUCTION_HOUSE_CLOSED")
f:SetScript("OnEvent", function(_, event, arg)
  if event == "ADDON_LOADED" and arg == ADDON then
    GoldLedgerDB = GoldLedgerDB or {}
    DB = GoldLedgerDB
    DB.version = 1
    DB.items = DB.items or {}
    DB.watch = DB.watch or {}
    DB.log = DB.log or {}
    HookMail()
  elseif event == "PLAYER_LOGIN" then
    local api = Auctionator and Auctionator.API and Auctionator.API.v1
    if api and api.RegisterForDBUpdate then
      pcall(api.RegisterForDBUpdate, CALLER, function() Snapshot() end)
    end
  elseif event == "AUCTION_HOUSE_CLOSED" and DB then
    Snapshot()
  end
end)
