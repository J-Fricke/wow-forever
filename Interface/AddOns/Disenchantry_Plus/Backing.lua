-- Disenchantry Plus: Backing
--
-- Disenchantry's windows use the game's dialog background, which is
-- see-through by design. This lays a solid dark backing under that background
-- on each window, so the window keeps its look and the world behind stays out.
-- /dplus <0-100> sets the backing's opacity (default 90).
--
-- The windows are found by their global names; ones Disenchantry builds later
-- (on first open) are picked up as they appear.

local PREFIX = "|cff0cd29fDisenchantry Plus|r "
local FRAMES = {
  "Disenchantry_MainFrame", "Disenchantry_StatisticsFrame", "Disenchantry_SettingsFrame",
  "Disenchantry_BlacklistFrame", "Disenchantry_CheckFrame", "Disenchantry_ForecastPreferences",
  "Disenchantry_CompactFrame",
}
local INSET = 6 -- the dialog border's inset

local db
local backed = {} -- frame -> backing texture

local function Opacity() return (db and db.opacity or 90) / 100 end

local function Back(frame)
  if backed[frame] then return end
  local tex = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
  tex:SetPoint("TOPLEFT", INSET, -INSET)
  tex:SetPoint("BOTTOMRIGHT", -INSET, INSET)
  tex:SetColorTexture(0.04, 0.035, 0.03, Opacity())
  -- Keep Disenchantry's own background texture drawn above the backing.
  if frame.Center and frame.Center.SetDrawLayer then frame.Center:SetDrawLayer("BACKGROUND", -7) end
  backed[frame] = tex
end

local function ApplyAll()
  for _, tex in pairs(backed) do tex:SetColorTexture(0.04, 0.035, 0.03, Opacity()) end
end

local ticker
local function Scan()
  local missing = false
  for _, name in ipairs(FRAMES) do
    local f = _G[name]
    if f then Back(f) else missing = true end
  end
  if not missing and ticker then ticker:Cancel(); ticker = nil end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(_, event, name)
  if event == "ADDON_LOADED" and name == "Disenchantry_Plus" then
    DisenchantryPlusDB = DisenchantryPlusDB or {}
    db = DisenchantryPlusDB
    if db.opacity == nil then db.opacity = 90 end
  elseif event == "PLAYER_LOGIN" then
    Scan()
    if not ticker then ticker = C_Timer.NewTicker(1, Scan) end
  end
end)

SLASH_DISENCHANTRYPLUS1 = "/dplus"
SlashCmdList.DISENCHANTRYPLUS = function(msg)
  local n = tonumber(msg)
  if n and n >= 0 and n <= 100 then
    db.opacity = math.floor(n + 0.5)
    ApplyAll()
    print(PREFIX .. "window backing at " .. db.opacity .. "%.")
  else
    print(PREFIX .. "/dplus <0-100> sets the window backing opacity (now " .. db.opacity .. "%).")
  end
end
