-- Luapad
-- An in-game scripting environment
-- by DarKSunrise aka Assassini
-- Ported to GMod 13 by SparkZ

luapad = {}

luapad.debugmode = true
luapad.debugsyntax = false
luapad.forcedownload = true
luapad.ignoreconsoleopen = true

local GLOB_CONFIG = {
  FRACGR = 0.61803398875, -- Golden ratio fraction for GUI elements
  PANLSZ = 3 / 4, -- The ratio panel will use according to the screen size
  DAYINS = 86400, -- The amount of second present in one day
  MAXMSL = 60000, -- As the maximum write string limit is 65532
  TIMSFM = {D = "%y/%m/%d", T = "%H:%M:%S"}, -- General timestamp format
  FMQUOT = "\"%s\"", -- Format something to put it in double quotes
  PATENM = "^[A-Z_]+$", -- General pattern matching a enumeration key
  PATTKN = "^[a-zA-Z_][a-zA-Z0-9_]*$", -- Key must be a single identifier token
  ICOFMT = {F = "icon16/%s.png", D = "page_white", V = "^[a-z0-9_]+$"}, -- Icon matching validation
  DELIMS = {V = "|", I = "\t", S = "_", N = "[\r\n]+", R = "\r\n?", L = "\n", T = "[\t\r\n]+"},
  TEMSRC = {N = "!", S = "#", F = "@"}, -- Symbols controlling the theme source
  ADDFON = {B = "resource/fonts/%s", V = "^[a-z0-9_.]+$"}, -- Where should the addon load the fonts
  ADDONN = {"Luapad", "luapad"}, -- Generic addon name used for messages and hashes
  DATADR = {"data/", "luapad/"}, -- General data directory used in the entire application
  SAVTAB = {"settings/", "saved_tabs.txt"}, -- Saved tabs configuration from stream info
  SAVTNS = {"Name", "Path", "Term", "Icon", "Teme", "Font", "Tabs", "Tabi", "Wrap", "Gwid", "Shpg"},
  SYNTAX = {"settings/", "%s_syntax_globals.txt"}, -- Syntax global entries file
  THMDEF = {"themes/", "default"}, -- Default theme configuration
  VALDFS = {"[%/\\:%*%?\"<>|]", "^([^%.]+)"}, -- File system name validation
  RESNAM = {CON = true, PRN = true, AUX = true, NUL = true}, -- Disabled folder names
  FMNAME = "untitled%d.txt", -- Untitled new file format string
  MSGCAL = "%s > %s:", -- Used for status messages send across the realms
  FFDRPT = "[%s%s]", -- File format identifier for user messages
  STORKY = "gmod_luapad",    -- Dedicated tab panel key to store stream info
  KEYMTR = setmetatable({}, {__mode = "k"}), -- Weak keys, no cleanup needed
  PRESND = {OK = "ambient/water/drip%s.wav", WR = "ambient/energy/spark%s.wav", ER = "ambient/energy/zap%s.wav"},
  DATFMT = "%Y-%m-%d %H:%M:%S", -- Date and time general format
  SRTTAB = { -- Values used for sorting the tabs. The array part is the menu order
    "name", "path", "type", "size", -- Name and path also arrange the equal ones
    ["name"] = function(pT, tS) return (luapad.IsHere(tS.Term) and tS.Term or tS.Name):lower() end,
    ["path"] = function(pT, tS) return (tS.Path..tS.Name):lower() end,
    ["type"] = function(pT, tS) return (tS.Name:match("%.([^%.]+)$") or ""):lower() end,
    ["size"] = function(pT, tS) return pT:GetContents():len() end
  },
  EDTMEN = { -- Edit menus for left and right click. The action receives the editor and the Shift state
    L = {
      {Key = "blank", Icon = "text_indent",
        {Key = "trail",    Icon = "text_align_left",     Act = function(pA, bS) pA:TrimSpaces() end},
        {Key = "lead",     Icon = "text_align_right",    Act = function(pA, bS) pA:TrimSpaces(true) end},
        {Key = "both",     Icon = "text_align_center",   Act = function(pA, bS) pA:TrimSpaces(false, true) end},
        {Key = "eol",      Icon = "text_align_justify",  Act = function(pA, bS) pA:JoinLines() end},
        {Key = "untab",    Icon = "text_indent_remove",  Act = function(pA, bS) pA:ConvertBlanks(false, bS) end},
        {Key = "tab",      Icon = "text_indent",         Act = function(pA, bS) pA:ConvertBlanks(true, bS) end}
      },
      {Key = "case", Icon = "text_smallcaps",
        {Key = "title",    Icon = "text_heading_1",      Act = function(pA, bS) return pA:ConvertCase("title") end},
        {Key = "upper",    Icon = "text_uppercase",      Act = function(pA, bS) return pA:ConvertCase("upper") end},
        {Key = "lower",    Icon = "text_lowercase",      Act = function(pA, bS) return pA:ConvertCase("lower") end},
        {Key = "invert",   Icon = "text_dropcaps",       Act = function(pA, bS) return pA:ConvertCase("invert") end},
        {Key = "camell",   Icon = "text_letterspacing",  Act = function(pA, bS) return pA:ConvertCase("camell") end},
        {Key = "camelu",   Icon = "text_kerning",        Act = function(pA, bS) return pA:ConvertCase("camelu") end},
        {Key = "snake",    Icon = "text_underline",      Act = function(pA, bS) return pA:ConvertCase("snake") end},
        {Key = "kebab",    Icon = "text_strikethrough",  Act = function(pA, bS) return pA:ConvertCase("kebab") end},
        {Key = "random",   Icon = "text_allcaps",        Act = function(pA, bS) return pA:ConvertCase("random") end}
      }
    },
    R = {
      {Key = "order", Icon = "text_list_bullets",
        {Key = "copies",   Icon = "page_copy",           Act = function(pA, bS) pA:RemoveLines() end},
        {Key = "empty",    Icon = "page_delete",         Act = function(pA, bS) pA:RemoveLines(true) end},
        {Key = "reverse",  Icon = "arrow_switch",        Act = function(pA, bS) pA:OrderLines() end},
        {Key = "random",   Icon = "arrow_refresh",       Act = function(pA, bS) pA:OrderLines(true) end}
      },
      {Key = "sort", Icon = "text_list_numbers",
        {Key = "textasc",  Icon = "arrow_down",          Act = function(pA, bS) pA:SortLines(false, bS and "fold" or "text") end},
        {Key = "textdesc", Icon = "arrow_up",            Act = function(pA, bS) pA:SortLines(true, bS and "fold" or "text") end},
        {Key = "numasc",   Icon = "arrow_down",          Act = function(pA, bS) pA:SortLines(false, bS and "integer" or "number") end},
        {Key = "numdesc",  Icon = "arrow_up",            Act = function(pA, bS) pA:SortLines(true, bS and "integer" or "number") end}
      }
    }
  },
  CFLAGS = bit.bor(FCVAR_ARCHIVE, FCVAR_PRINTABLEONLY),
  RFLAGS = bit.bor(FCVAR_ARCHIVE, FCVAR_PRINTABLEONLY, FCVAR_REPLICATED, FCVAR_NOTIFY)
}

-- Generate a file list for handling status bar sounds
for sS, sF in pairs(GLOB_CONFIG.PRESND) do
  local tF = file.Find(string.format("sound/".. sF, "*"), "GAME")
  local sP = string.GetPathFromFilename(sF)
  local sN = string.GetFileFromFilename(sF)
  local sK, iD, sU = sN:format("%d+"), 1, tF[1]
  -- Attach the path because find returns file only
  while(sU) do
    if(string.find(sU, sK)) then
      tF[iD] = sP:format("") .. tF[iD]
      iD = iD + 1
    else
      table.remove(tF, iD)
    end
    sU = tF[iD]
  end
  -- Register the list back
  GLOB_CONFIG.PRESND[sS] = tF
end

-- They can still do cs lua if you don't have 'sv_allowcslua 0'!!!
local VAR_CSL = GetConVar("sv_allowcslua")
local VAR_ADM = CreateConVar(GLOB_CONFIG.ADDONN[2].."_adminonly",  1, GLOB_CONFIG.RFLAGS, "Makes the luapad addon admin usable only", 0, 1)
local VAR_EDT = CreateConVar(GLOB_CONFIG.ADDONN[2].."_endataorg",  1, GLOB_CONFIG.RFLAGS, "File operation in the whole data folder", 0, 1)
local VAR_GAM = CreateConVar(GLOB_CONFIG.ADDONN[2].."_engameorg",  1, GLOB_CONFIG.RFLAGS, "File operation in the whole game folder", 0, 1)
local VAR_CHR = CreateConVar(GLOB_CONFIG.ADDONN[2].."_chatmtime",  1, GLOB_CONFIG.RFLAGS, "Chat messages timout for minge settings", 1, 10)
local VAR_ARN = CreateConVar(GLOB_CONFIG.ADDONN[2].."_autorenew", 14, GLOB_CONFIG.RFLAGS, "File grace period for auto renew in days", 0, 1000)
GLOB_CONFIG.VARADM = {VAR_ADM, VAR_EDT, VAR_GAM, VAR_CHR, VAR_ARN}

-- These are the client specific configurations
local VAR_GTW, VAR_TBI, VAR_TBS, VAR_SPR, VAR_WRP, VAR_MXF, VAR_STM, VAR_FSZ, VAR_THM
if(CLIENT) then
  VAR_GTW = CreateConVar(GLOB_CONFIG.ADDONN[2].."_gutterwin",   4, GLOB_CONFIG.CFLAGS, "This stores the inner panel gutter width", 4, 10)
  VAR_TBI = CreateConVar(GLOB_CONFIG.ADDONN[2].."_tabinsert",   0, GLOB_CONFIG.CFLAGS, "Tab key inserts a real tab instead of spaces", 0, 1)
  VAR_TBS = CreateConVar(GLOB_CONFIG.ADDONN[2].."_tabchsize",   2, GLOB_CONFIG.CFLAGS, "How many characters the tab uses when displayed", 1, 8)
  VAR_SPR = CreateConVar(GLOB_CONFIG.ADDONN[2].."_shwprgrph",   0, GLOB_CONFIG.CFLAGS, "Show whitespace and paragraph characters", 0, 1)
  VAR_WRP = CreateConVar(GLOB_CONFIG.ADDONN[2].."_wordwrap",    0, GLOB_CONFIG.CFLAGS, "Wrap long lines to fit the editor width", 0, 1)
  VAR_MXF = CreateConVar(GLOB_CONFIG.ADDONN[2].."_maxunamed",  10, GLOB_CONFIG.CFLAGS, "Maximum number of new files in the folder", 0, 100)
  VAR_STM = CreateConVar(GLOB_CONFIG.ADDONN[2].."_statmsgtm",   1, GLOB_CONFIG.CFLAGS, "Status messages time visible fraction delta", 0, 10)
  VAR_FSZ = CreateConVar(GLOB_CONFIG.ADDONN[2].."_fontisize",   2, GLOB_CONFIG.CFLAGS, "Default font size when argument is not here", 0, 6)
  VAR_THM = CreateConVar(GLOB_CONFIG.ADDONN[2].."_themename","XX", GLOB_CONFIG.CFLAGS, "Syntax highlighting theme being used")
  -- Search window options. They are not a part of the tab settings
  GLOB_CONFIG.VARSRC = {
    {"Case", CreateConVar(GLOB_CONFIG.ADDONN[2].."_matchcase", 0, GLOB_CONFIG.CFLAGS, "Search matches the letter case", 0, 1)},
    {"Word", CreateConVar(GLOB_CONFIG.ADDONN[2].."_wholeword", 0, GLOB_CONFIG.CFLAGS, "Search matches whole words only", 0, 1)},
    {"Wrap", CreateConVar(GLOB_CONFIG.ADDONN[2].."_wraparnd" , 1, GLOB_CONFIG.CFLAGS, "Search continues from the other end of the file", 0, 1)},
    {"Patt", CreateConVar(GLOB_CONFIG.ADDONN[2].."_luapattn" , 0, GLOB_CONFIG.CFLAGS, "Search uses Lua patterns", 0, 1)}
  }
  GLOB_CONFIG.VARUSR = {
    {VAR_GTW, "GetInt"   , function(pT, pA, vV) pA:SetGutterWidth(vV)  ; pA:GetStreamInfo().Gwid = pA:GetGutterWidth()   end},
    {VAR_TBI, "GetBool"  , function(pT, pA, vV) pA:SetTabInsert(vV)    ; pA:GetStreamInfo().Tabi = pA:GetTabInsert()     end},
    {VAR_TBS, "GetInt"   , function(pT, pA, vV) pA:SetTabSize(vV)      ; pA:GetStreamInfo().Tabs = pA:GetTabSize()       end},
    {VAR_SPR, "GetBool"  , function(pT, pA, vV) pA:SetShowParagraph(vV); pA:GetStreamInfo().Shpg = pA:GetShowParagraph() end},
    {VAR_WRP, "GetBool"  , function(pT, pA, vV) pA:SetWordWrap(vV)     ; pA:GetStreamInfo().Wrap = pA:GetWordWrap()      end},
    {VAR_FSZ, "GetInt"   , function(pT, pA, vV) pA:SetFontInfo(vV)     ; pA:GetStreamInfo().Font = pA:GetFontInfo()      end},
    {VAR_THM, "GetString", function(pT, pA, vV) luapad.SetThemeEntry(pT, vV) end}
  }
end

local COLOR_STATUS = {
  ["#TEMCO#"] = Color(  0,   0,   0,   0),
  ["STAT_OK"] = Color(72 , 205,  72, 255),
  ["STAT_WR"] = Color(205, 140,  72, 255),
  ["STAT_ER"] = Color(205,  72,  72, 255),
  ["COMS_OK"] = Color(92 , 205,  92, 255),
  ["COMS_WR"] = Color(205, 140,  92, 255),
  ["COMS_ER"] = Color(205,  92,  92, 255),
  ["COMS_SV"] = Color(156, 241, 255, 200),
  ["COMS_CL"] = Color(255, 241, 122, 200),
  ["COMS_MU"] = Color(100, 220, 100, 200),
  ["COMS_SH"] = Color(170, 140, 210, 255)
}

local ACCEPTED_STREAMS = {
  [GLOB_CONFIG.ADDONN[2]..".Upload"] = true,
  [GLOB_CONFIG.ADDONN[2]..".UploadClient"] = true
}

-- https://heyter.github.io/js-famfamfam-search/
-- Extension configurations
local ENABLE_EXTENS = {
  ["txt"]       = {Icon = "page_white_text"        },
  ["lua"]       = {Icon = "page_white_code"        },
  ["c"]         = {Icon = "page_white_c"           },
  ["h"]         = {Icon = "page_white_h"           },
  ["cpp"]       = {Icon = "page_white_cplusplus"   },
  ["csproj" ]   = {Icon = "page_white_visualstudio"},
  ["vcxproj"]   = {Icon = "page_white_visualstudio"},
  ["vbproj" ]   = {Icon = "page_white_visualstudio"},
  ["fsproj" ]   = {Icon = "page_white_visualstudio"},
  ["pyproj" ]   = {Icon = "page_white_visualstudio"},
  ["dbproj" ]   = {Icon = "page_white_visualstudio"},
  ["wixproj"]   = {Icon = "page_white_visualstudio"},
  ["cs"]        = {Icon = "page_white_csharp"      },
  ["rb"]        = {Icon = "page_white_ruby"        },
  ["ru"]        = {Icon = "page_white_ruby"        },
  ["sh"]        = {Icon = "page_white_tux"         },
  ["md"]        = {Icon = "page_white_put"         },
  ["sql"]       = {Icon = "page_white_database"    },
  ["csv"]       = {Icon = "page_white_excel"       },
  ["tsv"]       = {Icon = "page_white_excel"       },
  ["json"]      = {Icon = "page_white_code_red"    },
  ["yaml"]      = {Icon = "page_white_wrench"      },
  ["xml"]       = {Icon = "page_white_excel"       },
  ["php"]       = {Icon = "page_white_php"         },
  ["html"]      = {Icon = "page_white_world"       },
  ["svg"]       = {Icon = "page_white_vector"      },
  ["coffee"]    = {Icon = "page_white_cup"         },
  ["litcoffee"] = {Icon = "page_white_cup"         }
}

-- Browsed folder configurations
local ENABLE_FOLDER = {
  ["data"     ] = {ID = 1, Icon = "table_save"},
  ["lua"      ] = {ID = 2, Icon = "page_code" },
  ["addons"   ] = {ID = 3, Icon = "package"   },
  ["download" ] = {ID = 4, Icon = "transmit"  },
  ["gamemodes"] = {ID = 5, Icon = "joystick"  }
}

local RESTRICTED_FILES = {
  [(table.concat(GLOB_CONFIG.DATADR).."welcome.txt"):lower()] = true,
  [(table.concat(GLOB_CONFIG.DATADR)..table.concat(GLOB_CONFIG.SAVTAB)):lower()] = true,
  [(table.concat(GLOB_CONFIG.DATADR)..table.concat(GLOB_CONFIG.SYNTAX):format("cl")):lower()] = true,
  [(table.concat(GLOB_CONFIG.DATADR)..table.concat(GLOB_CONFIG.SYNTAX):format("sv")):lower()] = true,
  -- Relative to the addons folder if the files exists on a cloned local repository
  [("addons/luapad/"..table.concat(GLOB_CONFIG.DATADR).."welcome.txt"):lower()] = true,
  [("addons/luapad/"..table.concat(GLOB_CONFIG.DATADR)..table.concat(GLOB_CONFIG.SAVTAB)):lower()] = true,
  [("addons/luapad/"..table.concat(GLOB_CONFIG.DATADR)..table.concat(GLOB_CONFIG.SYNTAX):format("cl")):lower()] = true,
  [("addons/luapad/"..table.concat(GLOB_CONFIG.DATADR)..table.concat(GLOB_CONFIG.SYNTAX):format("sv")):lower()] = true,
}

local FMSYNTAX_HILIGHT = {
  X = {
    ["package"                   ] = true, ["wire_expression2_funcs"  ] = true,
    ["ArcCW|AttachmentTable"     ] = true, ["ArcCW|BulletProfileDict" ] = true,
    ["ArcCW|ClientMenus"         ] = true, ["CPUGateActions"          ] = true,
    ["CPUGatesSorted"            ] = true, ["E2Lib"                   ] = true,
    ["G_BPClassLoaders"          ] = true, ["G_BPMetaRegistry"        ] = true,
    ["GateActions"               ] = true, ["MediaPlayer"             ] = true,
    ["duplicator|EntityModifiers"] = true, ["duplicator|EntityClasses"] = true,
    ["properties|List"           ] = true, ["derma|SkinList"          ] = true,
    ["SligWolf_Addons"           ] = true, ["StreamRadioLib"          ] = true,
    ["WireGatesSorted"           ] = true, ["bpdermanode"             ] = true,
    ["bplayout"                  ] = true, ["bplist_meta"             ] = true,
    ["bplistdiff_meta"           ] = true, ["bplocalization"          ] = true,
    ["bpmodule_meta"             ] = true, ["bpmodule"                ] = true,
    ["bpnewrender2d_meta"        ] = true, ["bpnewrender2d"           ] = true,
    ["bpmoduleeditor_meta"       ] = true, ["bpmoduleeditor"          ] = true,
    ["bpnode_meta"               ] = true, ["bpnode"                  ] = true,
    ["bpobjectlinker_meta"       ] = true, ["bpobjectlinker"          ] = true,
    ["bppin_meta"                ] = true, ["bppin"                   ] = true,
    ["coastertabmanager|List"    ] = true, ["matproxy|ProxyList"      ] = true,
    ["trackmanager"              ] = true, ["tanktracktool"           ] = true,
    ["jcon|binds"                ] = true, ["net|Receivers"           ] = true,
    ["jcon|configCache"          ] = true, ["jcon|reg"                ] = true,
    ["jcon|jconcali"             ] = true, ["jcon|jconpanel"          ] = true
  },
  N = GLOB_CONFIG.ADDONN[2].. "._sG", -- Name
  I = "[\"%s\"]",   -- Index
  V = " = \"%s\"",  -- Value
  H = " = %s or {}" -- Header
}

local PATPATH_CONVERT = {
  {GLOB_CONFIG.DELIMS.V.."+", ""},
  {GLOB_CONFIG.DELIMS.T.."+", ""},
  {"[\\/]+", "/"}, {"[%.]+/", ""},
  {"/%.+/" , "/"}, {"^%.+/" , ""},
  {"^%.+"  , "" }, {"%.+$"  , ""},
  {"^[/]+" , "" }, {"[/]+$" , ""}, Divr = "/",
  Save = {GLOB_CONFIG.DELIMS.I.."+", ""},
  Sors = {"^"..GLOB_CONFIG.DATADR[1], "", 1},
  Base = {"^"..GLOB_CONFIG.DATADR[2], "", 1},
}

local FMSYNTAX_METATYP = {
  ["string"            ] = {ID = TYPE_STRING          },
  ["table"             ] = {ID = TYPE_TABLE           },
  ["thread"            ] = {ID = TYPE_THREAD          },
  ["Entity"            ] = {ID = TYPE_ENTITY          },
  ["Player"            ] = {ID = TYPE_ENTITY          },
  ["Weapon"            ] = {ID = TYPE_ENTITY          },
  ["NPC"               ] = {ID = TYPE_ENTITY          },
  ["Vehicle"           ] = {ID = TYPE_ENTITY          },
  ["CSEnt"             ] = {ID = TYPE_ENTITY          },
  ["NextBot"           ] = {ID = TYPE_ENTITY          },
  ["Vector"            ] = {ID = TYPE_VECTOR          },
  ["Angle"             ] = {ID = TYPE_ANGLE           },
  ["PhysObj"           ] = {ID = TYPE_PHYSOBJ         },
  ["ISave"             ] = {ID = TYPE_SAVE            },
  ["IRestore"          ] = {ID = TYPE_RESTORE         },
  ["CTakeDamageInfo"   ] = {ID = TYPE_DAMAGEINFO      },
  ["CEffectData"       ] = {ID = TYPE_EFFECTDATA      },
  ["CMoveData"         ] = {ID = TYPE_MOVEDATA        },
  ["CRecipientFilter"  ] = {ID = TYPE_RECIPIENTFILTER },
  ["CUserCmd"          ] = {ID = TYPE_USERCMD         },
  ["IMaterial"         ] = {ID = TYPE_MATERIAL        },
  ["Panel"             ] = {ID = TYPE_PANEL           },
  ["CLuaParticle"      ] = {ID = TYPE_PARTICLE        },
  ["CLuaEmitter"       ] = {ID = TYPE_PARTICLEEMITTER },
  ["ITexture"          ] = {ID = TYPE_TEXTURE         },
  ["ConVar"            ] = {ID = TYPE_CONVAR          },
  ["IMesh"             ] = {ID = TYPE_IMESH           },
  ["VMatrix"           ] = {ID = TYPE_MATRIX          },
  ["CSoundPatch"       ] = {ID = TYPE_SOUND           },
  ["pixelvis_handle_t" ] = {ID = TYPE_PIXELVISHANDLE  },
  ["DynamicLight"      ] = {ID = TYPE_DLIGHT          },
  ["IVideoWriter"      ] = {ID = TYPE_VIDEO           },
  ["File"              ] = {ID = TYPE_FILE            },
  ["CLuaLocomotion"    ] = {ID = TYPE_LOCOMOTION      },
  ["PathFollower"      ] = {ID = TYPE_PATH            },
  ["CNavArea"          ] = {ID = TYPE_NAVAREA         },
  ["IGModAudioChannel" ] = {ID = TYPE_SOUNDHANDLE     },
  ["CNavLadder"        ] = {ID = TYPE_NAVLADDER       },
  ["CNewParticleEffect"] = {ID = TYPE_PARTICLESYSTEM  },
  ["ProjectedTexture"  ] = {ID = TYPE_PROJECTEDTEXTURE},
  ["PhysCollide"       ] = {ID = TYPE_PHYSCOLLIDE     },
  ["SurfaceInfo"       ] = {ID = TYPE_SURFACEINFO     },
  ["Color"             ] = {ID = TYPE_COLOR           }
}

--[[
 * Checks whenever the parameter is present
]]
function luapad.IsHere(vA)
  return (vA ~= nil and vA ~= "")
end

--[[
 * Checks whenever the parameter is present
]]
function luapad.ToColor(vA, nD)
  return math.floor(math.Clamp(tonumber(vA) or nD, 0, 255))
end

-- https://heyter.github.io/js-famfamfam-search/
function luapad.ToIcon(sIco)
  return GLOB_CONFIG.ICOFMT.F:format(tostring(sIco))
end

--[[
 * Centralized theme directory
 * sN > Bare theme name (no extension). Pass "*" for a file.Find mask
 * Returns: Display path, DATA relative path, file name
]]
function luapad.GetThemeDir(sN)
  local tD, tM = GLOB_CONFIG.DATADR, GLOB_CONFIG.THMDEF
  local oB = table.concat(tD)..tM[1] -- data/luapad/themes/
  local sB = tD[2]..tM[1]            -- luapad/themes/
  local sF = tostring(sN or tM[2])..".txt"
  return oB, sB, sF
end

--[[
 * Validates an icon name from `icon16/`
 * sIco > Icon name without extension
 * sDef > Fallback when the icon is invalid (defaults to the page icon)
 * Returns: Usable icon name, whether the passed icon was accepted
]]
function luapad.GetIcon(sIco, sDef)
  local tC = GLOB_CONFIG.ICOFMT
  local sI = tostring(sIco or ""):Trim():lower()
  local bI = (luapad.IsHere(sI) and sI:match(tC.V) ~= nil and
              file.Exists("materials/"..luapad.ToIcon(sI), "GAME"))
  return (bI and sI or tostring(sDef or tC.D)), bI
end

--[[
 * Protects from spam messages
]]
local function canReplyTo(pUser)
  local nT, tR = CurTime(), GLOB_CONFIG.KEYMTR
  if((tR[pUser] or 0) > nT) then return false end
  tR[pUser] = nT + VAR_CHR:GetFloat()
  return true -- One reply per player every 2 seconds
end

--[[
 * Checks whenever the user is admin
 * oU > Played being checked
 * bS > Force checking for super-admin
]]
local function luapadIsAdmin(oU, bS)
  if(not IsValid(oU)) then return false end
  if(not oU:IsPlayer()) then return false end
  if(bS) then return oU:IsSuperAdmin() end
  return oU:IsAdmin()
end

--[[
 * Checks whenever the file is restricted
 * sF > Fill file path to check against low hashes
]]
local function canRestrict(sF)
  local sF = tostring(sF or ""):lower()
  local bR = RESTRICTED_FILES[sF]
  if(bR ~= nil) then return bR end
  return false -- File not present
end

--[[
 * Decodes a theme source string
 * sT > Theme string to decode
 * Returns:
 * [1] > The theme is inverted
 * [2] > Either file or skin char
 * [3] > Actual theme name
]]
function luapad.DecodeTheme(sT)
  local bI, sI, sD = false, "", ""
  if(not isstring(sT)) then return bI, sI, sD end
  local tT = GLOB_CONFIG.TEMSRC
  local sI, bI = sT:sub(1, 1), false
  if(sI == tT.N) then
    local nS, nE = sT:find(sI.."+")
    bI = ((nE - nS + 1) % 2) > 0
    sI = sT:sub(nE + 1, nE + 1)
    sI = (sI == tT.S or sI == tT.F) and sI or ""
    sD = (sI == "") and sT:sub(nE + 1) or sT:sub(nE + 2)
  else
    sI = sT:sub(1, 1)
    sI = (sI == tT.S or sI == tT.F) and sI or ""
    sD = (sI == "") and sT or sT:sub(2, -1)
  end
  return bI, sI, sD
end

--[[
 * The reverse process of the function above
]]
function luapad.EncodeTheme(bI, sI, sD)
  local tT, bI = GLOB_CONFIG.TEMSRC, tobool(bI)
  local sI, sD = tostring(sI or ""), tostring(sD or "")
  return (bI and (tT.N..sI..sD) or (sI..sD))
end

--[[
 * Checks if the path has disabled folder names
]]
function luapad.IsPath(sP)
  local sP = tostring(sP or "")
  if(not luapad.IsHere(sP)) then return false end
  local tP = PATPATH_CONVERT
  local tD = GLOB_CONFIG.RESNAM
  for iP = 1, #tP do
    sP = string.gsub(sP, unpack(tP[iP]))
  end
  local tN = tP.Divr:Explode(sP, false)
  for iN = 1, #tN do
    local sN = tN[iN]:upper()
    if(tD[sN]) then return false end
  end
  return true, sP
end

--[[
 * Calculates an inverted color
 * vC > Color to be inverted
 * bP > Revert in place flag
]]
function luapad.GetInvertColor(vC, bP)
  if(not IsColor(vC)) then return nil end
  local nR, nG, nB, nA = vC:Unpack()
  nR = luapad.ToColor(255 - nR, 0)
  nG = luapad.ToColor(255 - nG, 0)
  nB = luapad.ToColor(255 - nB, 0)
  if(bP) then
    vC:SetUnpacked(nR, nG, nB, nA)
    return vC
  else
    return Color(nR, nG, nB, nA)
  end
end

-- Client only. Draws an already formatted colored line in the chat
local function luapadSetChatDraw(sTxt, sKey, bSrv)
  local sSrc = (bSrv and "COMS_SV" or "COMS_CL")
  local cBas = COLOR_STATUS[sSrc] or color_white
  local cDrw = COLOR_STATUS[sKey] or color_white
  chat.AddText(cBas, GLOB_CONFIG.ADDONN[1]..": ", cDrw, sTxt)
end

--[[
 * The path provided is always relative to the game folder
]]
local function canOperateIn(sPath)
  local tP = PATPATH_CONVERT
  local bB, sB, oB = luapad.GetPath(sPath)
  local sN = oB:gsub("/.*$", "")
  local tC = ENABLE_FOLDER[sN]
  if(not tC) then return false end
  if(VAR_GAM:GetBool()) then return true end
  if(bB) then -- In the data folder
    if(VAR_EDT:GetBool()) then return true end
    local nS, nE = sB:find(tP.Base[1])
    if(nS and nE and nS == 1) then return true end
    return false -- Data specific access
  end; return false
end

--[[
 * Checks if the user can use the addon
 * pUser  > The player to be checked
 * bSudo > Require admin rights even when the admin-only convar is off
 * bImsg > Let the caller handle the message. Ignore sending to the chat
]]
local function canUserAccess(pUser, bSudo, bImsg)
  if(not IsValid(pUser)) then return false end
  if(game.SinglePlayer()) then return true end
  if(bSudo or VAR_ADM:GetBool()) then
    local bA = luapadIsAdmin(pUser, true)
    -- Only the server needs the gate. The client message is local
    if(not (bA or bImsg) and (CLIENT or canReplyTo(pUser))) then
      luapad.SetChat(pUser, "luapad.access.admin_only", "COMS_ER", pUser:Nick())
    end
    return bA
  end
  return true
end

local function canUserAcceptStream(ply, index)
  if(not ACCEPTED_STREAMS[index]) then return false end
  if(not luapadIsAdmin(ply, true)) then return false end
  return true -- Accepted steam form an admin
end

local function canWriteString(sCon)
  return (string.len(tostring(sCon or "")) <= GLOB_CONFIG.MAXMSL)
end

--[[
 * Visibility if the status bar does not include the frame visibility
 * Invalid or missing panels are count as invisible so return false
 * pPan > Panel to be checked for visibility (usually status bar)
]]
local function luapadIsVisible(pPan)
  if(SERVER) then return false end
  local pB = (IsValid(pPan) and pPan or nil)
  if(not pB) then return false end
  while(IsValid(pB)) do
    if(not pB:IsVisible()) then return false end
    pB = pB:GetParent()
  end; return true
end

--[[
 Returns true if
  1. Automatic renew is enabled
  2. File is missing from the system
  3. File has an invalid timestamp
  4. File is older than the interval
 Returns false otherwise
 * sN > File full path in the mounted FS
 * sP > The internal mount FS name
]]
local function isAutoRenewDue(sN, sP)
  local nD = VAR_ARN:GetFloat()
  if(nD == 0) then return false end
  local bE = file.Exists(sN, sP)
  if(not bE) then return true end
  local nT = file.Time(sN, sP)
  if(nT == 0) then return true end
  local nC = nD * GLOB_CONFIG.DAYINS
  return (os.time() - nT) > nC
end

local function getString(...)
  local tA, nA = table.Pack(...)
  for iA = 1, nA do tA[iA] = tostring(tA[iA]) end
  return unpack(tA)
end

--[[
 * Writes the format arguments as strings (count first)
]]
local function luapadWriteArgs(...)
  local nA = select("#", ...)
  net.WriteUInt(nA, 8)
  for iA = 1, nA do
    net.WriteString(tostring(select(iA, ...)))
  end
end

--[[
 * Reads the format arguments back in the same order
]]
local function luapadReadArgs()
  local nA, tA = net.ReadUInt(8), {}
  for iA = 1, nA do tA[iA] = net.ReadString() end
  return unpack(tA, 1, nA)
end

local function runScriptHandler(sCon, sID, aSta, bSkp)
  if(SERVER) then return end
  if(not bSkp) then -- Server broadcasts are already authorized
    local pUser = LocalPlayer()
    if(not canUserAccess(pUser)) then return end
    -- Only non-super-admins in multiplayer are bound by sv_allowcslua
    if(not (game.SinglePlayer() or luapadIsAdmin(pUser, true) or VAR_CSL:GetBool())) then
      aSta(language.GetPhrase("luapad.execute.svclua"), "COMS_ER"); return
    end -- Client side lua is disabled on the server
  end
  local oR = CompileString(sCon, sID, false)
  if(isfunction(oR)) then -- Compiled successfully
    local bS, sE = xpcall(oR, debug.traceback)
    if bS then -- The code executes successfully
      aSta(language.GetPhrase("luapad.execute.ok"), "COMS_CL", sID)
    else -- The code gives an error at runtime
      aSta(language.GetPhrase("luapad.execute.runtime"), "COMS_ER", sE)
    end
  else -- Error during compilation
    aSta(language.GetPhrase("luapad.execute.compile"), "COMS_ER", oR)
  end
end

--[[
 * Global shared function to show status in the console
]]
function luapad.SetConsole(sFmt, sKey, ...)
  if(not sKey) then return end
  local cDrw = COLOR_STATUS[sKey]
  if(not cDrw) then return end
  local sFmt = tostring(sFmt or "")
  local cTmc = COLOR_STATUS["#TEMCO#"]
  local sDes = GLOB_CONFIG.ADDONN[1]..": "
  local bFor = (select("#", ...) > 0)
  local sMsg = bFor and sFmt:format(getString(...)) or sFmt
  cTmc.r, cTmc.g = cDrw.r, cDrw.g
  cTmc.b, cTmc.a = cDrw.b, cDrw.a
  MsgC(cTmc, sDes..sMsg.."\n")
end

--[[
 * Populates the status bar with the popper message
 * The message alpha is fading until it disappears
 * sFmt > Base message. Either phrase key or direct
 * sKey > Color key from the status table
 * ...  > The values that match the format string
]]
function luapad.SetStatus(sFmt, sKey, ...)
  if(CLIENT) then
    if(not sKey) then return end
    local cDrw = COLOR_STATUS[sKey]
    if(not cDrw) then return end -- Unknown status key
    local pB = luapad.Statusbar -- Phrase key or plain text
    local bFor = (select("#", ...) > 0) -- Are there varargs
    local sFmt = language.GetPhrase(tostring(sFmt or ""))
    local sTxt = (bFor and sFmt:format(getString(...)) or sFmt)
    -- Proceed with drawing in case the panel is visible
    if(luapadIsVisible(pB)) then
      local tD = GLOB_CONFIG.DELIMS
      local tP = GLOB_CONFIG.PRESND
      local tE = tD.S:Explode(sKey)
      local tS = (tP[tE[2]] or tP["OK"])
      local nT, nS, nC = VAR_STM:GetFloat(), #tS, 0.01
      local nF = math.max(((nT > 0) and ((255 * nC) / nT) or 0), 0)
      if(nF == 0) then return end -- Status message disabled
      local sI = GLOB_CONFIG.ADDONN[2]..".Statusbar.Fade"
      -- Drop the old label. It removes its own timer and menu via OnRemove
      pB:Clear(); if(timer.Exists(sI)) then timer.Remove(sI) end
      -- Create a label item to hold the message
      local pLab = vgui.Create("DLabel", pB)
      pLab:SetText(sTxt) -- Apply the text message on the status label
      pLab:SetTextColor(Color(cDrw.r, cDrw.g, cDrw.b, cDrw.a)) -- Own copy
      pLab:SizeToContents() -- Stretch to fit the contents
      pLab:SetMouseInputEnabled(true) -- DLabel ignores the mouse by default
      pLab:SetCursor("hand") -- Show that the label is clickable
      pLab:SetTooltip(language.GetPhrase("luapad.status.info"))
      function pLab:RestoreAlpha()
        local cBar = self:GetTextColor()
        if(not cBar) then return end
        cBar.a = cDrw.a; self:SetTextColor(cBar)
      end
      function pLab:TimePause()
        if(timer.Exists(sI)) then timer.Pause(sI) end
      end
      function pLab:TimeResume()
        if(timer.Exists(sI)) then timer.UnPause(sI) end
      end
      function pLab:TimeRemove()
        if(timer.Exists(sI)) then timer.Remove(sI) end
      end
      -- Single place that decides whether the fade runs
      function pLab:UpdateTimer()
        local bP = (self.bPin or self.bMenu or self.bHover)
        if(bP) then self:TimePause() else self:TimeResume() end
      end
      function pLab:SetPinned(bPin)
        self.bPin = bPin
        if(bPin) then self:RestoreAlpha() end
        self:UpdateTimer()
      end
      function pLab:GetPinName()
        local sK = "luapad.status.pin_%s"
        local sV = (self.bPin and "off" or "on")
        return language.GetPhrase(sK:format(sV))
      end
      -- Hover: pause the fade while the cursor is on the label
      function pLab:OnCursorEntered()
        self.bHover = true
        self:RestoreAlpha(); self:UpdateTimer()
      end
      function pLab:OnCursorExited()
        self.bHover = false; self:UpdateTimer()
      end
      -- The label owns its timer and menu and cleans them up however it gets removed
      function pLab:OnRemove()
        self:TimeRemove()
        if(IsValid(self.pMenu)) then self.pMenu:Remove() end
      end
      -- Left click: pin / unpin
      function pLab:DoClick()
        if(not IsValid(self)) then return end
        self:SetPinned(not self.bPin)
      end
      -- Right click: context menu
      function pLab:DoRightClick()
        if(not IsValid(self)) then return end
        self.bMenu = true; self:UpdateTimer()
        local pMenu = DermaMenu()
        if(not IsValid(pMenu)) then self:Remove(); return end
        self.pMenu = pMenu -- Owned menu, closed when the label goes away
        pMenu:AddOption(language.GetPhrase("luapad.status.copy"), function()
          if(IsValid(self)) then SetClipboardText(self:GetText()) end
        end):SetIcon(luapad.ToIcon("page_copy"))
        pMenu:AddOption(language.GetPhrase("luapad.status.console"), function()
          if(IsValid(self)) then luapad.SetConsole(self:GetText(), sKey) end
        end):SetIcon(luapad.ToIcon("application_xp_terminal"))
        pMenu:AddSpacer()
        pMenu:AddOption(self:GetPinName(), function()
          if(IsValid(self)) then self:SetPinned(not self.bPin) end
        end):SetIcon(luapad.ToIcon("pencil"))
        pMenu:AddOption(language.GetPhrase("luapad.status.clear"), function()
          if(IsValid(self)) then self:Remove() end -- OnRemove kills the timer
        end):SetIcon(luapad.ToIcon("bin_empty"))
        -- Menu closed: drop the menu reason and let UpdateTimer decide
        pMenu.OnRemove = function()
          if(not IsValid(self)) then return end
          self.bMenu = false; self:UpdateTimer()
        end
        pMenu:Open()
      end
      -- Fire the timer up so the color can fade
      timer.Create(sI, nC, 0,
        function() -- Remove timer when label is invalid
          if(not IsValid(pLab)) then timer.Remove(sI); return end
          local cBar = pLab:GetTextColor()
          cBar.a = math.Clamp(cBar.a - nF, 0, 255)
          pLab:SetTextColor(cBar)
          -- Increase robustness of float arithmetic
          if(cBar.a <= 0) then
            timer.Remove(sI) -- Stop now, panel removal is deferred
            pLab:Remove()
          end
        end)
      -- https://wiki.facepunch.com/gmod/HL2_Sound_List
      if(nS > 0) then -- Play a custom random sound
        surface.PlaySound(tS[math.random(1, nS)])
      end
    else -- Application panel is not present use console
      luapadSetChatDraw(sTxt, sKey) -- Translated, SetConsole does not translate
    end
  else -- Server sends the key and the arguments. The client translates
    local oUsr = select(1, ...)
    if(not IsValid(oUsr)) then return end
    if(not oUsr:IsPlayer()) then return end
    local sP = GLOB_CONFIG.ADDONN[2] -- First vararg is player
    net.Start(sP..".StatusCallback") -- Message indentifier
    net.WriteString(tostring(sFmt or "")) -- Normalize format
    net.WriteString(sKey) -- Everything after the player
    luapadWriteArgs(select(2, ...))
    net.Send(oUsr)
  end
end

--[[
 * Global shared function to show a colored message in the chat
 * Works from both realms. Same arguments as other outputs
 * oUsr > The player to receive the message (ignored on the client)
 * sFmt > Message format. All substitutions are strings
 * sKey > Color key from the status table
 * ...  > The values that match the format string
]]
function luapad.SetChat(oUsr, sFmt, sKey, ...)
  if(not sKey) then return end
  local cDrw = COLOR_STATUS[sKey]
  if(not cDrw) then return end
  if(CLIENT) then -- The prefix is added by the chat draw routine
    local sFmt = language.GetPhrase(tostring(sFmt or ""))
    local bFor = (select("#", ...) > 0)
    local sTxt = (bFor and sFmt:format(getString(...)) or sFmt)
    luapadSetChatDraw(sTxt, sKey)
  else -- Send the key and the arguments. The client translates
    if(not IsValid(oUsr)) then return end
    if(not oUsr:IsPlayer()) then return end
    net.Start(GLOB_CONFIG.ADDONN[2]..".ChatText")
    net.WriteString(tostring(sFmt or ""))
    net.WriteString(sKey)
    luapadWriteArgs(...)
    net.Send(oUsr)
  end
end

--[[
 Generates a Lua based syntax highlighting file
]]
local function luapadSetSyntaxGlobals(bForce)
  -- Generate a syntax highlighting configuration file based on the instance
  local tB, tS = GLOB_CONFIG.DATADR, GLOB_CONFIG.SYNTAX
  if(not file.IsDir(tB[2]..tS[1], "DATA")) then file.CreateDir(tB[2]..tS[1]) end
  local sG = tB[2]..table.concat(tS):format(SERVER and "sv" or "cl")

  local bE, bA = file.Exists(sG, "DATA"), isAutoRenewDue(sG, "DATA")
  if(bE and not bA and not bForce) then return true end

  -- In-memory buffer with the same Write method as a file handle
  local fS = {Write = function(self, row) table.insert(self, tostring(row or "")) end}

  local bS, sE = xpcall(function()
    -- Allocate placeholders for registry elements
    local tMeta, tEnum, tPass = {}, {}, {}
    local tX = FMSYNTAX_HILIGHT.X -- Terminate recurs early
    local sN, sV = FMSYNTAX_HILIGHT.N, FMSYNTAX_HILIGHT.V
    local sI, sH = FMSYNTAX_HILIGHT.I, FMSYNTAX_HILIGHT.H

    local function extractStringKeys(tS, sB)
      if(not istable(tS)) then return {} end
      local tK = table.GetKeys(tS)
      local sP, nD = GLOB_CONFIG.PATTKN, 0
      for aK, aV in pairs(tK) do
        if(not (isstring(aV) and aV:find(sP))) then
          tK[aK] = nil; nD = nD + 1 -- The highlighter can never match this key
        end
      end
      if(luapad.debugmode and sB and nD > 0) then
        luapad.SetConsole("Syntax %s skipped %s non-token keys!", "STAT_WR", sB, nD)
      end
      return table.ClearKeys(tK, false)
    end

     -- Global registry includes itself
    local function exportSyntax(sB, tS, iD, sK)
      local iD, nU = math.max((tonumber(iD) or 0), 0), 0
      if(iD > 5) then return end -- Recursion depth
      if(tPass[tS]) then return end -- Already registered
      tPass[tS] = true -- Mark this table as processed
      local sD = GLOB_CONFIG.DELIMS.V
      local sP, sK = GLOB_CONFIG.PATENM, tostring(sK or "")
      local sU, rU = sB:gsub("^.-%[\"", ""):gsub("\"%]$", "")
      local tK, sC = extractStringKeys(tS, sB), ("\"][\"")
      local tU, bH = sC:Explode(sU), true; nU = (#tU + 1)
      table.sort(tK, function(u, v) return u < v end)
      for iE = 1, #tK do -- Loop alphabetically
        local vK = tK[iE]
        local vE = tS[vK]
        local vO = (iD == 0) and vK or (sK..sD..vK)
        if(isfunction(vE)) then
          if(bH) then bH = false
            fS:Write(sB)
            fS:Write(sH:format(sB))
            fS:Write("\n")
          end
          fS:Write(sB)
          fS:Write(sI:format(vK))
          fS:Write(sV:format("f"))
          fS:Write("\n")
          -- A method with the same name must not replace the global function
          if(iD == 0) then tMeta[vK] = true end
        elseif(istable(vE)) then
          if(not table.IsEmpty(vE) and not tX[vO]) then
            if(bH) then bH = false
              fS:Write(sB)
              fS:Write(sH:format(sB))
              fS:Write("\n")
            end
            if(iD == 0) then tMeta[vK] = true end -- The same for a library
            exportSyntax(sB..sI:format(vK), vE, iD + 1, vO)
          end
        elseif(string.upper(vK) == vK and vK:match(sP)) then
          if(bH) then bH = false
            fS:Write(sB)
            fS:Write(sH:format(sB))
            fS:Write("\n")
          end
          if(rU == 0) then table.insert(tEnum, vK) else
            tU[nU] = vK -- Register local enums
            table.insert(tEnum, table.concat(tU, sC))
          end -- Nothing is replaced no keys registered
        end
      end
    end

    fS:Write("-- This is an automatically generated cache file on the "..(SERVER and "server" or "client").."\n")
    fS:Write("-- The content includes global functions, meta-tables, and enumerations\n")
    fS:Write("-- Don't touch it, or you'll probably mess up your syntax highlighting\n")
    fS:Write("-- The timestamp of this generated file is ["..os.date(GLOB_CONFIG.DATFMT).."]\n")

    fS:Write("\n-- Global functions and libraries\n\n")
    exportSyntax(sN, _G) -- Global registry includes itself

    local nE = #tEnum
    if(nE > 0) then
      fS:Write("\n-- Enumerations\n\n")
      table.sort(tEnum, function(u, v) return u < v end)
      for iE = 1, nE do -- Loop alphabetically
        local sK = tEnum[iE]
        fS:Write(sN)
        fS:Write(sI:format(sK))
        fS:Write(sV:format("e"))
        fS:Write("\n")
      end
    end

    fS:Write("\n-- Meta-tables\n\n")
    -- https://wiki.facepunch.com/gmod/Enums/TYPE
    local sS = "-- Source: [%s][%s]\n"
    local tK = table.GetKeys(FMSYNTAX_METATYP)
    table.sort(tK, function(u, v) return u < v end)
    for iM = 1, #tK do -- Loop alphabetically
      local sC = tK[iM]
      local vM = FMSYNTAX_METATYP[sC]
      if (vM.ID) then -- Type exists in TypeID
        local mM = FindMetaTable(sC)
        if(mM and istable(mM)) then
          local tK, bH = extractStringKeys(mM, sC), true
          for iK = 1, #tK do
            local n = tK[iK]
            local e = mM[n]
            if (isfunction(e) and not tMeta[n]) then
              if(bH) then bH = false
                fS:Write(sS:format(tostring(vM.ID), sC))
              end
              fS:Write(sN)
              fS:Write(sI:format(n))
              fS:Write(sV:format("m"))
              fS:Write("\n"); tMeta[n] = true
            end
          end; if(not bH) then fS:Write("\n") end
        end
      end
    end

    local sQ, sD = GLOB_CONFIG.FMQUOT, GLOB_CONFIG.DATADR[1]
    local sP = sQ:format(GLOB_CONFIG.FFDRPT:format(sD..sG, ""))
    local sC = sQ:format("COMS_"..(SERVER and "SV" or "CL"))
    local sF = sQ:format("Syntax imported: %s")
    local sT = "luapad.SetConsole(%s, %s, %s)\n"
    fS:Write("-- Write a console message for the imported syntax\n")
    fS:Write(sT:format(sF, sC, sP))
  end, debug.traceback)

  if(not bS) then -- The old file on disk is untouched
    luapad.SetConsole("Syntax generation failed: %s", "STAT_ER", sE)
    return false
  end

  if(#fS == 0) then -- Nothing generated: keep the old file
    luapad.SetConsole("Syntax generation produced nothing: %s", "STAT_WR", sG)
    return false
  end

  file.Write(sG, table.concat(fS))
  luapad.SetConsole("Syntax globals generated: %s", "STAT_OK", sG)
  return true
end

--[[
 * Runs a syntax file from the DATA folder in a sandbox
 * Never "GAME", so download/ is never involved
 * The file can only fill luapad._sG and log to the console
 * sR > "cl" or "sv", which realm's tokens the file holds
 * Client-side syntax: This is generated direly on the client
 *   machine regardless of a connection to a server or not
 * Server-side file is supposed to be generated in single
 *   player because it is very dangerous to be networked via
 *   remote Lua code execution in the downloads the folder
 *   The attacker can potentially inject a harmful source code
 *   That's why server side is generated in SP then loaded if present
 * Return: Boolean success status
]]
local function luapadLoadSyntax(sR)
  local sF = GLOB_CONFIG.DATADR[2]..table.concat(GLOB_CONFIG.SYNTAX):format(sR)
  local sC = file.Read(sF, "DATA"); if(not sC) then return false end
  local fC = CompileString(sC, sF, false); if(not isfunction(fC)) then
    luapad.SetConsole("Syntax compile error: %s", "STAT_ER", fC); return false end
  luapad._sG = luapad._sG or {} -- Get a reference to the current highlight
  setfenv(fC, {luapad = {_sG = luapad._sG, SetConsole = luapad.SetConsole}})
  local bS, sE = xpcall(fC, debug.traceback); if(not bS) then -- Run the custom highlight code
    luapad.SetConsole("Syntax runtime error: %s", "STAT_ER", sE); return false
  end; return true
end

-- Load the client tokens. When present the server tokens also
local function luapadSyntaxInit(pPly, sCmd, tArg)
  local bForce = (sCmd ~= nil) -- Console command forces renewal
  if(SERVER) then -- The server only produces the file for the SP / listen host client
    if(not game.IsDedicated()) then luapadSetSyntaxGlobals(bForce) end
    return
  end
  -- Drop stale tokens. Keep the table reference the editor may hold
  if(luapad._sG) then table.Empty(luapad._sG) end
  luapadSetSyntaxGlobals(bForce) -- Client tokens, generated after everything has loaded
  if(luapadLoadSyntax("cl")) then -- Try to load the client generated tokens
    luapadLoadSyntax("sv") -- Present only in SP or on a listen server host
  else -- Client tokens environment file is missing. Load the addon fallback
    include(GLOB_CONFIG.DATADR[2].."syntax_globals.lua") -- Shipped tokens fallback
  end
end

-- Load the highlighting tokens using various events after the game has been started
if(GAMEMODE) then
  luapadSyntaxInit() -- Lua refresh: The game is already running
else
  hook.Remove("InitPostEntity", GLOB_CONFIG.ADDONN[2]..".SyntaxLoad")
  hook.Add("InitPostEntity", GLOB_CONFIG.ADDONN[2]..".SyntaxLoad", luapadSyntaxInit)
end

if(CLIENT) then
  concommand.Add(GLOB_CONFIG.ADDONN[2].."_syntax_reload", luapadSyntaxInit) -- Console command
end

if (SERVER) then
  util.AddNetworkString(GLOB_CONFIG.ADDONN[2]..".Upload")
  util.AddNetworkString(GLOB_CONFIG.ADDONN[2]..".ChatText")
  util.AddNetworkString(GLOB_CONFIG.ADDONN[2]..".UploadClient")
  util.AddNetworkString(GLOB_CONFIG.ADDONN[2]..".AdminSetting")
  util.AddNetworkString(GLOB_CONFIG.ADDONN[2]..".BroadcastUsers")
  util.AddNetworkString(GLOB_CONFIG.ADDONN[2]..".StatusCallback")

  if (luapad.forcedownload) then
    AddCSLuaFile("autorun/luapad.lua")
    AddCSLuaFile("vgui/luapad_editor.lua")
    AddCSLuaFile("luapad/syntax_globals.lua")
  end

  -- https://www.1001fonts.com/monospaced+programming-fonts.html
  local tFon = file.Find(GLOB_CONFIG.ADDFON.B:format("luapad_*.ttf"), "GAME")
  if(tFon and istable(tFon) and tFon[1]) then
    for iF = 1, #tFon do local sF = tFon[iF]
      if(sF:match(GLOB_CONFIG.ADDFON.V)) then
        resource.AddSingleFile(GLOB_CONFIG.ADDFON.B:format(tFon[iF]))
      end
    end
  end

  -- The server owners can write their own custom welcome files
  if(file.Exists(GLOB_CONFIG.DATADR[2].."welcome.txt", "DATA")) then
    resource.AddSingleFile(table.concat(GLOB_CONFIG.DATADR).."welcome.txt")
  end

  -- The server owners can write their own custom about files
  if(file.Exists(GLOB_CONFIG.DATADR[2].."about.txt", "DATA")) then
    resource.AddSingleFile(table.concat(GLOB_CONFIG.DATADR).."about.txt")
  end

  net.Receive(GLOB_CONFIG.ADDONN[2]..".AdminSetting",
    function(len, ply) -- Always admin, regardless of `luapad_adminonly`
      if(not canUserAccess(ply, true)) then return end
      local tC = GLOB_CONFIG.VARADM
      local nN, nU, nC = net.ReadUInt(8), 0, #tC

      if(nN > nC) then
        luapad.SetStatus("luapad.settings.admin.overflow", "COMS_ER", ply, nN, nC)
        return
      end

      for iD = 1, nN do
        local sN, sV = net.ReadString(), net.ReadString()
        local vC = nil -- Search for the convar in the whitelist
        for iC = 1, nC do
          if(tC[iC]:GetName() == sN) then vC = tC[iC]; break end
        end
        if(vC) then
          local nL, nH, bU = vC:GetMin(), vC:GetMax(), false
          local vV = sV -- String convars take the value as is
          if(nL or nH) then vV = tonumber(sV) -- Numeric convars are clamped
            if(vV) then
              vV = math.Clamp(vV, nL or vV, nH or vV)
              bU = (tonumber(vC:GetString()) ~= vV)
            end
          else
            bU = (vV ~= vC:GetString())
          end
          if(bU) then nU = nU + 1
            RunConsoleCommand(sN, tostring(vV))
            luapad.SetConsole("Admin %s changed [%s] to [%s]", "COMS_SV", ply:Nick(), sN, vV)
          end
        end
      end

      if(nU > 0) then -- Report back to the panel status bar
        luapad.SetStatus("luapad.settings.admin.updated", "COMS_OK", ply, nU, nN)
      else
        luapad.SetStatus("luapad.settings.admin.current", "COMS_WR", ply)
      end
    end)

  net.Receive(GLOB_CONFIG.ADDONN[2]..".Upload",
    function(len, ply)
      -- Super-admins only. A denied player gets the throttled chat message
      -- and its payload is never read from the net message
      if(not canUserAccess(ply, true)) then return end

      local sS, sI = net.ReadString(), net.ReadString()
      local bC = net.ReadBool()
      local sK, sE, cM, vA -- Phrase key, console text, color, argument

      local oR = CompileString(sS, sI, false)
      if(isfunction(oR)) then -- Compiled successfully
        local bS, sR = xpcall(oR, debug.traceback)
        if bS then -- The code executes successfully
          sK, sE, cM, vA = "luapad.execute.ok", "Execute %s successfully!", "COMS_SV", sI
        else -- The code gives an error at runtime
          sK, sE, cM, vA = "luapad.execute.runtime", "Runtime error: %s", "COMS_ER", sR
        end
      else -- Error during compilation
        sK, sE, cM, vA = "luapad.execute.compile", "Compilation error: %s", "COMS_ER", oR
      end

      if(bC) then -- The server console has no language library
        luapad.SetConsole(sE, cM, vA)
      else -- The client translates the key
        luapad.SetStatus(sK, cM, ply, vA)
      end
    end)

  net.Receive(GLOB_CONFIG.ADDONN[2]..".UploadClient",
    function(len, ply)
      -- Super admins only. Same gated denial as above
      if(not canUserAccess(ply, true)) then return end

      local sP = GLOB_CONFIG.ADDONN[2]
      local sS, sI = net.ReadString(), net.ReadString()

      net.Start(sP..".BroadcastUsers")
      net.WriteString(sS)
      net.WriteString(sI)
      net.Broadcast()

      -- Sent the status back to the client with the opened panel
      luapad.SetStatus("luapad.execute.broadcast", "COMS_OK", ply, sI)
    end)

  return
end

if (CLIENT) then

  net.Receive(GLOB_CONFIG.ADDONN[2]..".ChatText",
    function()
      local sF, sK = net.ReadString(), net.ReadString()
      luapad.SetChat(nil, sF, sK, luapadReadArgs())
    end)

  net.Receive(GLOB_CONFIG.ADDONN[2]..".BroadcastUsers",
    function(len)
      runScriptHandler(net.ReadString(), net.ReadString(), luapad.SetConsole, true)
    end)

  net.Receive(GLOB_CONFIG.ADDONN[2]..".StatusCallback",
    function() -- Output in the client panel
      local sF, sK = net.ReadString(), net.ReadString()
      luapad.SetStatus(sF, sK, luapadReadArgs())
    end)
end

function luapad.About()
  if(SERVER) then return end

  local sD = GLOB_CONFIG.DATADR[2]
  if (not file.Exists(sD.."about.txt", "DATA")) then
    return
  end

  luapad.AddTab("about.txt", file.Read(sD.."about.txt", "DATA"), table.concat(GLOB_CONFIG.DATADR), nil, "comment")
end


--[[
 * Shows a standard confirmation dialog window
 * sMsg > The already translated message being send to the user
 * sTxt > Enable text entry and fill it with this value
 * ...  > Button pairs in order: label, function (the function is optional)
 *        Labels are already translated by the caller
 *        Option 1 also runs when Enter is pressed in the text entry
]]
function luapad.ShowConfirmDialog(sMsg, sTxt, ...)
  if(SERVER) then return end

  -- Collect the button options as label/function pairs
  local tB, tA, nA = {}, table.Pack(...)
  for iD = 1, nA, 2 do
    table.insert(tB, {L = tA[iD], F = tA[iD + 1]})
  end

  local pFrame = vgui.Create("DFrame")
  if(not IsValid(pFrame)) then return end

  pFrame:SetTitle(language.GetPhrase("luapad.dialog.title"):format(GLOB_CONFIG.ADDONN[1]))
  pFrame:SetDraggable(false)
  pFrame:ShowCloseButton(false)
  pFrame:SetBackgroundBlur(true)
  pFrame:SetDrawOnTop(true)

  local pSors = vgui.Create("DPanel", pFrame)
  if(not IsValid(pSors)) then return end

  pSors:SetPaintBackground(false)

  local pText
  local pMesg = vgui.Create("DLabel", pSors)
  if(not IsValid(pMesg)) then return end

  pMesg:SetText(tostring(sMsg or ""))
  pMesg:SizeToContents()
  pMesg:SetContentAlignment(5)
  pMesg:SetTextColor(color_white)

  --[[
   * Closes the dialog and runs the option function
   * The first option reports as accept, the rest as cancel
   * iD > Option index
   * sK > Error phrase key override (text entry Enter)
  ]]
  local function runOption(iD, sK)
    local tO = tB[iD]
    local vV = (pText and pText:GetValue() or nil) -- Read before the frame closes
    pFrame:Close()
    if(not isfunction(tO.F)) then return end -- Plain close button
    local sP = ((iD == 1) and "accept" or "cancel")
    if(pText) then
      local bS, sE = pcall(tO.F, vV); if(not bS) then
        luapad.SetStatus(sK or ("luapad.dialog."..sP.."_val_err"), "STAT_ER", vV, sE) end
    else
      local bS, sE = pcall(tO.F); if(not bS) then
        luapad.SetStatus("luapad.dialog."..sP.."_err", "STAT_ER", sE) end
    end
  end

  if(luapad.IsHere(sTxt)) then
    pText = vgui.Create("DTextEntry", pSors)
    if(not IsValid(pText)) then return end

    pText:SetText(tostring(sTxt or ""))
    pText.OnEnter = function() runOption(1, "luapad.dialog.enter_err") end
  end

  local pBase = vgui.Create("DPanel", pFrame)
  if(not IsValid(pBase)) then return end

  pBase:SetTall(30)
  pBase:SetPaintBackground(false)

  -- Lay out the buttons left to right in the option order
  local nX = 5
  for iD = 1, #tB do
    local pB = vgui.Create("DButton", pBase)
    if(not IsValid(pB)) then return end
    pB:SetText(tostring(tB[iD].L or iD))
    pB:SizeToContents()
    pB:SetTall(20)
    pB:SetWide(pB:GetWide() + 20)
    pB:SetPos(nX, 5)
    pB.DoClick = function() runOption(iD) end
    nX = nX + pB:GetWide() + 5
  end

  pBase:SetWide(nX)

  local nW, nH = pMesg:GetSize()
  nW = math.max(nW, 400, nX) -- Many options must still fit

  pFrame:SetSize(nW + 50, nH + 25 + 75 + 10)
  pFrame:Center()

  pSors:StretchToParent(5, 25, 5, 45)
  pMesg:StretchToParent(5, 5, 5, 35)

  if(pText) then
    pText:StretchToParent(5, nil, 5, nil)
    pText:AlignBottom(5)
    pText:RequestFocus()
    pText:SelectAllText(true)
  end

  pBase:CenterHorizontal()
  pBase:AlignBottom(8)

  pFrame:MakePopup()
  pFrame:DoModal()

  return pFrame
end

--[[
 * Normalizes a path to the gmod file system
 * sOrg > The path to be checked and converted
 * fP   > Flag if the `sP` is relative to the data folder
 * sP   > Converted path for accessing the data folder
 * oP   > Original converted path relative to the game folder
]]
function luapad.GetPath(sOrg)
  local tP, fP, sP, oP = PATPATH_CONVERT
  local sD = (table.concat(GLOB_CONFIG.DATADR))
  local sB = tostring(sOrg or sD)
        sB = ((sB == "") and sD or sB)
  -- Copy of the path origin and convert it
  for iP = 1, #tP do
    sB = string.gsub(sB, unpack(tP[iP]))
  end
  -- Check if we are in the data/ folder and remove
  fP, sP, oP = false, sB.."/", sB.."/"
  -- Is the path is relative to the data folder
  if(string.find(sP, tP.Sors[1]) == 1) then
    fP, sP = true, string.gsub(sP, unpack(tP.Sors))
  end
  -- Return the normalized path and flag
  return fP, sP, oP
end

function luapad.Clear()
  if(SERVER) then return end
  if(IsValid(luapad.Frame)) then
    luapad.Frame:Close()
  end
  if(IsValid(luapad.Frame)) then
    luapad.Frame:Remove()
  end
  luapad.Frame = nil
end

function luapad.EqualizeThemeTab(vTre, sT)
  if(SERVER) then return end
  local bSe = input.IsKeyDown(KEY_LSHIFT)
  local bSr = input.IsKeyDown(KEY_RSHIFT)
  if(not (bSe or bSr)) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  local iT, pT = pS:GetTabIndex(vTre)
  if(not iT) then return end
  if(not IsValid(pT)) then return end
  -- Global theme is provided and updated
  local tI = pS:GetItems()
  local pA = pT:GetTextArea()
  local sN = pT:GetStreamInfo().Teme
  for iD = 1, #tI do
    if(iD ~= iT) then -- Our tab is updated
      local tP = tI[iD] -- Index the tab
      local cT = tP.Tab -- Refer the panel
      if(IsValid(cT)) then -- Apply theme
        local cA = cT:GetTextArea()
        cA:SetThemeArea(pA)
      end
    end
  end
  if(isstring(sT) and luapad.IsHere(sT)) then
    RunConsoleCommand(VAR_THM:GetName(), sT)
    luapad.SetStatus("luapad.theme.global", "STAT_OK", sN)
  else
    luapad.SetStatus("luapad.theme.all_tabs", "STAT_OK", sN)
  end
end

function luapad.SaveTabs()
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  local tN, tW = GLOB_CONFIG.SAVTNS, {}
  local tI = pS:GetItems()
  local aT, nI = pS:GetActiveTab(), #tI
  local sEx = GLOB_CONFIG.DELIMS.I
  if(nI == 0) then -- There is nothing to export. Report OK an bail out
    luapad.SetStatus("luapad.tabs.export_ne", "STAT_OK")
    return -- No need to process everything else when there is no file
  end
  for iD = 1, nI do
    local tP = tI[iD]
    local pT = tP.Tab
    if(IsValid(pT)) then
      local tS, tO = pT:GetStreamInfo(), {}
      for iN = 1, #tN do
        local sI = tN[iN]
        local vV = tS[sI] -- Booleans are stored as text
        local sV = ((vV == nil) and "" or tostring(vV))
        if(pT == aT and iN == 1) then
          sV = "*" .. sV -- Concat an asterisk
        end -- Active tab is marked with asterisk
        table.insert(tO, sV) -- Register value
      end -- Insert generated table in the output
      table.insert(tW, table.concat(tO, sEx))
    end
  end
  -- Generate a tabs save configuration file
  local tB, tS = GLOB_CONFIG.DATADR, GLOB_CONFIG.SAVTAB
  local sD, sP, sN = table.concat(tB), unpack(tS)
  local bB, sB, oB = luapad.GetPath(sD..sP)
  if(not bB) then  -- File not found then bail out
    luapad.SetStatus("luapad.tabs.export_na", "STAT_ER", oB, sN)
    return -- No need to process everything else when there is no file
  end
  if(not file.IsDir(sB, "DATA")) then file.CreateDir(sB) end
  file.Write(sB..sN, table.concat(tW, "\n"))
  luapad.SetStatus("luapad.tabs.export_ok", "STAT_OK", oB, sN)
end

--[[
 * Loads the tabs form the configuration snapshot
 * If a tab is loaded from the game folder it must be read only
]]
function luapad.LoadTabs()
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  -- Read the saved tabs file and load the related files
  local tB, tS = GLOB_CONFIG.DATADR, GLOB_CONFIG.SAVTAB
  local sD, sP, sN = table.concat(tB), unpack(tS)
  local bB, sB, oB = luapad.GetPath(sD..sP)
  if(not bB) then  -- File not found then bail out
    luapad.SetStatus("luapad.tabs.import_na", "STAT_ER", oB, sN)
    return -- No need to process everything else when there is no file
  end
  if(not file.IsDir(sB, "DATA")) then file.CreateDir(sB) end
  local sF = file.Read(sB..sN, "DATA")
  if(not sF) then  -- File not found then bail out
    luapad.SetStatus("luapad.tabs.import_miss", "STAT_ER", oB, sN)
    return -- No need to process everything else when there is no file
  end
  luapad.CloseTabAll() -- The * symbol is invalid for a file name
  local tD = GLOB_CONFIG.DELIMS
  local tW, aT, nS  = tD.N:Explode(sF, true), nil, 0
  for iD = 1, #tW do -- Basically we have one tab on one line
    local tO = tD.I:Explode(tW[iD]) -- Empty lines are excluded
    local bA = (string.sub(tO[1], 1, 1) == "*") -- File name starts with * when active
    if(bA) then tO[1] = string.sub(tO[1], 2, -1) end
    local bB, sB, oB, pT = luapad.GetPath(tO[2])
    if(luapad.IsHere(tO[1]) and luapad.IsHere(tO[2])) then -- No name to identify the file
      if(not canOperateIn(oB)) then nS = nS + 1 -- Same restriction as the file browser
        luapad.SetConsole("Saved tab [%s] skipped (restricted): %s%s", "STAT_WR", iD, oB, tO[1])
      elseif(bB) then -- Load a tab relative to the data folder
        pT = luapad.AddTab(tO[1], file.Read(sB..tO[1], "DATA"), oB, unpack(tO, 3))
      else -- Load a tab relative to the game folder
        pT = luapad.AddTab(tO[1], file.Read(oB..tO[1], "GAME"), oB, unpack(tO, 3))
      end -- Store the last tab found as active tab reference
      aT = ((bA and IsValid(pT)) and pT or aT)
    end
  end
  -- If a tab is marked as active set the last one marked
  if(aT and IsValid(aT)) then
    pS:SetActiveTab(aT)
    pS:SetActiveTabToTitle()
  end
  -- Show the tab status in case some are skipped
  if(nS > 0) then
    luapad.SetStatus("luapad.tabs.load_skip", "STAT_WR", oB, sN, nS)
  else
    luapad.SetStatus("luapad.tabs.import_ok", "STAT_OK", oB, sN)
  end
end

function luapad.Toggle()
  if(SERVER or not canUserAccess(LocalPlayer())) then return end

  if(IsValid(luapad.Frame)) then
    if(luapad.debugmode) then
      luapad.Frame:Close()
      luapad.Frame = nil
    else
      luapad.Frame:SetVisible(not luapad.Frame:IsVisible())
      return
    end
  end

  -- Build it, if it doesn't exist
  local nW, nH = ScrW(), ScrH()
  luapad.Frame = vgui.Create("DFrame")
  if(not IsValid(luapad.Frame)) then
    luapad.SetConsole("Failed creating the main frame!", "STAT_ER"); return
  end
  local mB = GLOB_CONFIG.PANLSZ
  local mR = (1 - mB) / 2
  local sW, sH = mB * nW, mB * nH
  local pW, pH = mR * nW, mR * nH
  luapad.Frame:SetSize(sW, sH)
  luapad.Frame:SetPos(pW, pH)
  luapad.Frame:SetTitle(GLOB_CONFIG.ADDONN[1])
  luapad.Frame:SetVisible(true)
  luapad.Frame:ShowCloseButton(true)
  luapad.Frame:SetIcon(luapad.ToIcon("application_xp_terminal"))
  function luapad.Frame:CloseSettings()
    -- Remove the open settings for user
    if(IsValid(luapad.UserSetting)) then
      luapad.UserSetting:Close()
    end
    if(IsValid(luapad.UserSetting)) then
      luapad.UserSetting:Remove()
    end; luapad.UserSetting = nil
    -- Remove the open settings for admin
    if(IsValid(luapad.AdminSetting)) then
      luapad.AdminSetting:Close()
    end
    if(IsValid(luapad.AdminSetting)) then
      luapad.AdminSetting:Remove()
    end; luapad.AdminSetting = nil
  end
  -- Configure debug mode panel close
  if(luapad.debugmode) then
    luapad.Frame:SetDeleteOnClose(true)
    function luapad.Frame:OnClose()
      self:SetVisible(false)
      self:CloseSettings()
      luapad.CloseSearch()
      luapad.SaveTabs()
    end
  else
    luapad.Frame:SetDeleteOnClose(false)
    function luapad.Frame:OnClose()
      self:SetVisible(true)
      self:CloseSettings()
      luapad.CloseSearch()
      luapad.SaveTabs()
      luapad.Toggle()
    end -- Thanks Microosoft -SparkZ
  end

  luapad.Frame:MakePopup()

  luapad.Toolbar = vgui.Create("DIconLayout", luapad.Frame)
  if(not IsValid(luapad.Toolbar)) then
    luapad.SetConsole("Failed creating an icon layout!", "STAT_ER")
    luapad.Frame:Remove(); return
  end
  luapad.Toolbar:SetPos(5, 30)
  luapad.Toolbar:SetSize(luapad.Frame:GetWide() - 6, 25)
  luapad.Toolbar:SetSpaceX(5)
  luapad.Toolbar:SetSpaceY(5)
  luapad.Toolbar:SetLayoutDir(TOP)
  luapad.Toolbar:DockPadding(2,2,2,2)
  luapad.Toolbar:Dock(TOP)
  luapad.Toolbar:SetStretchWidth(true)
  luapad.Toolbar:SetStretchHeight(false)

  local nX, nY = luapad.Toolbar:GetPos()
  local nW, nH = luapad.Toolbar:GetSize()
  local oW, oH = luapad.Frame:GetSize()
  luapad.PropertySheet = vgui.Create("DPropertySheet", luapad.Frame)
  if(not IsValid(luapad.PropertySheet)) then
    luapad.SetConsole("Failed creating a property sheet!", "STAT_ER")
    luapad.Frame:Remove(); return
  end
  luapad.PropertySheet:SetPos(5, nY + nH + 15)
  luapad.PropertySheet:SetSize(oW - 6, oH - 80)
  luapad.PropertySheet:SetPadding(2)
  luapad.PropertySheet:SetFadeTime(0)
  luapad.PropertySheet:DockPadding(2,2,2,2)
  luapad.PropertySheet:Dock(TOP)

  function luapad.PropertySheet:OnActiveTabChanged(pO, pN)
    local sN = GLOB_CONFIG.ADDONN[1]
    if(IsValid(pN)) then
      local tS = pN:GetPanel():GetStreamInfo()
      local sA = GLOB_CONFIG.FFDRPT:format(tS.Path, tS.Name)
      luapad.Frame:SetTitle(sN .. ": " .. sA)
    elseif(IsValid(pO)) then
      local tS = pO:GetPanel():GetStreamInfo()
      local sA = GLOB_CONFIG.FFDRPT:format(tS.Path, tS.Name)
      luapad.Frame:SetTitle(sN .. ": " .. sA)
    else
      local pA = self:GetTabSwitch()
      if(not IsValid(pA)) then return end
      local tS = pA:GetPanel():GetStreamInfo()
      local sA = GLOB_CONFIG.FFDRPT:format(tS.Path, tS.Name)
      luapad.Frame:SetTitle(sN .. ": " .. sA)
    end
  end

  function luapad.PropertySheet:SetActiveTabToTitle()
    local pA = self:GetActiveTab()
    if(not IsValid(pA)) then return end
    local sN = GLOB_CONFIG.ADDONN[1]
    local tS = pA:GetPanel():GetStreamInfo()
    local sA = GLOB_CONFIG.FFDRPT:format(tS.Path, tS.Name)
    luapad.Frame:SetTitle(sN .. ": " .. sA)
  end

  function luapad.PropertySheet:GetTabIndex(vTre, iOrg, bNop)
    if(IsValid(vTre)) then -- Valid panel
      local tI = self:GetItems()
      local iS = math.max((tonumber(iOrg) or 1), 1)
      local iE = #tI; if(iE == 0) then return nil end
      for iT = iS, iE do -- Try to match reference
        local tP = tI[iT] -- Try to index the item
        local vT = tP.Tab -- Try to index the tab
        local bT = IsValid(vT) -- Validate tab entry
        if(bT and vT == vTre) then return iT, vT end
      end; return nil -- Tab is not found in items
    elseif(isnumber(vTre)) then -- Tab index
      local iT = math.floor(vTre)
      if(iT <= 0) then return nil end
      local tI = self:GetItems() -- Read items
      local tP = tI[iT] -- Try to index the item
      if(not tP) then return nil end
      local vT = tP.Tab -- Try to index the tab
      if(not IsValid(vT)) then return nil end
      return iT, vT -- Return tab and index
    elseif(isstring(vTre)) then -- Tab index
      if(vTre == "") then return end -- Empty string
      local tI = self:GetItems() -- Loop the tab items
      local iS = math.max((tonumber(iOrg) or 1), 1)
      local iE = #tI; if(iE == 0) then return nil end
      for iT = iS, iE do -- Try to match some info string
        local tP = tI[iT] -- Try to index the item
        local vT = tP.Tab -- Try to index the tab
        if(IsValid(vT)) then -- Only check valid tabs
          local tS = vT:GetStreamInfo() -- Read stream info
          local sO = tS.Path .. tS.Name -- Generate file origin
          local sN, sT = tS.Name, tS.Term -- Extract term and name
          if(sT and sT:find(vTre, 1, bNop)) then return iT, vT end
          if(sO and sO:find(vTre, 1, bNop)) then return iT, vT end
          if(sN and sN:find(vTre, 1, bNop)) then return iT, vT end
        end -- This tab did not match the provided string
      end; return nil -- Tab is not found in items
    else return nil end
  end

  function luapad.PropertySheet:GetTabSwitch(vTre, ...)
    if(luapad.IsHere(vTre)) then -- There is an argument
      local iT, pT = self:GetTabIndex(vTre, ...)
      if(not iT) then return nil end
      return pT -- The argument is validated
    else
      local pT = self:GetActiveTab()
      if(not IsValid(pT)) then return nil end
      return pT -- No argument use active
    end
  end

  local oW, oH = luapad.Frame:GetSize()
  luapad.Statusbar = vgui.Create("DIconLayout", luapad.Frame)
  if(not IsValid(luapad.Statusbar)) then
    luapad.SetConsole("Failed creating status bar!", "STAT_ER")
    luapad.Frame:Remove(); return
  end
  luapad.Statusbar:SetPos(3, oH - 22)
  luapad.Statusbar:SetSize(oW - 6, 22)
  luapad.Statusbar:SetSpaceX(1)
  luapad.Statusbar:SetSpaceY(1)
  luapad.Statusbar:SetLayoutDir(LEFT)
  luapad.Statusbar:SetStretchWidth(true)
  luapad.Statusbar:SetStretchHeight(false)
  luapad.Statusbar.PerformLayout = luapad.Toolbar.PerformLayout
  luapad.Statusbar:DockMargin(5,5,5,5)
  luapad.Statusbar:DockPadding(2,2,2,2)
  luapad.Statusbar:Dock(TOP)
  luapad.Statusbar:InvalidateLayout(true)

  luapad.AddToolbarItem("luapad.toolbar.tip.new"       , "page_add"   , luapad.NewTab    , luapad.NewTabActive)
  luapad.AddToolbarItem("luapad.toolbar.tip.open"      , "folder_page", luapad.OpenScript, luapad.OpenBrowseMenu)
  luapad.AddToolbarItem("luapad.toolbar.tip.save"      , "disk"       , luapad.SaveScript, luapad.SaveAll)
  luapad.AddToolbarItem("luapad.toolbar.tip.saveas"    , "page_save"  , luapad.SaveAsScript)
  luapad.AddToolbarSpacer()
  luapad.AddToolbarItem("luapad.toolbar.tip.search" , "find"            , luapad.OpenSearch, function() luapad.OpenSearch(nil, "replace") end)
  luapad.AddToolbarItem("luapad.toolbar.tip.edit"   , "script_edit"     , luapad.OpenEditMenu    , luapad.OpenOrderMenu)
  luapad.AddToolbarItem("luapad.toolbar.tip.execute", "script_lightning", luapad.RunScriptClient , luapad.OpenExecuteMenu)
  luapad.AddToolbarItem("luapad.toolbar.tip.refresh", "page_refresh"    , luapad.RefreshTabActive, luapad.OpenRefreshMenu)
  luapad.AddToolbarItem("luapad.toolbar.tip.close"  , "page_delete"     , luapad.CloseTabActive  , luapad.OpenCloseMenu)
  luapad.AddToolbarSpacer()
  luapad.AddToolbarItem("luapad.toolbar.tip.settings", "cog", luapad.OpenSettingsUser, luapad.OpenSettingsAdmin)
  luapad.AddToolbarItem("luapad.toolbar.tip.font", "style", luapad.SetFontEntry, luapad.OpenFontMenu)
  luapad.AddToolbarItem("luapad.toolbar.tip.theme", "folder_palette", luapad.SetThemeEntry, luapad.OpenThemeMenu)
  luapad.AddToolbarItem("luapad.toolbar.tip.select" , "tab"       , luapad.OpenTabsMenu, luapad.OpenSortMenu)
  luapad.AddToolbarItem("luapad.toolbar.tip.tabs"   , "briefcase" , luapad.LoadTabs, luapad.SaveTabs)

  if (file.Exists(GLOB_CONFIG.DATADR[2]..table.concat(GLOB_CONFIG.SAVTAB), "DATA")) then
    luapad.LoadTabs()
  elseif (file.Exists(GLOB_CONFIG.DATADR[2].."welcome.txt", "DATA")) then
    luapad.AddTab("welcome.txt", file.Read(GLOB_CONFIG.DATADR[2].."welcome.txt", "DATA"), table.concat(GLOB_CONFIG.DATADR), nil, "bell")
  else
    luapad.NewTab()
  end

  luapad.PropertySheet:InvalidateLayout(true)
  luapad.Toolbar:InvalidateLayout(true)
end

--[[
 * This can add a custom item to the toolbar that adds custom behavior
 * vTip      > Tooltip used for help text (phrase key or plain text)
 * sIco      > Image icon to be displayed with
 * act(LRMD) > Action functions done by the user mouse
]]
function luapad.AddToolbarItem(vTip, sIco, actL, actR, actM, actD)
  if(SERVER) then return end

  local pB = luapad.Toolbar
  if(not IsValid(pB)) then return end

  local pBut, nS = pB:Add("DImageButton"), 22
  if(not IsValid(pBut)) then return end
  -- Configure image and help text
  pBut:SetImage(luapad.ToIcon(sIco or "lightning"))
  if(luapad.IsHere(vTip)) then -- Phrase key or plain text for custom items
    pBut:SetTooltip(language.GetPhrase(tostring(vTip)))
  end
  pBut:SetSize(nS, nS) -- Make the button a square image that runs functions
  -- Do not pass the button reference here unless the button must be changed
  if(actL) then
    function pBut:DoClick()
      local bS, sE = xpcall(actL, debug.traceback); if(not bS) then
        luapad.SetStatus("luapad.toolbar.lclick_err", "STAT_ER", pBut:GetTooltip(), sE) end
    end
  end
  if(actR) then
    function pBut:DoRightClick()
      local bS, sE = xpcall(actR, debug.traceback); if(not bS) then
        luapad.SetStatus("luapad.toolbar.rclick_err", "STAT_ER", pBut:GetTooltip(), sE) end
    end
  end
  if(actM) then
    function pBut:DoMiddleClick()
      local bS, sE = xpcall(actM, debug.traceback); if(not bS) then
        luapad.SetStatus("luapad.toolbar.mclick_err", "STAT_ER", pBut:GetTooltip(), sE) end
    end
  end
  if(actD) then
    function pBut:DoDoubleClick()
      local bS, sE = xpcall(actD, debug.traceback); if(not bS) then
        luapad.SetStatus("luapad.toolbar.dclick_err", "STAT_ER", pBut:GetTooltip(), sE) end
    end
  end

  return pBut
end

function luapad.AddToolbarSpacer()
  if(SERVER) then return end

  local pLab = luapad.Toolbar:Add("DLabel")
  if(not IsValid(pLab)) then return end

  pLab:SetText(" "..GLOB_CONFIG.DELIMS.V.." ")
  pLab:SizeToContents()

  return pLab
end

--[[
 * Closes a tab via term, name or full path
 * Closes only one tab if matched
]]
function luapad.CloseTabName(name, nopat)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  -- Check the property sheet tab
  local tI = pS:GetItems()
  local nI = #tI
  if(nI == 0) then -- Is there anything to close
    return -- There is nothing to close currently
  else -- At least one tab is available check its info
    local sT = tostring(name or "")
    local iT, pT = pS:GetTabIndex(sT, 1, nopat)
    if(not iT) then return end -- No such tab do nothing
    if(nI > 1) then
      pS:CloseTab(pT, true)
    else
      luapad.CloseTabAll()
    end
    pS:InvalidateLayout()
  end
end

--[[
 * Closes the tab by view panel reference
 * vTre > The tab reference that must be closed
]]
function luapad.CloseTabView(vTre)
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local iT, pT = pS:GetTabIndex(vTre)
  if(not iT) then return end

  -- Avoid triggering active tab close
  local aT = pS:GetActiveTab()
  if(aT == pT) then
    luapad.CloseTabActive()
    return
  end

  local tI = pS:GetItems()

  if(#tI == 1) then
    luapad.CloseTabAll()
  else
    pS:CloseTab(pT, true)
  end

  pS:InvalidateLayout()
end

--[[
 * Closes all tabs to the left
 * No tabs are found the index is empty
 * vTre > The tab to use as reference
 * bInc > Close also the reference tab
]]
function luapad.CloseTabLeft(vTre, bInc)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  local iT = pS:GetTabIndex(vTre)
  if(not iT) then return end
  if(not bInc) then iT = iT - 1 end
  local tI = pS:GetItems()
  if(iT <= 0) then return end
  -- Calculated closed tabs count
  local cT, nT = tI[1].Tab, iT
  -- Close all to the left including last
  if(iT == #tI) then
    luapad.CloseTabAll(); return
  end
  pS:SetActiveTab(tI[iT + 1].Tab)
  -- Clear all inactive tabs
  while(tI[1] and IsValid(cT)) do
    -- Remove a tab and register it
    pS:CloseTab(cT, true); nT = nT - 1
    if(nT <= 0) then break end
    cT = tI[1].Tab
  end
end

--[[
 * Closes all tabs to the right
 * No tabs are found the index is empty
 * vTre > The tab to use as reference
 * bInc > Close also the reference tab
]]
function luapad.CloseTabRight(vTre, bInc)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  local iT = pS:GetTabIndex(vTre)
  if(not iT) then return end
  if(not bInc) then iT = iT + 1 end
  local tI = pS:GetItems()
  if(iT > #tI) then return end
  -- Calculated closed tabs count
  local nT = (#tI - iT + 1)
  -- Close all to the right including 1-st
  if(iT == 1) then
    luapad.CloseTabAll(); return
  end
  pS:SetActiveTab(tI[iT - 1].Tab)
  -- Clear all inactive tabs
  local cT = tI[iT].Tab
  while(tI[iT] and IsValid(cT) and nT > 0) do
    -- Remove a tab and register it
    pS:CloseTab(cT, true); nT = nT - 1
    if(nT <= 0) then break end
    cT = tI[iT].Tab
  end
end

--[[
 * Closes the active tab
]]
function luapad.CloseTabActive()
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local tI = pS:GetItems()
  local nT = #tI

  if(nT == 0) then
    return
  elseif(nT == 1) then
    luapad.CloseTabAll()
  else
    local aT = pS:GetActiveTab()
    local iT = pS:GetTabIndex(aT)

    if(not IsValid(aT)) then return end
    if(not iT) then return end

    if(iT == 1) then
      pS:SetActiveTab(tI[2].Tab)
    else -- Avoid triggering active tab close
      pS:SetActiveTab(tI[iT - 1].Tab)
    end

    pS:CloseTab(aT, true)
    pS:InvalidateLayout()
  end
end

--[[
 * Closes Other tabs
 * vTre > The tab that must remain open
]]
function luapad.CloseTabOther(vTre)
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local iT = pS:GetTabIndex(vTre)
  if(not iT) then return end

  luapad.CloseTabLeft(vTre)
  luapad.CloseTabRight(vTre)
end

--[[
 * Closes all the tabs
]]
function luapad.CloseTabAll()
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  pS:Clear() -- Clear title to no file
  luapad.Frame:SetTitle(GLOB_CONFIG.ADDONN[1])
end

--[[
 * Reads the current file date/time in format
 * vTre > The tab reference that must be closed
]]
function luapad.GetTimeTabView(sFmt, vTre)
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local iT, pT = pS:GetTabIndex(vTre)
  if(not iT) then return end
  if(not IsValid(pT)) then return end

  local tS = pT:GetStreamInfo()
  local sP, sN = tS.Path, tS.Name
  local bB, sB, oB = luapad.GetPath(sP)
  local sF = (bB and sB..sN or oB..sN)
  local sO = (bB and "DATA" or "GAME")
  return os.date(sFmt, file.Time(sF, sO))
end

--[[
 * Reads the current file size in bytes
 * vTre > The tab reference that must be closed
]]
function luapad.GetSizeTabView(vTre)
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local iT, pT = pS:GetTabIndex(vTre)
  if(not iT) then return end
  if(not IsValid(pT)) then return end

  local tS = pT:GetStreamInfo()
  local sP, sN = tS.Path, tS.Name
  local bB, sB, oB = luapad.GetPath(sP)
  local sF = (bB and sB..sN or oB..sN)
  local sO = (bB and "DATA" or "GAME")
  return file.Size(sF, sO)
end

--[[
 * Sets or clears the custom tab label (stream info Term)
 * vTre > The tab to rename (defaults to the active tab)
 * sL   > New label. Empty or equal to the file name clears it
]]
function luapad.SetTabLabel(vTre, sL)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end
  local tS = pT:GetStreamInfo()
  local sD = GLOB_CONFIG.DELIMS.T
  -- Tabs and new lines are separators in the saved tabs file
  local sL = tostring(sL or ""):gsub(sD, " "):Trim()
  if(not luapad.IsHere(sL) or sL == tS.Name) then
    tS.Term = nil -- Back to the file name
    luapad.SetStatus("luapad.tabs.label_clear", "STAT_OK", tS.Name)
  else
    tS.Term = sL
    luapad.SetStatus("luapad.tabs.label_set", "STAT_OK", tS.Name, sL)
  end
  pT:SetText(tS.Term or tS.Name)
  pT:InvalidateLayout()
  pS:InvalidateLayout()
end

--[[
 * Sets or clears the custom tab icon (stream info Icon)
 * vTre > The tab to change (defaults to the active tab)
 * sI   > Icon name from `icon16/` without extension
 *        Empty restores the icon associated with the file extension
 * sD   > Forced default icon when provided
 * bC   > Force clear the icon instead of defaulting it
]]
function luapad.SetTabIcon(vTre, sI, sD, bC)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end
  local tS = pT:GetStreamInfo()
  if(not tS) then return end
  sI = tostring(sI or ""):Trim():lower()
  if(bC) then -- Remove the icon completely
    if(IsValid(pT.Image)) then
      pT.Image:Remove() -- Remove the panel
      pT.Image = nil -- Assign and empty value
    end -- Make sure to clear the image panel
    tS.Icon = "" -- Clear the stream info as well
    luapad.SetStatus("luapad.tabs.icon_clear", "STAT_OK", tS.Name)
  else -- The icon has to be changed
    local sN, sK -- Icon name to look up and status key to report
    if(luapad.IsHere(sI)) then -- The icon must be an existing file name
      sN, sK = sI, "luapad.tabs.icon_apply"
    else -- Back to the file extension icon
      local sE = string.GetExtensionFromFilename(tS.Name)
      local tE = luapad.IsHere(sE) and ENABLE_EXTENS[sE:lower()]
      sN, sK = (tE and tE.Icon), "luapad.tabs.icon_reset"
    end -- The icon selection method has been applied
    local sV, bV = luapad.GetIcon(sN, sD); if(not bV) then
      luapad.SetStatus("luapad.tabs.icon_miss", "STAT_ER", tostring(sN or sD)); return
    end -- Store the current icon in the stream
    tS.Icon = sV -- Make sure to update stream info
    if(not IsValid(pT.Image)) then
      pT.Image = vgui.Create("DImage", pT)
    end -- Apply the icon on the tab
    pT.Image:SetImage(luapad.ToIcon(sV))
    pT.Image:SizeToContents()
    luapad.SetStatus(sK, "STAT_OK", tS.Name, sV)
  end
  pT:InvalidateLayout()
  pS:InvalidateLayout()
end

--[[
 * Moves the caret to the beginning of a given row
 * vTre > The tab to move in (defaults to the active tab)
 * vR   > Row number to go to. Must be between 1 and the row count
]]
function luapad.GoToLine(vTre, vR)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end
  local pA = pT:GetTextArea()
  if(not IsValid(pA)) then return end
  local nM, iR = pA:GetRownum(), tonumber(vR)
  if(not iR or iR ~= math.floor(iR) or iR < 1 or iR > nM) then
    luapad.SetStatus("luapad.goto.invalid", "STAT_ER", tostring(vR or ""), nM); return
  end
  pS:SetActiveTab(pT) -- The row must be visible to the user
  pA:SetCaret({iR, 1}, {iR, 1})
  pA:RequestFocus()
  luapad.SetStatus("luapad.goto.ok", "STAT_OK", iR, nM)
end

--[[
 * Attaches the view options to a tab menu
 * pMenu > The sub-menu being populated
 * vTre  > The tab the options apply to
]]
local function luapadAttachSettingMenu(pMenu, vTre)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  if(not IsValid(pMenu)) then return end
  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end
  local pA, pO = pT:GetTextArea()
  if(not IsValid(pA)) then return end
  -- Rename the tab label. Empty restores the file name
  pO = pMenu:AddOption(language.GetPhrase("luapad.menu.settings.label"), function()
    local tS = pT:GetStreamInfo()
    luapad.ShowConfirmDialog(
      language.GetPhrase("luapad.dialog.tab.label"),
      (tS.Term or tS.Name), -- Prefill with what the tab shows now
      language.GetPhrase("luapad.dialog.button.save"), function(sName)
        luapad.SetTabLabel(pT, sName)
      end,
      language.GetPhrase("luapad.dialog.button.reset"), function()
        luapad.SetTabLabel(pT, "") -- Drop the custom label
      end,
      language.GetPhrase("luapad.dialog.button.cancel"))
  end)
  pO:SetImage(luapad.ToIcon("tag_blue_edit"))
  pO:SetTooltip(language.GetPhrase("luapad.menu.settings.label.tip"))
  -- Change the tab icon. Empty restores the file extension icon
  pO = pMenu:AddOption(language.GetPhrase("luapad.menu.settings.icon"), function()
    local tS, tI = pT:GetStreamInfo(), GLOB_CONFIG.ICOFMT
    luapad.ShowConfirmDialog(
      language.GetPhrase("luapad.dialog.tab.icon"),
      luapad.IsHere(tS.Icon) and tostring(tS.Icon) or tI.D,
      language.GetPhrase("luapad.dialog.button.save"), function(sIcon)
        luapad.SetTabIcon(pT, sIcon)
      end,
      language.GetPhrase("luapad.dialog.button.reset"), function()
        luapad.SetTabIcon(pT, "") -- Drop the custom icon
      end,
      language.GetPhrase("luapad.dialog.button.clear"), function()
        luapad.SetTabIcon(pT, "", nil, true) -- Drop the custom icon
      end,
      language.GetPhrase("luapad.dialog.button.cancel"))
  end)
  pO:SetImage(luapad.ToIcon("image_edit"))
  pO:SetTooltip(language.GetPhrase("luapad.menu.settings.icon.tip"))
  -- Jump to a row. Prefill with the row the caret is on
  pO = pMenu:AddOption(language.GetPhrase("luapad.menu.settings.goto"), function()
    local tC = pA:GetTable().Caret
    luapad.ShowConfirmDialog(
      language.GetPhrase("luapad.dialog.tab.goto"):format(pA:GetRownum()),
      tostring(tC and tC[1] or 1),
      language.GetPhrase("luapad.dialog.button.goto"), function(sRow)
        luapad.GoToLine(pT, sRow)
      end,
      language.GetPhrase("luapad.dialog.button.cancel"))
  end)
  pO:SetImage(luapad.ToIcon("text_list_numbers"))
  pO:SetTooltip(language.GetPhrase("luapad.menu.settings.goto.tip"))
  -- Trim trailing or leading spaces
  pO = pMenu:AddOption(language.GetPhrase("luapad.menu.settings.trim"), function()
    local bSe = input.IsKeyDown(KEY_LSHIFT)
    local bSr = input.IsKeyDown(KEY_RSHIFT)
    pA:TrimSpaces(bSe or bSr)
  end)
  pO:SetImage(luapad.ToIcon("textfield_rename"))
  pO:SetTooltip(language.GetPhrase("luapad.menu.settings.trim.tip"))
  pO = pMenu:AddOption(language.GetPhrase("luapad.menu.settings.gutter"), function()
    local iG = pA:GetGutterWidth()
    local bSe = input.IsKeyDown(KEY_LSHIFT)
    local bSr = input.IsKeyDown(KEY_RSHIFT)
    iG = iG + ((bSe or bSr) and -1 or 1)
    pA:SetGutterWidth(iG)
    pA:GetStreamInfo().Gwid = pA:GetGutterWidth()
  end)
  pO:SetImage(luapad.ToIcon("application_side_expand"))
  pO:SetTooltip(language.GetPhrase("luapad.menu.settings.gutter.tip"))
  -- Show paragraph is disabled by default
  pMenu:AddOption(language.GetPhrase("luapad.menu.settings.paragraph"), function()
    pA:SetShowParagraph(not pA:GetShowParagraph())
    pA:GetStreamInfo().Shpg = pA:GetShowParagraph()
  end):SetImage(luapad.ToIcon(pA:GetShowParagraph() and "note_go" or "note"))
  -- Force it to insert tabs instead of spaces
  pMenu:AddOption(language.GetPhrase("luapad.menu.settings.tabstop"), function()
    pA:SetTabInsert(not pA:GetTabInsert())
    pT:GetStreamInfo().Tabi = pA:GetTabInsert()
  end):SetImage(luapad.ToIcon(pA:GetTabInsert() and "tab_go" or "tab"))
  -- Enable word wrap only if the rows are long. Disabled by default
  pMenu:AddOption(language.GetPhrase("luapad.menu.settings.wordwrap"), function()
    pA:SetWordWrap(not pA:GetWordWrap())
    pT:GetStreamInfo().Wrap = pA:GetWordWrap()
  end):SetImage(luapad.ToIcon(pA:GetWordWrap() and "book_go" or "book"))
end

--[[
 * Adjusts the font size for the tabs
]]
local function luapadAttachFontMenu(pMenu, vTre)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  if(not IsValid(pMenu)) then return end
  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end
  local pA = pT:GetTextArea()
  if(not IsValid(pA)) then return end
  local iF, tF, iD = pA:GetFontInfo()
  pMenu:AddOption(language.GetPhrase("luapad.menu.font.default"), function()
    local tS = pT:GetStreamInfo()
    pA:SetFontInfo(iD)
    tS.Font = pA:GetFontInfo()
    RunConsoleCommand(VAR_FSZ:GetName(), tS.Font)
  end):SetImage(luapad.ToIcon("shape_square_key"))
  -- Add font size options
  if(iF <= 0 or #tF == 0) then return end
  local pIn, pOp = pMenu:AddSubMenu(language.GetPhrase("luapad.menu.font.sizes"))
  if(not IsValid(pIn)) then return end
  pOp:SetIcon(luapad.ToIcon("text_uppercase"))
  for iS = 1, #tF do -- List all available sizes
    local sI = (iS ~= iF) and "shape_square" or "shape_square_go"
    pIn:AddOption(tostring(tF[iS]), function()
        local tS = pT:GetStreamInfo()
        pA:SetFontInfo(iS) -- Current size will have an arrow
        tS.Font = pA:GetFontInfo()
        RunConsoleCommand(VAR_FSZ:GetName(), tS.Font)
      end):SetImage(luapad.ToIcon(sI))
  end
end

--[[
 * Attaches a theme files list to a menu
]]
local function luapadAttachThemeMenu(pMenu, vTre)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  if(not IsValid(pMenu)) then return end
  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end
  local tD = GLOB_CONFIG.THMDEF
  local tT = GLOB_CONFIG.TEMSRC
  -- Export the current theme to a file
  pMenu:AddOption(language.GetPhrase("luapad.menu.theme.export"), function()
    local oB, sB, sF = luapad.GetThemeDir()
    luapad.ShowConfirmDialog(
      language.GetPhrase("luapad.dialog.theme.export"):format(oB),
      tD[2],
      language.GetPhrase("luapad.dialog.button.save"), function(sName)
        luapad.SaveThemeFile(pT, sName) -- Validates the name itself
      end,
      language.GetPhrase("luapad.dialog.button.cancel")
    )
  end):SetImage(luapad.ToIcon("picture_save"))
  -- Invert theme custom colors
  pMenu:AddOption(language.GetPhrase("luapad.menu.theme.invert"), function()
    local sB = pT:GetStreamInfo().Teme
    local bI, sI, sT = luapad.DecodeTheme(sB)
    local sD = luapad.EncodeTheme((not bI), sI, sT)
    pT:GetTextArea():SetThemeInvert()
    pT:GetStreamInfo().Teme = sD
    luapad.EqualizeThemeTab(pT, sD)
  end):SetImage(luapad.ToIcon("contrast"))
  -- Update theme global variable
  pMenu:AddOption(language.GetPhrase("luapad.menu.theme.update"), function()
    local sB = pT:GetStreamInfo().Teme
    local bI, sI, sT = luapad.DecodeTheme(sB)
    local sD = luapad.EncodeTheme(bI, sI, sT)
    RunConsoleCommand(VAR_THM:GetName(), sD)
    luapad.SetStatus("luapad.theme.global", "STAT_OK", sD)
  end):SetImage(luapad.ToIcon("paintbrush"))
  -- Attach default theme control options
  local pIn, pOp = pMenu:AddSubMenu(language.GetPhrase("luapad.menu.theme.default"))
  if(not IsValid(pIn)) then return end
  pOp:SetIcon(luapad.ToIcon("report_picture"))
  pIn:AddOption(language.GetPhrase("luapad.menu.theme.light"),
    function() local sD = "XX"
      pT:GetTextArea():SetThemeDefault(false, false)
      pT:GetStreamInfo().Teme = sD
      luapad.EqualizeThemeTab(pT, sD)
    end):SetImage(luapad.ToIcon("picture"))
  pIn:AddOption(language.GetPhrase("luapad.menu.theme.dark"),
    function() local sD = "VX"
      pT:GetTextArea():SetThemeDefault(true, false)
      pT:GetStreamInfo().Teme = sD
      luapad.EqualizeThemeTab(pT, sD)
    end):SetImage(luapad.ToIcon("picture"))
  pIn:AddOption(language.GetPhrase("luapad.menu.theme.light_bold"),
    function() local sD = "XV"
      pT:GetTextArea():SetThemeDefault(false, true)
      pT:GetStreamInfo().Teme = sD
      luapad.EqualizeThemeTab(pT, sD)
    end):SetImage(luapad.ToIcon("photo"))
  pIn:AddOption(language.GetPhrase("luapad.menu.theme.dark_bold"),
    function() local sD = "VV"
      pT:GetTextArea():SetThemeDefault(true, true)
      pT:GetStreamInfo().Teme = sD
      luapad.EqualizeThemeTab(pT, sD)
    end):SetImage(luapad.ToIcon("photo"))
  -- Update the theme via a skin
  local pIn, pOp = pMenu:AddSubMenu(language.GetPhrase("luapad.menu.theme.skin"))
  if(not IsValid(pIn)) then return end
  pOp:SetIcon(luapad.ToIcon("picture_key"))
  local tS = derma.GetSkinTable()
  for sS, vS in pairs(tS) do
    pIn:AddOption(tostring(sS),
      function()
        local sD = luapad.EncodeTheme(false, tT.S, sS)
        luapad.SetThemeSkin(pT, vS, sS)
        pT:GetStreamInfo().Teme = sD
        luapad.EqualizeThemeTab(pT, sD)
      end):SetImage(luapad.ToIcon("palette"))
  end
  local oB, sB, sF = luapad.GetThemeDir("*")
  local tF = file.Find(sB..sF, "DATA")
  if(not tF) then return end -- No files were added
  if(#tF == 0) then return end -- An empty file table
  local pIn, pOp = pMenu:AddSubMenu(language.GetPhrase("luapad.menu.theme.file"))
  if(not IsValid(pIn)) then return end
  pOp:SetIcon(luapad.ToIcon("picture_go"))
  for iF = 1, #tF do -- Loop and add al files to the menu
    local vF = tF[iF]:gsub("%..*$", "")
    if(luapad.IsHere(vF)) then
      pIn:AddOption(vF, -- Stripped extension
        function() -- Populate the menu with files
          local sD = luapad.EncodeTheme(false, tT.F, vF)
          luapad.SetThemeFile(pT, vF)
          pT:GetStreamInfo().Teme = sD
          luapad.EqualizeThemeTab(pT, sD)
        end):SetImage(luapad.ToIcon("palette"))
    end
  end
end

--[[
 * Attaches a copy menu to context
 * Nothing will change the active tab
 * vTre > The tab index to copy
]]
local function luapadAttachCopyMenu(pMenu, vTre)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  if(not IsValid(pMenu)) then return end
  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end
  pMenu:AddOption(language.GetPhrase("luapad.menu.copy.name"), function()
    SetClipboardText(pT:GetStreamInfo().Name)
  end):SetImage(luapad.ToIcon("page_green"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.copy.label"), function()
    local tS = pT:GetStreamInfo()
    SetClipboardText(tS.Term or tS.Name)
  end):SetImage(luapad.ToIcon("tag_green"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.copy.path"), function()
    SetClipboardText(pT:GetStreamInfo().Path)
  end):SetImage(luapad.ToIcon("folder"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.copy.full"), function()
    local tS = pT:GetStreamInfo()
    SetClipboardText(tS.Path .. tS.Name)
  end):SetImage(luapad.ToIcon("folder_page"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.copy.theme"), function()
    SetClipboardText(pT:GetStreamInfo().Teme)
  end):SetImage(luapad.ToIcon("palette"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.copy.date"), function()
    local sF = GLOB_CONFIG.TIMSFM.D
    SetClipboardText(luapad.GetTimeTabView(sF, pT))
  end):SetImage(luapad.ToIcon("calendar"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.copy.time"), function()
    local sF = GLOB_CONFIG.TIMSFM.T
    SetClipboardText(luapad.GetTimeTabView(sF, pT))
  end):SetImage(luapad.ToIcon("clock"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.copy.size"), function()
    SetClipboardText(luapad.GetSizeTabView(pT))
  end):SetImage(luapad.ToIcon("drive"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.copy.index"), function()
    local pS = pT:GetPropertySheet()
    local iT = pS:GetTabIndex(pT)
    SetClipboardText(tostring(iT or "N/A"))
  end):SetImage(luapad.ToIcon("key"))
end

--[[
 * Attaches a file menu to context
 * Nothing will change the active tab
 * vTre > The tab index to manipulate
]]
local function luapadAttachFileMenu(pMenu, vTre)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  if(not IsValid(pMenu)) then return end
  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end
  pMenu:AddOption(language.GetPhrase("luapad.menu.file.new"), function()
    local tS = pT:GetStreamInfo()
    luapad.NewTab(nil, tS.Path)
  end):SetImage(luapad.ToIcon("page_add"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.file.open"), function()
    local tS = pT:GetStreamInfo()
    luapad.OpenScript(tS.Path)
  end):SetImage(luapad.ToIcon("folder_page"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.file.save"), function()
    luapad.SaveScript(pT)
  end):SetImage(luapad.ToIcon("disk"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.file.saveas"), function()
    luapad.SaveAsScript(pT)
  end):SetImage(luapad.ToIcon("page_save"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.file.delete"), function()
    luapad.DeleteScript(pT)
  end):SetImage(luapad.ToIcon("page_delete"))
end

--[[
 * Attaches a refresh menu to context
 * Nothing will change the active tab
 * vTre > The tab index to refresh
]]
local function luapadAttachRefreshMenu(pMenu, vTre)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  if(not IsValid(pMenu)) then return end
  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end
  pMenu:AddOption(language.GetPhrase("luapad.menu.tabs.this"), function()
    luapad.RefreshTabView(pT)
  end):SetImage(luapad.ToIcon("arrow_down"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.tabs.active"), function()
    luapad.RefreshTabActive()
  end):SetImage(luapad.ToIcon("arrow_refresh"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.tabs.right"), function()
    luapad.RefreshTabRight(pT)
  end):SetImage(luapad.ToIcon("arrow_right"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.tabs.left"), function()
    luapad.RefreshTabLeft(pT)
  end):SetImage(luapad.ToIcon("arrow_left"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.tabs.right_inc"), function()
    luapad.RefreshTabRight(pT, true)
  end):SetImage(luapad.ToIcon("arrow_turn_right"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.tabs.left_inc"), function()
    luapad.RefreshTabLeft(pT, true)
  end):SetImage(luapad.ToIcon("arrow_turn_left"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.tabs.others"), function()
    luapad.RefreshTabOther(pT)
  end):SetImage(luapad.ToIcon("arrow_out"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.tabs.all"), function()
    luapad.RefreshTabAll()
  end):SetImage(luapad.ToIcon("arrow_in"))
end

--[[
 * Attaches run script menu to context
 * Nothing will change the active tab
 * vTre > The tab index to run
]]
local function luapadAttachExecuteMenu(pMenu, vTre)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  if(not IsValid(pMenu)) then return end
  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end
  pMenu:AddOption(language.GetPhrase("luapad.menu.execute.client"), function()
    luapad.RunScriptClient(pT)
  end):SetImage(luapad.ToIcon("user_go"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.execute.server"), function()
    luapad.RunScriptServer(pT)
  end):SetImage(luapad.ToIcon("server_go"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.execute.shared"), function()
    luapad.RunScriptClient(pT)
    luapad.RunScriptServer(pT, true)
  end):SetImage(luapad.ToIcon("computer_go"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.execute.broadcast"), function()
    luapad.RunScriptBroadcast(pT)
  end):SetImage(luapad.ToIcon("feed_go"))
end

--[[
 * Attaches a close menu to context
 * vTre > The tab index to close
]]
local function luapadAttachCloseMenu(pMenu, vTre)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  if(not IsValid(pMenu)) then return end
  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end
  pMenu:AddOption(language.GetPhrase("luapad.menu.tabs.this"), function()
    luapad.CloseTabView(pT)
  end):SetImage(luapad.ToIcon("arrow_down"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.tabs.active"), function()
    luapad.CloseTabActive()
  end):SetImage(luapad.ToIcon("arrow_refresh"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.tabs.right"), function()
    luapad.CloseTabRight(pT)
  end):SetImage(luapad.ToIcon("arrow_right"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.tabs.left"), function()
    luapad.CloseTabLeft(pT)
  end):SetImage(luapad.ToIcon("arrow_left"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.tabs.right_inc"), function()
    luapad.CloseTabRight(pT, true)
  end):SetImage(luapad.ToIcon("arrow_turn_right"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.tabs.left_inc"), function()
    luapad.CloseTabLeft(pT, true)
  end):SetImage(luapad.ToIcon("arrow_turn_left"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.tabs.others"), function()
    luapad.CloseTabOther(pT)
  end):SetImage(luapad.ToIcon("arrow_out"))
  pMenu:AddOption(language.GetPhrase("luapad.menu.tabs.all"), function()
    luapad.CloseTabAll()
  end):SetImage(luapad.ToIcon("arrow_in"))
end

--[[
 * Refreshes all the tabs on name
]]
function luapad.RefreshTabName(name, nopat)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  -- Check the property sheet tab
  local tI = pS:GetItems()
  local nI, nU = #tI, 0
  -- Is there anything to refresh
  if(nI == 0) then return end
  -- At least one tab is available check its info
  local sT = tostring(name or "")
  local iT, pT = pS:GetTabIndex(sT, 1, nopat)
  if(not iT) then return end -- No such tab do nothing
  while(iT and IsValid(pT)) do
    local tS = pT:GetStreamInfo()
    local sD, sN = tS.Path, tS.Name
    local bB, sB, oB = luapad.GetPath(sD)
    -- Check whenever the origin is the data folder
    if(bB) then -- Others are read only and skipped
      local sF = (sB .. sN)
      local sCon = file.Read(sF, "DATA")
      if(sCon) then
        nU = nU + 1; pT:SetContents(sCon)
      else
        luapad.SetStatus("luapad.refresh.all_fail", "STAT_ER", oB, sN, nU, nI)
        return
      end -- Only the data file system can be refreshed
    end -- There is no point to refresh other file systems
    iT, pT = pS:GetTabIndex(sT, iT + 1, nopat)
  end

  -- In case the loop is executed
  if(nU <= 0) then -- All tabs are not from the data folder
    luapad.SetStatus("luapad.refresh.all_none", "STAT_WR")
  else -- Not every tab may be from the data folder
    luapad.SetStatus("luapad.refresh.all_ok", "STAT_OK", nU, nI)
  end
end

--[[
 * Refreshes a tab by a given index
 * vTre > The tab index to refresh
]]
function luapad.RefreshTabView(vTre)
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local iT, pT = pS:GetTabIndex(vTre)
  if(not iT) then return end

  -- Avoid triggering active tab close
  local aT = pS:GetActiveTab()
  if(aT == pT) then
    luapad.RefreshTabActive()
    return
  end

  local tS = pT:GetStreamInfo()
  local sD, sN = tS.Path, tS.Name
  local bB, sB, oB = luapad.GetPath(sD)

  if(bB) then
    local sF = (sB .. sN)
    local sCon = file.Read(sF, "DATA")
    if(sCon) then pT:SetContents(sCon)
      luapad.SetStatus("luapad.refresh.ok", "STAT_OK", oB, sN)
    else
      luapad.SetStatus("luapad.refresh.missing", "STAT_ER", oB, sN)
    end
  else
    luapad.SetStatus("luapad.refresh.readonly", "STAT_WR", oB, sN)
  end
end

--[[
 * Refreshes all tabs to the left
 * No tabs are found the index is empty
 * vTre > The tab to use as reference
 * bInc > Close also the reference tab
]]
function luapad.RefreshTabLeft(vTre, bInc)
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local iT = pS:GetTabIndex(vTre)
  if(not iT) then return end

  local tI = pS:GetItems()
  local nI, nU = #tI, 0
  if(nI <= 0) then return end

  local iE = (bInc and iT or (iT - 1))

  for iR = 1, iE do
    local cT = tI[iR].Tab
    if(IsValid(cT)) then
      local tS = cT:GetStreamInfo()
      local sD, sN = tS.Path , tS.Name
      local bB, sB, oB = luapad.GetPath(sD)
      if(bB) then
        local sF = (sB .. sN)
        local sCon = file.Read(sF, "DATA")
        if(sCon) then
          nU = nU + 1; cT:SetContents(sCon)
        else
          luapad.SetStatus("luapad.refresh.all_fail", "STAT_ER", oB, sN, nU, nI)
          return
        end
      end
    end
  end

  -- In case the loop is executed
  if(nU <= 0) then -- All tabs are not from the data folder
    luapad.SetStatus("luapad.refresh.all_none", "STAT_WR")
  else -- Not every tab may be from the data folder
    luapad.SetStatus("luapad.refresh.all_ok", "STAT_OK", nU, nI)
  end
end

--[[
 * Refreshes all tabs to the right
 * No tabs are found the index is empty
 * vTre > The tab to use as reference
 * bInc > Close also the reference tab
]]
function luapad.RefreshTabRight(vTre, bInc)
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local iT = pS:GetTabIndex(vTre)
  if(not iT) then return end

  local tI = pS:GetItems()
  local nI, nU = #tI, 0
  if(nI <= 0) then return end

  local iS = (bInc and iT or (iT + 1))

  for iR = iS, nI do
    local cT = tI[iR].Tab
    if(IsValid(cT)) then
      local tS = cT:GetStreamInfo()
      local sD, sN = tS.Path , tS.Name
      local bB, sB, oB = luapad.GetPath(sD)
      if(bB) then
        local sF = (sB .. sN)
        local sCon = file.Read(sF, "DATA")
        if(sCon) then
          nU = nU + 1; cT:SetContents(sCon)
        else
          luapad.SetStatus("luapad.refresh.all_fail", "STAT_ER", oB, sN, nU, nI)
          return
        end
      end
    end
  end

  -- In case the loop is executed
  if(nU <= 0) then -- All tabs are not from the data folder
    luapad.SetStatus("luapad.refresh.all_none", "STAT_WR")
  else -- Not every tab may be from the data folder
    luapad.SetStatus("luapad.refresh.all_ok", "STAT_OK", nU, nI)
  end
end

--[[
 * Refreshes the active tab
]]
function luapad.RefreshTabActive()
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local aT = pS:GetActiveTab()
  if(not IsValid(aT)) then return end

  local tS = aT:GetStreamInfo()
  if(not tS) then return end

  local sD, sN = tS.Path, tS.Name
  local bB, sB, oB = luapad.GetPath(sD)

  if(bB) then
    local sCon = file.Read(sB .. sN, "DATA")
    if(sCon) then aT:SetContents(sCon)
      luapad.SetStatus("luapad.refresh.ok", "STAT_OK", oB, sN)
    else
      luapad.SetStatus("luapad.refresh.missing", "STAT_ER", oB, sN)
    end
  else
    luapad.SetStatus("luapad.refresh.readonly", "STAT_WR", oB, sN)
  end
end

--[[
 * Refreshes all tabs to the right
 * No tabs are found the index is empty
 * vTre > The tab to use as reference
 * bInc > Close also the reference tab
]]
function luapad.RefreshTabOther(vTre)
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local iT = pS:GetTabIndex(vTre)
  if(not iT) then return end

  local tI = pS:GetItems()
  local nI, nU = #tI, 0
  if(nI <= 0) then return end

  for iR = 1, nI do
    local cT = tI[iR].Tab
    if(iR ~= iT and IsValid(cT)) then
      local tS = cT:GetStreamInfo()
      local sD, sN = tS.Path , tS.Name
      local bB, sB, oB = luapad.GetPath(sD)
      if(bB) then
        local sF = (sB .. sN)
        local sCon = file.Read(sF, "DATA")
        if(sCon) then
          nU = nU + 1; cT:SetContents(sCon)
        else
          luapad.SetStatus("luapad.refresh.all_fail", "STAT_ER", oB, sN, nU, nI)
          return
        end
      end
    end
  end

  -- In case the loop is executed
  if(nU <= 0) then -- All tabs are not from the data folder
    luapad.SetStatus("luapad.refresh.all_none", "STAT_WR")
  else -- Not every tab may be from the data folder
    luapad.SetStatus("luapad.refresh.all_ok", "STAT_OK", nU, nI)
  end
end

function luapad.RefreshTabAll()
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local tI = pS:GetItems()
  local nI, nU = #tI, 0
  if(nI <= 0) then return end

  for iR = 1, nI do
    local cT = tI[iR].Tab
    if(IsValid(cT)) then
      local tS = cT:GetStreamInfo()
      local sD, sN = tS.Path, tS.Name
      local bB, sB, oB = luapad.GetPath(sD)
      if(bB) then
        local sF = (sB .. sN)
        local sCon = file.Read(sF, "DATA")
        if(sCon) then
          nU = nU + 1; cT:SetContents(sCon)
        else
          luapad.SetStatus("luapad.refresh.all_fail", "STAT_ER", oB, sN, nU, nI)
          return
        end
      end
    end
  end

  -- In case the loop is executed
  if(nU <= 0) then -- All tabs are not from the data folder
    luapad.SetStatus("luapad.refresh.all_none", "STAT_WR")
  else -- Not every tab may be from the data folder
    luapad.SetStatus("luapad.refresh.all_ok", "STAT_OK", nU, nI)
  end
end

function luapad.GetRownum(sCon)
  local tDem = GLOB_CONFIG.DELIMS -- General delimiter reference
  local sCon = tostring(sCon or "") -- The contents to be extracted
  local nRow = select(2, sCon:gsub(tDem.R, tDem.L):gsub(tDem.L, ""))
  return (nRow + 1) -- Nine new lines are ten rows (two digits)
end

--[[
 * Adds a tab to the property sheet files
 * name > The file name used used for streaming
 * cont > Text panel contents manipulated
 * path > The file path. Relative to the game folder
 * term > Tab custom title instead of the file name
 * icon > The icon being displayed on the tab node
 * teme > The theme being used for this specific tab
 * font > Font size ID to apply on the opened tab
 * tabs > Setup the opened file tab symbol size
 * tabi > Should the tab key insert actual tabs
 * wrap > Wrap the text to the next virtual line
 * gwid > Gutter width when not provided uses global
 * shpg > Show paragraph forced when adding the tab
]]
function luapad.AddTab(name, cont, path, term, icon, teme, font, tabs, tabi, wrap, gwid, shpg)
  if(SERVER) then return end
  local sCon, sIco = tostring(cont or ""), luapad.GetIcon(icon) -- The contents are not exported
  local sNam = (luapad.IsHere(name) and tostring(name or "") or GLOB_CONFIG.FMNAME:format(0))
  local sPth = (luapad.IsHere(path) and tostring(path or "") or table.concat(GLOB_CONFIG.DATADR))
  local sTag = (luapad.IsHere(term) and tostring(term) or nil)
  local sTem = (luapad.IsHere(teme) and tostring(teme) or VAR_THM:GetString())
  local iFon = math.floor(tonumber(font) or VAR_FSZ:GetFloat())
  local iTab = (tonumber(tabs) or VAR_TBS:GetInt())
  local bTab = (sCon:sub(1, 1) == "\t" or sCon:find("\n\t", 1, true) ~= nil)
  -- Saved tab settings win. Otherwise detect tabs or use the user settings
  local bTab = (bTab or VAR_TBI:GetBool()) -- Automatic global tabs detection
  if(luapad.IsHere(tabi)) then bTab = tobool(tabi) end -- Per-tab override
  local bWrp = VAR_WRP:GetBool() -- A saved "false" must not fall back to the user setting
  if(luapad.IsHere(wrap)) then bWrp = tobool(wrap) end -- Override the global config
  local iGuw = VAR_GTW:GetInt() -- Gutter width in case ,of global configuration
  if(luapad.IsHere(gwid)) then iGuw = tonumber(gwid) or iGuw end -- Default to convar
  iGuw = math.max(iGuw, 1 + string.len(tostring(luapad.GetRownum(sCon)))) -- Autofit
  local bSpg = VAR_SPR:GetBool() -- Show paragraph global configuration
  if(luapad.IsHere(shpg)) then bSpg = tobool(shpg) end

  local pSheet = luapad.PropertySheet
  if(not IsValid(pSheet)) then
    luapad.SetConsole("Failed creating an property sheet!", "STAT_ER")
    luapad.Frame:Remove(); return
  end

  local pText = vgui.Create("DLuapadEditor", pSheet)
  if(not IsValid(pText)) then
    luapad.SetConsole("Failed creating an editor panel!", "STAT_ER")
    luapad.Frame:Remove(); return
  end

  local nW, nH = pSheet:GetSize()
  pText:SetSize(nW, nH - 22)
  pText:Dock(FILL)
  pText:SetTabSize(iTab)
  pText:SetFontInfo(iFon)
  pText:SetTabInsert(bTab)
  pText:SetWordWrap(bWrp)
  pText:SetGutterWidth(iGuw)
  pText:SetShowParagraph(bSpg)
  pText[GLOB_CONFIG.STORKY] = {}

 --[[
   * Retrieves the storage info from the tab
  ]]
  function pText:GetStreamInfo()
    local tT = self:GetTable()
    return tT[GLOB_CONFIG.STORKY]
  end

  -- Configure stream info
  local tSor = pText:GetStreamInfo()
  tSor.Name = sNam -- The actual file name associated with the tab
  tSor.Path = sPth -- File path always relative to the game folder
  tSor.Term = sTag -- Tab term in case provided is displayed instead of name
  tSor.Icon = sIco -- Custom tab icon usually defined by the file extension
  tSor.Teme = sTem -- The theme being used for the tab text area
  tSor.Font = pText:GetFontInfo() -- The font being applied on the text area
  tSor.Tabs = pText:GetTabSize()  -- The tab size used when opening a file
  tSor.Tabi = pText:GetTabInsert() -- Whether the tab key inserts a real tab
  tSor.Wrap = pText:GetWordWrap() -- Whether long lines are wrapped
  tSor.Gwid = pText:GetGutterWidth() -- Line numbers gutter width
  tSor.Shpg = pText:GetShowParagraph() -- Individual show paragraph

  -- Configure the export values. Remove storage delimiter
  for sN, sS in pairs(tSor) do
    if(isstring(sS) and luapad.IsHere(sS)) then
      tSor[sN] = tSor[sN]:gsub(unpack(PATPATH_CONVERT.Save))
    end -- Make sure in the entries the delimiter is removed
  end

  -- A reference to the current
  local tInfo = pSheet:AddSheet(tostring(sTag or sNam), pText, luapad.ToIcon(sIco), false, false)
  local pTab  = tInfo.Tab; pTab:SetTooltip(sPth .. sNam)

  --[[
   * Retrieves the editor text area panel
  ]]
  function pTab:GetTextArea()
    return self:GetPanel()
  end

 --[[
   * Retrieves the storage info from the tab
   * An alias for the text area stream info
  ]]
  function pTab:GetStreamInfo()
    local pT = self:GetTextArea()
    if(not IsValid(pT)) then return nil end
    return pT:GetStreamInfo()
  end

  --[[
   * Retrieves the text from this tab
  ]]
  function pTab:GetContents()
    local pT = self:GetTextArea()
    if(not IsValid(pT)) then return "" end
    return (pT:GetText() or "") -- Tabs are kept as real tabs
  end

  --[[
   * Retrieves the text from this tab
  ]]
  function pTab:SetContents(sC)
    local pT = self:GetTextArea()
    if(not IsValid(pT)) then return end
    pT:SetText(tostring(sC or "")) -- The editor renders tabs itself
    pT:RequestFocus()
    pT:SizeToContents()
  end

  --[[
   * Makes this tab the active one
  ]]
  function pTab:DoClick()
    self:GetPropertySheet():SetActiveTab(self)
  end

  --[[
   * Close the tab middle-clicked
  ]]
  function pTab:DoMiddleClick()
    local pS = self:GetPropertySheet()
    local tI = pS:GetItems()
    if(#tI == 1) then
      luapad.CloseTabAll()
    else
      pS:CloseTab(self, true)
    end
  end

  --[[
   * Open a new tab
  ]]
  function pTab:DoDoubleClick()
    local tS = self:GetStreamInfo()
    local bB, sB, oB = luapad.GetPath(tS.Path)
    if(bB) then
      luapad.NewTab(nil, oB)
    else
      luapad.NewTab()
    end
  end

  --[[
   * Show some tab options
  ]]
  function pTab:DoRightClick()
    local pMenu = DermaMenu()
    if(not IsValid(pMenu)) then return end
    pMenu:SetPos(gui.MousePos())

    -- Action menu with its sub-menus
    local pIn, pOp = pMenu:AddSubMenu(language.GetPhrase("luapad.menu.action"))
    pOp:SetIcon(luapad.ToIcon("lightning"))
    -- Action > File operations
    local sIn, sOp = pIn:AddSubMenu(language.GetPhrase("luapad.menu.file"))
    sOp:SetIcon(luapad.ToIcon("table"))
    luapadAttachFileMenu(sIn, self)
    -- Action > Refresh a tab
    local sIn, sOp = pIn:AddSubMenu(language.GetPhrase("luapad.menu.refresh"))
    sOp:SetIcon(luapad.ToIcon("table_refresh"))
    luapadAttachRefreshMenu(sIn, self)
    -- Action > Execute a script
    local sIn, sOp = pIn:AddSubMenu(language.GetPhrase("luapad.menu.execute"))
    sOp:SetIcon(luapad.ToIcon("table_go"))
    luapadAttachExecuteMenu(sIn, self)
    -- Action > Close tabs
    local sIn, sOp = pIn:AddSubMenu(language.GetPhrase("luapad.menu.close"))
    sOp:SetIcon(luapad.ToIcon("table_delete"))
    luapadAttachCloseMenu(sIn, self)

    -- View menu with its sub-menus
    local pIn, pOp = pMenu:AddSubMenu(language.GetPhrase("luapad.menu.view"))
    pOp:SetIcon(luapad.ToIcon("eye"))
    -- View > Change tab theme
    local sIn, sOp = pIn:AddSubMenu(language.GetPhrase("luapad.menu.theme"))
    sOp:SetIcon(luapad.ToIcon("folder_palette"))
    luapadAttachThemeMenu(sIn, self)
    -- View > Change tab font
    local sIn, sOp = pIn:AddSubMenu(language.GetPhrase("luapad.menu.font"))
    sOp:SetIcon(luapad.ToIcon("style"))
    luapadAttachFontMenu(sIn, self)

    -- Settings changes per tab
    local pIn, pOp = pMenu:AddSubMenu(language.GetPhrase("luapad.menu.settings"))
    pOp:SetIcon(luapad.ToIcon("cog"))
    luapadAttachSettingMenu(pIn, self)

    -- Copy tab internals
    local pIn, pOp = pMenu:AddSubMenu(language.GetPhrase("luapad.menu.copy"))
    pOp:SetIcon(luapad.ToIcon("table_multiple"))
    luapadAttachCopyMenu(pIn, self)

    -- Open menu
    pMenu:Open()
  end

  pTab:SetContents(sCon)
  pSheet:SetActiveTab(pTab)
  pSheet:InvalidateLayout()

  luapad.SetThemeEntry(pTab, sTem)

  return pTab
end

local function luapadSetCheckBox(pForm, vaRef, fAct)
  if(not IsValid(pForm)) then return end
  local sN = vaRef:GetName()
  local sP = pForm:GetStreamInfo()
  local sA = GLOB_CONFIG.ADDONN[2].."_+"
  local sK = sP:format(string.gsub(sN, sA, ""))
  local sT = (language.GetPhrase(sK) or sK)
  pForm:SetStreamInfo("DCheckBoxLabel", sK)
  local pI = vgui.Create("DCheckBoxLabel", pForm)
  if(not IsValid(pI)) then pForm:Close(); return end
  pI:SetText(sT)
  pI:SetDark(true)
  pI:Dock(TOP)
  pI:SetTall(30)
  if(vaRef:IsFlagSet(FCVAR_REPLICATED)) then
    pI:SetValue(vaRef:GetBool()) -- Client cannot change it
  else
    pI:SetConVar(sN)
  end
  pI:SetTooltip(language.GetPhrase(sK..".tip"))
  if(isfunction(fAct)) then
    function pI:OnChange(vV) fAct(vV) end
  end
  return pI
end

local function luapadSetTextEntry(pForm, vaRef, fAct)
  if(not IsValid(pForm)) then return end
  local sN = vaRef:GetName()
  local sP = pForm:GetStreamInfo()
  local sA = GLOB_CONFIG.ADDONN[2].."_+"
  local sK = sP:format(string.gsub(sN, sA, ""))
  local sT = (language.GetPhrase(sK) or sK)
  pForm:SetStreamInfo("DTextEntry", sK)
  local nG, wL = 5, 180
  local pI = vgui.Create("DPanel", pForm)
  if(not IsValid(pI)) then pForm:Close(); return end
  pI:SetPaintBackground(false)
  pI:Dock(TOP)
  pI:SetTall(30)
  -- Create label
  local pL = vgui.Create("DLabel", pI)
  if(not IsValid(pL)) then pForm:Close(); return end
  pL:SetText(sT)
  pL:SetDark(true)
  local sH = language.GetPhrase(sK..".tip")
  pL:SetTooltip(sH)
  -- Create text entry
  local pE = vgui.Create("DTextEntry", pI)
  if(not IsValid(pE)) then pForm:Close(); return end
  if(vaRef:IsFlagSet(FCVAR_REPLICATED)) then
    pE:SetValue(vaRef:GetString()) -- Client cannot change it
  else
    pE:SetConVar(vaRef:GetName())
  end
  pE:SetTooltip(sH)
  -- Adjust the text entry width
  pI.PerformLayout = function(self, nW, nH)
    pL:SetPos(0, 0)
    pL:SetSize(wL, nH)
    pE:SetPos(wL + nG, 0)
    pE:SetSize((nW - wL - nG), nH)
  end
  if(isfunction(fAct)) then
    function pE:OnEnter() fAct(self:GetText()) end
  end
  return pE, pL, pI
end

local function luapadSetNumSlider(pForm, vaRef, nDec, fAct)
  if(not IsValid(pForm)) then return end
  local sN = vaRef:GetName()
  local sP = pForm:GetStreamInfo()
  local sA = GLOB_CONFIG.ADDONN[2].."_+"
  local sK = sP:format(string.gsub(sN, sA, ""))
  local sT = (language.GetPhrase(sK) or sK)
  pForm:SetStreamInfo("DNumSlider", sK)
  local pS = vgui.Create("DNumSlider", pForm)
  if(not IsValid(pS)) then pForm:Close(); return end
  pS:Dock(TOP)
  pS:SetTall(30)
  pS:SetText(sT)
  pS:SetDark(true)
  pS:SetMinMax(vaRef:GetMin() or 0, vaRef:GetMax() or 1)
  if(nDec ~= nil) then pS:SetDecimals(nDec) end
  if(vaRef:IsFlagSet(FCVAR_REPLICATED)) then
    pS:SetValue(vaRef:GetFloat()) -- Client cannot change it
  else
    pS:SetConVar(vaRef:GetName())
  end
  local sH = language.GetPhrase(sK..".tip")
  pS:SetTooltip(sH)
  pS.Label:SetTooltip(sH)
  if(isfunction(fAct)) then
    function pS:OnValueChanged(vV) fAct(vV) end
  end; return pS
end

local function luapadSetButton(pForm, sKey, fAcL, fAcR)
  if(not IsValid(pForm)) then return end
  local sP = pForm:GetStreamInfo()
  local sK = sP:format(sKey)
  local sT = (language.GetPhrase(sK) or sK)
  pForm:SetStreamInfo("DButton", sK)
  local pB = vgui.Create("DButton", pForm)
  if(not IsValid(pB)) then pForm:Close(); return end
  pB:Dock(TOP)
  pB:SetTall(30)
  pB:SetText(sT)
  pB:SetTooltip(language.GetPhrase(sK..".tip"))
  if(isfunction(fAcL)) then
    function pB:DoClick() fAcL() end
  end
  if(isfunction(fAcR)) then
    function pB:DoRightClick() fAcR() end
  end
  return pB
end

--[[
 * Opens a frame panel to manipulate the user settings
 * If the panel is opened the main frame is considered visible
 * If an item fails to create the panel closing will report it
]]
function luapad.OpenSettingsUser()
  if(SERVER) then return end
  if(IsValid(luapad.Frame)) then
    luapad.Frame:CloseSettings()
  end
  luapad.UserSetting = vgui.Create("DFrame")
  local pFrame = luapad.UserSetting
  if(not IsValid(pFrame)) then
    local sE = language.GetPhrase("luapad.settings.error.no_frame")
    luapad.SetConsole(sE:format("user"), "STAT_ER"); return
  end
  -- Custom frame configuration
  local pItem = nil
  local nX, nY = gui.MousePos()
  local nW, nH = 400, 400
  local sW, sH = ScrW(), ScrH()
  -- Custom frame class methods
  pFrame[GLOB_CONFIG.STORKY] = {}
  function pFrame:SetStreamInfo(...)
    local tT = self:GetTable()
    tT[GLOB_CONFIG.STORKY] = {}
    tT[GLOB_CONFIG.STORKY].P = "luapad.settings.user.%s"
    tT[GLOB_CONFIG.STORKY].A = {...} -- Current info
  end
  function pFrame:GetStreamInfo()
    local tT = self:GetTable()
    local tS = tT[GLOB_CONFIG.STORKY]
    return tS.P, tS.A
  end
  function pFrame:OnClose()
    if(IsValid(self)) then
      local sP, tA = self:GetStreamInfo()
      if(sP and not table.IsEmpty(tA)) then local sC, sI = unpack(tA)
        luapad.SetStatus(sP:format("no_item"), "STAT_ER", "user", sC, sI)
      end
    end
    self:Remove(); luapad.UserSetting = nil
  end
  pFrame:SetTitle(language.GetPhrase("luapad.settings.user.title"):format(GLOB_CONFIG.ADDONN[1]))
  pFrame:SetStreamInfo()
  pFrame:SetSize(nW, nH)
  pFrame:SetIcon(luapad.ToIcon("user"))
  pFrame:DockPadding(10,30,10,10)
  pFrame:SetPos(math.Clamp(nX, 0, sW - nW), math.Clamp(nY, 0, sH - nH))
  pFrame:SetDeleteOnClose(true)
  -- Stream info mapping with UI panels
  local tKeys = {Vars = {}, Info = {"Gwid", "Tabi", "Tabs", "Shpg", "Wrap", "Font", "Teme"}}
  -- The range comes from the convar itself, so the numbers are not duplicated
  pItem = luapadSetCheckBox(pFrame, VAR_TBI)
  if(not IsValid(pItem)) then return end
  tKeys.Vars[VAR_TBI] = pItem
  pItem = luapadSetCheckBox(pFrame, VAR_SPR)
  if(not IsValid(pItem)) then return end
  tKeys.Vars[VAR_SPR] = pItem
  pItem = luapadSetCheckBox(pFrame, VAR_WRP)
  if(not IsValid(pItem)) then return end
  tKeys.Vars[VAR_WRP] = pItem
  pItem = luapadSetTextEntry(pFrame, VAR_THM)
  if(not IsValid(pItem)) then return end
  tKeys.Vars[VAR_THM] = pItem
  pItem = luapadSetNumSlider(pFrame, VAR_TBS, 0)
  if(not IsValid(pItem)) then return end
  tKeys.Vars[VAR_TBS] = pItem
  pItem = luapadSetNumSlider(pFrame, VAR_GTW, 0)
  if(not IsValid(pItem)) then return end
  tKeys.Vars[VAR_GTW] = pItem
  pItem = luapadSetNumSlider(pFrame, VAR_FSZ, 0)
  if(not IsValid(pItem)) then return end
  tKeys.Vars[VAR_FSZ] = pItem
  pItem = luapadSetNumSlider(pFrame, VAR_MXF, 0)
  if(not IsValid(pItem)) then return end
  pItem = luapadSetNumSlider(pFrame, VAR_STM, 2)
  if(not IsValid(pItem)) then return end
  -- Update the settings panel from a source table
  local function updatePanelSettings(tS)
    if(not istable(tS)) then return end
    local tC = GLOB_CONFIG.VARUSR

    for iD = 1, #tC do
      local vO, vM = tC[iD][1], tC[iD][2]
      local pI = tKeys.Vars[vO]

      if(IsValid(pI)) then
        local vV = tS[tKeys.Info[iD]]

        if(vV == nil) then
          vV = vO[vM](vO)
        end

        pI:SetValue(vV)
      end
    end
  end
  -- Apply the current configuration setting on one tab
  local function applySingleUnit(vTre)
    local tC = GLOB_CONFIG.VARUSR
    local pS = luapad.PropertySheet; if(not IsValid(pS)) then
      luapad.SetConsole("Sheet panel invalid!", "STAT_ER"); return false end
    local pT = pS:GetTabSwitch(vTre); if(not IsValid(pT)) then
      luapad.SetConsole("Active tab invalid!", "STAT_ER"); return false end
    local pA = pT:GetTextArea(); if(not IsValid(pA)) then
      luapad.SetConsole("Text area invalid!", "STAT_ER"); return false end
    for iD = 1, #tC do local tV = tC[iD]
      local vO, vM, vF = tV[1], tV[2], tV[3]
      if(isstring(vM) and isfunction(vF)) then
        local bS, oR = pcall(vO[vM], vO); if(not bS) then
          luapad.SetConsole("Convar [%s] method [%s] error: %s!", "STAT_ER", iD, vM, oR); return false end
        local bS, oR = pcall(vF, pT, pA, oR); if(not bS) then
          luapad.SetConsole("Action [%s] update [%s] error: %s!", "STAT_ER", iD, vM, oR); return false end
      end
    end; return true
  end
  -- Apply the current configuration setting on all tabs
  pItem = luapadSetButton(pFrame, "manager", applySingleUnit,
    function() -- Apply on all tabs just loops on the property sheet
      local pS = luapad.PropertySheet; if(not IsValid(pS)) then
        luapad.SetConsole("Sheet panel invalid!", "STAT_WR"); return end
      local tI = pS:GetItems() -- Loop trough all the tabs and call
      for iD = 1, #tI do if(not applySingleUnit(tI[iD].Tab)) then return end end
    end)
  if(not IsValid(pItem)) then return end
  -- Update the panel from the active tab or current convars
  pItem = luapadSetButton(pFrame, "syncmenu",
    function() -- Left click: active tab settings
      local pS = luapad.PropertySheet
      if(not IsValid(pS)) then return end
      local pT = pS:GetTabSwitch()
      if(not IsValid(pT)) then return end
      local tS = pT:GetStreamInfo()
      if(not istable(tS)) then return end
      updatePanelSettings(tS)
    end,
    function() -- Right click: current convar settings
      local tS = {}
      local tC = GLOB_CONFIG.VARUSR
      for iD = 1, #tC do
        local vO, vM = tC[iD][1], tC[iD][2]
        tS[tKeys.Info[iD]] = vO[vM](vO)
      end
      updatePanelSettings(tS)
    end
  )
  if(not IsValid(pItem)) then return end
  -- Reset all the values to the defaults
  pItem = luapadSetButton(pFrame, "revert",
    function() local tC = GLOB_CONFIG.VARUSR
      for iD = 1, #tC do local tV = tC[iD]; tV[1]:Revert() end
    end)
  if(not IsValid(pItem)) then return end
  pFrame:InvalidateLayout(true)
  pFrame:InvalidateChildren(true)
  local iX, iY = pItem:GetPos()
  local iW, iH = pItem:GetSize()
  local nL, nT, nR, nB = pFrame:GetDockPadding()
  pFrame:SetSize(nW, iY + iH + nB)
  pFrame:SetStreamInfo()
  pFrame:MakePopup()
end

--[[
 * Sends admin setting values to the server
 * tV > Array of {convar, value} pairs
]]
local function luapadSendAdmin(tV)
  if(SERVER) then return end
  if(not istable(tV)) then return end
  local tC, nV = GLOB_CONFIG.ADDONN, #tV
  net.Start(tC[2]..".AdminSetting")
  net.WriteUInt(nV, 8)
  for iD = 1, nV do
    local vV = tV[iD]
    net.WriteString(vV[1]:GetName())
    net.WriteString(tostring(vV[2]))
  end
  net.SendToServer()
end

--[[
 * Opens a frame panel to manipulate the user settings
 * If the panel is opened the main frame is considered visible
 * If an item fails to create the panel closing will report it
]]
function luapad.OpenSettingsAdmin()
  if(SERVER) then return end
  local user = LocalPlayer()
  if(not canUserAccess(user, true, true)) then
    luapad.SetStatus("luapad.settings.denied", "STAT_WR"); return end
  if(IsValid(luapad.Frame)) then
    luapad.Frame:CloseSettings()
  end
  luapad.AdminSetting = vgui.Create("DFrame")
  local pFrame = luapad.AdminSetting
  if(not IsValid(pFrame)) then
    local sE = language.GetPhrase("luapad.settings.error.no_frame")
    luapad.SetConsole(sE:format("admin"), "STAT_ER"); return
  end
  -- Custom frame configuration
  local pItem, tVar = nil, {}
  local nX, nY = gui.MousePos()
  local nW, nH = 400, 400
  local sW, sH = ScrW(), ScrH()
  -- Custom frame class methods
  pFrame[GLOB_CONFIG.STORKY] = {}
  function pFrame:SetStreamInfo(...)
    local tT = self:GetTable()
    tT[GLOB_CONFIG.STORKY] = {}
    tT[GLOB_CONFIG.STORKY].P = "luapad.settings.admin.%s"
    tT[GLOB_CONFIG.STORKY].A = {...} -- Current info
  end
  function pFrame:GetStreamInfo()
    local tT = self:GetTable()
    local tS = tT[GLOB_CONFIG.STORKY]
    return tS.P, tS.A
  end
  function pFrame:OnClose()
    if(IsValid(self)) then
      local sP, tA = self:GetStreamInfo()
      if(sP and not table.IsEmpty(tA)) then local sC, sI = unpack(tA)
        luapad.SetStatus(sP:format("no_item"), "STAT_ER", "admin", sC, sI)
      end
    end
    self:Remove(); luapad.AdminSetting = nil
  end
  pFrame:SetTitle(language.GetPhrase("luapad.settings.admin.title"):format(GLOB_CONFIG.ADDONN[1]))
  pFrame:SetStreamInfo()
  pFrame:SetSize(nW, nH)
  pFrame:SetIcon(luapad.ToIcon("user_suit"))
  pFrame:DockPadding(10,30,10,10)
  pFrame:SetPos(math.Clamp(nX, 0, sW - nW), math.Clamp(nY, 0, sH - nH))
  pFrame:SetDeleteOnClose(true)
  -- The controls hold pending values until they are sent to the server
  pItem = luapadSetCheckBox(pFrame, VAR_ADM)
  if(not IsValid(pItem)) then pFrame:Close() return end
  table.insert(tVar, {pItem, VAR_ADM, "GetChecked"})
  pItem = luapadSetCheckBox(pFrame, VAR_EDT)
  if(not IsValid(pItem)) then pFrame:Close() return end
  table.insert(tVar, {pItem, VAR_EDT, "GetChecked"})
  pItem = luapadSetCheckBox(pFrame, VAR_GAM)
  if(not IsValid(pItem)) then pFrame:Close() return end
  table.insert(tVar, {pItem, VAR_GAM, "GetChecked"})
  pItem = luapadSetNumSlider(pFrame, VAR_CHR, 0)
  if(not IsValid(pItem)) then pFrame:Close() return end
  table.insert(tVar, {pItem, VAR_CHR, "GetValue"})
  pItem = luapadSetNumSlider(pFrame, VAR_ARN, 0)
  if(not IsValid(pItem)) then pFrame:Close() return end
  table.insert(tVar, {pItem, VAR_ARN, "GetValue"})
  -- Reads the control values or the convar defaults
  local function collectValues(bDef)
    local tV = {}
    for iD = 1, #tVar do local tI = tVar[iD]
      local pI, vC, sM = tI[1], tI[2], tI[3]
      local vV = (bDef and vC:GetDefault() or pI[sM](pI))
      if(isbool(vV)) then vV = (vV and 1 or 0) -- Boolean
      elseif(isnumber(vV)) then vV = math.Round(vV, pI:GetDecimals())
      else vV = tostring(vV or "") end -- Default to string
      tV[iD] = {vC, vV} -- String does not need conversion
    end; return tV
  end
  -- Updates the controls with the provided or replicated values
  local function updateControls(tV)
    for iD = 1, #tVar do local tI = tVar[iD]
      local pI, vC, sM = tI[1], tI[2], tI[3]
      local vV = (tV and tV[iD][2] or vC:GetString())
      if(sM == "GetChecked") then
        pI:SetValue(tobool(vV))
      elseif(sM == "GetText") then
        pI:SetValue(tostring(vV))
      else
        pI:SetValue(tonumber(vV) or 0)
      end
    end
  end
  -- Send the pending values to the server or reload the replicated ones
  pItem = luapadSetButton(pFrame, "manager",
    function() local tV = collectValues(false); luapadSendAdmin(tV) end,
    function() updateControls() end)
  if(not IsValid(pItem)) then pFrame:Close() return end
  -- Reset all the values to the defaults on the server
  pItem = luapadSetButton(pFrame, "revert",
    function() local tV = collectValues(true)
      updateControls(tV); luapadSendAdmin(tV)
    end)
  if(not IsValid(pItem)) then pFrame:Close() return end
  pFrame:InvalidateLayout(true)
  pFrame:InvalidateChildren(true)
  local iX, iY = pItem:GetPos()
  local iW, iH = pItem:GetSize()
  local nL, nT, nR, nB = pFrame:GetDockPadding()
  pFrame:SetSize(nW, iY + iH + nB)
  pFrame:SetStreamInfo()
  pFrame:MakePopup()
end

function luapad.OpenExecuteMenu()
  local pMenu = DermaMenu()
  if(not IsValid(pMenu)) then return end
  pMenu:SetPos(gui.MousePos())
  luapadAttachExecuteMenu(pMenu)
  pMenu:Open()
end

function luapad.OpenRefreshMenu()
  local pMenu = DermaMenu()
  if(not IsValid(pMenu)) then return end
  pMenu:SetPos(gui.MousePos())
  luapadAttachRefreshMenu(pMenu)
  pMenu:Open()
end

function luapad.OpenCloseMenu()
  local pMenu = DermaMenu()
  if(not IsValid(pMenu)) then return end
  pMenu:SetPos(gui.MousePos())
  luapadAttachCloseMenu(pMenu)
  pMenu:Open()
end

--[[
 * Makes a tab active and scrolls the tab list to it
 * vTre > The tab to be shown
]]
function luapad.ShowTab(vTre)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end
  pS:SetActiveTab(pT)
  pS.tabScroller:ScrollToChild(pT)
  pT:GetTextArea():RequestFocus()
end

--[[
 * Sorts the tabs. The active tab stays the same
 * Tabs with equal values are arranged by name and then by path
 * sKey  > Value to sort by: name, path, type or size (content length)
 * bDesc > Use descending order
]]
function luapad.SortTabs(sKey, bDesc)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  local tS, tI, tV = GLOB_CONFIG.SRTTAB, pS:GetItems(), {}
  local fGet = tS[sKey] -- The menu order is not a function
  if(not isfunction(fGet) or #tI == 0) then return end
  for iD = 1, #tI do
    local pT = tI[iD].Tab; local tN = pT:GetStreamInfo()
    tV[iD] = {Item = tI[iD], ID = iD, Val = fGet(pT, tN),
      Name = tS.name(pT, tN), Path = tS.path(pT, tN)}
  end
  table.sort(tV, function(u, v)
    if(u.Val ~= v.Val) then
      if(bDesc) then return u.Val > v.Val end
      return u.Val < v.Val
    end
    if(u.Name ~= v.Name) then return u.Name < v.Name end
    if(u.Path ~= v.Path) then return u.Path < v.Path end
    return u.ID < v.ID
  end)
  -- The sheet and its scroller have separate lists which must match
  local pC = pS.tabScroller
  for iD = 1, #tV do
    tI[iD] = tV[iD].Item
    pC.Panels[iD] = tV[iD].Item.Tab
  end
  pC:InvalidateLayout(true)
  local pA = pS:GetActiveTab()
  if(IsValid(pA)) then pC:ScrollToChild(pA) end
  local sK = "luapad.menu.sort."..sKey..(bDesc and ".desc" or ".asc")
  luapad.SetStatus("luapad.tabs.sorted", "STAT_OK", #tI, language.GetPhrase(sK))
end

--[[
 * Opens a menu with all the tabs to choose the active one
]]
function luapad.OpenTabsMenu()
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  local tI, pA = pS:GetItems(), pS:GetActiveTab()
  if(#tI == 0) then return end
  local pMenu = DermaMenu()
  if(not IsValid(pMenu)) then return end
  pMenu:SetPos(gui.MousePos())
  for iD = 1, #tI do
    local pT = tI[iD].Tab
    local tS = pT:GetStreamInfo()
    local sN = (luapad.IsHere(tS.Term) and tS.Term or tS.Name)
    local pO = pMenu:AddOption(iD..": "..sN, function()
      if(IsValid(pT)) then luapad.ShowTab(pT) end
    end) -- The active tab is marked instead of showing its icon
    pO:SetImage(luapad.ToIcon((pT == pA) and "tick" or luapad.GetIcon(tS.Icon)))
    pO:SetTooltip(tS.Path..tS.Name)
  end
  pMenu:Open()
end

--[[
 * Opens a menu with the options for sorting the tabs
]]
function luapad.OpenSortMenu()
  if(SERVER) then return end
  local pMenu = DermaMenu()
  if(not IsValid(pMenu)) then return end
  pMenu:SetPos(gui.MousePos())
  local tS = GLOB_CONFIG.SRTTAB
  for iD = 1, #tS do
    local sKey = tS[iD]
    local sK = "luapad.menu.sort."..sKey
    pMenu:AddOption(language.GetPhrase(sK..".asc"), function()
      luapad.SortTabs(sKey, false)
    end):SetImage(luapad.ToIcon("arrow_down"))
    pMenu:AddOption(language.GetPhrase(sK..".desc"), function()
      luapad.SortTabs(sKey, true)
    end):SetImage(luapad.ToIcon("arrow_up"))
  end
  pMenu:Open()
end

--[[
 * Attaches the edit options to a menu as they are described in the configuration
 * pMenu > The menu being populated
 * tM    > Menu description with groups of options
 * vTre  > The tab the options apply to
]]
local function luapadAttachEditMenu(pMenu, tM, vTre)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  if(not IsValid(pMenu)) then return end
  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end
  for iG = 1, #tM do
    local tG = tM[iG]
    local sG = "luapad.menu.edit."..tG.Key
    local pIn, pOp = pMenu:AddSubMenu(language.GetPhrase(sG))
    pOp:SetImage(luapad.ToIcon(tG.Icon))
    for iD = 1, #tG do
      local tO = tG[iD]
      local sK = sG.."."..tO.Key
      local pO = pIn:AddOption(language.GetPhrase(sK), function()
        local pA = (IsValid(pT) and pT:GetTextArea() or nil)
        if(not IsValid(pA)) then return end
        local bS = (input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT))
        if(tO.Act(pA, bS) == false) then
          luapad.SetStatus("luapad.edit.select", "STAT_WR")
        end
        pA:RequestFocus()
      end)
      pO:SetImage(luapad.ToIcon(tO.Icon))
      pO:SetTooltip(language.GetPhrase(sK..".tip"))
    end
  end
end

function luapad.OpenEditMenu(vTre)
  if(SERVER) then return end
  local pMenu = DermaMenu()
  if(not IsValid(pMenu)) then return end
  pMenu:SetPos(gui.MousePos())
  luapadAttachEditMenu(pMenu, GLOB_CONFIG.EDTMEN.L, vTre)
  pMenu:Open()
end

function luapad.OpenOrderMenu(vTre)
  if(SERVER) then return end
  local pMenu = DermaMenu()
  if(not IsValid(pMenu)) then return end
  pMenu:SetPos(gui.MousePos())
  luapadAttachEditMenu(pMenu, GLOB_CONFIG.EDTMEN.R, vTre)
  pMenu:Open()
end

function luapad.SetFontEntry(vTre)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end
  pT:GetTextArea():SetFontInfo()
end

function luapad.OpenFontMenu(vTre)
  local pMenu = DermaMenu()
  if(not IsValid(pMenu)) then return end
  pMenu:SetPos(gui.MousePos())
  luapadAttachFontMenu(pMenu, vTre)
  pMenu:Open()
end

--[[
 * Apply a theme on a tab via the console variable
 * vTre > Tab index to update the theme for
 * sTem > Theme source to use. Defaults to convar
]]
function luapad.SetThemeEntry(vTre, sTem)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end
  local pA = pT:GetTextArea()
  if(not IsValid(pA)) then return end
  local sV = tostring(sTem or VAR_THM:GetString())
  local tT = GLOB_CONFIG.TEMSRC
  local bI, sI, sT = luapad.DecodeTheme(sV)
  local sD = luapad.EncodeTheme(bI, sI, sT)
  if(sI == tT.S) then
    local tS = derma.GetNamedSkin(sT)
    if(istable(tS)) then
      luapad.SetThemeSkin(pT, tS, sT)
    else
      pA:SetThemeDefault()
      luapad.SetStatus("luapad.theme.skin_na", "STAT_WR", sT)
    end
  elseif(sI == tT.F) then
    luapad.SetThemeFile(pT, sT)
  else
    local bD = (sT:sub(1, 1) == "V")
    local bB = (sT:sub(2, 2) == "V")
    pT:GetTextArea():SetThemeDefault(bD, bB)
  end
  -- Apply theme inversion
  if(bI) then pA:SetThemeInvert() end
  -- Save theme in the stream info
  pT:GetStreamInfo().Teme = sD
end

--[[
 * Opens the theme selection context menu
]]
function luapad.OpenThemeMenu(vTre)
  local pMenu = DermaMenu()
  if(not IsValid(pMenu)) then return end
  pMenu:SetPos(gui.MousePos())
  luapadAttachThemeMenu(pMenu, vTre)
  pMenu:Open()
end

--[[
 * Saves the current tab theme to a file
 * vTre > The tab to save the theme for (def active)
 * sN   > A custom name for our theme
 * bOvr > Force overwrite flag
]]
function luapad.SaveThemeFile(vTre, sN, bOvr)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end
  local pA = pT:GetTextArea()
  if(not IsValid(pA)) then return end
  local tV = GLOB_CONFIG.VALDFS
  local sN = tostring(sN or GLOB_CONFIG.THMDEF[2]) -- Bare name, no extension
  if(not luapad.IsHere(sN)) then
    luapad.SetStatus("luapad.theme.missing", "STAT_ER", sN); return end
  if(not luapad.IsPath(sN)) then
    luapad.SetStatus("luapad.theme.reserved", "STAT_ER", sN); return end
  if(sN:match(tV[1]) or sN:find(".", 1, true)) then
    luapad.SetStatus("luapad.theme.invalid", "STAT_ER", sN); return end
  local oB, sB, sF = luapad.GetThemeDir(sN)
  if(not file.IsDir(sB, "DATA")) then file.CreateDir(sB) end
  if(bOvr or not file.Exists(sB..sF, "DATA")) then
    -- Build everything first so an error cannot leave a truncated file
    local tK, tL = pA:GetThemeKeys(), {}
    local tH, sEx = pA:GetTable().Highlight, GLOB_CONFIG.DELIMS.I
    for iK = 1, #tK do local sK = tK[iK]
      local tE = tH[sK]
      if(tE) then local nR, nG, nB, nA = tE[1]:Unpack()
        tL[#tL + 1] = table.concat({sK, nR, nG, nB, nA, (tE[2] and "V" or "X")}, sEx)
      end
    end
    file.Write(sB..sF, table.concat(tL, "\n").."\n")
    if(file.Exists(sB..sF, "DATA")) then
      luapad.SetStatus("luapad.theme.save_ok", "STAT_OK", oB, sF)
    else
      luapad.SetStatus("luapad.theme.open_fail", "STAT_ER", oB, sF)
    end
  else
    luapad.ShowConfirmDialog(
      language.GetPhrase("luapad.dialog.theme.exists"), sN,
      language.GetPhrase("luapad.dialog.button.save"), function(sName)
        local sU = tostring(sName or "") -- Passed as typed. Dots are rejected above
        luapad.SaveThemeFile(pT, sU, (sU == sN)) -- Same name confirms overwrite
      end,
      language.GetPhrase("luapad.dialog.button.cancel"))
  end
end

--[[
 * Apply a theme on a tab via a theme file
 * vTre > Theme index/object to apply for
 * sN   > Theme file to apply (no extension)
]]
function luapad.SetThemeFile(vTre, sN)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end
  local tV = GLOB_CONFIG.VALDFS
  local sN = tostring(sN or GLOB_CONFIG.THMDEF[2])
  if(not luapad.IsHere(sN)) then
    luapad.SetStatus("luapad.theme.missing", "STAT_ER", sN); return end
  if(not luapad.IsPath(sN)) then
    luapad.SetStatus("luapad.theme.reserved", "STAT_ER", sN); return end
  if(sN:match(tV[1]) or sN:find(".", 1, true)) then
    luapad.SetStatus("luapad.theme.invalid", "STAT_ER", sN); return end
  local oB, sB, sF = luapad.GetThemeDir(sN)
  local sR = file.Read(sB..sF, "DATA") -- Reading never creates folders
  if(not sR) then
    luapad.SetStatus("luapad.theme.file_miss", "STAT_WR", oB, sF)
    return
  end
  local pA = pT:GetTextArea()
  if(not IsValid(pA)) then return end
  local sEx = GLOB_CONFIG.DELIMS.I
  local sRw = GLOB_CONFIG.DELIMS.N
  local tW = sRw:Explode(sR, true)
  local tH = pA:GetTable().Highlight
  for iD = 1, #tW do -- Every line contains token and color
    local tT = sEx:Explode(tW[iD])
    for iT = 1, 6 do tT[iT] = tostring(tT[iT] or ""):Trim() end
    local sT = tT[1] -- Color token to search for
    if(tH[sT]) then -- Color token is present so update
      local nR = luapad.ToColor(tT[2], 0)
      local nG = luapad.ToColor(tT[3], 0)
      local nB = luapad.ToColor(tT[4], 0)
      local nA = luapad.ToColor(tT[5], 255)
      tH[sT][1] = Color(nR, nG, nB, nA)
      tH[sT][2] = (tT[6]:sub(1, 1) == "V")
    end
  end
  pA:RefreshView()
  pA:InvalidateLayout()
end

--[[
 * Apply a theme on a tab via a derma skin
]]
function luapad.SetThemeSkin(vTre, tS, sS)
  if(SERVER) then return end
  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end
  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end
  local pA = pT:GetTextArea()
  if(not IsValid(pA)) then return end
  local tS = (tS or derma.GetDefaultSkin())
  if(not istable(tS)) then return end
  local tH = pA:GetTable().Highlight
  local sD = GLOB_CONFIG.DELIMS.V
  local tK, tM = pA:GetThemeKeys()
  for iK = 1, #tK do
    local sK = tK[iK]
    local vM = tM[sK]
    if(vM and isstring(vM[1])) then
      local sP, bB = vM[1], tobool(tH[sK][2])
      local bO = (vM[2] ~= nil) and tobool(vM[2]) or bB
      local vP, tP = tS, sD:Explode(sP)
      for iP = 1, #tP do vP = vP[tP[iP]]
        if(not vP) then
          luapad.SetStatus("luapad.theme.skin_miss", "STAT_WR", sS, sP)
          return -- Somewhere along the way a color cannot be obtained
        end
      end
      if(not IsColor(vP)) then
        luapad.SetStatus("luapad.theme.skin_bad", "STAT_WR", sS, sP)
        return -- Somewhere along the way a color cannot be obtained
      end
      tH[sK][1], tH[sK][2] = vP, bO
    end -- Update the string expression
  end
  pA:RefreshView()
  pA:InvalidateLayout()
end

function luapad.IsOpen(name, path)
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return false end

  local tI = pS:GetItems()
  local nI = #tI
  if(nI <= 0) then return false end

  local sPth = tostring(path or "")
  local sNam = tostring(name or "")

  if(sPth ~= "") then
    sNam = sPth .. sNam
  end

  for iD = 1, nI do
    local tP = tI[iD]
    local pT = tP.Tab
    if(IsValid(pT)) then
      local tS = pT:GetStreamInfo()
      local sF = tS.Path .. tS.Name
      local sN, sT = tS.Name, tS.Term
      if(sPth ~= "") then
        if(sF == sNam) then return true end
      else
        if(sN == sNam) then return true end
        if(sT == sNam) then return true end
      end
    end
  end; return false
end

--[[
 * Adds a new tab to the property sheet files
 * New tabs must always be opened in the data folder
 * cont > Text panel contents manipulated
 * path > The file path relative to the game folder
]]
function luapad.NewTab(cont, path)
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local bB, sB, oB = luapad.GetPath(path)

  if(bB) then
    local pA = pS:GetActiveTab()
    local nF = VAR_MXF:GetInt()
    local sF = GLOB_CONFIG.FMNAME
    local tI, iF = pS:GetItems(), nil
    local sCon = tostring(cont or "")

    file.CreateDir(sB)

    for iD = 1, nF do
      local sN = sF:format(iD)
      if(not file.Exists(sB..sN, "DATA") and not luapad.IsOpen(sN)) then
        iF = iD
        break
      end
    end

    if(iF) then -- Index is present open the file
      if(IsValid(pA)) then local tS = pA:GetStreamInfo()
        luapad.AddTab(sF:format(iF), sCon, oB, nil, nil, tS.Teme, tS.Font, tS.Tabs)
        luapad.SetStatus("luapad.newtab.active", "STAT_OK", oB)
      else
        luapad.AddTab(sF:format(iF), sCon, oB)
        luapad.SetStatus("luapad.newtab.default", "STAT_OK", oB)
      end
    else -- Rise a status bar message
      luapad.SetStatus("luapad.newtab.limit", "STAT_ER", nF, oB)
    end
  else
    luapad.SetStatus("luapad.newtab.denied", "STAT_WR", oB)
  end
end

--[[
 * Adds a new tab relative to the active tab path
]]
function luapad.NewTabActive()
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local aT = pS:GetActiveTab()
  if(not IsValid(aT)) then return end

  luapad.NewTab(nil, aT:GetStreamInfo().Path)
end

--[[
 * Every request is relative to the main game folder
 * Paths starting with `data/` use the `data` folder
 * This is done so that the file can be reloaded properly
 * Otherwise it will just read the game file system where
 * the content is refreshed during the game startup
]]
function luapad.OpenTree()
  if(SERVER) then return end

  local pSheet = luapad.PropertySheet
  if(not IsValid(pSheet)) then return end

  if (luapad.BrowserArea) then
    local pB = luapad.BrowserArea
    if(IsValid(pB)) then pB:Remove() end
    luapad.BrowserArea = nil
  end

  local nR = GLOB_CONFIG.FRACGR
  local nX, nY = pSheet:GetPos()
  local nW, nH = pSheet:GetSize()
  local nM = (nR * nW) / 2
  -- Browser position and size
  local xB, yB = (nX + (nW - nM)), (nY + 22)
  local xS, yS = nM, (nH - 23)
  -- Base panel to dock others to
  luapad.BrowserArea = vgui.Create("DPanel", luapad.Frame)
  if(not IsValid(luapad.BrowserArea)) then return end
  luapad.BrowserArea:DockPadding(2,2,2,2)
  luapad.BrowserArea:SetPos(xB, yB)
  luapad.BrowserArea:SetSize(xS, yS)

  -- Close Button with the entire span
  local pClose = vgui.Create("DButton", luapad.BrowserArea)
  if(not IsValid(pClose)) then return end
  pClose:Dock(LEFT)
  pClose:SetWide(16)
  pClose:SetText("X")
  pClose:SetTooltip(language.GetPhrase("luapad.panel.close"))
  function pClose:DoClick()
    local pB = luapad.BrowserArea
    if(IsValid(pB)) then pB:Remove() end
    luapad.BrowserArea = nil
  end

  -- Tree panel to browse for a file
  local pTree = vgui.Create("DFileBrowser", luapad.BrowserArea)
  if(not IsValid(pTree)) then return end
  pTree:Clear()
  pTree:Dock(FILL)
  pTree:SetTooltip(language.GetPhrase("luapad.browse.tree"))
  luapad.BrowserArea:InvalidateChildren(true)
  -- Populate an origin relative to the game folder
  function pTree:PopulateOrigin(sD)
    -- Check of the leading folder is enabled
    local bB, sB, oB = luapad.GetPath(sD)
    local sN = oB:gsub("/.*$", "")
    local tC = ENABLE_FOLDER[sN]
    if(not tC) then pClose:DoClick()
      luapad.SetStatus("luapad.browse.banned", "STAT_WR", oB)
      return
    end
    local tK = table.GetKeys(ENABLE_EXTENS)
    local sE = "*."..table.concat(tK, " *.")
    self:SetTooltip(language.GetPhrase("luapad.browse.structure"):format(oB))
    self:SetPath(bB and "DATA" or "GAME")
    self:SetBaseFolder((bB and sB or oB):sub(1, -2))
    self:SetFileTypes(sE)
    self:SetOpen(true)
  end
  -- Open the file when double clicked
  function pTree:OnDoubleClick(sF, pP)
    local sN = string.GetFileFromFilename(sF)
    local sD = string.GetPathFromFilename(sF)
    local sE = string.GetExtensionFromFilename(sF)
    local tE = (sE and ENABLE_EXTENS[sE] or nil)
    local sI = (tE and tE.Icon or "page")
    local bP, sT = (self:GetPath() == "DATA"), VAR_THM:GetString()
    local bB, sB, oB = luapad.GetPath(bP and GLOB_CONFIG.DATADR[1]..sD or sD)
    if(luapad.IsOpen(sN, oB)) then
      luapad.SetStatus("luapad.browse.opened", "STAT_WR", oB, sN)
      return
    end
    if(bB) then -- The contents in the data folder are refreshed on write
      luapad.AddTab(sN, file.Read(sB .. sN, "DATA"), oB, nil, sI, sT)
    else -- Every other folder could not be refreshed but read
      luapad.AddTab(sN, file.Read(oB .. sN, "GAME"), oB, nil, sI, sT)
    end
  end
  -- Called after a file is clicked
  function pTree:OnSelect(sF, pF)
  end
  -- Copy the full path after right click
  function pTree:OnRightClick(sF, pF)
    SetClipboardText(sF)
  end
  return pTree
end

--[[
 * Selects the next match in the active tab. Works with closed search window
 * bRev > Search backwards
]]
function luapad.SearchNext(bRev)
  if(SERVER) then return end
  local pF, pA, tQ = luapad.SearchFrame, nil, nil
  if(IsValid(pF)) then pA, tQ = pF:GetSearch() end
  if(not pA) then luapad.OpenSearch(); return end
  local iR, tM, bW, sE = pA:FindMatch(tQ, bRev)
  if(sE) then
    luapad.SetStatus("luapad.search.error", "STAT_ER", sE)
  elseif(not iR) then
    luapad.SetStatus("luapad.search.missing", "STAT_WR", tQ.Src)
  else -- Move the caret to mark the match
    pA:SetCaret({iR, tM[2] + 1}, {iR, tM[1]})
    local sK = (bW and "luapad.search.wrapped" or "luapad.search.found")
    luapad.SetStatus(sK, "STAT_OK", tQ.Src, iR, tM[1], tM[2])
  end
end

--[[
 * Shows how many matches there are in the active tab
]]
function luapad.SearchCount()
  if(SERVER) then return end
  local pF = luapad.SearchFrame
  if(not IsValid(pF)) then return end
  local pA, tQ = pF:GetSearch()
  if(not pA) then return end
  local nC, sE = pA:CountMatches(tQ)
  if(sE) then luapad.SetStatus("luapad.search.error", "STAT_ER", sE); return end
  luapad.SetStatus("luapad.search.count", "STAT_OK", nC, tQ.Src)
end

--[[
 * Replaces the selected match and selects the next one
 * When the selection is not a match only selects the next one
]]
function luapad.SearchReplace()
  if(SERVER) then return end
  local pF = luapad.SearchFrame
  if(not IsValid(pF)) then return end
  local pA, tQ, sR = pF:GetSearch()
  if(not pA) then return end
  local bR, sE = pA:ReplaceMatch(tQ, sR)
  if(sE) then luapad.SetStatus("luapad.search.error", "STAT_ER", sE); return end
  luapad.SearchNext()
end

--[[
 * Replaces all the matches in the active tab with one undo step
]]
function luapad.SearchReplaceAll()
  if(SERVER) then return end
  local pF = luapad.SearchFrame
  if(not IsValid(pF)) then return end
  local pA, tQ, sR = pF:GetSearch()
  if(not pA) then return end
  local nC, sE = pA:ReplaceAllMatches(tQ, sR)
  if(sE) then luapad.SetStatus("luapad.search.error", "STAT_ER", sE); return end
  luapad.SetStatus("luapad.search.replaced", "STAT_OK", nC, tQ.Src)
end

--[[
 * Closes the search window together with the main frame
 * In debug mode it is deleted, otherwise it is hidden and keeps its texts
]]
function luapad.CloseSearch()
  if(SERVER) then return end
  local pF = luapad.SearchFrame
  if(IsValid(pF)) then pF:Close() end
  if(not luapad.debugmode) then return end
  if(IsValid(pF)) then pF:Remove() end
  luapad.SearchFrame = nil
end

--[[
 * Creates a label and a text entry on a search page
]]
local function luapadSetSearchEntry(pPage, sKey, nY, nW)
  local pL = vgui.Create("DLabel", pPage)
  pL:SetPos(8, nY)
  pL:SetSize(80, 22)
  pL:SetDark(true)
  pL:SetText(language.GetPhrase("luapad.search."..sKey))
  local pE = vgui.Create("DTextEntry", pPage)
  pE:SetPos(92, nY)
  pE:SetSize(nW - 100, 22)
  pE:SetTooltip(language.GetPhrase("luapad.search."..sKey..".tip"))
  function pE:OnKeyCodePressed(nC) -- Same keys as the editor
    if(nC ~= KEY_F3) then return end
    luapad.SearchNext(input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL))
    return true
  end
  return pE
end

--[[
 * Creates a row of equal buttons on a search page
 * ... > Pairs of phrase key and function
]]
local function luapadSetSearchButtons(pPage, nY, nW, ...)
  local tA = {...}
  local nB = #tA / 2
  local nS = math.floor((nW - 16 - (nB - 1) * 5) / nB)
  for iB = 1, nB do
    local sK, fA = "luapad.search."..tA[2 * iB - 1], tA[2 * iB]
    local pB = vgui.Create("DButton", pPage)
    pB:SetPos(8 + (iB - 1) * (nS + 5), nY)
    pB:SetSize(nS, 24)
    pB:SetText(language.GetPhrase(sK))
    pB:SetTooltip(language.GetPhrase(sK..".tip"))
    function pB:DoClick() fA() end
  end
end

--[[
 * Opens the search window. There is only one, so it is reused when present
 * The window is not modal and the editor can be used while it is opened
 * sCon  > Text to search for. Defaults to the selection in the active tab
 * sPage > The page to be shown: find (default), replace or row
]]
function luapad.OpenSearch(sCon, sPage)
  if(SERVER) then return end
  local pMain, pSheet = luapad.Frame, luapad.PropertySheet
  if(not IsValid(pMain) or not IsValid(pSheet)) then return end

  local sP = tostring(sPage or "find")
  if(sCon == nil) then
    local pT = pSheet:GetTabSwitch()
    local pA = (IsValid(pT) and pT:GetTextArea() or nil)
    sCon = (IsValid(pA) and pA:GetSelection() or "")
  end

  local pFrame = luapad.SearchFrame
  if(IsValid(pFrame)) then
    pFrame:SetVisible(true)
    pFrame:MakePopup() -- Bring it above the editor
    pFrame:ShowPage(sP, sCon); return pFrame
  end

  pFrame = vgui.Create("DFrame")
  if(not IsValid(pFrame)) then
    luapad.SetConsole("Failed creating the search window!", "STAT_ER"); return
  end
  luapad.SearchFrame = pFrame

  local nW, nH = 400, 270
  local nX, nY = pMain:GetPos()
  pFrame:SetSize(nW, nH)
  pFrame:SetPos(math.Clamp(nX + pMain:GetWide() - nW - 40, 0, math.max(ScrW() - nW, 0)),
                math.Clamp(nY + 90, 0, math.max(ScrH() - nH, 0)))
  pFrame:SetTitle(language.GetPhrase("luapad.search.title"):format(GLOB_CONFIG.ADDONN[1]))
  pFrame:SetIcon(luapad.ToIcon("find"))
  pFrame:SetScreenLock(true)
  pFrame:SetDeleteOnClose(false) -- F3 uses the texts when the window is closed

  -- Last used search and replace text
  local tI = {Find = "", Repl = ""}
  pFrame[GLOB_CONFIG.STORKY] = tI
  function pFrame:GetStreamInfo()
    return self:GetTable()[GLOB_CONFIG.STORKY]
  end

  --[[
   * Returns the editor of the active tab, the search query and the replacement
   * Nothing is returned when there is no editor or text to search for
  ]]
  function pFrame:GetSearch()
    local pS = luapad.PropertySheet
    if(not IsValid(pS)) then return nil end
    local pT = pS:GetTabSwitch()
    if(not IsValid(pT)) then return nil end
    local pA = pT:GetTextArea()
    if(not IsValid(pA)) then return nil end
    local tS, tO = self:GetStreamInfo(), {}
    for iD = 1, #GLOB_CONFIG.VARSRC do
      local tV = GLOB_CONFIG.VARSRC[iD]
      tO[tV[1]] = tV[2]:GetBool()
    end
    local tQ = pA:GetSearchQuery(tS.Find, tO)
    if(not tQ) then return nil end
    return pA, tQ, tS.Repl
  end

  local tPage = {} -- Tab and the entry to be focused for every page
  local nP = nW - 28 -- Page width without the sheet padding
  local pTabs = vgui.Create("DPropertySheet", pFrame)
  pTabs:SetPos(5, 28)
  pTabs:SetSize(nW - 10, 160)
  pTabs:SetFadeTime(0)
  local function addPage(sKey, sIco)
    local pPage = vgui.Create("DPanel", pTabs)
    local sN = language.GetPhrase("luapad.search.page."..sKey)
    tPage[sKey] = {Tab = pTabs:AddSheet(sN, pPage, luapad.ToIcon(sIco), false, false).Tab}
    return pPage
  end

  local function findNext() luapad.SearchNext(false) end
  local function findPrev() luapad.SearchNext(true) end

  -- Find page
  local pPage = addPage("find", "find")
  local pFind = luapadSetSearchEntry(pPage, "text", 8, nP)
  tPage.find.Entry = pFind
  luapadSetSearchButtons(pPage, 92, nP,
    "prev", findPrev, "next", findNext, "total", luapad.SearchCount)

  -- Replace page
  local pPage = addPage("replace", "text_replace")
  local pFrep = luapadSetSearchEntry(pPage, "text", 8, nP)
  local pRepl = luapadSetSearchEntry(pPage, "with", 36, nP)
  tPage.replace.Entry = pFrep
  luapadSetSearchButtons(pPage, 64, nP,
    "prev", findPrev, "next", findNext, "total", luapad.SearchCount)
  luapadSetSearchButtons(pPage, 92, nP,
    "replace", luapad.SearchReplace, "replall", luapad.SearchReplaceAll)

  -- Go to row page
  local pPage = addPage("row", "text_linespacing")
  local pRow = luapadSetSearchEntry(pPage, "row", 8, nP)
  local function goToRow() luapad.GoToLine(nil, pRow:GetText()) end
  pRow:SetNumeric(true)
  pRow.OnEnter = goToRow
  tPage.row.Entry = pRow
  luapadSetSearchButtons(pPage, 92, nP, "goto", goToRow)

  -- Both pages use the same text
  function pFind:OnChange() tI.Find = self:GetText(); pFrep:SetText(tI.Find) end
  function pFrep:OnChange() tI.Find = self:GetText(); pFind:SetText(tI.Find) end
  function pRepl:OnChange() tI.Repl = self:GetText() end

  -- Enter drops the focus by default. Take it back to continue the search
  local function findEnter(self)
    local bS = (input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT))
    if(luapad.IsHere(tI.Find)) then luapad.SearchNext(bS) end
    self:RequestFocus()
  end
  pFind.OnEnter, pFrep.OnEnter = findEnter, findEnter
  function pRepl:OnEnter() luapad.SearchReplace(); self:RequestFocus() end

  -- Options shared between the pages. Remembered by the client
  local pOpts = vgui.Create("DPanel", pFrame)
  pOpts:SetPos(5, 192)
  pOpts:SetSize(nW - 10, nH - 197)
  for iD = 1, #GLOB_CONFIG.VARSRC do
    local sN = GLOB_CONFIG.VARSRC[iD][2]:GetName()
    local sK = "luapad.search."..sN:gsub("^"..GLOB_CONFIG.ADDONN[2].."_", "")
    local pC = vgui.Create("DCheckBoxLabel", pOpts)
    pC:SetPos(10 + ((iD - 1) % 2) * (nW / 2), 12 + math.floor((iD - 1) / 2) * 28)
    pC:SetText(language.GetPhrase(sK))
    pC:SetDark(true)
    pC:SetConVar(sN)
    pC:SetTooltip(language.GetPhrase(sK..".tip"))
    pC:SizeToContents()
  end

  function pFrame:ShowPage(sKey, sCon)
    -- The search works with single rows. Keep the previous text otherwise
    if(luapad.IsHere(sCon) and not sCon:find("\n", 1, true)) then tI.Find = sCon end
    local tP = (tPage[sKey] or tPage.find)
    pFind:SetText(tI.Find); pFrep:SetText(tI.Find)
    pTabs:SetActiveTab(tP.Tab)
    tP.Entry:RequestFocus()
    tP.Entry:SelectAllText(true)
  end

  pFrame:MakePopup()
  pFrame:ShowPage(sP, sCon)

  return pFrame
end

--[[
 * Opens the file broswer with origin equl to:
 * 1. Path is given: Use it to override browser tree origin
 * 2. Path is empty: Use default or active tab for origin
]]
function luapad.OpenScript(path)
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local tI = pS:GetItems()
  local bD = (input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT))

  if(path ~= nil) then
    local bB, sB, oB = luapad.GetPath(path)
    if(not canOperateIn(oB)) then
      luapad.SetStatus("luapad.browse.restrict", "STAT_WR", oB)
      return -- The passed
    end
    local pB = luapad.OpenTree()
    if(not IsValid(pB)) then
      luapad.SetStatus("luapad.browse.restrict", "STAT_ER", oB)
      return
    end
    pB:PopulateOrigin(oB)
    luapad.SetStatus("luapad.browse.provided", "STAT_OK", oB)
  elseif(bD or #tI == 0) then -- No active tab is present and path is empty
    local oB = table.concat(GLOB_CONFIG.DATADR)
    local pB = luapad.OpenTree()
    if(not IsValid(pB)) then
      luapad.SetStatus("luapad.browse.noitem", "STAT_ER", oB)
      return
    end
    pB:PopulateOrigin(oB)
    luapad.SetStatus("luapad.browse.default", "STAT_OK", oB)
  else -- If editor is not empty there will always be an active tab
    local aT = pS:GetActiveTab()
    if(not IsValid(aT)) then
      luapad.SetStatus("luapad.browse.noactb", "STAT_ER")
      return
    end
    local tS = aT:GetStreamInfo()
    if(not canOperateIn(tS.Path)) then
      luapad.SetStatus("luapad.browse.restrict", "STAT_WR", tS.Path)
      return
    end
    local pB = luapad.OpenTree()
    if(not IsValid(pB)) then
      luapad.SetStatus("luapad.browse.noitem", "STAT_ER", tS.Path)
      return
    end
    pB:PopulateOrigin(tS.Path)
    luapad.SetStatus("luapad.browse.active", "STAT_OK", tS.Path)
  end
end

function luapad.OpenBrowseMenu()
  if(SERVER) then return end

  local tK = table.GetKeys(ENABLE_FOLDER)
  table.sort(tK, function(u, v)
    local ru = ENABLE_FOLDER[u]
    local rv = ENABLE_FOLDER[v]
    return (ru.ID < rv.ID)
  end)
  local pMenu = DermaMenu()
  if(not IsValid(pMenu)) then return end
  pMenu:SetPos(gui.MousePos())
  local uI = "computer"
  for iD = 1, #tK do
    local sD = tK[iD]
    local sU = language.GetPhrase("luapad.browse.origin."..sD)
    local sI = (ENABLE_FOLDER[sD].Icon or uI)
    pMenu:AddOption(sU, function()
      local bB, sB, oB = luapad.GetPath(sD.."/")
      if(not canOperateIn(oB)) then
        luapad.SetStatus("luapad.browse.restrict", "STAT_WR", oB)
        return -- The passed`
      end
      local pB = luapad.OpenTree()
      if(not IsValid(pB)) then
        luapad.SetStatus("luapad.browse.noitem", "STAT_ER", oB)
        return
      end
      pB:PopulateOrigin(oB)
    end):SetImage(luapad.ToIcon(sI))
  end; pMenu:Open()
end

function luapad.SaveScript(vTre)
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end

  local tS = pT:GetStreamInfo()
  local sD, sN = tS.Path, tS.Name

  -- Configure parameters
  local tV = GLOB_CONFIG.VALDFS
  local bB, sB, oB = luapad.GetPath(sD)

  if(bB) then
    if(not canOperateIn(oB)) then
      luapad.SetStatus("luapad.save.origin", "STAT_ER", oB, sN)
      return
    end
    if(not luapad.IsHere(sN)) then
      luapad.SetStatus("luapad.name.missing", "STAT_ER", sN)
      return
    end
    if(not luapad.IsPath(oB..sN)) then
      luapad.SetStatus("luapad.name.reserved", "STAT_ER", oB..sN)
      return
    end
    if(sN:match(tV[1])) then
      luapad.SetStatus("luapad.name.invalid", "STAT_ER", sN)
      return
    end
    if(canRestrict(oB .. sN)) then
      luapad.SetStatus("luapad.save.restricted", "STAT_ER", oB, sN)
      return
    end
    -- Read contents and path
    local sF, sC = (sB .. sN), (pT:GetContents() or "")
    -- Check is the file exists
    if (not file.Exists(sF, "DATA")) then
      luapad.SaveAsScript(pT)
    else
      file.Write(sF, sC)
      pT:SetTooltip(oB..sN)
      pS:SetActiveTab(pT)

      if(file.Size(sF, "DATA") == string.len(sC)) then
        luapad.SetStatus("luapad.save.ok", "STAT_OK", oB, sN)
      else
        luapad.SetStatus("luapad.save.fail", "STAT_ER", oB, sN)
      end
    end
  else
    luapad.SetStatus("luapad.save.readonly", "STAT_WR", oB, sN)
  end
end

function luapad.SaveAsScript(vTre)
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end

  local tS = pT:GetStreamInfo()

  luapad.ShowConfirmDialog(
    language.GetPhrase("luapad.dialog.file.saveas"),
    tS.Path .. tS.Name,
    -- The dialog function which handles the input
    language.GetPhrase("luapad.dialog.button.save"), function(sName)
      -- Configure parameters
      local tV = GLOB_CONFIG.VALDFS
      local sD = string.GetPathFromFilename(sName)
      local sN = string.GetFileFromFilename(sName)
      local bB, sB, oB = luapad.GetPath(sD)
      -- In case the folder is relative to data can trigger a save
      if(bB) then
        -- Perform parameter check
        if(not canOperateIn(oB)) then
          luapad.SetStatus("luapad.save.origin", "STAT_ER", oB, sN)
          return
        end
        if(not luapad.IsHere(sN)) then
          luapad.SetStatus("luapad.name.missing", "STAT_ER", sN)
          return
        end
        if(not luapad.IsPath(oB..sN)) then
          luapad.SetStatus("luapad.name.reserved", "STAT_ER", oB..sN)
          return
        end
        if(sN:match(tV[1])) then
          luapad.SetStatus("luapad.name.invalid", "STAT_ER", sN)
          return
        end
        if(canRestrict(oB .. sN)) then
          luapad.SetStatus("luapad.save.restricted", "STAT_ER", oB, sN)
          return
        end
        -- Produce a folder relative to the data folder
        local sF, sC = (sB .. sN), (pT:GetContents() or "")
        -- Write the actual contents
        file.CreateDir(sB)
        file.Write(sF, sC)
        -- Check if the file exists
        if file.Exists(sF, "DATA") then
          luapad.SetStatus("luapad.save.ok", "STAT_OK", oB, sN)
          -- Save As gives the tab a new identity
          tS.Path, tS.Name, tS.Term = oB, sN, nil
          -- Icon handling according to extension
          local sE = string.GetExtensionFromFilename(sN)
          local tE = (luapad.IsHere(sE) and ENABLE_EXTENS[sE:lower()] or nil)
          tS.Icon = luapad.GetIcon(tE and tE.Icon or nil)
          -- Drop the old label, refresh the icon
          pT:SetText(sN)
          pT:SetImage(luapad.ToIcon(tS.Icon))
          pT:SetTooltip(oB..sN)
          pT:InvalidateLayout()
          pS:SetActiveTab(pT)
        else
          luapad.SetStatus("luapad.save.fail", "STAT_ER", oB, sN)
        end
      else
        luapad.SetStatus("luapad.save.readonly", "STAT_WR", oB, sN)
      end
    end,
    language.GetPhrase("luapad.dialog.button.cancel")
  )
end

function luapad.SaveAll()
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local tI = pS:GetItems()
  local nI, nU = #tI, 0
  if(nI <= 0) then return end
  local tV = GLOB_CONFIG.VALDFS

  for iT = 1, nI do
    local cT = tI[iT].Tab
    if(IsValid(cT)) then
      local tS = cT:GetStreamInfo()
      local sD, sN = tS.Path, tS.Name
      local bB, sB, oB = luapad.GetPath(sD)
      if(bB) then
        if(not canOperateIn(oB)) then
          luapad.SetStatus("luapad.save.origin", "STAT_ER", oB, sN)
          return -- First unsuccessful file
        end
        if(not luapad.IsHere(sN)) then
          luapad.SetStatus("luapad.name.missing", "STAT_ER", sN)
          return -- First unsuccessful file
        end
        if(not luapad.IsPath(oB..sN)) then
          luapad.SetStatus("luapad.name.reserved", "STAT_ER", oB..sN)
          return -- First unsuccessful file
        end
        if(sN:match(tV[1])) then
          luapad.SetStatus("luapad.name.invalid", "STAT_ER", sN)
          return -- First unsuccessful file
        end
        if(canRestrict(oB .. sN)) then
          luapad.SetStatus("luapad.save.restricted", "STAT_ER", oB, sN)
          return -- First unsuccessful file
        end
        local sF, sC = (sB .. sN), (cT:GetContents() or "")
        file.CreateDir(sB); file.Write(sF, sC)
        if(file.Exists(sF, "DATA")) then
          nU = nU + 1
        else
          luapad.SetStatus("luapad.save.all_fail", "STAT_ER", oB, sN, nU, nI)
          return -- First unsuccessful file
        end
      end
    end
  end

  -- In case the loop is executed
  if(nU <= 0) then -- All tabs are not from the data folder
    luapad.SetStatus("luapad.save.all_none", "STAT_WR")
  else -- Not every tab may be from the data folder
    luapad.SetStatus("luapad.save.all_ok", "STAT_OK", nU, nI)
  end
end

--[[
 * Delete the associated file with a given tab
 * Tab reference to be deleted. Defaults to active
]]
function luapad.DeleteScript(vTre)
  if(SERVER) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local pT = pS:GetTabSwitch(vTre)
  if(not IsValid(pT)) then return end

  local tS = pT:GetStreamInfo()

  luapad.ShowConfirmDialog(
    language.GetPhrase("luapad.dialog.file.delete"):format(tS.Path, tS.Name), nil,
    language.GetPhrase("luapad.dialog.button.delete"), function()
      local sD, sN = tS.Path, tS.Name
      local bB, sB, oB = luapad.GetPath(sD)

      if(bB) then

        if(not canOperateIn(oB)) then
          luapad.SetStatus("luapad.delete.origin", "STAT_ER", oB, sN)
          return
        end

        local sF = (sB .. sN)

        if (not file.Exists(sF, "DATA")) then
          luapad.SetStatus("luapad.delete.missing", "STAT_WR", oB, sN)
          return
        else
          if(canRestrict(oB .. sN)) then
            luapad.SetStatus("luapad.delete.restricted", "STAT_ER", oB, sN)
            return
          end

          file.Delete(sF)

          if file.Exists(sF, "DATA") then
            luapad.SetStatus("luapad.delete.fail", "STAT_ER", oB, sN)
          else
            luapad.SetStatus("luapad.delete.ok", "STAT_OK", oB, sN)
          end
        end
      else
        luapad.SetStatus("luapad.delete.readonly", "STAT_WR", oB, sN)
      end
    end,
    language.GetPhrase("luapad.dialog.button.cancel")
  )
end

function luapad.RunScriptClient(vTre)
  local user = LocalPlayer()
  if(SERVER or not canUserAccess(user)) then return end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local cT = pS:GetTabSwitch(vTre)
  if(not IsValid(cT)) then return end

  local sC = cT:GetContents()
  local tS = cT:GetStreamInfo()
  local sD, sN = tS.Path, tS.Name

  local sI = GLOB_CONFIG.MSGCAL:format(user:Nick(), "Client")..
             GLOB_CONFIG.FFDRPT:format(getString(sD, sN))

  runScriptHandler(sC, sI, luapad.SetStatus)
end

function luapad.RunScriptServer(vTre, bCon)
  local user = LocalPlayer()
  if(SERVER or not canUserAccess(user)) then return end

  local sA = GLOB_CONFIG.ADDONN[2]..".Upload"
  if(not canUserAcceptStream(user, sA)) then
    luapad.SetStatus("luapad.execute.denied", "COMS_WR")
    return
  end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local cT = pS:GetTabSwitch(vTre)
  if(not IsValid(cT)) then return end

  local sC = cT:GetContents()

  if(not canWriteString(sC)) then
    luapad.SetStatus("luapad.execute.too_big", "COMS_WR")
    return
  end

  local tS = cT:GetStreamInfo()
  local sD, sN = tS.Path, tS.Name
  local sI = GLOB_CONFIG.MSGCAL:format(user:Nick(), "Server")
           ..GLOB_CONFIG.FFDRPT:format(getString(sD, sN))

  net.Start(sA)
  net.WriteString(sC)
  net.WriteString(sI)
  net.WriteBool(bCon)
  net.SendToServer()
end

function luapad.RunScriptBroadcast(vTre)
  local user = LocalPlayer()
  if(SERVER or not canUserAccess(user)) then return end

  local sA = GLOB_CONFIG.ADDONN[2]..".UploadClient"
  if(not canUserAcceptStream(user, sA)) then
    luapad.SetStatus("luapad.execute.denied", "COMS_WR")
    return
  end

  local pS = luapad.PropertySheet
  if(not IsValid(pS)) then return end

  local cT = pS:GetTabSwitch(vTre)
  if(not IsValid(cT)) then return end

  local sC = cT:GetContents()

  if(not canWriteString(sC)) then
    luapad.SetStatus("luapad.execute.too_big", "COMS_WR")
    return
  end

  local tS = cT:GetStreamInfo()
  local sD, sN = tS.Path, tS.Name
  local sI = GLOB_CONFIG.MSGCAL:format(user:Nick(), "Broadcast")..
             GLOB_CONFIG.FFDRPT:format(getString(sD, sN))

  net.Start(sA)
  net.WriteString(sC)
  net.WriteString(sI)
  net.SendToServer()
end

concommand.Add(GLOB_CONFIG.ADDONN[1], luapad.Toggle)
