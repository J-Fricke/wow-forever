-- Forever Hunter Pets Plus: FilterKeeper
--
-- Forever Hunter Pets (FHP) reads the Beast Training list 1.5 s after the window
-- opens. To see every row it briefly switches all three filters on (including
-- "Already known"), then switches back about 0.3 s later. When that switch-back
-- misses, learned ranks stay in the list.
--
-- This keeps the player's own filter choices:
--  * saved when the window closes (after FHP is done), so the dropdown choices
--    are what gets remembered
--  * reapplied 2.5 s after the window opens, past FHP's read (1.5 s), its
--    switch-back (~1.8 s) and its row selection (2.1 s); checked again at 4 s
-- FHP's data gathering stays intact: it reads the full list before we reapply.

local FILTERS = { "available", "unavailable", "used" }
local DEFAULTS = { available = true, unavailable = true, used = false }
local APPLY_AT, CHECK_AT = 2.5, 4.0
local SAVE_AFTER = 2.6 -- seconds open before a close counts as the player's choice

local db
local isOpen, openedAt, token = false, 0, 0

local function Relevant()
  local _, class = UnitClass("player")
  if class ~= "HUNTER" then return false end
  if IsTradeskillTrainer and IsTradeskillTrainer() then return false end
  return GetTrainerServiceTypeFilter ~= nil and SetTrainerServiceTypeFilter ~= nil
end

local function Shown(kind)
  local ok, v = pcall(GetTrainerServiceTypeFilter, kind)
  return ok and v ~= nil and v ~= false and v ~= 0
end

local function Apply(t)
  if t ~= token or not isOpen or not db then return end
  if InCombatLockdown and InCombatLockdown() then return end
  for _, kind in ipairs(FILTERS) do
    local want = db.filters[kind]
    if want ~= nil and Shown(kind) ~= want then
      pcall(SetTrainerServiceTypeFilter, kind, want)
    end
  end
end

local function Save()
  if not db then return end
  for _, kind in ipairs(FILTERS) do db.filters[kind] = Shown(kind) end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("TRAINER_SHOW")
events:RegisterEvent("TRAINER_CLOSED")
events:SetScript("OnEvent", function(_, event, name)
  if event == "ADDON_LOADED" then
    if name == "ForeverHunterPets_Plus" then
      ForeverHunterPetsPlusDB = ForeverHunterPetsPlusDB or {}
      db = ForeverHunterPetsPlusDB
      db.filters = db.filters or {}
      for kind, value in pairs(DEFAULTS) do
        if db.filters[kind] == nil then db.filters[kind] = value end
      end
    end
  elseif event == "TRAINER_SHOW" then
    -- A filter change can fire TRAINER_SHOW while the window is already open; only a real opening counts.
    if isOpen or not Relevant() then return end
    isOpen, openedAt, token = true, GetTime(), token + 1
    local t = token
    C_Timer.After(APPLY_AT, function() Apply(t) end)
    C_Timer.After(CHECK_AT, function() Apply(t) end)
  elseif event == "TRAINER_CLOSED" then
    if isOpen and GetTime() - openedAt >= SAVE_AFTER then Save() end
    isOpen = false
  end
end)
