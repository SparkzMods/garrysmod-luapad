--[[
 * Functions shared by the other tests
 * This is not a test file. GLuaTest ignores files without cases
]]
local S = {}
local function none() end

-- Runs a function while some library functions are replaced. They are always restored
function S.Mock(tM, fR) -- Every row is {library, function name, replacement}
  local tO = {}
  for iD, v in ipairs(tM) do tO[iD] = rawget(v[1], v[2]); v[1][v[2]] = v[3] end
  local bS, vE = pcall(fR)
  for iD = #tM, 1, -1 do tM[iD][1][tM[iD][2]] = tO[iD] end
  if(not bS) then error(vE, 0) end; return vE
end
function S.Player(bA) -- Imitation of a player. Super admin when requested
  return {IsValid = function() return true end, IsPlayer = function() return true end, Nick = function() return "Tester" end,
    IsAdmin = function() return bA end, IsSuperAdmin = function() return bA end}
end
--[[
 * Sends a message to the server as a player. Nothing leaves the server
 * Returns: Messages sent back {Name, To, values...}, console commands, count of the values being read
]]
function S.Send(sN, oP, ...)
  local tI, tO, tC, nR = {...}, {}, {}, 0
  local function Read() nR = nR + 1; return tI[nR] end
  local function Write(v) table.insert(tO[#tO], v) end
  local function Start(s) table.insert(tO, {Name = s}) end
  local tM = {{_G, "MsgC", none}, {_G, "RunConsoleCommand", function(...) table.insert(tC, {...}) end},
    {game, "SinglePlayer", function() return false end}, {net, "Start", Start},
    {net, "Send", function(p) tO[#tO].To = p end}, {net, "Broadcast", function() tO[#tO].To = "all" end}}
  for _, s in ipairs({"String", "UInt", "Bool"}) do
    table.insert(tM, {net, "Read"..s, Read}); table.insert(tM, {net, "Write"..s, Write}) end
  S.Mock(tM, function() net.Receivers[sN:lower()](0, oP) end)
  return tO, tC, nR
end
function S.Hook() -- Generates the syntax file when the game is started
  return (hook.GetTable().InitPostEntity or {})["luapad.SyntaxLoad"]
end
function S.Syntax(bD) -- Returns everything being written to the disk as {name, text}
  local tW, fH = {}, S.Hook()
  S.Mock({{_G, "MsgC", none}, {game, "IsDedicated", function() return bD end}, {file, "CreateDir", none},
    {file, "Write", function(n, s) table.insert(tW, {n, s}) end}}, function() fH(nil, "test") end)
  return tW
end
-- Runs a syntax file and returns its tokens. The environment is limited like the one used by
-- the client for the generated file. The shipped file is included there, so it has more functions
function S.Tokens(sC, sN, bS)
  local fC = CompileString(sC, sN, false)
  if(not isfunction(fC)) then error(tostring(fC), 0) end
  local tL = {_sG = {}, SetConsole = none, SetStatus = (bS and none or nil)}; setfenv(fC, {luapad = tL}); fC(); return tL._sG
end
--[[
 * Creates an editor. Its file is used only by the client, so it is loaded
 * here in a separate environment with an imitation of the client libraries
 * The other libraries are the real ones from the game
]]
function S.Editor(sT)
  if(not S.Class) then
    local function empty() return setmetatable({}, {__index = function() return none end}) end
    local tE = {CLIENT = true, SERVER = false, surface = empty(), input = empty(), language = {GetPhrase = function(s) return s end}}
    tE.surface.GetTextSize = function() return 8, 16 end -- Size of one font cell
    tE.vgui = {Register = function(_, t) S.Class = t end, Create = empty}
    local fC = CompileString(file.Read("vgui/luapad_editor.lua", "LUA"), "luapad_editor.lua", false)
    if(not isfunction(fC)) then error(tostring(fC), 0) end
    setfenv(fC, setmetatable(tE, {__index = _G})); fC()
  end
  local tP = {GetTable = function(self) return self end, SetCursor = none, InvalidateLayout = none}
  local pE = setmetatable({}, {__index = function(_, k) local v = S.Class[k]; if(v == nil) then v = tP[k] end; return v end})
  pE:Init(); pE:SetText(sT or ""); return pE
end
return S
