-- Guild Online: a pinned list of online guild members, in the look of
-- EllesmereUI's minimap Friends Online tooltip.
--
-- Left-click EllesmereUI's minimap Friends Online button: the list pops out and
-- stays. Click again to close it; it also closes by itself once the mouse has
-- been away for GuildOnlineDB.autoHide seconds. Right-click the button opens
-- the Friends window (the button's usual click). While the list is pinned, the
-- hover tooltip rests so the two stay apart.
--
-- Drag the list to move it; it opens there from then on. /gol reset hangs it
-- from the button again.
--
-- Rows: name in class color with level, zone on the right, grouped by zone like
-- EllesmereUI's list. Hover a row for rank, notes and status. Left-click
-- whispers, Shift+Left-click invites.
-- Also: /gol (toggle), /gol auto <seconds> (0 keeps it open), and a key in
-- Options > Keybindings > AddOns.

local ADDON = ...
local PREFIX = "|cff0cd29fGuild Online|r "
local FRIENDS_ATLAS = "housefinder_neighborhood-friends-icon"
local EUI = EllesmereUI

-- Layout numbers from EllesmereUI's friends tooltip.
local PAD, ROW_H, HDR_H, GAP = 8, 14, 16, 2
local NAME_SIZE, HDR_SIZE = 10, 12
local MAX_ROWS = 40
local ROSTER_THROTTLE = 10
local DIM = "|cff888888"

BINDING_NAME_GUILDONLINE_TOGGLE = "Toggle Guild Online list"

local db
local panel, header, moreText, closeBtn
local rows = {}
local anchorBtn
local idle, lastRoster = 0, 0

-------------------------------------------------------------------------------
-- EllesmereUI look, with a plain fallback
-------------------------------------------------------------------------------
local function Font()
  return (EUI and EUI.GetFontPath and EUI.GetFontPath("minimap"))
    or (EUI and EUI.EXPRESSWAY) or "Fonts\\FRIZQT__.TTF"
end

local function SetNameFont(fs, size)
  if EUI and EUI.SetFontFamily then EUI.SetFontFamily(fs, Font(), size, "", false)
  else fs:SetFont(Font(), size, "") end
end

local function AccentHex()
  local ac = EUI and (EUI.ELLESMERE_GREEN or EUI._accentColor)
  if ac then return ("%02x%02x%02x"):format((ac.r or 0.05) * 255, (ac.g or 0.82) * 255, (ac.b or 0.62) * 255) end
  return "0cd29f"
end

local function ClassColored(text, class)
  local cc = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
  if cc and EUI and EUI.GetClassColor then cc = EUI.GetClassColor(class) or cc end
  if not cc then return text end
  if EUI and EUI.ColorText then return EUI.ColorText(text, cc.r, cc.g, cc.b) end
  return ("|cff%02x%02x%02x%s|r"):format(cc.r * 255, cc.g * 255, cc.b * 255, text)
end

local function ApplyLook()
  if EUI and EUI.PaintTooltipLook then EUI.PaintTooltipLook(panel) end
end

-------------------------------------------------------------------------------
-- Roster
-------------------------------------------------------------------------------
local function RequestRoster()
  if not IsInGuild() then return end
  local now = GetTime()
  if now - lastRoster < ROSTER_THROTTLE then return end
  lastRoster = now
  if C_GuildInfo and C_GuildInfo.GuildRoster then C_GuildInfo.GuildRoster()
  elseif GuildRoster then GuildRoster() end
end

-- Sort orders, cycled by right-clicking the header. Ties fall back to the name.
-- Location groups by zone (empty zones last), the order of EllesmereUI's list.
local SORT_ORDER = { "zone", "level", "class", "rank" }
local SORT_LABEL = { zone = "Location", level = "Level", class = "Class", rank = "Rank" }
local SORTS = {
  zone = function(a, b)
    if (a.zone == "") ~= (b.zone == "") then return a.zone ~= "" end
    if a.zone ~= b.zone then return a.zone < b.zone end
    return a.short < b.short
  end,
  level = function(a, b)
    if a.level ~= b.level then return a.level > b.level end
    return a.short < b.short
  end,
  class = function(a, b)
    local ac, bc = a.className or "", b.className or ""
    if ac ~= bc then return ac < bc end
    if a.level ~= b.level then return a.level > b.level end
    return a.short < b.short
  end,
  rank = function(a, b)
    if a.rankIndex ~= b.rankIndex then return a.rankIndex < b.rankIndex end
    if a.level ~= b.level then return a.level > b.level end
    return a.short < b.short
  end,
}

local function NextSort()
  local cur = db.sort or "zone"
  for i, key in ipairs(SORT_ORDER) do
    if key == cur then return SORT_ORDER[i % #SORT_ORDER + 1] end
  end
  return "zone"
end

local function OnlineMembers()
  local list = {}
  for i = 1, (GetNumGuildMembers() or 0) do
    local name, rank, rankIndex, level, className, zone, note, officerNote, online, status, class, _, _, isMobile =
      GetGuildRosterInfo(i)
    if online and name and not isMobile then
      list[#list + 1] = {
        full = name, short = name:match("^[^-]+") or name,
        rank = rank, rankIndex = rankIndex or 99, level = level or 0, className = className, class = class,
        zone = zone or "", note = note, officerNote = officerNote, status = status,
      }
    end
  end
  table.sort(list, SORTS[db.sort] or SORTS.zone)
  return list
end

-------------------------------------------------------------------------------
-- Row actions
-------------------------------------------------------------------------------
local function Whisper(name)
  local sendTell = (ChatFrameUtil and ChatFrameUtil.SendTell) or ChatFrame_SendTell
  if sendTell then sendTell(name, DEFAULT_CHAT_FRAME) end
end

local function Invite(name)
  if C_PartyInfo and C_PartyInfo.InviteUnit then C_PartyInfo.InviteUnit(name)
  elseif InviteUnit then InviteUnit(name) end
end

local function RowEnter(self)
  idle = 0
  local m = self.member
  if not m then return end
  self.hl:Show()
  GameTooltip:SetOwner(self, "ANCHOR_NONE")
  local onRight = panel:GetCenter() > (UIParent:GetWidth() / 2)
  if onRight then GameTooltip:SetPoint("TOPRIGHT", panel, "TOPLEFT", -4, 0)
  else GameTooltip:SetPoint("TOPLEFT", panel, "TOPRIGHT", 4, 0) end
  local cc = m.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[m.class]
  GameTooltip:AddLine(m.full, cc and cc.r or 1, cc and cc.g or 1, cc and cc.b or 1)
  GameTooltip:AddLine(("Level %d %s"):format(m.level, m.className or ""), 1, 1, 1)
  if m.rank then GameTooltip:AddDoubleLine("Rank", m.rank, 0.6, 0.6, 0.6, 1, 1, 1) end
  if m.zone ~= "" then GameTooltip:AddDoubleLine("Zone", m.zone, 0.6, 0.6, 0.6, 1, 1, 1) end
  if m.status == 1 then GameTooltip:AddLine("Away", 1, 0.8, 0.2)
  elseif m.status == 2 then GameTooltip:AddLine("Busy", 1, 0.3, 0.3) end
  if m.note and m.note ~= "" then
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("Note: " .. m.note, 0.85, 0.85, 0.85, true)
  end
  local canOfficer = C_GuildInfo and C_GuildInfo.CanViewOfficerNote and C_GuildInfo.CanViewOfficerNote()
  if canOfficer and m.officerNote and m.officerNote ~= "" then
    GameTooltip:AddLine("Officer: " .. m.officerNote, 0.5, 0.9, 0.5, true)
  end
  GameTooltip:AddLine(" ")
  GameTooltip:AddDoubleLine("Left-click", "Whisper", 0.6, 0.6, 0.6, 0.05, 0.82, 0.62)
  GameTooltip:AddDoubleLine("Shift+Left-click", "Invite", 0.6, 0.6, 0.6, 0.05, 0.82, 0.62)
  GameTooltip:AddDoubleLine("Drag", "Move the list", 0.6, 0.6, 0.6, 0.05, 0.82, 0.62)
  GameTooltip:Show()
end

local function RowLeave(self)
  self.hl:Hide()
  GameTooltip:Hide()
end

local function RowClick(self, button)
  local m = self.member
  if not m or button ~= "LeftButton" then return end
  if IsShiftKeyDown() then Invite(m.full) else Whisper(m.full) end
end

-------------------------------------------------------------------------------
-- Dragging (from anywhere on the list, rows included)
-------------------------------------------------------------------------------
local dragged = false -- a drag that starts on the header ends without a collapse

local function DragStart()
  dragged = true
  GameTooltip:Hide()
  panel:StartMoving()
end

local function DragStop()
  panel:StopMovingOrSizing()
  local point, _, relPoint, x, y = panel:GetPoint(1)
  db.pos = { point = point, relPoint = relPoint, x = x, y = y }
end

local function GetRow(i)
  if rows[i] then return rows[i] end
  local row = CreateFrame("Button", nil, panel)
  row:SetHeight(ROW_H)
  row:RegisterForClicks("LeftButtonUp")
  row:RegisterForDrag("LeftButton")
  row.hl = row:CreateTexture(nil, "BACKGROUND")
  row.hl:SetAllPoints()
  row.hl:SetColorTexture(1, 1, 1, 0.08)
  row.hl:Hide()
  row.name = row:CreateFontString(nil, "OVERLAY")
  row.name:SetPoint("LEFT", row, "LEFT", 0, 0)
  row.name:SetJustifyH("LEFT")
  row.zone = row:CreateFontString(nil, "OVERLAY")
  row.zone:SetPoint("RIGHT", row, "RIGHT", 0, 0)
  row.zone:SetJustifyH("RIGHT")
  row:SetScript("OnEnter", RowEnter)
  row:SetScript("OnLeave", RowLeave)
  row:SetScript("OnClick", RowClick)
  row:SetScript("OnDragStart", DragStart)
  row:SetScript("OnDragStop", DragStop)
  rows[i] = row
  return row
end

-------------------------------------------------------------------------------
-- Panel
-------------------------------------------------------------------------------
local function Rebuild()
  if not panel or not panel:IsShown() then return end
  local scale = (EUI and EUI.TooltipFontScale and EUI.TooltipFontScale()) or 1
  panel:SetScale(scale)
  local font = Font()
  header:SetFont(font, HDR_SIZE, "")
  moreText:SetFont(font, NAME_SIZE, "")
  closeBtn.text:SetFont(font, NAME_SIZE, "")

  local list = IsInGuild() and OnlineMembers() or {}
  header:SetText(("Guild (|cff%s%d|r)  %s%s|r"):format(AccentHex(), #list, DIM, SORT_LABEL[db.sort] or "Location"))

  local y = -PAD - 5
  header:ClearAllPoints()
  header:SetPoint("TOP", panel, "TOP", 0, y)
  y = y - HDR_H - 5

  local shown = math.min(#list, MAX_ROWS)
  local nameW, zoneW = 0, 0
  for i = 1, shown do
    local m, row = list[i], GetRow(i)
    row.member = m
    SetNameFont(row.name, NAME_SIZE)
    row.zone:SetFont(font, NAME_SIZE, "")
    local tag = (m.status == 1 and " |cffffcc33AFK|r") or (m.status == 2 and " |cffff5555DND|r") or ""
    local text = ClassColored(m.short, m.class)
    if m.level > 0 then text = text .. " |cffb0b0b0" .. m.level .. "|r" end
    row.name:SetText(text .. tag)
    row.name:SetTextColor(1, 1, 1, 0.85)
    row.zone:SetText(m.zone ~= "" and (DIM .. m.zone .. "|r") or "")
    nameW = math.max(nameW, row.name:GetStringWidth() or 0)
    zoneW = math.max(zoneW, row.zone:GetStringWidth() or 0)
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", panel, "TOPLEFT", PAD, y)
    row:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -PAD, y)
    row:Show()
    y = y - ROW_H - GAP
  end
  for i = shown + 1, #rows do rows[i]:Hide(); rows[i].member = nil end

  moreText:ClearAllPoints()
  if #list == 0 then
    moreText:SetText(DIM .. (IsInGuild() and "No guild members online" or "Join a guild to see members") .. "|r")
  elseif #list > shown then
    moreText:SetText(DIM .. ("...and %d more"):format(#list - shown) .. "|r")
  else
    moreText:SetText("")
  end
  if moreText:GetText() ~= "" then
    moreText:SetPoint("TOPLEFT", panel, "TOPLEFT", PAD, y)
    moreText:Show()
    nameW = math.max(nameW, moreText:GetStringWidth() or 0)
    y = y - ROW_H - GAP
  else
    moreText:Hide()
  end

  local w = math.max(PAD + nameW + 16 + zoneW + PAD, header:GetStringWidth() + 40, 160)
  if db.collapsed then
    -- Header only: the rows hide and the width stays, so the header keeps its place.
    for i = 1, #rows do rows[i]:Hide() end
    moreText:Hide()
    panel:SetSize(w, PAD + 5 + HDR_H + PAD)
  else
    panel:SetSize(w, -y + PAD - GAP)
  end
  ApplyLook()
end

local function Place()
  panel:ClearAllPoints()
  local p = db.pos
  if p then
    panel:SetPoint(p.point, UIParent, p.relPoint, p.x, p.y)
  elseif anchorBtn and anchorBtn:IsVisible() then
    local x, yc = anchorBtn:GetCenter()
    local right = x > UIParent:GetWidth() / 2
    local top = yc > UIParent:GetHeight() / 2
    local v = top and "TOP" or "BOTTOM"
    if right then panel:SetPoint(v .. "RIGHT", anchorBtn, v .. "LEFT", -4, 0)
    else panel:SetPoint(v .. "LEFT", anchorBtn, v .. "RIGHT", 4, 0) end
  else
    panel:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -240, -200)
  end
end

local function CreatePanel()
  panel = CreateFrame("Frame", "GuildOnlinePanel", UIParent, (not (EUI and EUI.MakeTooltipLook)) and "BackdropTemplate" or nil)
  panel:SetFrameStrata("DIALOG")
  panel:SetClampedToScreen(true)
  panel:EnableMouse(true)
  panel:SetMovable(true)
  panel:RegisterForDrag("LeftButton")
  panel:SetScript("OnDragStart", DragStart)
  panel:SetScript("OnDragStop", DragStop)
  if EUI and EUI.MakeTooltipLook then
    EUI.MakeTooltipLook(panel)
  else
    panel:SetBackdrop({
      bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
      edgeFile = "Interface\\ChatFrame\\ChatFrameBackground", edgeSize = 1,
    })
    panel:SetBackdropColor(0.067, 0.067, 0.067, 0.95)
    panel:SetBackdropBorderColor(1, 1, 1, 0.15)
  end
  panel:Hide()

  header = panel:CreateFontString(nil, "OVERLAY")
  header:SetFont(Font(), HDR_SIZE, "")
  header:SetJustifyH("CENTER")
  header:SetTextColor(1, 1, 1, 0.9)

  -- The header bar: click collapses the list to the header and opens it again; drag moves it.
  local headerBtn = CreateFrame("Button", nil, panel)
  headerBtn:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
  headerBtn:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -22, 0)
  headerBtn:SetHeight(PAD + 5 + HDR_H + 3)
  headerBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  headerBtn:RegisterForDrag("LeftButton")
  headerBtn:SetScript("OnMouseDown", function() dragged = false end)
  headerBtn:SetScript("OnDragStart", DragStart)
  headerBtn:SetScript("OnDragStop", DragStop)
  local function HeaderTip(self)
    idle = 0
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:AddDoubleLine("Click", db.collapsed and "Show the list" or "Collapse to the header", 0.6, 0.6, 0.6, 0.05, 0.82, 0.62)
    GameTooltip:AddDoubleLine("Right-click", "Sort by " .. SORT_LABEL[NextSort()], 0.6, 0.6, 0.6, 0.05, 0.82, 0.62)
    GameTooltip:AddDoubleLine("Drag", "Move", 0.6, 0.6, 0.6, 0.05, 0.82, 0.62)
    GameTooltip:Show()
  end
  headerBtn:SetScript("OnClick", function(self, button)
    if dragged then dragged = false return end
    if button == "RightButton" then
      db.sort = NextSort()
      Rebuild()
      if self:IsMouseOver() then HeaderTip(self) end
      return
    end
    db.collapsed = not db.collapsed
    GameTooltip:Hide()
    Rebuild()
  end)
  headerBtn:SetScript("OnEnter", function(self)
    HeaderTip(self)
  end)
  headerBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

  moreText = panel:CreateFontString(nil, "OVERLAY")
  moreText:SetFont(Font(), NAME_SIZE, "")
  moreText:SetJustifyH("LEFT")

  closeBtn = CreateFrame("Button", nil, panel)
  closeBtn:SetSize(14, 14)
  closeBtn:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -5, -5)
  closeBtn.text = closeBtn:CreateFontString(nil, "OVERLAY")
  closeBtn.text:SetFont(Font(), NAME_SIZE, "")
  closeBtn.text:SetPoint("CENTER")
  closeBtn.text:SetText("x")
  closeBtn.text:SetTextColor(1, 1, 1, 0.35)
  closeBtn:SetScript("OnEnter", function(self) self.text:SetTextColor(1, 1, 1, 0.9) end)
  closeBtn:SetScript("OnLeave", function(self) self.text:SetTextColor(1, 1, 1, 0.35) end)
  closeBtn:SetScript("OnClick", function() panel:Hide() end)

  local tick = 0
  panel:SetScript("OnUpdate", function(self, elapsed)
    if self:IsMouseOver() or (anchorBtn and anchorBtn:IsMouseOver()) then
      idle = 0
    else
      idle = idle + elapsed
      if db.autoHide > 0 and idle >= db.autoHide then self:Hide() return end
    end
    tick = tick + elapsed
    if tick >= 15 then tick = 0; RequestRoster() end
  end)
  panel:SetScript("OnShow", function() idle = 0; RequestRoster(); Rebuild() end)
  panel:SetScript("OnHide", function(self) self:StopMovingOrSizing(); GameTooltip:Hide() end)
end

function GuildOnline_Toggle()
  if not panel then return end
  if panel:IsShown() then panel:Hide() return end
  Place()
  panel:Show()
end

-------------------------------------------------------------------------------
-- EllesmereUI minimap Friends Online button
-------------------------------------------------------------------------------
-- The button sits on the minimap or, with EllesmereUI's flyout, one level deeper.
local function Search(frame, depth)
  for _, child in ipairs({ frame:GetChildren() }) do
    local icon = child._icon
    if icon and icon.GetAtlas and icon:GetAtlas() == FRIENDS_ATLAS then return child end
    if depth > 1 then
      local found = Search(child, depth - 1)
      if found then return found end
    end
  end
end

local function FindFriendsButton()
  return Minimap and Search(Minimap, 3)
end

local function HookFriendsButton(btn)
  if btn._guildOnline then return end
  btn._guildOnline = true
  anchorBtn = btn
  local origClick = btn:GetScript("OnClick")
  local origEnter = btn:GetScript("OnEnter")
  local origLeave = btn:GetScript("OnLeave")
  btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  btn:SetScript("OnClick", function(self, button)
    if button == "RightButton" then
      if origClick then origClick(self, button) end
    else
      if origLeave then origLeave(self) end
      GuildOnline_Toggle()
    end
  end)
  btn:SetScript("OnEnter", function(self, ...)
    if panel and panel:IsShown() then idle = 0 return end
    if origEnter then origEnter(self, ...) end
  end)
end

local function TryHook(attempt)
  local btn = FindFriendsButton()
  if btn then HookFriendsButton(btn) return end
  if attempt < 10 then C_Timer.After(2, function() TryHook(attempt + 1) end) end
end

-------------------------------------------------------------------------------
-- Events and slash command
-------------------------------------------------------------------------------
local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("GUILD_ROSTER_UPDATE")
events:SetScript("OnEvent", function(_, event, arg1)
  if event == "ADDON_LOADED" and arg1 == ADDON then
    GuildOnlineDB = GuildOnlineDB or {}
    db = GuildOnlineDB
    if db.autoHide == nil then db.autoHide = 30 end
    EUI = EllesmereUI
    CreatePanel()
  elseif event == "PLAYER_LOGIN" then
    TryHook(1)
  elseif event == "GUILD_ROSTER_UPDATE" then
    Rebuild()
  end
end)

SLASH_GUILDONLINE1 = "/gol"
SlashCmdList.GUILDONLINE = function(msg)
  local cmd, arg = (msg or ""):lower():match("^(%S*)%s*(.-)$")
  if cmd == "auto" then
    local n = tonumber(arg)
    if n and n >= 0 then
      db.autoHide = n
      print(PREFIX .. (n > 0 and ("closes after %d s with the mouse away."):format(n) or "stays open until you click."))
    else
      print(PREFIX .. "/gol auto <seconds>   (0 keeps it open; now " .. db.autoHide .. ")")
    end
  elseif cmd == "reset" then
    db.pos = nil
    if panel:IsShown() then Place() end
    print(PREFIX .. "opens beside the Friends Online button again.")
  else
    GuildOnline_Toggle()
  end
end
