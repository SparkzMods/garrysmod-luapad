--[[
 * Access rights and messages received by the server
 * Executed by GLuaTest and by data/luapad/tools/tests/run.lua
]]
local S = include("tests/luapad/sandbox.lua")
local sCode = "luapadTestRun = (luapadTestRun or 0) + 1"

return {
  groupName = "Luapad network",
  beforeEach = function() luapadTestRun = nil end,
  afterEach = function() luapadTestRun = nil end,
  cases = {
    { name = "Super admin runs code on the server",
      func = function() local oP = S.Player(true); local tO = S.Send("luapad.Upload", oP, sCode, "a.lua", false)
        expect(luapadTestRun).to.equal(1); expect(#tO).to.equal(1)
        expect(tO[1].Name).to.equal("luapad.StatusCallback"); expect(tO[1].To == oP).to.equal(true)
        expect(tO[1][1]).to.equal("luapad.execute.ok"); expect(tO[1][4]).to.equal("a.lua")
      end },
    { name = "Regular player can not run code",
      func = function() local tO, _, nR = S.Send("luapad.Upload", S.Player(false), sCode, "a.lua", false)
        expect(luapadTestRun).to.beNil(); expect(nR).to.equal(0) -- The code is not even received
        expect(tO[1].Name).to.equal("luapad.ChatText"); expect(tO[1][1]).to.equal("luapad.access.admin_only")
        tO, _, nR = S.Send("luapad.UploadClient", S.Player(false), sCode, "a.lua")
        expect(nR).to.equal(0); expect(#tO).to.equal(1); expect(tO[1].Name).to.equal("luapad.ChatText")
      end },
    { name = "Denied player is not flooded with messages",
      func = function() local oP = S.Player(false)
        expect(#S.Send("luapad.Upload", oP)).to.equal(1); expect(#S.Send("luapad.Upload", oP)).to.equal(0)
      end },
    { name = "Missing player is ignored",
      func = function() local tO, _, nR = S.Send("luapad.Upload", nil, sCode, "a.lua", false)
        expect(#tO).to.equal(0); expect(nR).to.equal(0); expect(luapadTestRun).to.beNil()
      end },
    { name = "Errors are reported to the admin",
      func = function()
        expect(S.Send("luapad.Upload", S.Player(true), "x = = 1", "a.lua", false)[1][1]).to.equal("luapad.execute.compile")
        local tO = S.Send("luapad.Upload", S.Player(true), "error(\"my problem\")", "a.lua", false)
        expect(tO[1][1]).to.equal("luapad.execute.runtime"); expect(tO[1][4]:find("my problem", 1, true)).to.exist()
      end },
    { name = "Result is shown in the server console when requested",
      func = function() expect(#S.Send("luapad.Upload", S.Player(true), sCode, "a.lua", true)).to.equal(0)
        expect(luapadTestRun).to.equal(1)
      end },
    { name = "Client code is sent to all players and does not run on the server",
      func = function() local tO = S.Send("luapad.UploadClient", S.Player(true), sCode, "a.lua")
        expect(tO[1].Name).to.equal("luapad.BroadcastUsers"); expect(tO[1].To).to.equal("all")
        expect(tO[1][1]).to.equal(sCode); expect(tO[1][2]).to.equal("a.lua"); expect(luapadTestRun).to.beNil()
        expect(tO[2][1]).to.equal("luapad.execute.broadcast")
      end },
    { name = "Admin setting is limited to its range",
      func = function() local tO, tC = S.Send("luapad.AdminSetting", S.Player(true), 1, "luapad_autorenew", "5000")
        expect(#tC).to.equal(1); expect(tC[1][1]).to.equal("luapad_autorenew"); expect(tC[1][2]).to.equal("1000")
        expect(tO[1][1]).to.equal("luapad.settings.admin.updated")
      end },
    { name = "Only the settings of the addon can be changed",
      func = function()
        for _, v in ipairs({{"sv_cheats", "1"}, {"luapad_autorenew", "text"}, {"luapad_autorenew", GetConVar("luapad_autorenew"):GetString()}}) do
          local tO, tC = S.Send("luapad.AdminSetting", S.Player(true), 1, v[1], v[2])
          expect(#tC).to.equal(0); expect(tO[1][1]).to.equal("luapad.settings.admin.current") end
        local _, tC, nR = S.Send("luapad.AdminSetting", S.Player(false), 1, "luapad_autorenew", "5")
        expect(#tC).to.equal(0); expect(nR).to.equal(0)
      end },
    { name = "Too many settings are not read",
      func = function() local tO, tC, nR = S.Send("luapad.AdminSetting", S.Player(true), 200, "luapad_autorenew", "5")
        expect(#tC).to.equal(0); expect(nR).to.equal(1); expect(tO[1][1]).to.equal("luapad.settings.admin.overflow")
      end }
  }
}
