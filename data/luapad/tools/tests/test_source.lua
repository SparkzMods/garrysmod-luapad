-- Syntax and names which are used, but never defined
local T = ...
local bc = require("jit.bc")
-- Provided by the game. Add a name here only when it really exists there
local tKnow = {}
for s in ([[CLIENT SERVER GAMEMODE luapad CompileString DermaMenu FILL FindMetaTable LEFT LocalPlayer TOP derma player]]):gmatch("%S+") do tKnow[s] = true end
local function Globals(sN) -- Returns the global names being read and written
  local fN = assert(loadstring(T.Read(sN), "@"..sN)); local tR, tW, tO = {}, {}, {}
  bc.dump(fN, {write = function(_, ...) for _, s in ipairs({...}) do table.insert(tO, s) end end,
    flush = function() end, close = function() end}, true)
  for sL in table.concat(tO):gmatch("[^\n]+") do
    local sO, sG = sL:match("%s(G[GS]ET)%s.-;%s\"([%w_]+)\"")
    if(sO == "GGET") then tR[sG] = true elseif(sO == "GSET") then tW[sG] = true end
  end; return tR, tW
end
for _, sN in ipairs({"lua/autorun/luapad.lua", "lua/vgui/luapad_editor.lua"}) do
  T.Test(sN, function() local tR, tW = Globals(sN); local tB = {}
    for sG in pairs(tR) do
      if(not (tW[sG] or tKnow[sG] or _G[sG] ~= nil)) then table.insert(tB, sG) end
    end; T.Equal(T.List(tB), "", "undefined")
  end)
end
T.Test("lua/luapad/syntax_globals.lua", function()
  assert(loadstring(T.Read("lua/luapad/syntax_globals.lua"), "@syntax_globals.lua")) end)
