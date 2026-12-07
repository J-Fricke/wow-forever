-- Grimlight Auctions Plus: DEProfit
--
-- Your real disenchant profit, as a section under Disenchantry's Statistics
-- window, built from what Grimlight already records for this character:
--  * disenchants: GrimlightAuctionsDB.ledger.entries (kind "disenchant", item
--    key, result "id x qty" signature, owner tag of the character)
--  * purchases:   GrimlightAuctionsCharDB.purchaseJournal.entries (buyouts)
--  * sales:       GrimlightAuctionsCharDB.saleJournal.entries
--
--  Bought   each disenchant takes one unit of the oldest earlier purchase of
--           that item, at the price paid; the rest count as looted (free)
--  Sold     material sales since the first recorded disenchant, at what the
--           buyer paid less the AH cut, up to the units disenchanting gave
--  On hand  the remaining units at today's Auctionator price
--  Profit   sold + on hand - bought
-- Read only: nothing here writes to Grimlight's data.

local SECTION_H = 150
local LABEL_X, VALUE_X = 18, -20
local GOLD = { 1, 0.82, 0 }
local LINE = { 0.65, 0.48, 0.18, 0.6 }

local panel, lines

-------------------------------------------------------------------------------
-- Numbers
-------------------------------------------------------------------------------
local function IsPos(n) return type(n) == "number" and n > 0 and n < 2^53 end

local function Money(copper)
  if not copper then return "—" end
  local sign = copper < 0 and "-" or ""
  copper = math.floor(math.abs(copper) + 0.5)
  if GetCoinTextureString then return sign .. GetCoinTextureString(copper) end
  return ("%s%dg %ds %dc"):format(sign, math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100)
end

local function MarketPrice(id)
  local api = Auctionator and Auctionator.API and Auctionator.API.v1
  if not api or type(api.GetAuctionPriceByItemID) ~= "function" then return nil end
  local ok, price = pcall(api.GetAuctionPriceByItemID, "GrimlightAuctions_Plus", id)
  return ok and IsPos(price) and price or nil
end

local function ParseResult(sig, into)
  if type(sig) ~= "string" then return end
  for id, qty in sig:gmatch("(%d+)x(%d+)") do
    id, qty = tonumber(id), tonumber(qty)
    if id and qty then into[id] = (into[id] or 0) + qty end
  end
end

local function SaleNet(e)
  if IsPos(e.total) then
    if type(e.cut) == "number" then return e.total - e.cut end
    return math.floor(e.total * 0.95)
  end
  if IsPos(e.net) then return e.net end
end

local function Compute()
  local acct, char = GrimlightAuctionsDB, GrimlightAuctionsCharDB
  if type(acct) ~= "table" or type(char) ~= "table" then return nil end
  local owner = char.ledgerOwner
  local entries = acct.ledger and acct.ledger.entries
  local r = { bought = 0, cost = 0, looted = 0, soldValue = 0, onHandValue = 0, unpriced = 0, first = nil }
  if not owner or type(entries) ~= "table" then return r end

  -- This character's disenchants, oldest first.
  local des = {}
  for _, e in ipairs(entries) do
    if type(e) == "table" and e.kind == "disenchant" and e.owner == owner and IsPos(e.t) and IsPos(e.key) then
      des[#des + 1] = e
    end
  end
  table.sort(des, function(a, b) return a.t < b.t end)
  if #des == 0 then return r end
  r.first = des[1].t

  -- Purchases per item, oldest first, with units left to match.
  local buys = {}
  local pj = char.purchaseJournal and char.purchaseJournal.entries
  if type(pj) == "table" then
    for _, e in ipairs(pj) do
      if type(e) == "table" and e.kind == "buy" and e.status == "purchased"
        and IsPos(e.key) and IsPos(e.qty) and IsPos(e.total) and IsPos(e.t) then
        local list = buys[e.key] or {}
        list[#list + 1] = { t = e.t, left = e.qty, unit = e.total / e.qty }
        buys[e.key] = list
      end
    end
    for _, list in pairs(buys) do table.sort(list, function(a, b) return a.t < b.t end) end
  end

  local obtained = {}
  for _, de in ipairs(des) do
    local paid
    for _, b in ipairs(buys[de.key] or {}) do
      if b.t <= de.t and b.left > 0 then
        b.left, paid = b.left - 1, b.unit
        break
      end
    end
    if paid then r.bought, r.cost = r.bought + 1, r.cost + paid
    else r.looted = r.looted + 1 end
    ParseResult(de.result, obtained)
  end

  -- Material sales since the first disenchant.
  local sold = {}
  local sj = char.saleJournal and char.saleJournal.entries
  if type(sj) == "table" then
    for _, e in ipairs(sj) do
      if type(e) == "table" and e.status == "sold" and obtained[e.key] and IsPos(e.t) and e.t >= r.first then
        local net = SaleNet(e)
        if net and IsPos(e.qty) then
          local s = sold[e.key] or { units = 0, net = 0 }
          s.units, s.net = s.units + e.qty, s.net + net
          sold[e.key] = s
        end
      end
    end
  end

  for id, units in pairs(obtained) do
    local s = sold[id]
    local counted = 0
    if s and s.units > 0 then
      counted = math.min(s.units, units)
      r.soldValue = r.soldValue + s.net / s.units * counted
    end
    local left = units - counted
    if left > 0 then
      local price = MarketPrice(id)
      if price then r.onHandValue = r.onHandValue + price * left
      else r.unpriced = r.unpriced + 1 end
    end
  end
  r.profit = r.soldValue + r.onHandValue - r.cost
  return r
end

-------------------------------------------------------------------------------
-- Section under Disenchantry's Statistics window
-------------------------------------------------------------------------------
local function Text(parent, font, x, y, right)
  local fs = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlightSmall")
  fs:SetPoint(right and "TOPRIGHT" or "TOPLEFT", x, y)
  fs:SetJustifyH(right and "RIGHT" or "LEFT")
  return fs
end

local function Row(y, label)
  local l = Text(panel, nil, LABEL_X, y)
  l:SetText(label)
  local count = Text(panel, "GameFontDisableSmall", -170, y, true)
  local value = Text(panel, nil, VALUE_X, y, true)
  return { label = l, count = count, value = value }
end

local function Refresh()
  if not panel or not panel:IsShown() then return end
  local r = Compute()
  if not r then
    lines.note:SetText("Grimlight's records load with Grimlight Auctions.")
    return
  end
  if not r.first then
    for _, key in ipairs({ "bought", "looted", "sold", "hand" }) do
      lines[key].count:SetText(""); lines[key].value:SetText("")
    end
    lines.profit.value:SetText("")
    lines.note:SetText("Fills in as Grimlight records your disenchants on this character.")
    return
  end
  lines.bought.count:SetText(r.bought .. (r.bought == 1 and " item" or " items"))
  lines.bought.value:SetText(Money(r.cost))
  lines.looted.count:SetText(r.looted .. (r.looted == 1 and " item" or " items"))
  lines.looted.value:SetText("free")
  lines.sold.value:SetText(Money(r.soldValue))
  lines.hand.value:SetText(Money(r.onHandValue))
  local p = r.profit
  lines.profit.label:SetText((p < 0 and "Loss" or "Profit") .. (r.unpriced > 0 and " *" or ""))
  lines.profit.label:SetTextColor(p < 0 and 1 or 0.2, p < 0 and 0.25 or 1, 0.2)
  lines.profit.value:SetText(Money(p))
  lines.note:SetText(("Since %s. %s"):format(date("%b %d", r.first),
    r.unpriced > 0 and "* Some materials have no Auctionator price yet." or "On hand uses today's Auctionator price."))
end

local function Build(win)
  panel = CreateFrame("Frame", nil, win, "BackdropTemplate")
  panel:SetPoint("TOPLEFT", win, "BOTTOMLEFT", 0, 2)
  panel:SetPoint("TOPRIGHT", win, "BOTTOMRIGHT", 0, 2)
  panel:SetHeight(SECTION_H)
  local bd = win.GetBackdrop and win:GetBackdrop()
  if bd then
    panel:SetBackdrop(bd)
    if win.GetBackdropColor then panel:SetBackdropColor(win:GetBackdropColor()) end
    if win.GetBackdropBorderColor then panel:SetBackdropBorderColor(win:GetBackdropBorderColor()) end
  else
    panel:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
      edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 14,
      insets = { left = 3, right = 3, top = 3, bottom = 3 } })
  end

  lines = {}
  local heading = Text(panel, "GameFontNormal", LABEL_X, -12)
  heading:SetText("Your disenchant profit")
  heading:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
  local sub = Text(panel, "GameFontDisableSmall", VALUE_X, -14, true)
  sub:SetText("from Grimlight's records")

  lines.bought = Row(-36, "Bought to disenchant")
  lines.looted = Row(-54, "Looted")
  lines.sold = Row(-72, "Materials sold")
  lines.hand = Row(-90, "Materials on hand")

  local sep = panel:CreateTexture(nil, "ARTWORK")
  sep:SetColorTexture(LINE[1], LINE[2], LINE[3], LINE[4])
  sep:SetPoint("TOPLEFT", LABEL_X, -106)
  sep:SetPoint("TOPRIGHT", VALUE_X + 2, -106)
  sep:SetHeight(1)

  lines.profit = Row(-112, "Profit")
  lines.profit.label:SetFontObject("GameFontHighlight")
  lines.profit.value:SetFontObject("GameFontHighlight")
  lines.note = Text(panel, "GameFontDisableSmall", LABEL_X, -132)

  panel:SetScript("OnShow", Refresh)
  local tick = 0
  panel:SetScript("OnUpdate", function(_, elapsed)
    tick = tick + elapsed
    if tick >= 5 then tick = 0; Refresh() end
  end)
  win:HookScript("OnShow", Refresh)
  Refresh()
end

local function TryAttach(attempt)
  local win = _G.Disenchantry_StatisticsFrame
  if win then Build(win) return end
  if attempt < 10 then C_Timer.After(3, function() TryAttach(attempt + 1) end) end
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function() TryAttach(1) end)
