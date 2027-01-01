--[[
 * Checks whether the addon is loaded on the server correctly
 * Executed by GLuaTest and by data/luapad/tools/tests/run.lua
]]
local S = include("tests/luapad/sandbox.lua")
local tName = {"Upload", "ChatText", "UploadClient", "AdminSetting", "BroadcastUsers", "StatusCallback"}

return {
  groupName = "Luapad addon",
  cases = {
    { name = "Library is loaded",
      func = function() expect(luapad).to.exist(); expect(luapad.SetStatus).to.exist() end },
    { name = "User interface is not loaded on the server",
      func = function() expect(luapad.Toggle).to.beNil(); expect(luapad.OpenSearch).to.beNil() end },
    { name = "Network messages are registered",
      func = function()
        for _, sN in ipairs(tName) do expect(util.NetworkStringToID("luapad."..sN)).to.beGreaterThan(0) end
      end },
    { name = "Server listens only for the messages of the client",
      func = function() local sW = ""
        for _, sN in ipairs(tName) do if(net.Receivers[("luapad."..sN):lower()]) then sW = sW..sN.." " end end
        expect(sW).to.equal("Upload UploadClient AdminSetting ")
      end },
    { name = "Admin settings have limits",
      func = function()
        for sN, tL in pairs({adminonly = {0, 1}, endataorg = {0, 1}, engameorg = {0, 1}, chatmtime = {1, 10}, autorenew = {0, 1000}}) do
          local vC = GetConVar("luapad_"..sN); expect(vC).to.exist()
          expect(vC:GetMin()).to.equal(tL[1]); expect(vC:GetMax()).to.equal(tL[2])
        end
      end },
    { name = "Theme names are restored",
      func = function()
        for _, sT in ipairs({"default", "#Dark", "@mine", "!default", "!#Dark", "!@mine"}) do
          expect(luapad.EncodeTheme(luapad.DecodeTheme(sT))).to.equal(sT) end
        expect(luapad.EncodeTheme(luapad.DecodeTheme("!!#Dark"))).to.equal("#Dark") -- Inverted twice
      end },
    { name = "Color is inverted without changing its transparency",
      func = function() local cA = Color(255, 0, 100, 50); local cB = luapad.GetInvertColor(cA)
        expect(cB.r).to.equal(0); expect(cB.g).to.equal(255); expect(cB.b).to.equal(155); expect(cB.a).to.equal(50)
        expect(cA.r).to.equal(255); luapad.GetInvertColor(cA, true); expect(cA.r).to.equal(0)
      end },
    { name = "Reserved folder names are not accepted",
      func = function()
        for _, sP in ipairs({"", "data/con/a.txt", "NUL", "data\\aux"}) do expect((luapad.IsPath(sP))).to.equal(false) end
        local bP, sP = luapad.IsPath("/data\\luapad//../a.txt"); expect(bP).to.equal(true); expect(sP).to.equal("data/luapad/a.txt")
      end }
  }
}
