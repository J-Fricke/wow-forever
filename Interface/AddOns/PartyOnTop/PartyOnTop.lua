-- PartyOnTop
--
-- Addon map markers (Forever++'s dungeons and raids, quest icons) can sit at a
-- frame level above the world map's party and raid member dots. While the map
-- is open, this keeps the group member layer one level above the highest
-- addon marker, so your group is always drawn on top.

local map = WorldMapFrame
if not map then return end

local GROUP_TEMPLATES = { "GroupMembersPinTemplate" }
local INTERVAL = 0.5

local function GroupPins()
  local pins = {}
  if not map.EnumeratePinsByTemplate then return pins end
  for _, template in ipairs(GROUP_TEMPLATES) do
    for pin in map:EnumeratePinsByTemplate(template) do pins[#pins + 1] = pin end
  end
  return pins
end

-- Highest frame level among shown canvas frames that aren't the map's own
-- pins (the map tags its pins with pinTemplate), counting one child level for
-- markers that draw a ring in a frame above their icon.
local function TopAddonLevel(canvas)
  local top = 0
  local kids = { canvas:GetChildren() }
  for i = 1, #kids do
    local f = kids[i]
    if not f.pinTemplate and f:IsShown() then
      local level = f:GetFrameLevel() + (f:GetNumChildren() > 0 and 1 or 0)
      if level > top then top = level end
    end
  end
  return top
end

local function Lift()
  local pins = GroupPins()
  if #pins == 0 then return end
  local canvas = map:GetCanvas()
  if not canvas then return end
  local want = TopAddonLevel(canvas) + 1
  for _, pin in ipairs(pins) do
    if pin:GetFrameLevel() < want then pin:SetFrameLevel(want) end
  end
end

-- Runs only while the map is open (the frame hides with it).
local elapsed = INTERVAL
local watcher = CreateFrame("Frame", nil, map)
watcher:SetScript("OnShow", function() elapsed = INTERVAL end)
watcher:SetScript("OnUpdate", function(_, dt)
  elapsed = elapsed + dt
  if elapsed < INTERVAL then return end
  elapsed = 0
  pcall(Lift)
end)
