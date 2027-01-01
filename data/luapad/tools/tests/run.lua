--[[
 * Quick check outside of the game. Needs only LuaJIT
 * The editor works on the client, so the game is replaced by an imitation
 * The files in the gluatest folder are for the server. They are executed by
 * GLuaTest in the real game and also here with an imitation of it
 * Usage from the repository root folder:
 *   luajit data/luapad/tools/tests/run.lua [name]
 *   name > Run only the test files containing that name
]]
local sDir = arg[0]:gsub("\\", "/"):match("^(.*)/") or "."
local sRoot, nRoot = sDir:gsub("/?data/luapad/tools/tests$", "")
if(nRoot == 0) then sRoot = sDir.."/../../../.." elseif(sRoot == "") then sRoot = "." end
package.path = sDir.."/?.lua;"..package.path

local T = {Root = sRoot.."/", GMod = require("gmod")}
local nPass, nFail = 0, 0

function T.Read(sN) -- Read a repository file
  local f = assert(io.open(T.Root..sN, "rb"), "Missing "..sN)
  local s = f:read("*a"); f:close(); return (s:gsub("\r\n", "\n"))
end
-- Returns the translations and a list with the repeated keys
function T.Phrases(sL)
  local t, d = {}, {}
  for sR in T.Read("resource/localization/"..sL.."/luapad.properties"):gsub("^\239\187\191", ""):gmatch("[^\n]+") do
    local k, v = sR:match("^([^=#][^=]*)=(.*)$")
    if(k) then if(t[k]) then table.insert(d, k) end; t[k] = v end
  end; return t, d
end
function T.Load() -- Loads a new copy of the addon
  T.GMod.Reset((T.Phrases("en")))
  for _, sN in ipairs({"lua/autorun/luapad.lua", "lua/vgui/luapad_editor.lua"}) do
    assert(loadstring(T.Read(sN), "@"..sN))() end
  return luapad
end
-- Minimal version of the GLuaTest expectations which are being used
local function expect(v) local function Check(b, s, c) if(not b) then
    error("expected "..tostring(v).." to "..s.." "..tostring(c), 3) end end
  return {to = {
    equal         = function(c) Check(v == c, "equal", c) end,
    beGreaterThan = function(c) Check(v > c, "be greater than", c) end,
    beNil         = function() Check(v == nil, "be", nil) end,
    exist         = function() Check(v ~= nil, "exist", "") end
  }}
end
function T.Group(sN) -- Run a file in GLuaTest format
  local sP = "data/luapad/tools/tests/gluatest/"
  T.GMod.Reset(nil, T.Read)
  assert(loadstring(T.Read("lua/autorun/luapad.lua"), "@lua/autorun/luapad.lua"))()
  include = function(n) return assert(loadstring(T.Read(sP..n:match("[^/]*$")), "@"..n))() end
  local tG = include(sN..".lua")
  for _, tC in ipairs(tG.cases) do
    -- The same as GLuaTest, only the case itself can use `expect`
    setfenv(tC.func, setmetatable({expect = expect}, {__index = _G}))
    if(tG.beforeEach) then tG.beforeEach({}) end
    T.Test(tC.name, tC.func)
    if(tG.afterEach) then tG.afterEach({}) end
  end
end
function T.List(t) table.sort(t); return table.concat(t, ", ") end
function T.Equal(a, b, s) if(a ~= b) then
  error((s or "value")..": expected "..("%q"):format(tostring(b))..", got "..("%q"):format(tostring(a)), 2) end end
function T.True(v, s) if(not v) then error(s or "expected true", 2) end end
function T.Test(sN, fT)
  local bS, vE = xpcall(fT, function(e) return tostring(e) end)
  if(bS) then nPass = nPass + 1; print("  ok    "..sN)
  else nFail = nFail + 1; print("  FAIL  "..sN.."\n          "..vE) end
end

for _, sN in ipairs({"source", "language", "search", "window", "tabs", "edit", "syntax"}) do
  if(not arg[1] or sN:find(arg[1], 1, true)) then print(sN)
    local bS, vE = pcall(function() assert(loadfile(sDir.."/test_"..sN..".lua"))(T) end)
    if(not bS) then nFail = nFail + 1; print("  FAIL  "..tostring(vE)) end
  end
end
for _, sN in ipairs({"addon", "network", "syntax", "editor"}) do
  if(not arg[1] or sN:find(arg[1], 1, true)) then print(sN.." ( GLuaTest )")
    local bS, vE = pcall(T.Group, sN)
    if(not bS) then nFail = nFail + 1; print("  FAIL  "..tostring(vE)) end
  end
end
print(("\npassed %d, failed %d"):format(nPass, nFail))
os.exit((nFail == 0 and nPass > 0) and 0 or 1)
