-- CompareKeeper
--
-- The game compares a hovered item with what you wear (Shift, or Always Compare
-- Items) and lists the stat changes. Bag slots ask for that comparison again on
-- every tooltip refresh; item rows in addon windows (GearQuest, AH lists, the
-- dungeon journal) ask once, so the comparison goes away on the next refresh,
-- and GearQuest puts its own plain "Currently equipped" tooltips in its place.
-- While an item tooltip is up and comparing is on, this asks the game again
-- whenever its comparison is missing. /ck turns it on and off.

local PREFIX = "|cff0cd29fCompareKeeper|r "
local INTERVAL = 0.25
local db

local function CompareWanted()
  if IsModifiedClick("COMPAREITEMS") then return true end
  local get = (C_CVar and C_CVar.GetCVarBool) or GetCVarBool
  return get and get("alwaysCompareItems")
end

-- The hovered item's link when it's gear that goes in a slot.
local function GearLink(tt)
  local link
  if tt.GetItem then
    local ok, _, l = pcall(tt.GetItem, tt)
    if ok and type(l) == "string" then link = l end
  end
  if not link then return nil end
  local _, _, _, equipLoc = C_Item.GetItemInfoInstant(link)
  if type(equipLoc) ~= "string" or equipLoc == "" or equipLoc == "INVTYPE_BAG"
    or equipLoc == "INVTYPE_NON_EQUIP_IGNORE" then return nil end
  return link
end

-- The game's comparison opens with a "Currently Equipped" header line;
-- a plain tooltip of the worn item (GearQuest's) has its name there.
local function GameComparisonShown()
  local tip = ShoppingTooltip1
  if not (tip and tip:IsShown()) then return false end
  local first = _G.ShoppingTooltip1TextLeft1
  local text = first and first:GetText()
  return text ~= nil and (text == CURRENTLY_EQUIPPED or text == EQUIPPED)
end

-- Items the game won't compare (gear you wear, or nothing worn in its slot)
-- stay without a comparison however often it's asked, and each ask redraws the
-- tooltip. So asking stops for a hover after MAX_MISSES asks in a row that
-- brought no comparison back.
local MAX_MISSES = 2
local hoverKey, misses, asked = nil, 0, false

local function IsWorn(link)
  local isEquipped = (C_Item and C_Item.IsEquippedItem) or IsEquippedItem
  return isEquipped and isEquipped(link) and true or false
end

local elapsed = 0
local watcher = CreateFrame("Frame")
watcher:SetScript("OnUpdate", function(_, dt)
  elapsed = elapsed + dt
  if elapsed < INTERVAL then return end
  elapsed = 0
  if not (db and db.enabled) or InCombatLockdown() then return end
  local tt = GameTooltip
  if not tt:IsShown() or (tt.IsForbidden and tt:IsForbidden()) then return end
  local link = CompareWanted() and GearLink(tt)
  if not link or IsWorn(link) then return end
  local key = tostring(tt:GetOwner()) .. link
  if key ~= hoverKey then hoverKey, misses, asked = key, 0, false end
  if GameComparisonShown() then misses, asked = 0, false return end
  if asked then misses = misses + 1 end
  if misses >= MAX_MISSES then return end
  asked = true
  if GameTooltip_ShowCompareItem then pcall(GameTooltip_ShowCompareItem, tt) end
end)

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(_, _, name)
  if name ~= "CompareKeeper" then return end
  CompareKeeperDB = CompareKeeperDB or {}
  db = CompareKeeperDB
  if db.enabled == nil then db.enabled = true end
end)

SLASH_COMPAREKEEPER1 = "/ck"
SlashCmdList.COMPAREKEEPER = function()
  db.enabled = not db.enabled
  print(PREFIX .. (db.enabled and "on: item comparisons stay up." or "off: the game's own comparison behavior."))
end
