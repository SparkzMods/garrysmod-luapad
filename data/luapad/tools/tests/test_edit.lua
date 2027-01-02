-- Blanks, letter case, order and sorting of the lines
local T = ...
local M = T.GMod
T.Load()
local pE = vgui.Create("DLuapadEditor")
-- Runs a method on a new text and checks that it is a single undo step
local function Run(sT, tS, sM, ...) -- Text, selection or nil for none, method and arguments
  pE:SetText(sT); pE:SetTabSize(4); local sO = pE:GetText()
  if(tS) then pE:SetCaret({tS[3], tS[4]}, {tS[1], tS[2]}) end
  local tC = pE:CopyPosition(pE.Caret)
  pE[sM](pE, ...); local sN = pE:GetText()
  T.Equal(#pE.Undo, (sN ~= sO) and 1 or 0, "undo steps")
  if(sN ~= sO) then pE:DoUndo(); T.Equal(pE:GetText(), sO, "undo")
    T.Equal(pE.Caret[1].."|"..pE.Caret[2], tC[1].."|"..tC[2], "undo caret")
    pE:DoRedo(); T.Equal(pE:GetText(), sN, "redo") end
  return sN
end
local function Case(sM, t) T.Test("Case "..sM, function() for _, v in ipairs(t) do
  T.Equal(Run(v[1], {1, 1, 1, #v[1] + 1}, "ConvertCase", sM), v[2].."\n", v[1]) end end) end

T.Test("Trim", function() local s = " \ta b\t \n\n  c"
  T.Equal(Run(s, nil, "TrimSpaces"), " \ta b\n\n  c\n", "trailing")
  T.Equal(Run(s, nil, "TrimSpaces", true), "a b\t \n\nc\n", "leading")
  T.Equal(Run(s, nil, "TrimSpaces", false, true), "a b\n\nc\n", "both")
  T.Equal(Run("a \nb \nc ", {2, 1, 2, 2}, "TrimSpaces"), "a \nb\nc \n", "selected")
end)
T.Test("Trim keeps the caret on the same text", function()
  pE:SetText("  abc  "); pE:SetCaret({1, 5}, {1, 4}); pE:TrimSpaces(false, true)
  T.Equal(pE:GetSelection(), "b"); T.Equal(pE.Caret[2], 3)
end)
T.Test("EOL to space", function()
  T.Equal(Run("a\nb\nc", nil, "JoinLines"), "a b c\n")
  T.Equal(Run("a\nb\nc\nd", {2, 1, 3, 2}, "JoinLines"), "a\nb c\nd\n"); T.Equal(Run("a", nil, "JoinLines"), "a\n")
end)
T.Test("Tab to space", function()
  T.Equal(Run("\ta\tb", nil, "ConvertBlanks", false), "    a\tb\n"); T.Equal(Run("  \ta", nil, "ConvertBlanks", false), "    a\n")
  T.Equal(Run("\ta\tb", nil, "ConvertBlanks", false, true), "    a   b\n"); T.Equal(Run("жж\tb", nil, "ConvertBlanks", false, true), "жж  b\n")
end)
T.Test("Space to tab", function()
  T.Equal(Run("      a    b", nil, "ConvertBlanks", true), "\t  a    b\n")
  T.Equal(Run("    a   b c", nil, "ConvertBlanks", true, true), "\ta\tb c\n")
end)
T.Test("Tabs and spaces do not move the text", function() math.randomseed(5)
  for i = 1, 2000 do local t = {}
    for k = 1, math.random(12) do t[k] = ({" ", "\t", "a", "ж"})[math.random(4)] end
    local s, bT, bA = table.concat(t), (math.random(2) == 1), (math.random(2) == 1)
    pE:SetText(s); pE:SetTabSize(math.random(8)); local nV = pE:ColumnToVisual(1, #s + 1)
    pE:SetCaret({1, #s + 1}); pE:ConvertBlanks(bT, bA); local n = pE.Rows[1]
    T.Equal(pE:ColumnToVisual(1, #n + 1), nV, "width"); T.Equal(n:gsub("[ \t]", ""), (s:gsub("[ \t]", "")), "text")
    T.Equal(pE.Caret[2], #n + 1, "caret")
    if(not bT and bA) then T.Equal(n:find("\t"), nil, "tabs left") end
  end
end)

Case("upper", {{"aB1 жЯё", "AB1 ЖЯЁ"}}); Case("lower", {{"aB1 жЯЁ", "ab1 жяё"}})
Case("title", {{"hello wORLD don't", "Hello World Don't"}, {"здравей СВЯТ", "Здравей Свят"}})
Case("invert", {{"aB1 жЯ", "Ab1 Жя"}})
Case("camell", {{"my_var", "myVar"}, {"MyVar", "myVar"}, {"MY_LONG_VAR", "myLongVar"}, {"my-var", "myVar"}, {"HTMLParser", "htmlParser"},
  {"local my_var = _other_var + 5-x", "local myVar = _otherVar + 5-x"}})
Case("camelu", {{"my_var", "MyVar"}, {"myVar", "MyVar"}, {"моя_дума", "МояДума"}})
Case("snake", {{"MyVar", "my_var"}, {"myHTMLParser2", "my_html_parser2"}, {"my-var", "my_var"}, {"a - b --note", "a - b --note"}})
Case("kebab", {{"MyVar", "my-var"}, {"my_long_var", "my-long-var"}, {"_MyVar", "_my-var"}})
T.Test("Case random", function() local s = "Random text with letters"
  for i = 1, 20 do T.Equal(Run(s, {1, 1, 1, #s + 1}, "ConvertCase", "random"):lower(), s:lower().."\n") end
end)
T.Test("Case does not lose bytes in other encodings", function() local s = "\192\225\150_x\255 \152\145y"
  for _, k in ipairs({"title", "upper", "lower", "invert", "camell", "camelu", "snake", "kebab", "random"}) do
    local n = Run(s, {1, 1, 1, #s + 1}, "ConvertCase", k); T.Equal(#n:gsub("[_%-%s]", ""), #s:gsub("[_%-%s]", ""), k) end
end)
T.Test("Case keeps the selection", function()
  pE:SetText("x MyVar y"); pE:SetCaret({1, 3}, {1, 8}); T.Equal(pE:ConvertCase("snake"), true)
  T.Equal(pE:GetSelection(), "my_var"); T.Equal(pE.Caret[2], 3, "selected backwards")
  pE:SetCaret({1, 1}); T.Equal(pE:ConvertCase("upper"), false, "no selection"); T.Equal(pE:GetText(), "x my_var y\n")
end)

T.Test("Remove copies", function()
  T.Equal(Run("a\nb\na\nA\nb", nil, "RemoveLines"), "a\nb\nA\n")
  T.Equal(Run("a\na\na\nb", {2, 1, 3, 2}, "RemoveLines"), "a\na\nb\n", "selected")
end)
T.Test("Remove empty", function()
  T.Equal(Run("\na\n\n \nb\n\n", nil, "RemoveLines", true), "a\n \nb\n")
  T.Equal(Run("a\n\n\nb", {2, 1, 3, 1}, "RemoveLines", true), "a\n\nb\n", "selected")
  T.Equal(Run("\n\n", nil, "RemoveLines", true), "", "only empty")
end)
T.Test("Bookmarks follow the rows which are left", function()
  pE:SetText("a\n\nb\n\nc"); for _, i in ipairs({1, 2, 5}) do pE:ToggleBookMark(i) end; pE:RemoveLines(true)
  T.Equal(pE:GetText(), "a\nb\nc\n"); T.Equal(#pE.Book, 2, "count")
  T.True(pE:IsBookMarkRow(1) and pE:IsBookMarkRow(3) and not pE:IsBookMarkRow(2), "rows")
end)
T.Test("Reverse and random order", function()
  T.Equal(Run("a\nb\nc", nil, "OrderLines"), "c\nb\na\n"); T.Equal(Run("a\nb\nc\nd", {2, 1, 3, 2}, "OrderLines"), "a\nc\nb\nd\n")
  local u = {}; for i = 1, 300 do local t = Run("a\nb\nc", nil, "OrderLines", true):sub(1, -2); u[t] = true
    local r = string.Explode("\n", t); table.sort(r); T.Equal(table.concat(r), "abc") end
  T.Equal(#table.GetKeys(u), 6, "every order is possible")
end)
T.Test("Sort text", function() local s = "b\nB\na\nA"
  T.Equal(Run(s, nil, "SortLines", false, "text"), "A\nB\na\nb\n"); T.Equal(Run(s, nil, "SortLines", true, "text"), "b\na\nB\nA\n")
  T.Equal(Run(s, nil, "SortLines", false, "fold"), "A\na\nB\nb\n"); T.Equal(Run(s, nil, "SortLines", false), "A\na\nB\nb\n", "default")
end)
T.Test("Sort numbers", function() local s = "item 10\nitem 9.5\nnone\nx = -3\n0x10\n1e3\nfile-5"
  T.Equal(Run(s, nil, "SortLines", false, "number"), "x = -3\nfile-5\nitem 9.5\nitem 10\n0x10\n1e3\nnone\n")
  T.Equal(Run(s, nil, "SortLines", true, "number"), "1e3\n0x10\nitem 10\nitem 9.5\nfile-5\nx = -3\nnone\n")
  T.Equal(Run("2.9\n2.1\n1.5", nil, "SortLines", false, "number"), "1.5\n2.1\n2.9\n")
  T.Equal(Run("2.9\n2.1\n1.5", nil, "SortLines", false, "integer"), "1.5\n2.9\n2.1\n", "integers")
end)

local tEn = T.Phrases("en")
luapad.SetStatus = function(sK) M.Status = sK end
luapad.PropertySheet = vgui.Create("DPropertySheet"); local pT = vgui.Create("DTab")
function pT:GetTextArea() return pE end
function luapad.PropertySheet:GetTabSwitch() return pT end
for _, v in ipairs({{"OpenEditMenu", 6, 9}, {"OpenOrderMenu", 4, 4}}) do
  T.Test("Menu "..v[1], function()
    luapad[v[1]](); local t = M.Menu.Options; T.Equal(#t, 2, "groups")
    for i = 1, 2 do T.Equal(#t[i].Sub.Options, v[i + 1], t[i]:GetText())
      T.True(not t[i]:GetText():find("luapad.", 1, true), "missing phrase")
      for _, o in ipairs(t[i].Sub.Options) do
        T.True(not o:GetText():find("luapad.", 1, true), "missing phrase "..o:GetText())
        pE:SetText("b 2\n\na 1"); pE:SelectAll(); M.Status = nil; o:DoClick(); T.Equal(M.Status, nil, o:GetText())
      end
    end
  end)
end
T.Test("Every option has a help text", function() local m = {}
  for k in pairs(tEn) do if(k:find("^luapad%.menu%.edit%.%w+%.%w+$") and not tEn[k..".tip"]) then table.insert(m, k) end end
  T.Equal(T.List(m), "", "missing")
end)
T.Test("Shift and missing selection", function()
  luapad.OpenOrderMenu(); local oS = M.Menu.Options[2].Sub.Options[1]
  pE:SetText("b\nB\na"); oS:DoClick(); T.Equal(pE:GetText(), "B\na\nb\n")
  M.Keys[KEY_LSHIFT] = true; oS:DoClick(); M.Keys = {}; T.Equal(pE:GetText(), "a\nB\nb\n")
  luapad.OpenEditMenu(); pE:SetCaret({1, 1}); M.Menu.Options[2].Sub.Options[2]:DoClick()
  T.Equal(M.Status, "luapad.edit.select"); T.Equal(pE:GetText(), "a\nB\nb\n")
end)
T.Test("Every option does what its name says", function()
  local function Check(sM, iG, iO, sT, sN, sS) -- Menu, group, option, text and result without and with Shift
    for _, v in ipairs({{false, sN}, {true, sS or sN}}) do
      pE:SetText(sT); pE:SetTabSize(4); pE:SelectAll(); luapad[sM]()
      local oO = M.Menu.Options[iG].Sub.Options[iO]
      M.Keys[KEY_RSHIFT] = v[1]; oO:DoClick(); M.Keys = {}
      T.Equal(pE:GetText(), v[2].."\n", oO:GetText()..(v[1] and " with Shift" or ""))
    end
  end
  for i, s in ipairs({" a b", "a b ", "a b"}) do Check("OpenEditMenu", 1, i, " a b ", s) end
  Check("OpenEditMenu", 1, 4, "a\nb", "a b")
  Check("OpenEditMenu", 1, 5, "\ta\tb", "    a\tb", "    a   b"); Check("OpenEditMenu", 1, 6, "    a   b", "\ta   b", "\ta\tb")
  for i, s in ipairs({"My_Var Ab", "MY_VAR AB", "my_var ab", "MY_vAR aB", "myVar ab", "MyVar Ab", "my_var ab", "my-var ab"}) do
    Check("OpenEditMenu", 2, i, "my_Var Ab", s) end
  Check("OpenOrderMenu", 1, 1, "a\na\n\nb", "a\n\nb"); Check("OpenOrderMenu", 1, 2, "a\na\n\nb", "a\na\nb")
  Check("OpenOrderMenu", 1, 3, "a\nb\nc", "c\nb\na")
  Check("OpenOrderMenu", 2, 1, "b\nB\na", "B\na\nb", "a\nB\nb"); Check("OpenOrderMenu", 2, 2, "b\nB\na", "b\na\nB", "b\nB\na")
  Check("OpenOrderMenu", 2, 3, "10\n2.9\n2.1", "2.1\n2.9\n10", "2.9\n2.1\n10")
  Check("OpenOrderMenu", 2, 4, "2.1\n2.9\n10", "10\n2.9\n2.1", "10\n2.1\n2.9")
end)
