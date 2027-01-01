-- Syntax highlighting: the generated file, the shipped file and the colors in the editor
local T = ...
local fInit, tText = nil, {}
local function none() end
-- Runs a syntax file and returns its tokens and the arguments of its console message
local function Tokens(sC) local tL, tM = {_sG = {}}, nil
  function tL.SetConsole(...) tM = {...} end
  setfenv(assert(loadstring(sC)), {luapad = tL})(); return tL._sG, tM
end

concommand.Add = function(s, f) if(s == "luapad_syntax_reload") then fInit = f end end -- The command generates the file again
table.ClearKeys = table.ClearKeys or function(t) local r = {}; for _, v in pairs(t) do table.insert(r, v) end; return r end
T.Load(); concommand.Add = none
file.CreateDir, file.Read = none, none
file.Write = function(n, s) tText = {n, s} end
testMath = {IsValid = none}; testLib = {Run = none} -- The function and the library are also methods
local fMeta = FindMetaTable
function FindMetaTable(s) return s == "Entity" and {IsValid = none, GetPos = none, testLib = none} or nil end
fInit(nil, "luapad_syntax_reload"); FindMetaTable = fMeta

T.Test("Generated file keeps the functions which are also methods", function()
  T.Equal(tText[1], "luapad/settings/cl_syntax_globals.txt"); local tG = Tokens(tText[2])
  T.Equal(tG.IsValid, "f"); T.Equal(tG.GetPos, "m"); T.Equal(tG.print, "f"); T.Equal(tG.FCVAR_ARCHIVE, "e")
  T.Equal(tG.testLib and tG.testLib.Run, "f", "library"); T.Equal(tG.testMath.IsValid, "f", "function in a library")
end)
testMath, testLib = nil, nil
T.Test("Shipped file", function() local sC = T.Read("lua/luapad/syntax_globals.lua"); local tG, tM = Tokens(sC)
  T.Equal(tG.IsValid, "f"); T.Equal(tG.print, "f"); T.Equal(tG.GetPos, "m")
  T.Equal(tM[1], "Syntax imported: %s", "message"); T.Equal(tM[2], "COMS_CL"); T.Equal(tM[3], "[lua/luapad/syntax_globals.lua]")
  local tK, tD = {}, {} -- A method must not replace anything written above
  for k, v in sC:gmatch("\nluapad%._sG%[\"([^\"]+)\"%] = ([^\n]+)") do
    if(tK[k] and v == "\"m\"") then table.insert(tD, k) end; tK[k] = true end
  T.Equal(T.List(tD), "", "repeated")
end)
T.Test("Function and method with the same name have different colors", function()
  luapad._sG = {IsValid = "f", GetPos = "m", ents = {Create = "f"}}
  local pE = vgui.Create("DLuapadEditor")
  local function Color(sT, sN) pE:SetText(sT) -- Name of the color used for a word
    for _, v in ipairs(pE:SyntaxColorRowID(1)) do
      if(v[1]:find(sN, 1, true)) then
        for k, c in pairs(pE.Highlight) do if(c == v[2]) then return k end end
      end
    end
  end
  for k in pairs(pE.Highlight) do pE.Highlight[k] = {k} end -- Every color is unique
  T.Equal(Color("IsValid(a)", "IsValid"), "code.function"); T.Equal(Color("x = IsValid(a)", "IsValid"), "code.function")
  T.Equal(Color("a:IsValid()", "IsValid"), "code.metatable"); T.Equal(Color("a:GetPos()", "GetPos"), "code.metatable")
  T.Equal(Color("ents.Create(a)", "Create"), "code.function"); T.Equal(Color("ents.Create(a)", "ents"), "code.library")
  T.Equal(Color("a:unknownName()", "unknownName"), "code.none")
  T.Equal(Color("a : IsValid()", "IsValid"), "code.metatable", "spaces"); T.Equal(Color("a.GetPos(b)", "GetPos"), "code.function", "dot")
  T.Equal(Color("a..GetPos", "GetPos"), "code.metatable", "concatenation"); T.Equal(Color("a:b(1, IsValid(c))", "IsValid"), "code.function")
  T.Equal(Color("a: 5 IsValid(c)", "IsValid"), "code.function", "other token between")
  T.Equal(Color("a:ents", "ents"), "code.library"); T.Equal(Color("a:end", "end"), "code.construct")
  -- Use the operators of another language
  local sC, nI = T.Read("lua/vgui/luapad_editor.lua"):gsub("IDX = %b{}", 'IDX = {["->"] = "m"}')
  local sC, nO = sC:gsub('%["=="%] = true', '%0, ["->"] = true', 1); T.Equal(nI + nO, 2, "definitions")
  assert(loadstring(sC))(); pE = vgui.Create("DLuapadEditor")
  for k in pairs(pE.Highlight) do pE.Highlight[k] = {k} end
  T.Equal(Color("a->IsValid()", "IsValid"), "code.metatable"); T.Equal(Color("a:IsValid()", "IsValid"), "code.function")
end)
file.CreateDir, file.Read, file.Write = nil, nil, nil
