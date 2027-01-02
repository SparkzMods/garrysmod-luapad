--[[
 * Text operations of the editor using the libraries of the game
 * Executed by GLuaTest and by data/luapad/tools/tests/run.lua
]]
local S = include("tests/luapad/sandbox.lua")
local function Select(pE) local nR = pE:GetRownum(); pE:SetCaret({nR, pE.Rows[nR]:len() + 1}, {1, 1}) end
local function Case(sT, sM) local pE = S.Editor(sT); Select(pE); pE:ConvertCase(sM); return pE:GetText() end
local function Run(sT, sM, ...) local pE = S.Editor(sT); pE[sM](pE, ...); return pE:GetText() end
local function Replace(sT, sF, sR, tO) local pE = S.Editor(sT)
  local nC = pE:ReplaceAllMatches(pE:GetSearchQuery(sF, tO), sR); return pE:GetText(), nC end

return {
  groupName = "Luapad editor",
  cases = {
    { name = "Letter case works for ASCII and cyrillic",
      func = function()
        expect(Case("aB1 жЯё", "upper")).to.equal("AB1 ЖЯЁ\n"); expect(Case("aB1 жЯЁ", "lower")).to.equal("ab1 жяё\n")
        expect(Case("hello СВЯТ", "title")).to.equal("Hello Свят\n"); expect(Case("aB жЯ", "invert")).to.equal("Ab Жя\n")
      end },
    { name = "Words are converted between the naming styles",
      func = function()
        expect(Case("MyVar HTMLParser", "snake")).to.equal("my_var html_parser\n"); expect(Case("my_var", "kebab")).to.equal("my-var\n")
        expect(Case("my_var", "camell")).to.equal("myVar\n"); expect(Case("my_var", "camelu")).to.equal("MyVar\n")
      end },
    { name = "Search ignores the letter case",
      func = function() local sT, nC = Replace("Foo foo ЗДРАВЕЙ", "foo", "x"); expect(sT).to.equal("x x ЗДРАВЕЙ\n"); expect(nC).to.equal(2)
        expect((Replace("Foo ЗДРАВЕЙ", "здравей", "x"))).to.equal("Foo x\n")
        expect((Replace("Foo foo", "foo", "x", {Case = true}))).to.equal("Foo x\n")
      end },
    { name = "Search uses patterns with captures",
      func = function() expect((Replace("X = 5", "(%a+) = (%d+)", "%2 = %1", {Patt = true}))).to.equal("5 = X\n")
        local _, nC = Replace("abc", "[a", "x", {Patt = true}); expect(nC).to.beNil()
      end },
    { name = "Spaces and tabs are trimmed and converted",
      func = function()
        expect(Run(" \ta \n b\t", "TrimSpaces", false, true)).to.equal("a\nb\n")
        expect(Run("\ta\tb", "ConvertBlanks", false, true)).to.equal("    a   b\n")
        expect(Run("    a   b", "ConvertBlanks", true, true)).to.equal("\ta\tb\n")
      end },
    { name = "Lines are sorted, reversed and removed",
      func = function()
        expect(Run("b\nB\na", "SortLines", false, "text")).to.equal("B\na\nb\n"); expect(Run("b\nB\na", "SortLines", false)).to.equal("a\nB\nb\n")
        expect(Run("x 10\nx 9.5\nnone\nx -3", "SortLines", false, "number")).to.equal("x -3\nx 9.5\nx 10\nnone\n")
        expect(Run("a\nb", "OrderLines")).to.equal("b\na\n"); expect(Run("a\na\n\nb", "RemoveLines")).to.equal("a\n\nb\n")
        expect(Run("a\n\nb", "RemoveLines", true)).to.equal("a\nb\n"); expect(Run("a\nb", "JoinLines")).to.equal("a b\n")
      end },
    { name = "Every change is undone at once",
      func = function() local pE = S.Editor("foo\nx\nfoo"); pE:ReplaceAllMatches(pE:GetSearchQuery("foo"), "bar")
        expect(pE:GetText()).to.equal("bar\nx\nbar\n"); expect(#pE.Undo).to.equal(1)
        pE:DoUndo(); expect(pE:GetText()).to.equal("foo\nx\nfoo\n"); pE:DoRedo(); expect(pE:GetText()).to.equal("bar\nx\nbar\n")
      end }
  }
}
