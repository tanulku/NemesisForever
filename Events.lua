-- NemesisForever - Events
-- Game-event dispatcher plus an internal message bus so detection, scoring,
-- persistence and presentation never call each other's internals directly.

local ADDON, ns = ...

local lifecycle = CreateFrame("Frame")
local frame = CreateFrame("Frame")
local eventHandlers = {}
local busHandlers = {}
local enabled = false

local function SafeDispatch(list, ...)
  for i = 1, #list do
    local ok, err = pcall(list[i], ...)
    if not ok then geterrorhandler()(err) end
  end
end

local function IsArsenalLoaded()
  if _G.ArsenalForever ~= nil then return true end
  if C_AddOns and C_AddOns.IsAddOnLoaded then
    local ok, loaded = pcall(C_AddOns.IsAddOnLoaded, "ArsenalForever")
    if ok and loaded then return true end
  elseif IsAddOnLoaded then
    local ok, loaded = pcall(IsAddOnLoaded, "ArsenalForever")
    if ok and loaded then return true end
  end
  return false
end

local function RegisterGameEvent(event)
  local ok = pcall(frame.RegisterEvent, frame, event)
  if not ok then
    ns.unsupportedEvents = ns.unsupportedEvents or {}
    ns.unsupportedEvents[event] = true
    return false
  end
  return true
end

-- Registers a game event. Stored immediately; actually registered on the frame
-- only while Nemesis Forever is active. Unknown events (not present on this
-- client) are reported once in debug mode instead of raising an error.
function ns:On(event, fn)
  if not eventHandlers[event] then
    eventHandlers[event] = {}
    if enabled then
      if not RegisterGameEvent(event) then
        eventHandlers[event] = {}
      end
    end
  end
  table.insert(eventHandlers[event], fn)
  return true
end

frame:SetScript("OnEvent", function(_, event, ...)
  if ns.DebugTap and not (ns.Debug and ns.Debug.IsActive and ns.Debug:IsActive()) then
    ns.DebugTap(event, ...)
  end
  local list = eventHandlers[event]
  if list then SafeDispatch(list, ...) end
end)

function ns:Listen(msg, fn)
  busHandlers[msg] = busHandlers[msg] or {}
  table.insert(busHandlers[msg], fn)
end

function ns:Fire(msg, ...)
  local list = busHandlers[msg]
  if list then SafeDispatch(list, ...) end
end

-- Coalesces bursts of calls into one call after `delay` seconds.
local pending = {}
function ns:Throttle(key, delay, fn)
  if pending[key] then return end
  pending[key] = true
  C_Timer.After(delay, function()
    pending[key] = nil
    local ok, err = pcall(fn)
    if not ok then geterrorhandler()(err) end
  end)
end

function ns:SetEnabled(on)
  on = on and true or false
  if on == enabled then
    if ns.Debug then ns.Debug:SetActive(on and ns.settings and ns.settings.debug) end
    return
  end
  enabled = on
  if on then
    for ev in pairs(eventHandlers) do
      RegisterGameEvent(ev)
    end
    if ns.Debug then ns.Debug:SetActive(ns.settings and ns.settings.debug) end
    ns:Fire("ENABLED_CHANGED", true)
  else
    frame:UnregisterAllEvents()
    if ns.Debug then ns.Debug:SetActive(false) end
    if ns.Nameplates then ns.Nameplates:HideAll() end
    if ns.Alerts then ns.Alerts:HideAll() end
    ns:Fire("ENABLED_CHANGED", false)
  end
end

function ns:IsEnabled()
  return enabled
end

---------------------------------------------------------------------------
-- Lifecycle
---------------------------------------------------------------------------
lifecycle:RegisterEvent("ADDON_LOADED")
lifecycle:RegisterEvent("PLAYER_LOGIN")
lifecycle:SetScript("OnEvent", function(_, event, arg1)
  if event == "ADDON_LOADED" then
    if arg1 ~= ADDON then return end
    ns.DB:Init()
    ns:Fire("DB_READY")
  elseif event == "PLAYER_LOGIN" then
    ns.DB:InitCharacter()
    if ns.Theme then ns.Theme:Resolve() end
    ns.arsenalActive = IsArsenalLoaded()
    ns:Fire("LOGIN")
    if ns.arsenalActive then
      ns.Print("Arsenal Forever is already enabled and includes Nemesis Forever. Pausing Nemesis Forever tracking, alerts, and nameplate markers to avoid duplicates — you can safely disable standalone Nemesis Forever.")
      ns:SetEnabled(false)
    else
      ns:SetEnabled(true)
    end
  end
end)

ns:On("PLAYER_ENTERING_WORLD", function(isLogin, isReload)
  ns:Fire("ENTERING_WORLD", isLogin, isReload)
end)
