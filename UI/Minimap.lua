-- NemesisForever - Minimap button + AddOn compartment entry

local ADDON, ns = ...
local L = ns.L
local UI, Theme = ns.UI, ns.Theme

local MM = {}
ns.Minimap = MM

local button

local function UpdatePosition()
  local angle = math.rad(ns.settings.minimapAngle or 200)
  local radius = (Minimap:GetWidth() / 2) + 6
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

local function ShowTooltip(owner, anchor)
  GameTooltip:SetOwner(owner, anchor or "ANCHOR_LEFT")
  local accent = Theme:GetColor("ACCENT")
  GameTooltip:AddLine("Nemesis Forever", accent[1], accent[2], accent[3])
  if ns.arsenalActive then
    GameTooltip:AddLine(L["Paused while Arsenal Forever is enabled"], 0.95, 0.72, 0.35)
    GameTooltip:AddLine(" ")
  end
  local t = ns.Ledger:Totals()
  if t.top then
    local c = Theme:GetRankColor(t.top.rank)
    GameTooltip:AddDoubleLine(L["Top rival:"], string.format("%s  %d  %s", ns.DisplayName(t.top), t.top.hateScore,
      ns.Rankings:Label(t.top.rank)), 0.8, 0.8, 0.8, c[1], c[2], c[3])
  end
  GameTooltip:AddDoubleLine(L["Recorded enemies:"], t.enemies, 0.8, 0.8, 0.8, 1, 1, 1)
  GameTooltip:AddDoubleLine(L["Killed you / Revenge:"], t.deaths .. " / " .. t.revenge, 0.8, 0.8, 0.8, 1, 1, 1)
  GameTooltip:AddLine(" ")
  GameTooltip:AddLine(L["Left-click: open ledger"], 0.6, 0.6, 0.6)
  if ns.arsenalActive then
    GameTooltip:AddLine(L["Drag: move"], 0.6, 0.6, 0.6)
  else
    GameTooltip:AddLine(L["Right-click: add current target   Drag: move"], 0.6, 0.6, 0.6)
  end
  GameTooltip:Show()
end

local function DragOnUpdate()
  local mx, my = Minimap:GetCenter()
  local s = Minimap:GetEffectiveScale()
  if not (mx and my and s and s > 0) then return end
  local cx, cy = GetCursorPosition()
  ns.settings.minimapAngle = math.deg(math.atan2(cy / s - my, cx / s - mx))
  UpdatePosition()
end

local function Build()
  button = CreateFrame("Button", "NemesisForeverMinimapButton", Minimap)
  button:SetSize(31, 31)
  button:SetFrameStrata("MEDIUM")
  button:SetFrameLevel(8)
  button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  button:RegisterForDrag("LeftButton")
  button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

  local bg = button:CreateTexture(nil, "BACKGROUND")
  bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
  bg:SetSize(24, 24)
  bg:SetPoint("CENTER", 0, 1)
  bg:SetVertexColor(0.08, 0.06, 0.06, 1)

  local icon = button:CreateTexture(nil, "ARTWORK")
  local helmTex = Theme:GetTexture("HELMET")
  if not pcall(icon.SetTexture, icon, helmTex, "CLAMP", "CLAMP", "TRILINEAR") then
    icon:SetTexture(helmTex)
  end
  icon:SetSize(22, 22)
  icon:SetPoint("CENTER", 0, 1)

  -- At 50px the ring's centre lines up with the button's centre (LibDBIcon layout).
  local border = button:CreateTexture(nil, "OVERLAY")
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  border:SetSize(50, 50)
  border:SetPoint("TOPLEFT")
  UI.SetColor(border, "ACCENT", 1)

  button:SetScript("OnClick", function(_, btn)
    if btn == "RightButton" then
      if ns.arsenalActive then
        ns.Print(L["Paused while Arsenal Forever is enabled"])
        return
      end
      ns.Commands:AddTarget(false)
    else
      ns.Main:Toggle()
    end
  end)
  button:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", DragOnUpdate) end)
  button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
  button:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
  button:SetScript("OnEnter", function(self) ShowTooltip(self) end)
  button:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

function MM:Refresh()
  if not ns.settings.minimap then
    if button then button:Hide() end
    return
  end
  if not button then Build() end
  UpdatePosition()
  button:Show()
end

ns:Listen("LOGIN", function() MM:Refresh() end)
ns:Listen("SETTINGS_CHANGED", function() MM:Refresh() end)

-- AddOn compartment (declared in the .toc)
function NemesisForever_OnCompartmentClick(_, mouseButton)
  if mouseButton == "RightButton" then
    if ns.arsenalActive then
      ns.Print(L["Paused while Arsenal Forever is enabled"])
      return
    end
    ns.Commands:AddTarget(false)
  else
    ns.Main:Toggle()
  end
end

function NemesisForever_OnCompartmentEnter(_, menuButton)
  ShowTooltip(menuButton, "ANCHOR_LEFT")
end

function NemesisForever_OnCompartmentLeave()
  GameTooltip:Hide()
end
