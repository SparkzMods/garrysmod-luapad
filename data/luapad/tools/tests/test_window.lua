-- The search window and its shortcuts
local T = ...
local M, pE = T.GMod, nil
local function Start(sT) -- Opens the addon with a single tab
  T.Load(); pE = vgui.Create("DLuapadEditor"); pE:SetText(sT)
  luapad.Frame = vgui.Create("DFrame"); luapad.Frame:SetSize(1440, 810); luapad.Frame:SetPos(240, 135)
  local pT = vgui.Create("DTab"); function pT:GetTextArea() return pE end
  luapad.PropertySheet = vgui.Create("DPropertySheet")
  function luapad.PropertySheet:GetTabSwitch() return pT end
  luapad.SetStatus = function(sK) M.Status = sK end
end
local function Press(nK, bC) -- Function keys and the letters have different events
  M.Keys[KEY_LCONTROL] = bC
  if(nK == KEY_F3) then pE:CustomOnKeyCodePressed(nK) else pE:CustomOnKeyCodeTyped(nK) end; M.Keys = {}
end
local function Click(sK) local sN = T.Phrases("en")["luapad.search."..sK]
  for _, p in ipairs(M.Panels) do
    if(p.__class == "DButton" and p:GetText() == sN) then p:DoClick(); return end end
  error("Missing button "..sN)
end
local function Info() return luapad.SearchFrame:GetStreamInfo() end

T.Test("Ctrl + F takes the selection", function()
  Start("foo bar\nFoo baz"); pE:SetCaret({1, 4}, {1, 1}); Press(KEY_F, true)
  T.True(IsValid(luapad.SearchFrame), "window"); T.Equal(Info().Find, "foo"); T.Equal(M.Focus:GetText(), "foo")
end)
T.Test("Selection on many rows keeps the previous text", function()
  luapad.OpenSearch("a\nb"); T.Equal(Info().Find, "foo")
end)
T.Test("Enter and Shift + Enter keep the focus", function() local pF = M.Focus
  pF:OnEnter(); T.Equal(pE.Caret[1], 2, "next"); T.True(M.Focus == pF, "focus")
  M.Keys[KEY_LSHIFT] = true; pF:OnEnter(); M.Keys = {}; T.Equal(pE.Caret[1], 1, "previous")
end)
T.Test("Ctrl + H uses the same window", function() local pF = luapad.SearchFrame
  Press(KEY_H, true); T.True(luapad.SearchFrame == pF)
end)
T.Test("Buttons", function() Info().Repl = "qux"
  Click("total"); T.Equal(M.Status, "luapad.search.count")
  Click("replace"); T.Equal(pE:GetText(), "qux bar\nFoo baz\n"); T.Equal(pE.Caret[1], 2)
  Click("replall"); T.Equal(pE:GetText(), "qux bar\nqux baz\n"); T.Equal(M.Status, "luapad.search.replaced")
  Click("next"); T.Equal(M.Status, "luapad.search.missing")
end)
T.Test("Options are read from the convars", function()
  pE:SetText("Foo foo"); pE:SetCaret({1, 1}); M.Vars["luapad_matchcase"]:SetString(1)
  Click("next"); T.Equal(pE:GetSelection(), "foo")
end)
T.Test("F3 works with closed window", function() local pF = luapad.SearchFrame
  pF:Close(); T.True(IsValid(pF), "deleted"); pE:SetText("x\nfoo"); Press(KEY_F3)
  T.Equal(pE.Caret[1], 2); T.Equal(pF:IsVisible(), false, "visible")
  pE:SetCaret({1, 1}); luapad.OpenSearch(); T.Equal(pF:IsVisible(), true, "visible"); T.Equal(Info().Repl, "qux")
end)
T.Test("Main frame hides the window without debug mode", function() local pF = luapad.SearchFrame
  luapad.debugmode = false; luapad.CloseSearch()
  T.True(luapad.SearchFrame == pF and IsValid(pF), "deleted"); T.Equal(pF:IsVisible(), false, "visible")
end)
T.Test("Main frame deletes the window in debug mode", function() local pF = luapad.SearchFrame
  luapad.debugmode = true; luapad.CloseSearch(); T.Equal(luapad.SearchFrame, nil); T.Equal(IsValid(pF), false)
  luapad.CloseSearch(); luapad.SearchCount(); luapad.SearchReplace(); luapad.SearchReplaceAll()
end)
T.Test("F3 without a window opens it", function()
  Press(KEY_F3); T.True(IsValid(luapad.SearchFrame)); T.Equal(Info().Find, "")
end)
T.Test("Controls do not overlap", function()
  for i, a in ipairs(M.Panels) do for j, b in ipairs(M.Panels) do
    if(i < j and a.__parent and a.__parent == b.__parent and a.__parent.__class == "DPanel" and a.__w and b.__w) then
      T.True(a.__x + a.__w <= b.__x or b.__x + b.__w <= a.__x or
             a.__y + a.__h <= b.__y or b.__y + b.__h <= a.__y, a:GetText().." and "..b:GetText()) end
  end end
end)
