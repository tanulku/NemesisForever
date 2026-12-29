-- NemesisForever - Settings window (/nemesis settings) + AddOns settings entry

local ADDON, ns = ...
local L = ns.L
local C = ns.Const
local UI, Theme = ns.UI, ns.Theme

local Settings_ = {}
ns.Settings = Settings_

local frame

local function Changed()
  ns:Fire("SETTINGS_CHANGED")
end

local CHECKS = {
  { key = "proximityAlerts", text = "Enable proximity alerts" },
  { key = "alertSound", text = "Play alert sound" },
  { key = "centerAlert", text = "Show center-screen alert" },
  { key = "nameplateMarkers", text = "Mark known enemies on nameplates" },
  { key = "trackRevenge", text = "Track revenge kills" },
  { key = "autoRecordHigh", text = "Auto-record likely killers" },
  { key = "includeUncertain", text = "Include uncertain killer attribution" },
  { key = "excludeBattlegrounds", text = "Exclude battlegrounds" },
  { key = "includeSpecialZones", text = "Include special PvP zones" },
  { key = "strongSoundBloodNemesis", text = "Stronger sound for pinned Blood Nemesis" },
  { key = "animations", text = "Animations" },
}

local TOOLTIPS = {
  autoRecordHigh = "When exactly one enemy player was targeting you as you died, record them automatically as your likely killer.",
  includeUncertain = "When only one possible killer is known but the evidence is weak, record them without asking.",
  includeSpecialZones = "Count deaths in free-for-all or special combat zones.",
}

local function Build()
  frame = CreateFrame("Frame", "NemesisForeverSettingsFrame", UIParent, "BackdropTemplate")
  frame:SetSize(620, 580)
  frame:SetPoint("CENTER", 0, 20)
  frame:SetFrameStrata("DIALOG")
  frame:SetToplevel(true)
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  UI.Window(frame):SetText("Nemesis Forever")
  tinsert(UISpecialFrames, "NemesisForeverSettingsFrame")

  UI.WindowClose(frame)
  local inset = frame.inset
  local header = UI.Section(frame)
  header:SetPoint("TOPLEFT", inset.side, -inset.top)
  header:SetPoint("TOPRIGHT", -inset.side, -inset.top)
  header:SetHeight(36)
  frame.controls = {}
  local function Track(c)
    frame.controls[#frame.controls + 1] = c
    return c
  end

  local s = ns.settings
  local title = UI.Text(header, 20, "LIGHT_TITLE", true)
  title:SetPoint("LEFT", 12, 0)
  title:SetText(L["Settings"])
  local mini = Track(UI.CheckBox(header, L["Minimap button"],
    function() return s.minimap end,
    function(v) s.minimap = v; Changed() end,
    "LIGHT_TEXT"))
  mini:SetPoint("RIGHT", header, "RIGHT", -114, 0)
  mini:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    local tip = ns.arsenalActive
      and L["The Nemesis Forever button on the minimap. Hidden, open via AddOn Compartment or Options > AddOns > Nemesis Forever."]
      or L["The Nemesis Forever button on the minimap. Hidden, open the ledger with /nemesis."]
    GameTooltip:SetText(tip, 1, 1, 1, 1, true)
    GameTooltip:Show()
  end)
  mini:SetScript("OnLeave", function() GameTooltip:Hide() end)

  local pausedNote = UI.Text(header, 11, "ACCENT", false, "LEFT")
  pausedNote:SetPoint("LEFT", title, "RIGHT", 12, 0)
  pausedNote:SetPoint("RIGHT", mini, "LEFT", -10, 0)
  pausedNote:SetWordWrap(false)
  pausedNote:SetText(L["Paused while Arsenal Forever is enabled"])
  pausedNote:Hide()
  frame.pausedNote = pausedNote

  local panel = UI.ParchmentPanel(frame)
  panel:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -6)
  panel:SetPoint("BOTTOMRIGHT", -inset.side, inset.bottom + 40)

  for i, def in ipairs(CHECKS) do
    local col = (i - 1) % 2
    local row = math.floor((i - 1) / 2)
    local cb = Track(UI.CheckBox(panel, L[def.text],
      function() return s[def.key] end,
      function(v) s[def.key] = v; Changed() end))
    cb:SetPoint("TOPLEFT", 12 + col * 286, -12 - row * 28)
    if TOOLTIPS[def.key] then
      cb:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L[TOOLTIPS[def.key]], 1, 1, 1, 1, true)
        GameTooltip:Show()
      end)
      cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
  end

  local y = -12 - math.ceil(#CHECKS / 2) * 28 - 10
  local div = UI.Divider(panel, "INK_MUTED", 0.4)
  div:SetPoint("TOPLEFT", 12, y)
  div:SetPoint("TOPRIGHT", -12, y)
  y = y - 12

  local cooldown = Track(UI.Stepper(panel, L["Alert cooldown"], 10, 600, 10,
    function() return s.alertCooldown end, function(v) s.alertCooldown = v; Changed() end, L["%d sec"]))
  cooldown:SetPoint("TOPLEFT", 12, y)
  local duration = Track(UI.Stepper(panel, L["Alert duration"], 2, 10, 1,
    function() return s.alertDuration end, function(v) s.alertDuration = v; Changed() end, L["%d sec"]))
  duration:SetPoint("TOPLEFT", 298, y)
  y = y - 30

  local scale = Track(UI.Stepper(panel, L["UI scale"], 0.7, 1.5, 0.05,
    function() return s.uiScale end, function(v) s.uiScale = v; Changed() end, "%.2f"))
  scale:SetPoint("TOPLEFT", 12, y)
  local history = Track(UI.Stepper(panel, L["History per enemy"], 10, 200, 10,
    function() return s.historyLimit end, function(v) s.historyLimit = v; Changed() end, "%d"))
  history:SetPoint("TOPLEFT", 298, y)
  y = y - 34

  local rankLabel = UI.Text(panel, 12, "INK")
  rankLabel:SetPoint("TOPLEFT", 12, y - 4)
  rankLabel:SetText(L["Minimum alert rank"])
  local rankOpts = {}
  for _, r in ipairs(C.RANKS) do rankOpts[#rankOpts + 1] = { value = r.key, text = L[r.label] } end
  local rank = Track(UI.Choice(panel, 150, rankOpts,
    function() return s.minAlertRank end, function(v) s.minAlertRank = v; Changed() end))
  rank:SetPoint("LEFT", rankLabel, "RIGHT", 10, 0)

  -- Notes block, centered in the free space below the controls and kept clear
  -- of the parchment's shaded edges.
  local TEXT_W = 540
  local area = CreateFrame("Frame", nil, panel)
  area:SetPoint("TOPLEFT", 0, y - 22)
  area:SetPoint("BOTTOMRIGHT", 0, 6)
  local holder = CreateFrame("Frame", nil, area)
  holder:SetWidth(TEXT_W)

  local note = UI.Text(holder, 11, "TEXT")
  note:SetWidth(TEXT_W)
  note:SetPoint("TOPLEFT")
  note:SetText(L["Alerts only fire for enemies the game itself shows you (nameplates, target). Nemesis Forever never estimates distance or position."])

  local tips = UI.Text(holder, 11, "TEXT")
  tips:SetWidth(TEXT_W)
  tips:SetPoint("TOPLEFT", note, "BOTTOMLEFT", 0, -12)
  tips:SetSpacing(3)
  tips:SetText(table.concat({
    L["Adding enemies manually:"],
    L["- Target an enemy-faction player, then right-click the minimap button to add them."],
    L["- Or use the Add Target button in the ledger, or type /nemesis target."],
    L["- No target? Type /nemesis add Name (or /nemesis add Grimjaw Bloodfang)."],
  }, "\n"))

  holder:SetHeight(note:GetStringHeight() + 12 + tips:GetStringHeight())
  holder:SetPoint("CENTER", area, "CENTER", 0, 0)

  local test = UI.Button(frame, L["Test Alert"], 110, 22, function() ns.Alerts:Test() end)
  test:SetPoint("BOTTOMLEFT", 16, 16)

  frame:SetScript("OnShow", function(self)
    self:SetScale(ns.settings.uiScale or 1)
    if self.pausedNote then self.pausedNote:SetShown(ns.arsenalActive and true or false) end
    for _, c in ipairs(self.controls) do c:Refresh() end
  end)
  frame:Hide()
end

function Settings_:Show()
  if not ns.char then return end
  if not frame then Build() end
  frame:Show()
end

function Settings_:Toggle()
  if frame and frame:IsShown() then frame:Hide() else self:Show() end
end

-- Native AddOns settings entry: a small page that opens the themed window.
local function RegisterBlizzardPanel()
  if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
  local canvas = CreateFrame("Frame")
  local title = canvas:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -16)
  title:SetText("Nemesis Forever")
  local desc = canvas:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
  desc:SetText(L["Remember the enemy players who kill you in world PvP."])
  local open = CreateFrame("Button", nil, canvas, "UIPanelButtonTemplate")
  open:SetSize(200, 24)
  open:SetPoint("TOPLEFT", desc, "BOTTOMLEFT", 0, -16)
  open:SetText(L["Open Nemesis Forever Settings"])
  open:SetScript("OnClick", function()
    if SettingsPanel and SettingsPanel:IsShown() and not InCombatLockdown() then HideUIPanel(SettingsPanel) end
    Settings_:Show()
  end)
  local ok, category = pcall(Settings.RegisterCanvasLayoutCategory, canvas, "Nemesis Forever")
  if ok and category then pcall(Settings.RegisterAddOnCategory, category) end
end

ns:Listen("LOGIN", function() pcall(RegisterBlizzardPanel) end)
ns:Listen("SETTINGS_CHANGED", function()
  if frame and frame:IsShown() then
    frame:SetScale(ns.settings.uiScale or 1)
    for _, c in ipairs(frame.controls) do c:Refresh() end
  end
  ns.Main:Refresh()
end)
