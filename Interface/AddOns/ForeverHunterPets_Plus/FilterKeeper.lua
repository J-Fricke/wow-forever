-- Forever Hunter Pets Plus: FilterKeeper
--
-- Forever Hunter Pets (FHP) reads the Beast Training list 1.5 s after the window
-- opens. To see every row it briefly switches all three filters on (including
-- "Already known"), then switches back about 0.3 s later. When that switch-back
-- misses, learned ranks stay in the list.
--
-- This keeps the player's own filter choices:
--  * snapshot the filters 0.5 s after the window opens, before FHP's read: that
--    is exactly what the player last set in the dropdown
--  * put that snapshot back 2.5 s after opening, past FHP's read (1.5 s), its
--    switch-back (~1.8 s) and its row selection (2.1 s); checked again at 4 s
-- FHP's data gathering stays intact: it reads the full list before we restore.

local FILTERS = { "available", "unavailable", "used" }
local SNAPSHOT_AT, APPLY_AT, CHECK_AT = 0.5, 2.5, 4.0

local isOpen, token, snapshot = false, 0, nil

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

local function Snapshot(t)
  if t ~= token or not isOpen then return end
  snapshot = {}
  for _, kind in ipairs(FILTERS) do snapshot[kind] = Shown(kind) end
end

local function Restore(t)
  if t ~= token or not isOpen or not snapshot then return end
  if InCombatLockdown and InCombatLockdown() then return end
  for _, kind in ipairs(FILTERS) do
    if Shown(kind) ~= snapshot[kind] then
      pcall(SetTrainerServiceTypeFilter, kind, snapshot[kind])
    end
  end
end

local events = CreateFrame("Frame")
events:RegisterEvent("TRAINER_SHOW")
events:RegisterEvent("TRAINER_CLOSED")
events:SetScript("OnEvent", function(_, event)
  if event == "TRAINER_SHOW" then
    -- A filter change can fire TRAINER_SHOW while the window is already open; only a real opening counts.
    if isOpen or not Relevant() then return end
    isOpen, token, snapshot = true, token + 1, nil
    local t = token
    C_Timer.After(SNAPSHOT_AT, function() Snapshot(t) end)
    C_Timer.After(APPLY_AT, function() Restore(t) end)
    C_Timer.After(CHECK_AT, function() Restore(t) end)
  elseif event == "TRAINER_CLOSED" then
    isOpen = false
  end
end)
