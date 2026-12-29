-- Nemesis Forever unit tests (pure Lua). From the NemesisForever root: lua tests/run.lua

local failed = 0
local function Test(name, fn)
  local ok, err = pcall(fn)
  print((ok and "ok   " or "FAIL ") .. name .. (ok and "" or ("\n     " .. tostring(err))))
  if not ok then failed = failed + 1 end
end

local function Eq(got, want, what)
  if got ~= want then error(string.format("%s: got %s, want %s", what, tostring(got), tostring(want)), 2) end
end

local function Load(file, ns)
  return assert(loadfile(file))("NemesisForever", ns)
end

local ns = {
  L = setmetatable({}, { __index = function(_, k) return k end }),
  Clamp = function(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
  end,
  Now = function() return 10000 end,
  CurrentZone = function() return "Stranglethorn Vale" end,
  settings = { historyLimit = 3 },
  char = { pvpDeaths = 0, enemies = {} },
  Fire = function() end,
}

Load("Constants.lua", ns)
Load("Rivalry/Rankings.lua", ns)
Load("Rivalry/EncounterHistory.lua", ns)
Load("Rivalry/HateMeter.lua", ns)

Test("Rankings AtLeast and ForScore match threshold definitions", function()
  Eq(ns.Rankings:ForScore(0).key, "STRANGER", "score 0")
  Eq(ns.Rankings:ForScore(45).key, "RIVAL", "score 45")
  Eq(ns.Rankings:ForScore(100).key, "BLOOD_NEMESIS", "score 100")
  Eq(ns.Rankings:AtLeast("NEMESIS", "RIVAL"), true, "NEMESIS >= RIVAL")
  Eq(ns.Rankings:AtLeast("ENEMY", "RIVAL"), false, "ENEMY < RIVAL")
end)

Test("HateMeter clamps score and computes repeat + same-zone bonuses", function()
  local rec = {
    deathsTo = 0,
    lastKilledPlayerAt = 0,
    autoHate = 0,
    manualHateAdjustment = 0,
    hateScore = 0,
    rank = "STRANGER",
  }
  Eq(ns.HateMeter:DeathDelta(rec, 10000, 1), ns.Const.HATE.FIRST_DEATH, "first death")
  rec.deathsTo = 2
  rec.lastKilledPlayerAt = 9500
  local expected = ns.Const.HATE.REPEAT_DEATH + ns.Const.HATE.QUICK_REPEAT_BONUS + ns.Const.HATE.SAME_ZONE_BONUS
  Eq(ns.HateMeter:DeathDelta(rec, 10000, 3), expected, "repeat + quick + same zone")
  ns.HateMeter:AddAuto(rec, 200)
  Eq(rec.hateScore, ns.Const.HATE.MAX, "clamped at max")
  Eq(rec.rank, "BLOOD_NEMESIS", "rank updated to BLOOD_NEMESIS")
end)

Test("EncounterHistory enforces settings.historyLimit cap", function()
  local rec = { history = {} }
  for i = 1, 5 do
    ns.History:Add(rec, ns.Const.HISTORY.KIND_SEEN, "Zone " .. i)
  end
  Eq(#rec.history, 3, "history capped at 3")
  Eq(rec.history[1].zone, "Zone 5", "newest entry first")
end)

if failed > 0 then
  print(failed .. " failed")
  os.exit(1)
end
print("all passed")
