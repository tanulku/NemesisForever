-- NemesisForever - Events
-- Game-event dispatcher plus an internal message bus so detection, scoring,
-- persistence and presentation never call each other's internals directly.

local ADDON, ns = ...

local frame = CreateFrame("Frame")
local eventHandlers = {}
local busHandlers = {}

local function SafeDispatch(list, ...)
  for i = 1, #list do
    local ok, err = pcall(list[i], ...)
    if not ok then geterrorhandler()(err) end
  end
end

-- Registers a game event. Unknown events (not present on this client) are
-- reported once in debug mode instead of raising an error.
function ns:On(event, fn)
  if not eventHandlers[event] then
    local ok = pcall(frame.RegisterEvent, frame, event)
    if not ok then
      ns.unsupportedEvents = ns.unsupportedEvents or {}
      ns.unsupportedEvents[event] = true
      return false
    end
    eventHandlers[event] = {}
  end
  table.insert(eventHandlers[event], fn)
  return true
end

frame:SetScript("OnEvent", function(_, event, ...)
  if ns.DebugTap then ns.DebugTap(event, ...) end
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

---------------------------------------------------------------------------
-- Lifecycle
---------------------------------------------------------------------------
ns:On("ADDON_LOADED", function(name)
  if name ~= ADDON then return end
  ns.DB:Init()
  ns:Fire("DB_READY")
end)

ns:On("PLAYER_LOGIN", function()
  ns.DB:InitCharacter()
  ns:Fire("LOGIN")
end)

ns:On("PLAYER_ENTERING_WORLD", function(isLogin, isReload)
  ns:Fire("ENTERING_WORLD", isLogin, isReload)
end)
