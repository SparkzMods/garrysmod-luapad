-- Search and replace methods of the editor
local T = ...
T.Load()
local pE = vgui.Create("DLuapadEditor")
local function Replace(sT, sF, sR, tO) -- Replace everything in a new text
  pE:SetText(sT); local nC, sE = pE:ReplaceAllMatches(pE:GetSearchQuery(sF, tO), sR)
  return pE:GetText(), nC, sE
end
local function Select(iR, tM) pE:SetCaret({iR, tM[2] + 1}, {iR, tM[1]}) end
local function Check(sN, tC) -- Rows of text, find, replace, options and result
  T.Test(sN, function() for _, v in ipairs(tC) do
    T.Equal((Replace(v[1], v[2], v[3], v[4])), v[5].."\n", v[2].." in "..v[1]) end end)
end
local tP, tPC = {Patt = true}, {Patt = true, Case = true}

Check("Letter case", {
  {"Foo foo\nfoobar", "foo", "x", nil, "x x\nxbar"},
  {"Foo foo\nfoobar", "foo", "x", {Case = true}, "Foo x\nxbar"}})
Check("Letter case in cyrillic", {
  {"Здравей ЗДРАВЕЙ здравей", "здравей", "x", nil, "x x x"},
  {"Здравей здравей", "здравей", "x", {Case = true}, "Здравей x"},
  {"ЁЯРп ёярП", "ёярп", "x", nil, "x x"}})
Check("Whole word", {
  {"Foo foo\nfoobar foo_", "foo", "x", {Word = true}, "x x\nfoobar foo_"},
  {"кот котка", "кот", "x", {Word = true}, "x котка"}})
Check("Plain text has no special characters", {
  {"a.b axb", "a.b", "%1", nil, "%1 axb"}})
Check("Patterns with captures", {
  {"Local X = 5", "(%a+) = (%d+)", "%2 = %1 [%0] %%", tP, "Local 5 = X [X = 5] %"},
  {"x(A)y", "%((%u)%)", "%1", tPC, "xAy"}, {"f(a(b))", "%b()", "", tP, "f"}})
Check("Patterns with letter case", {
  {"Print ABC", "[a-c]+", "<%0>", tP, "Print <ABC>"}, {"aZ9 Zz", "%u", "_", tP, "__9 __"},
  {"aZ9", "%u", "_", tPC, "a_9"}, {"x]y", "[]]", "-", tP, "x-y"}})
Check("Pattern anchor is the row start", {{"foofoo\nfoo", "^foo", "x", tP, "xfoo\nx"}})
Check("Empty matches are skipped", {{"aaa", "a*", "-", tP, "-"}, {"bbb", "a*", "-", tP, "bbb"}})
Check("UTF-8 characters are not split", {{"жa", ".", "-", tP, "ж-"}})
Check("Delete the matches", {{"a\nb\nc", "b", "", nil, "a\n\nc"}, {"abc", "abc", "", nil, ""}})

T.Test("Wrong patterns do not change the text", function()
  for _, v in ipairs({{"[a", "x"}, {"b", "%3"}}) do
    local sT, nC, sE = Replace("abc\nabc", v[1], v[2], tP)
    T.Equal(sT, "abc\nabc\n"); T.Equal(nC, nil); T.True(sE, "error message"); T.Equal(#pE.Undo, 0, "undo")
  end
end)
T.Test("Replace all is one undo step and keeps the bookmarks", function()
  local sT = "one foo\nx\nfoo foo\nlast\n"
  pE:SetText(sT); pE:ToggleBookMark(3); pE:SetCaret({3, 8})
  T.Equal(pE:ReplaceAllMatches(pE:GetSearchQuery("foo"), "longer"), 3, "count")
  T.Equal(#pE.Undo, 1, "undo"); T.True(pE:IsBookMarkRow(3), "bookmark"); T.Equal(pE.Caret[1], 3, "caret row")
  pE:DoUndo(); T.Equal(pE:GetText(), sT); T.True(pE:IsBookMarkRow(3), "bookmark"); T.Equal(pE.Caret[2], 8, "caret")
  pE:DoRedo(); T.Equal(pE:GetText(), "one longer\nx\nlonger longer\nlast\n")
end)
T.Test("Replace only a selected match", function() local tQ = pE:GetSearchQuery("foo")
  pE:SetText("foo bar"); pE:SetCaret({1, 3}, {1, 1}); T.Equal(pE:ReplaceMatch(tQ, "x"), false)
  pE:SetCaret({1, 4}, {1, 1}); T.Equal(pE:ReplaceMatch(tQ, "x"), true); T.Equal(pE:GetText(), "x bar\n")
end)
T.Test("Wrap around finds the same match in both directions", function()
  pE:SetText("a\nfoo\nb"); Select(2, {1, 3})
  for _, bR in ipairs({false, true}) do
    T.Equal(pE:FindMatch(pE:GetSearchQuery("foo"), bR), nil, "no wrap")
    local iR, _, bW = pE:FindMatch(pE:GetSearchQuery("foo", {Wrap = true}), bR)
    T.Equal(iR, 2, "row"); T.Equal(bW, true, "wrap")
  end
end)
T.Test("Random texts", function() math.randomseed(7)
  local function Word(s, n) local t = {}
    for i = 1, n do local k = math.random(#s); t[i] = s:sub(k, k) end; return table.concat(t) end
  for i = 1, 2000 do local tR = {}
    for k = 1, math.random(5) do tR[k] = Word("abA _", math.random(0, 9)) end
    local sT, sF = table.concat(tR, "\n"), Word("ab", math.random(3)); pE:SetText(sT)
    local sE, nE = pE:GetText():gsub(sF, "Q") -- There are no special characters
    local tQ = pE:GetSearchQuery(sF, {Case = true})
    T.Equal(pE:CountMatches(tQ), nE, "count "..sF)
    for _, bR in ipairs({false, true}) do -- Walk through all the matches
      -- Going back may align overlapping matches in a different way
      if(not bR or not (sF..sF:sub(2)):find(sF, 2, true)) then
        local nC = 0; if(bR) then pE:SetCaret({pE:GetRownum(), 1}) else pE:SetCaret({1, 1}) end
        while(true) do local iR, tM = pE:FindMatch(tQ, bR); if(not iR) then break end
          Select(iR, tM); nC = nC + 1; T.Equal(pE:GetSelection(), sF, "selection") end
        T.Equal(nC, nE, (bR and "previous " or "next ")..sF)
      end
    end
    T.Equal(pE:ReplaceAllMatches(tQ, "Q"), nE, "replaced"); T.Equal(pE:GetText(), sE)
  end
end)
