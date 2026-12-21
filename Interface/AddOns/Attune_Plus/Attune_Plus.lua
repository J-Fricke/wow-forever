-- Attune Plus
--
-- A button beside Attune's List/Icons toggle collapses the side list, so the
-- attunement steps take the whole window, and the window can be resized down
-- to MIN_W wide (Attune's own minimum is 1010) to sit beside the world map.
-- While collapsed, a dropdown beside the button picks from the same list.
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
  if picker then
    picker:SetShown(collapsed and true or false)
    if collapsed then picker:Refresh() end
  end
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

-- While the list is collapsed, a dropdown beside the button holds the same
-- list, flat and scrolling; picking an entry selects it as a click on the
-- list would.
local picker

local function NodeText(node)
  return node.text or tostring(node.value)
end

-- The selected entry's name, found by walking its path through the tree.
local function SelectedText()
  local status = tree and (tree.status or tree.localstatus)
  local selected = status and status.selected
  if not (selected and tree.tree) then return nil end
  local nodes, text = tree.tree, nil
  for part in tostring(selected):gmatch("[^\001]+") do
    local found
    for _, node in ipairs(nodes or {}) do
      if tostring(node.value) == part then found = node break end
    end
    if not found then break end
    text = NodeText(found)
    nodes = found.children
  end
  return text
end

-- One flat list, laid out as the side list is: headings for the expansion
-- and group levels, entries indented under them, the open one marked.
local INDENT = "    "
local function AddNodes(root, nodes, path, depth)
  for _, node in ipairs(nodes or {}) do
    if node.visible ~= false then
      local value = path and (path .. "\001" .. tostring(node.value)) or tostring(node.value)
      local pad = INDENT:rep(depth)
      if node.children and #node.children > 0 then
        if depth == 0 then
          root:CreateTitle(NodeText(node))
        else
          root:CreateTitle(pad .. "|cffb0b0b0" .. NodeText(node) .. "|r")
        end
        AddNodes(root, node.children, value, depth + 1)
      else
        root:CreateRadio(pad .. NodeText(node),
          function()
            local status = tree and (tree.status or tree.localstatus)
            return status and status.selected == value
          end,
          function()
            if tree and not node.disabled then tree:SelectByValue(value) end
            C_Timer.After(0, function() if picker then picker:Refresh() end end)
          end)
      end
    end
  end
end

local function EnsurePicker(header)
  if picker then return end
  picker = CreateFrame("Button", nil, header, "BackdropTemplate")
  picker:SetSize(220, 18)
  picker:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
  picker:SetBackdropColor(0, 0, 0, 0.6)
  picker:SetBackdropBorderColor(0.4, 0.4, 0.4, 1)
  picker.text = picker:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  picker.text:SetPoint("LEFT", 6, 0)
  picker.text:SetPoint("RIGHT", -16, 0)
  picker.text:SetJustifyH("LEFT")
  picker.text:SetWordWrap(false)
  picker.arrow = picker:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  picker.arrow:SetPoint("RIGHT", -5, 0)
  picker.arrow:SetText("v")
  picker.Refresh = function(self)
    self.text:SetText(SelectedText() or "Choose...")
  end
  picker:SetScript("OnClick", function(self)
    if not (tree and tree.tree and MenuUtil and MenuUtil.CreateContextMenu) then return end
    MenuUtil.CreateContextMenu(self, function(_, root)
      if root.SetScrollMode then root:SetScrollMode(UIParent:GetHeight() * 0.6) end
      AddNodes(root, tree.tree, nil, 0)
    end)
  end)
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
  EnsurePicker(header)
  picker:ClearAllPoints()
  picker:SetPoint("LEFT", button, "RIGHT", 4, 0)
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
