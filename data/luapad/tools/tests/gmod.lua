--[[
 * Minimal Garry's Mod client for running the addon outside of the game
 * Only what the tested functions need is present. Panels are not drawn,
 * they only remember their position, size, text and visibility
]]
local M = {Keys = {}, Vars = {}, Panels = {}, Class = {}, Phrases = {}, Width = 1920, Height = 1080}
local function none() end
local function empty() return setmetatable({}, {__index = function() return none end}) end

---------------- TYPES ----------------
local function istype(s) return function(v) return type(v) == s end end
isbool, isnumber, isstring = istype("boolean"), istype("number"), istype("string")
istable, isfunction = istype("table"), istype("function")
function tobool(v) return not (v == nil or v == false or v == 0 or v == "0" or v == "false") end
function IsValid(v)
  if(type(v) ~= "table") then return false end
  if(v.__valid ~= nil) then return v.__valid end
  return (isfunction(v.IsValid) and v:IsValid() or false)
end
local tColor = {} -- Methods of every color
function tColor:Unpack() return self.r, self.g, self.b, self.a end
function tColor:SetUnpacked(r, g, b, a) self.r, self.g, self.b, self.a = r, g, b, a end
function Color(r, g, b, a) return setmetatable({r = r, g = g, b = b, a = a or 255}, {__index = tColor}) end
function IsColor(v) return (istable(v) and v.r ~= nil) end
color_white, color_black = Color(255, 255, 255), Color(0, 0, 0)

---------------- EXTENSIONS ----------------
function math.Clamp(x, a, b) return math.max(a, math.min(b, x)) end
function table.Empty(t) for k in pairs(t) do t[k] = nil end end
function table.IsEmpty(t) return next(t) == nil end
function table.GetKeys(t) local r = {}; for k in pairs(t) do table.insert(r, k) end; return r end
function table.ClearKeys(t) local r = {}; for _, v in pairs(t) do table.insert(r, v) end; return r end
function table.Copy(t) local r = {}; for k, v in pairs(t) do r[k] = (istable(v) and table.Copy(v) or v) end; return r end
function table.Pack(...) return {...}, select("#", ...) end
function string.Trim(s) return s:match("^%s*(.-)%s*$") end
function string.Implode(s, t) return table.concat(t, s) end
function string.GetPathFromFilename(s) return s:match("^(.*/)") or "" end
function string.GetFileFromFilename(s) return s:match("([^/]*)$") end
function string.Explode(p, s, b) local r, i = {}, 1
  while(true) do local iS, iE = s:find(p, i, not b)
    if(not iS) then table.insert(r, s:sub(i)); return r end
    table.insert(r, s:sub(i, iS - 1)); i = iE + 1 end end

---------------- ENUMERATORS ----------------
for i, k in ipairs({"KEY_LCONTROL", "KEY_RCONTROL", "KEY_LSHIFT", "KEY_RSHIFT", "KEY_LALT", "KEY_RALT",
  "KEY_A", "KEY_B", "KEY_C", "KEY_F", "KEY_G", "KEY_H", "KEY_I", "KEY_N", "KEY_O", "KEY_Q", "KEY_S", "KEY_T",
  "KEY_V", "KEY_X", "KEY_Y", "KEY_Z", "KEY_F1", "KEY_F2", "KEY_F3", "KEY_F4", "KEY_F5", "KEY_UP", "KEY_DOWN",
  "KEY_LEFT", "KEY_RIGHT", "KEY_HOME", "KEY_END", "KEY_PAGEUP", "KEY_PAGEDOWN", "KEY_ENTER", "KEY_BACKSPACE",
  "KEY_DELETE", "KEY_TAB", "KEY_BACKQUOTE"}) do _G[k] = i end
for i, k in ipairs({"STRING", "TABLE", "THREAD", "ENTITY", "VECTOR", "ANGLE", "PHYSOBJ", "SAVE", "RESTORE",
  "DAMAGEINFO", "EFFECTDATA", "MOVEDATA", "RECIPIENTFILTER", "USERCMD", "MATERIAL", "PANEL", "PARTICLE",
  "PARTICLEEMITTER", "TEXTURE", "CONVAR", "IMESH", "MATRIX", "SOUND", "PIXELVISHANDLE", "DLIGHT", "VIDEO", "FILE",
  "LOCOMOTION", "PATH", "NAVAREA", "SOUNDHANDLE", "NAVLADDER", "PARTICLESYSTEM", "PROJECTEDTEXTURE",
  "PHYSCOLLIDE", "SURFACEINFO", "COLOR"}) do _G["TYPE_"..k] = i end
FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_PRINTABLEONLY, FCVAR_REPLICATED = 128, 256, 1024, 8192
MOUSE_LEFT, MOUSE_RIGHT, TEXT_ALIGN_RIGHT = 107, 108, 2

---------------- LIBRARIES ----------------
bit = require("bit")
hook, net, timer, concommand, cvars, util = empty(), empty(), empty(), empty(), empty(), empty()
surface, draw, gui, chat, resource = empty(), empty(), empty(), empty(), empty()
surface.GetTextSize = function() return 8, 16 end -- Size of one font cell
file = {Find = function() return {}, {} end, Exists = function() return false end, IsDir = function() return false end}
game = {SinglePlayer = function() return true end}
system = {IsLinux = function() return true end, IsOSX = function() return false end, IsWindows = function() return false end}
language = {GetPhrase = function(s) return M.Phrases[s] or s end}
input = {IsKeyDown = function(n) return M.Keys[n] == true end, IsMouseDown = function() return false end}
include, AddCSLuaFile, RunConsoleCommand, SetClipboardText, MsgC = none, none, none, none, none
RealTime, CurTime = function() return 0 end, function() return 0 end
ScrW, ScrH = function() return M.Width end, function() return M.Height end

function CreateConVar(n, d, _, _, nL, nH) local o = {v = tostring(d)}; M.Vars[n] = o
  function o:GetString() return o.v end
  function o:GetFloat() return tonumber(o.v) or 0 end
  function o:GetInt() return math.floor(o:GetFloat()) end
  function o:GetBool() return o:GetFloat() ~= 0 end
  function o:GetName() return n end
  function o:GetMin() return nL end
  function o:GetMax() return nH end
  function o:SetString(s) o.v = tostring(s) end
  return o end
function GetConVar(n) return M.Vars[n] end
function CompileString(s, n, b) local f, e = loadstring(s, "@"..n) -- Returns the error when it is not thrown
  if(not f and b ~= false) then error(e, 2) end; return f or e end
function PrintTable() end
function FindMetaTable(s) return s == "Entity" and {GetPos = none} or nil end

---------------- PANELS ----------------
local P = {} -- Methods of every panel
function P:GetTable() return self end
function P:GetParent() return self.__parent end
function P:SetSize(w, h) self.__w, self.__h = w, h end
function P:GetSize() return self.__w or 0, self.__h or 0 end
function P:GetWide() return self.__w or 0 end
function P:GetTall() return self.__h or 0 end
function P:SetPos(x, y) self.__x, self.__y = x, y end
function P:GetPos() return self.__x or 0, self.__y or 0 end
function P:SetText(s) self.__text = tostring(s) end
function P:GetText() return self.__text or "" end
function P:SetVisible(b) self.__visible = b end
function P:IsVisible() return self.__visible end
function P:RequestFocus() M.Focus = self end
function P:SetConVar(n) assert(M.Vars[n], "Missing convar "..n); self.__convar = n end
function P:SetDeleteOnClose(b) self.__delete = b end
function P:Remove() self.__valid = false end
function P:Close() self:SetVisible(false)
  if(self.__delete ~= false) then self:Remove() end
  if(self.OnClose) then self:OnClose() end end
function P:AddSheet(s, p) local t = {Tab = vgui.Create("DTab", self), Panel = p, Name = s}
  function t.Tab:GetPanel() return p end
  if(not self.Items) then self.Items, self.tabScroller = {}, vgui.Create("DHorizontalScroller", self)
    self.tabScroller.Panels = {} end
  table.insert(self.Items, t); table.insert(self.tabScroller.Panels, t.Tab); return t end
function P:GetItems() return self.Items or {} end
function P:ScrollToChild(p) self.__scroll = p end
function P:SetActiveTab(p) self.__active = p end
function P:GetActiveTab() return self.__active end
-- Methods without an effect in the tests. Add a name here only when it really exists in the game
for s in ([[InvalidateLayout MakePopup Open SelectAllText SetAllowNonAsciiCharacters SetCursor SetDark SetFadeTime SetIcon
  SetMultiline SetNumeric SetScreenLock SetScroll SetTitle SetTooltip SetUp SizeToContents]]):gmatch("%S+") do P[s] = none end
function P:GetScroll() return 0 end

vgui = {}
function vgui.Register(n, t) M.Class[n] = t end
function vgui.Create(n, p)
  local tC = M.Class[n] or {}
  local o = setmetatable({__valid = true, __visible = true, __class = n, __parent = p},
    {__index = function(_, k) if(tC[k] ~= nil) then return tC[k] end; return P[k] end})
  table.insert(M.Panels, o); if(tC.Init) then o:Init() end; return o
end

function DermaMenu() -- The last opened menu is used by the tests
  M.Menu = vgui.Create("DMenu"); M.Menu.Options = {}
  function M.Menu:AddOption(s, f) local o = vgui.Create("DMenuOption", self)
    o:SetText(s); o.DoClick = f; o.SetImage = function(_, i) o.Image = i end
    table.insert(self.Options, o); return o end
  function M.Menu:AddSubMenu(s) local o, m = self:AddOption(s), vgui.Create("DMenu", self)
    m.Options, m.AddOption, m.AddSubMenu, o.Sub = {}, self.AddOption, self.AddSubMenu, m; return m, o end
  return M.Menu end

---------------- CONTROL ----------------
-- Libraries which are not present on the server
local tClient = {surface = surface, draw = draw, gui = gui, chat = chat, language = language, input = input, vgui = vgui,
  DermaMenu = DermaMenu, SetClipboardText = SetClipboardText, ScrW = ScrW, ScrH = ScrH}
--[[
 * Starts with a new game
 * tP > Translated phrases
 * fR > Reads a repository file. When present the game is a dedicated server
]]
function M.Reset(tP, fR)
  CLIENT, SERVER, luapad = (fR == nil), (fR ~= nil), nil
  for k, v in pairs(tClient) do if(CLIENT) then _G[k] = v else _G[k] = nil end end
  game.SinglePlayer, game.IsDedicated = function() return CLIENT end, function() return SERVER end
  file.Read = function(n, p) return fR and p == "LUA" and fR("lua/"..n) or nil end
  file.Time, file.Write, file.CreateDir = function() return 0 end, none, none
  local tH, tI, nI = {}, {}, 0
  function hook.Add(e, n, f) tH[e] = tH[e] or {}; tH[e][n] = f end
  function hook.GetTable() return tH end
  function util.AddNetworkString(s) nI = nI + 1; tI[s] = nI; return nI end
  function util.NetworkStringToID(s) return tI[s] or 0 end
  net.Receivers = {}
  function net.Receive(s, f) net.Receivers[s:lower()] = f end
  M.Keys, M.Vars, M.Panels, M.Class, M.Phrases, M.Focus = {}, {}, {}, {}, (tP or {}), nil
  CreateConVar("sv_allowcslua", 0)
end

return M
