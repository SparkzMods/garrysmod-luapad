-- The phrases used in the source must be present in the translation
local T = ...
local tEn, tDup = T.Phrases("en")
local sSrc = T.Read("lua/autorun/luapad.lua")..T.Read("lua/vgui/luapad_editor.lua")
T.Test("en has no repeated keys", function() T.Equal(T.List(tDup), "", "repeated") end)
T.Test("en has all the phrases used by the source", function() local m, u = {}, {}
  -- Keys ending with a dot are completed by the source at run time
  for _, sP in ipairs({"GetPhrase%(\"(luapad%.[%w_%.]+)\"%)", "SetStatus%(\"(luapad%.[%w_%.]+)\"", "AddToolbarItem%(\"(luapad%.[%w_%.]+)\""}) do
    for k in sSrc:gmatch(sP) do if(k:sub(-1) ~= "." and not tEn[k] and not u[k]) then u[k] = true; table.insert(m, k) end end end
  for _, k in ipairs({"name", "path", "type", "size"}) do for _, o in ipairs({".asc", ".desc"}) do
    if(not tEn["luapad.menu.sort."..k..o]) then table.insert(m, "luapad.menu.sort."..k..o) end end end
  T.Equal(T.List(m), "", "missing")
end)
