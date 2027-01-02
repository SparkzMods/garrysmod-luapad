--[[
 * Syntax highlighting generated from everything that is present in the game
 * Executed by GLuaTest and by data/luapad/tools/tests/run.lua
]]
local S = include("tests/luapad/sandbox.lua")

return {
  groupName = "Luapad syntax",
  cases = {
    { name = "Dedicated server does not generate a file",
      func = function() expect(#S.Syntax(true)).to.equal(0) end },
    { name = "Generated file has the functions, libraries and enumerators",
      func = function() local tW = S.Syntax(false)
        expect(#tW).to.equal(1); expect(tW[1][1]).to.equal("luapad/settings/sv_syntax_globals.txt")
        local tG = S.Tokens(tW[1][2], tW[1][1]) -- The file must be small enough to compile
        expect(tG.PrintTable).to.equal("f"); expect(tG.math.floor).to.equal("f"); expect(tG.string.find).to.equal("f")
        expect(tG.FCVAR_ARCHIVE).to.equal("e"); expect(tG.GetPos).to.equal("m"); expect(tG.package).to.beNil()
      end },
    { name = "Generated file is the same every time",
      func = function() local function Text() return (S.Syntax(false)[1][2]:gsub("%[%d+%-%d+%-%d+ %d+:%d+:%d+%]", "")) end
        expect(Text() == Text()).to.equal(true)
      end },
    { name = "File shipped with the addon is correct",
      func = function() local tG = S.Tokens(file.Read("luapad/syntax_globals.lua", "LUA"), "syntax_globals.lua", true)
        expect(tG.PrintTable).to.equal("f"); expect(tG.math.floor).to.equal("f")
      end }
  }
}
