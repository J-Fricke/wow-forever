-- Attune Plus
--
-- A button beside Attune's List/Icons toggle collapses the side list, so the
-- attunement steps take the whole window, and the window can be resized down
-- to MIN_W wide (Attune's own minimum is 1010) to sit beside the world map.
-- The collapsed state is remembered.
--
-- Attune keeps its window and tree in locals; the tree reaches us through
-- Attune_InstallIconView, a global Attune calls each time it builds the tree.

local MIN_W, MIN_H = 520, 400

local db
local tree -- Attune's current TreeGroup widget
local button

local function Window(widget)
  local f = widget and widget.frame
  while f and f:GetParent() and f:GetParent() ~= UIParent do f = f:GetParent() end
  return f
end

local function Apply()
  if not (tree and tree.treeframe and tree.border) then return end
  local collapsed = db and db.collapsed
  local treeframe, border = tree.treeframe, tree.border
  border:ClearAllPoints()
  if collapsed then
    treeframe:Hide()
    if tree.dragger then tree.dragger:Hide() end
    border:SetPoint("TOPLEFT", tree.frame, "TOPLEFT")
  else
    treeframe:Show()
    if tree.dragger then tree.dragger:Show() end
    border:SetPoint("TOPLEFT", treeframe, "TOPRIGHT")
  end
  border:SetPoint("BOTTOMRIGHT", tree.frame, "BOTTOMRIGHT")
  if button then button.text:SetText(collapsed and ">>" or "<<") end
  -- Let the steps pane lay itself out at its new width.
  local w = tree.frame:GetWidth()
  if w and w > 0 and tree.OnWidthSet then tree:OnWidthSet(w) end
  if tree.DoLayout then pcall(tree.DoLayout, tree) end
end

-- Ours: the content width counts the list only while it shows.
local function WrapWidth(widget)
  if widget.attunePlusWrapped or not widget.OnWidthSet then return end
  widget.attunePlusWrapped = true
  local orig = widget.OnWidthSet
  widget.OnWidthSet = function(self, width, ...)
    orig(self, width, ...)
    if self == tree and db and db.collapsed and self.content then
      self.content.width = math.max(0, width - 20)
    end
  end
end

local function EnsureButton(widget)
  local header = widget.attuneViewToggle
  if not header then return end
  if not button then
    -- A child of Attune's List/Icons band, so it shows and hides with it.
    button = CreateFrame("Button", nil, header)
    button:SetSize(22, 16)
    button.text = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    button.text:SetPoint("CENTER")
    button:SetScript("OnClick", function()
      db.collapsed = not db.collapsed
      Apply()
    end)
    button:SetScript("OnEnter", function(self) self.text:SetTextColor(1, 1, 1) end)
    button:SetScript("OnLeave", function(self) self.text:SetTextColor(1, 0.82, 0) end)
  end
  button:ClearAllPoints()
  button:SetPoint("LEFT", header, "RIGHT", 4, 0)
  button:Show()
end

local function Lower(widget)
  local win = Window(widget)
  if not win then return end
  if win.SetResizeBounds then win:SetResizeBounds(MIN_W, MIN_H)
  elseif win.SetMinResize then win:SetMinResize(MIN_W, MIN_H) end
end

local function Capture(widget)
  if not widget then return end
  tree = widget
  WrapWidth(widget)
  -- Attune adds the tree to its window right after this call; lay out then.
  C_Timer.After(0, function()
    if tree ~= widget then return end
    EnsureButton(widget)
    Lower(widget)
    Apply()
  end)
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self, _, name)
  if name ~= "Attune_Plus" then return end
  AttunePlusDB = AttunePlusDB or {}
  db = AttunePlusDB
  if db.collapsed == nil then db.collapsed = false end
  if type(Attune_InstallIconView) == "function" then
    hooksecurefunc("Attune_InstallIconView", Capture)
  end
  self:UnregisterEvent("ADDON_LOADED")
end)
