-- NemesisForever - Main ledger window (/nemesis)

local ADDON, ns = ...
local L = ns.L
local UI, Theme = ns.UI, ns.Theme

local Main = {}
ns.Main = Main

local frame
local state = { search = "", sort = "RECENT", sortDir = "DESC", filter = "ALL" }

local function DefaultSortDir(sortKey)
  if sortKey == "NAME" or sortKey == "CLASS" then return "ASC" end
  return "DESC"
end

local SORTS = {
  { value = "RECENT", text = L["Most recent"] },
  { value = "HATE", text = L["Hate"] },
  { value = "DEATHS", text = L["Deaths"] },
  { value = "REVENGE", text = L["Revenge kills"] },
  { value = "SEEN", text = L["Last seen"] },
  { value = "NAME", text = L["Name"] },
  { value = "CLASS", text = L["Class"] },
  { value = "LEVEL", text = L["Level"] },
}

-- Latest thing that happened with this enemy (added, seen, killed you, revenge).
local function LastActivity(rec)
  return math.max(rec.lastSeenAt or 0, rec.lastKilledPlayerAt or 0, rec.lastRevengeAt or 0, rec.firstEncounter or 0)
end

-- Numeric sort keys, highest first. NAME and CLASS sort alphabetically instead.
local SORT_VALUE = {
  RECENT = LastActivity,
  HATE = function(r) return r.hateScore or 0 end,
  DEATHS = function(r) return r.deathsTo or 0 end,
  REVENGE = function(r) return r.revengeKills or 0 end,
  SEEN = function(r) return r.lastSeenAt or 0 end,
  LEVEL = function(r) return r.level or 0 end,
}

local function ClassSortKey(rec)
  local c = ns.ClassName(rec.class)
  return c and c:lower() or nil
end

local derivedCache = {}
local cachedFilterOpts, filterOptsDirty = nil, true
local lastSortKey, lastSortDir, lastFilterKey

local function GetDerived(rec)
  local d = derivedCache[rec]
  if not d then
    local nameLow = ns.DisplayName(rec):lower()
    local notes = rec.notes
    d = {
      nameLow = nameLow,
      hay = (notes and notes ~= "") and (nameLow .. " " .. notes:lower()) or nameLow,
    }
    derivedCache[rec] = d
  end
  return d
end

local function InvalidateDerived()
  wipe(derivedCache)
  filterOptsDirty = true
  cachedFilterOpts = nil
end

local function FilterOptions()
  if cachedFilterOpts and not filterOptsDirty then
    return cachedFilterOpts
  end
  local opts = {
    { value = "ALL", text = L["All"] },
    { value = "NEMESIS", text = L["Nemesis+"] },
    { value = "PINNED", text = L["Pinned"] },
    { value = "ZONE", text = L["Seen in this zone"] },
  }
  local classes = {}
  for _, rec in pairs(ns.Ledger:Enemies()) do
    if rec.class then classes[rec.class] = true end
  end
  local sorted = {}
  for cls in pairs(classes) do sorted[#sorted + 1] = cls end
  table.sort(sorted)
  for _, cls in ipairs(sorted) do
    opts[#opts + 1] = { value = "CLASS:" .. cls, text = ns.ClassName(cls) }
  end
  cachedFilterOpts = opts
  filterOptsDirty = false
  return opts
end

local function Passes(rec, zone)
  local q = state.search
  if q ~= "" then
    if not GetDerived(rec).hay:find(q, 1, true) then return false end
  end
  local f = state.filter
  if f == "NEMESIS" then return ns.Rankings:AtLeast(rec.rank, "NEMESIS") end
  if f == "PINNED" then return rec.pinned end
  if f == "ZONE" then return rec.lastSeenZone == zone or rec.lastDeathZone == zone end
  local cls = f:match("^CLASS:(.+)$")
  if cls then return rec.class == cls end
  return true
end

local function Sorted()
  local zone = ns.CurrentZone()
  local value = SORT_VALUE[state.sort]
  local byClass = state.sort == "CLASS"
  local asc = state.sortDir == "ASC"
  local isLevel = state.sort == "LEVEL"
  local isName = state.sort == "NAME"
  local decorated = {}
  for _, rec in pairs(ns.Ledger:Enemies()) do
    if Passes(rec, zone) then
      decorated[#decorated + 1] = {
        rec = rec,
        pinned = rec.pinned and true or false,
        val = value and value(rec) or nil,
        cls = byClass and ClassSortKey(rec) or nil,
        hate = rec.hateScore or 0,
        nameLow = GetDerived(rec).nameLow,
        key = rec.key,
      }
    end
  end
  table.sort(decorated, function(a, b)
    if a.pinned ~= b.pinned then return a.pinned end
    if value then
      if a.val ~= b.val then
        if isLevel then
          if a.val <= 0 then return false end
          if b.val <= 0 then return true end
        end
        if asc then return a.val < b.val else return a.val > b.val end
      end
      if a.hate ~= b.hate then return a.hate > b.hate end
    elseif byClass then
      if a.cls ~= b.cls then
        if not a.cls then return false end
        if not b.cls then return true end
        if asc then return a.cls < b.cls else return a.cls > b.cls end
      end
      if a.hate ~= b.hate then return a.hate > b.hate end
    end
    if a.nameLow ~= b.nameLow then
      if isName and not asc then return a.nameLow > b.nameLow end
      return a.nameLow < b.nameLow
    end
    return a.key < b.key
  end)
  local out = {}
  for i = 1, #decorated do out[i] = decorated[i].rec end
  return out
end

local function Build()
  frame = CreateFrame("Frame", "NemesisForeverMainFrame", UIParent, "BackdropTemplate")
  frame:SetSize(730, 620)
  frame:SetPoint("CENTER")
  frame:SetFrameStrata("HIGH")
  frame:SetToplevel(true)
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  UI.Window(frame):SetText("Nemesis Forever")
  UI.WindowClose(frame)
  tinsert(UISpecialFrames, "NemesisForeverMainFrame")
  local inset = frame.inset

  -- Header: dark crimson band
  local header = UI.Section(frame)
  header:SetPoint("TOPLEFT", inset.side, -inset.top)
  header:SetPoint("TOPRIGHT", -inset.side, -inset.top)
  header:SetHeight(64)
  header:SetClipsChildren(true)

  local icon = header:CreateTexture(nil, "OVERLAY")
  local embTex = Theme:GetTexture("EMBLEM")
  if not pcall(icon.SetTexture, icon, embTex, "CLAMP", "CLAMP", "TRILINEAR") then
    icon:SetTexture(embTex)
  end
  icon:SetSize(44, 44)
  icon:SetPoint("LEFT", 10, 0)

  local title = UI.Text(header, 24, "LIGHT_TITLE", true)
  title:SetPoint("TOPLEFT", icon, "TOPRIGHT", 10, -2)
  title:SetText(Theme:GetTitle())

  local mini = UI.CheckBox(header, L["Minimap button"],
    function() return ns.settings.minimap end,
    function(v) ns.settings.minimap = v; ns:Fire("SETTINGS_CHANGED") end,
    "LIGHT_TEXT")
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
  frame.minimapCheck = mini

  local subtitle = UI.Text(header, 11, "LIGHT_MUTED")
  subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -3)
  subtitle:SetPoint("RIGHT", mini, "LEFT", -12, 0)
  subtitle:SetWordWrap(false)
  subtitle:SetText(L["Your enemies remember you. You remember them."])
  frame.subtitle = subtitle

  local accent = UI.Divider(frame, "RULE_DARK", 0.9)
  accent:SetPoint("TOPLEFT", header, "BOTTOMLEFT")
  accent:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT")
  accent:SetHeight(2)

  -- Toolbar (on the dark window body)
  local searchLabel = UI.Text(frame, 12, "LIGHT_TEXT")
  searchLabel:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 6, -16)
  searchLabel:SetText(L["Search:"])
  local search = UI.EditBox(frame, 170, 22, 40)
  search:SetPoint("LEFT", searchLabel, "RIGHT", 10, 0)
  search:SetScript("OnTextChanged", function(self)
    state.search = ns.Trim(self:GetText()):lower()
    ns:Throttle("main-refresh", 0.2, function() Main:Refresh() end)
  end)
  search:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)

  local sortLabel = UI.Text(frame, 12, "LIGHT_TEXT")
  sortLabel:SetPoint("LEFT", search, "RIGHT", 14, 0)
  sortLabel:SetText(L["Sort:"])
  local sort = UI.Choice(frame, 120, SORTS, function() return state.sort end, function(v)
    state.sort = v
    state.sortDir = DefaultSortDir(v)
    Main:Refresh()
  end)
  sort:SetPoint("LEFT", sortLabel, "RIGHT", 6, 0)
  frame.sortButton = sort

  local filterLabel = UI.Text(frame, 12, "LIGHT_TEXT")
  filterLabel:SetPoint("LEFT", sort, "RIGHT", 14, 0)
  filterLabel:SetText(L["Show:"])
  local filter = UI.Choice(frame, 140, FilterOptions, function() return state.filter end, function(v)
    state.filter = v
    Main:Refresh()
  end)
  filter:SetPoint("LEFT", filterLabel, "RIGHT", 6, 0)
  frame.filterButton = filter

  -- Footer: dark section with totals and actions
  local footerBand = UI.Section(frame)
  footerBand:SetPoint("BOTTOMLEFT", inset.side, inset.bottom)
  footerBand:SetPoint("BOTTOMRIGHT", -inset.side, inset.bottom)
  footerBand:SetHeight(36)

  local footer = UI.Text(footerBand, 12, "LIGHT_TEXT")
  footer:SetPoint("LEFT", 12, 0)
  frame.footer = footer

  local settingsBtn = UI.Button(footerBand, L["Settings"], 96, 22, function() ns.Settings:Toggle() end)
  settingsBtn:SetPoint("RIGHT", -8, 0)
  local addBtn = UI.Button(footerBand, L["Add Target"], 96, 22, function() ns.Commands:AddTarget() end)
  addBtn:SetPoint("RIGHT", settingsBtn, "LEFT", -6, 0)
  addBtn.tooltip = L["Add your current target (an enemy-faction player) to the ledger."]

  -- Body: two parchment pages, list and details
  local list = UI.EnemyList(frame)
  list:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -48)
  list:SetPoint("BOTTOMLEFT", footerBand, "TOPLEFT", 0, 6)
  list:SetWidth(356)
  list.onSelect = function(rec) Main:Select(rec.key) end
  list.onSort = function(sortKey)
    if state.sort == sortKey then
      state.sortDir = (state.sortDir == "ASC") and "DESC" or "ASC"
    else
      state.sort = sortKey
      state.sortDir = DefaultSortDir(sortKey)
    end
    Main:Refresh()
  end
  frame.list = list

  local details = UI.EnemyDetails(frame)
  details:SetPoint("TOPLEFT", list, "TOPRIGHT", 6, 0)
  details:SetPoint("BOTTOMRIGHT", footerBand, "TOPRIGHT", 0, 6)
  frame.details = details

  frame:SetScript("OnShow", function()
    if frame.subtitle then
      if ns.arsenalActive then
        frame.subtitle:SetText(L["Paused while Arsenal Forever is enabled — viewing saved ledger only."])
        UI.SetColor(frame.subtitle, "ACCENT")
      else
        frame.subtitle:SetText(L["Your enemies remember you. You remember them."])
        UI.SetColor(frame.subtitle, "LIGHT_MUTED")
      end
    end
    Main:Refresh()
  end)
  frame:Hide()
end

function Main:Select(key)
  self.selected = key
  if frame then
    frame.list:SetSelected(key)
    frame.details:SetRecord(ns.Ledger:Get(key))
  end
end

function Main:Refresh()
  if not frame or not frame:IsShown() then return end
  frame:SetScale(ns.settings.uiScale or 1)
  local data = Sorted()
  if self.selected and not ns.Ledger:Get(self.selected) then self.selected = nil end
  if not self.selected and data[1] then self.selected = data[1].key end
  frame.list:SetData(data)
  frame.list:SetSelected(self.selected)
  frame.list:SetSort(state.sort, state.sortDir)
  frame.details:SetRecord(ns.Ledger:Get(self.selected))
  if lastSortKey ~= state.sort or lastSortDir ~= state.sortDir then
    lastSortKey, lastSortDir = state.sort, state.sortDir
    frame.sortButton:Refresh(false)
  end
  if lastFilterKey ~= state.filter or filterOptsDirty then
    local needRebuild = filterOptsDirty
    lastFilterKey = state.filter
    frame.filterButton:Refresh(needRebuild)
  end
  if frame.minimapCheck then frame.minimapCheck:Refresh() end

  local t = ns.Ledger:Totals()
  frame.footer:SetText(string.format(L["Killed you: %d     Revenge kills: %d     Enemies: %d"],
    t.deaths, t.revenge, t.enemies))
end

function Main:Show(key)
  if not ns.char then return end
  if not frame then Build() end
  if key then self.selected = key end
  frame:Show()
  self:Refresh()
end

function Main:Hide()
  if frame then frame:Hide() end
end

function Main:Toggle()
  if frame and frame:IsShown() then self:Hide() else self:Show() end
end

ns:Listen("LEDGER_CHANGED", function()
  InvalidateDerived()
  if frame and frame:IsShown() then
    ns:Throttle("main-refresh", ns.Const.UI_REFRESH_THROTTLE, function() Main:Refresh() end)
  end
end)
