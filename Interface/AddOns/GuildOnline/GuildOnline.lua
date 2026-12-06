-- Guild Online: a pinned list of online guild members.
--
-- Left-click EllesmereUI's minimap Friends Online button: the list pops out and
-- stays. Click again to close it; it also closes by itself once the mouse has
-- been away for GuildOnlineDB.autoHide seconds. Right-click the button opens
-- the Friends window (the button's usual click). While the list is pinned, the
-- hover tooltip rests so the two stay apart.
--
-- Rows: level, name in class color, zone. Hover a row for rank, notes and
-- status. Left-click whispers, Shift+Left-click invites.
-- Also: /gol (toggle), /gol auto <seconds> (0 keeps it open), and a key in
-- Options > Keybindings > AddOns.

local ADDON = ...
local PREFIX = "|cff0cd29fGuild Online|r "
local FRIENDS_ATLAS = "housefinder_neighborhood-friends-icon"
local ROW_H, PAD, MAX_ROWS = 16, 8, 40
local ROSTER_THROTTLE = 10

BINDING_NAME_GUILDONLINE_TOGGLE = "Toggle Guild Online list"

local db
local panel, title, moreText
local rows = {}
local anchorBtn
local idle, lastRoster = 0, 0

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

local function OnlineMembers()
  local list = {}
  for i = 1, (GetNumGuildMembers() or 0) do
    local name, rank, _, level, className, zone, note, officerNote, online, status, class, _, _, isMobile =
      GetGuildRosterInfo(i)
    if online and name and not isMobile then
      list[#list + 1] = {
        full = name, short = name:match("^[^-]+") or name,
        rank = rank, level = level or 0, className = className, class = class,
        zone = zone or "", note = note, officerNote = officerNote, status = status,
      }
    end
  end
  table.sort(list, function(a, b)
    if a.level ~= b.level then return a.level > b.level end
    return a.short < b.short
  end)
  return list
end

local function ClassColor(class)
  local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
  if c then return c.r, c.g, c.b end
  return 1, 1, 1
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
  GameTooltip:SetOwner(self, "ANCHOR_NONE")
  local onRight = panel:GetCenter() > (UIParent:GetWidth() / 2)
  if onRight then GameTooltip:SetPoint("TOPRIGHT", panel, "TOPLEFT", -4, 0)
  else GameTooltip:SetPoint("TOPLEFT", panel, "TOPRIGHT", 4, 0) end
  local r, g, b = ClassColor(m.class)
  GameTooltip:AddLine(m.full, r, g, b)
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
  GameTooltip:Show()
  self.hl:Show()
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

local function GetRow(i)
  if rows[i] then return rows[i] end
  local row = CreateFrame("Button", nil, panel)
  row:SetHeight(ROW_H)
  row:RegisterForClicks("LeftButtonUp")
  row.hl = row:CreateTexture(nil, "BACKGROUND")
  row.hl:SetAllPoints()
  row.hl:SetColorTexture(0.05, 0.82, 0.62, 0.15)
  row.hl:Hide()
  row.level = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  row.level:SetPoint("LEFT", 0, 0)
  row.level:SetJustifyH("RIGHT")
  row.level:SetTextColor(0.7, 0.7, 0.7)
  row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  row.name:SetJustifyH("LEFT")
  row.zone = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  row.zone:SetPoint("RIGHT", 0, 0)
  row.zone:SetJustifyH("RIGHT")
  row.zone:SetTextColor(0.6, 0.6, 0.6)
  row:SetScript("OnEnter", RowEnter)
  row:SetScript("OnLeave", RowLeave)
  row:SetScript("OnClick", RowClick)
  rows[i] = row
  return row
end

-------------------------------------------------------------------------------
-- Panel
-------------------------------------------------------------------------------
local function Rebuild()
  if not panel or not panel:IsShown() then return end
  if not IsInGuild() then
    title:SetText("Guild Online: join a guild to see members")
    for _, row in ipairs(rows) do row:Hide() end
    moreText:Hide()
    panel:SetSize(title:GetStringWidth() + PAD * 2, 22 + PAD)
    return
  end

  local list = OnlineMembers()
  local guildName = GetGuildInfo("player") or "Guild"
  title:SetText(("%s  |cffb0b0b0%d online|r"):format(guildName, #list))

  local shown = math.min(#list, MAX_ROWS)
  local levelW, nameW, zoneW = 0, 0, 0
  for i = 1, shown do
    local m, row = list[i], GetRow(i)
    row.member = m
    row.level:SetText(m.level)
    local r, g, b = ClassColor(m.class)
    local tag = (m.status == 1 and " |cffffcc33AFK|r") or (m.status == 2 and " |cffff5555DND|r") or ""
    row.name:SetText(m.short .. tag)
    row.name:SetTextColor(r, g, b)
    row.zone:SetText(m.zone)
    levelW = math.max(levelW, row.level:GetStringWidth())
    nameW = math.max(nameW, row.name:GetStringWidth())
    zoneW = math.max(zoneW, row.zone:GetStringWidth())
  end

  local rowW = levelW + 6 + nameW + 16 + zoneW
  local y = -(PAD + 18)
  for i = 1, shown do
    local row = rows[i]
    row.level:SetWidth(levelW)
    row.name:ClearAllPoints()
    row.name:SetPoint("LEFT", row, "LEFT", levelW + 6, 0)
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", panel, "TOPLEFT", PAD, y)
    row:SetWidth(rowW)
    row:Show()
    y = y - ROW_H
  end
  for i = shown + 1, #rows do rows[i]:Hide(); rows[i].member = nil end

  if #list > shown then
    moreText:SetText(("...and %d more"):format(#list - shown))
    moreText:ClearAllPoints()
    moreText:SetPoint("TOPLEFT", panel, "TOPLEFT", PAD, y - 2)
    moreText:Show()
    y = y - ROW_H
  else
    moreText:Hide()
  end

  panel:SetSize(math.max(rowW, title:GetStringWidth() + 24) + PAD * 2, -y + PAD)
end

local function Place()
  panel:ClearAllPoints()
  if anchorBtn and anchorBtn:IsVisible() then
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
  panel = CreateFrame("Frame", "GuildOnlinePanel", UIParent, "BackdropTemplate")
  panel:SetFrameStrata("DIALOG")
  panel:SetClampedToScreen(true)
  panel:EnableMouse(true)
  panel:SetBackdrop({
    bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
    edgeFile = "Interface\\ChatFrame\\ChatFrameBackground", edgeSize = 1,
  })
  panel:SetBackdropColor(0.04, 0.04, 0.05, 0.92)
  panel:SetBackdropBorderColor(0.05, 0.82, 0.62, 0.6)
  panel:Hide()

  title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  title:SetPoint("TOPLEFT", PAD, -PAD)
  title:SetTextColor(0.05, 0.82, 0.62)

  local close = CreateFrame("Button", nil, panel)
  close:SetSize(14, 14)
  close:SetPoint("TOPRIGHT", -4, -5)
  close.text = close:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  close.text:SetPoint("CENTER")
  close.text:SetText("x")
  close.text:SetTextColor(0.6, 0.6, 0.6)
  close:SetScript("OnEnter", function(self) self.text:SetTextColor(1, 1, 1) end)
  close:SetScript("OnLeave", function(self) self.text:SetTextColor(0.6, 0.6, 0.6) end)
  close:SetScript("OnClick", function() panel:Hide() end)

  moreText = panel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")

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
  panel:SetScript("OnHide", function() GameTooltip:Hide() end)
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
  btn:SetScript("OnLeave", function(self, ...)
    if origLeave then origLeave(self, ...) end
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
  else
    GuildOnline_Toggle()
  end
end
