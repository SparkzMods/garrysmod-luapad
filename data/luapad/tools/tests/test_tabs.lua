-- Choosing and sorting the tabs
local T = ...
local M, pS = T.GMod, nil
T.Load()
luapad.SetStatus = function(sK) M.Status = sK end
pS = vgui.Create("DPropertySheet"); luapad.PropertySheet = pS
function pS:GetTabSwitch(vT) return vT or self:GetActiveTab() end
local function Add(sN, sP, sT, sL) -- Name, path, text and label
  local pE = vgui.Create("DLuapadEditor"); pE:SetText(sT)
  local pT, tS = pS:AddSheet(sL or sN, pE).Tab, {Name = sN, Path = sP, Term = sL, Icon = "page"}
  function pT:GetTextArea() return pE end
  function pT:GetStreamInfo() return tS end
  function pT:GetContents() return pE:GetText() end
  return pT
end
local function Order() local t = {} -- Both lists of the sheet must have the same order
  for i, v in ipairs(pS:GetItems()) do t[i] = v.Tab:GetStreamInfo().Name
    T.True(pS.tabScroller.Panels[i] == v.Tab, "scroller order") end
  T.Equal(#pS.tabScroller.Panels, #pS:GetItems(), "scroller size"); return table.concat(t, " ")
end
local pB = Add("b.txt", "data/z/", "12345")
local pA = Add("A.lua", "data/y/", "1")
local pC = Add("c.lua", "data/x/", "123")
local pD = Add("d", "data/w/", "1234567", "Aa")
pS:SetActiveTab(pC)

for _, v in ipairs({
  {"name", "A.lua d b.txt c.lua", "c.lua b.txt d A.lua"}, -- The label of `d` is `Aa`
  {"path", "d c.lua A.lua b.txt", "b.txt A.lua c.lua d"},
  {"type", "d A.lua c.lua b.txt", "b.txt A.lua c.lua d"}, -- Same types are always arranged by name
  {"size", "A.lua c.lua b.txt d", "d b.txt c.lua A.lua"}}) do
  T.Test("Sort by "..v[1], function()
    luapad.SortTabs(v[1], false); T.Equal(Order(), v[2], "ascending")
    luapad.SortTabs(v[1], true); T.Equal(Order(), v[3], "descending")
    T.True(pS:GetActiveTab() == pC, "active tab"); T.True(pS.tabScroller.__scroll == pC, "scroll")
    T.Equal(M.Status, "luapad.tabs.sorted")
  end)
end
T.Test("Unknown sorting does nothing", function() local s = Order()
  luapad.SortTabs("nothing"); luapad.SortTabs(); luapad.SortTabs(1); T.Equal(Order(), s)
end)
T.Test("Sort menu", function()
  luapad.OpenSortMenu(); T.Equal(#M.Menu.Options, 8)
  M.Menu.Options[1]:DoClick(); T.Equal(Order(), "A.lua d b.txt c.lua")
  M.Menu.Options[8]:DoClick(); T.Equal(Order(), "d b.txt c.lua A.lua")
end)
T.Test("Tabs menu", function()
  luapad.OpenTabsMenu(); local t = M.Menu.Options
  T.Equal(#t, 4); T.Equal(t[1]:GetText(), "1: Aa"); T.Equal(t[2]:GetText(), "2: b.txt")
  T.Equal(t[3].Image, "icon16/tick.png", "active"); T.True(t[1].Image ~= t[3].Image, "not active")
  t[2]:DoClick(); T.True(pS:GetActiveTab() == pB); T.True(M.Focus ~= nil, "focus")
  pD:Remove(); t[1]:DoClick(); T.True(pS:GetActiveTab() == pB, "closed tab")
end)
