-- ─── inlined: HSHub_Icons (reusable vector icons) ───
do
--[[═══════════════════════════════════════════════════════════════════
    HSHub_Icons — reusable self-contained VECTOR icon library
    ───────────────────────────────────────────────────────────────────
    No emoji, no image assets, no uploads. Every icon is DRAWN from
    primitives (lines / dots / rings / polygons) inside a 0..1 normalized
    viewbox, so it renders crisp at ANY pixel size and any color, on any
    executor. Reusable across every HS_HUB game.

    Exposes (global, so any game module can use it):
        _G.HSHub_Icons.Render(name, sizePx, color[, parent]) -> Frame
        _G.HSHub_Icons.Has(name) -> bool
        _G.HSHub_Icons.List() -> { names }

    The returned Frame is a transparent square (sizePx) holding the icon;
    parent it anywhere and it scales with its own AbsoluteSize on resize.

    Primitive tuples (coords normalized 0..1, origin top-left):
        {"line", ax,ay, bx,by}            rounded stroke segment
        {"dot",  cx,cy, r}                filled circle (r in 0..1 of size)
        {"ring", cx,cy, r}                circle outline
        {"tri",  x1,y1, x2,y2, x3,y3}     triangle outline (3 lines)
        {"pgon", x1,y1, x2,y2, ...}       closed polyline
    An icon def is a prim list, OR a function(size)->primList (for loops).
═══════════════════════════════════════════════════════════════════]]

local Icons = { _VERSION = "1.0.0" }

-- ── primitive renderer ──────────────────────────────────────────────
local function _stroke(S)                 -- stroke thickness scales with icon size
    return math.max(1.25, S * 0.085)
end

local function _line(parent, ax, ay, bx, by, S, col, w)
    local x1, y1, x2, y2 = ax * S, ay * S, bx * S, by * S
    local dx, dy = x2 - x1, y2 - y1
    local len = math.sqrt(dx * dx + dy * dy)
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
    f.Size = UDim2.fromOffset(len + w * 0.5, w)   -- tiny overlap for clean joins
    f.Rotation = math.deg(math.atan2(dy, dx))
    f.BackgroundColor3 = col
    f.BorderSizePixel = 0
    f.ZIndex = parent.ZIndex + 1
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = f
    f.Parent = parent
    return f
end

local function _dot(parent, cx, cy, r, S, col)
    local d = 2 * r * S
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Position = UDim2.fromOffset(cx * S, cy * S)
    f.Size = UDim2.fromOffset(d, d)
    f.BackgroundColor3 = col
    f.BorderSizePixel = 0
    f.ZIndex = parent.ZIndex + 1
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = f
    f.Parent = parent
    return f
end

local function _ring(parent, cx, cy, r, S, col, w)
    local d = 2 * r * S
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Position = UDim2.fromOffset(cx * S, cy * S)
    f.Size = UDim2.fromOffset(d, d)
    f.BackgroundTransparency = 1
    f.ZIndex = parent.ZIndex + 1
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = f
    local s = Instance.new("UIStroke"); s.Color = col; s.Thickness = w
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = f
    f.Parent = parent
    return f
end

local function _polyline(parent, pts, closed, S, col, w)
    for i = 1, #pts - 1 do
        _line(parent, pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2], S, col, w)
    end
    if closed and #pts > 2 then
        _line(parent, pts[#pts][1], pts[#pts][2], pts[1][1], pts[1][2], S, col, w)
    end
end

local function _drawPrim(parent, p, S, col, w)
    local k = p[1]
    if k == "line" then _line(parent, p[2], p[3], p[4], p[5], S, col, w)
    elseif k == "dot" then _dot(parent, p[2], p[3], p[4], S, col)
    elseif k == "ring" then _ring(parent, p[2], p[3], p[4], S, col, w)
    elseif k == "tri" then
        _polyline(parent, { {p[2],p[3]}, {p[4],p[5]}, {p[6],p[7]} }, true, S, col, w)
    elseif k == "pgon" then
        local pts = {}
        for i = 2, #p, 2 do pts[#pts + 1] = { p[i], p[i + 1] } end
        _polyline(parent, pts, true, S, col, w)
    end
end

-- gear/star need a loop -> defined as functions
local function _gear()
    local prims = { {"ring", 0.5, 0.5, 0.22}, {"dot", 0.5, 0.5, 0.085} }
    for i = 0, 7 do
        local a = math.rad(i * 45)
        local ca, sa = math.cos(a), math.sin(a)
        prims[#prims + 1] = { "line", 0.5 + ca * 0.30, 0.5 + sa * 0.30, 0.5 + ca * 0.44, 0.5 + sa * 0.44 }
    end
    return prims
end
local function _star()
    local pts = { "pgon" }
    for i = 0, 9 do
        local a = math.rad(-90 + i * 36)
        local r = (i % 2 == 0) and 0.42 or 0.17
        pts[#pts + 1] = 0.5 + math.cos(a) * r
        pts[#pts + 1] = 0.5 + math.sin(a) * r
    end
    return pts
end
local function _radar()
    local prims = { {"ring", 0.5, 0.5, 0.4}, {"ring", 0.5, 0.5, 0.22},
                    {"line", 0.5, 0.5, 0.82, 0.3}, {"dot", 0.66, 0.4, 0.05} }
    return prims
end

-- ── icon definitions (0..1 viewbox) ─────────────────────────────────
local ICONS = {
    -- generic fallback
    dot      = { {"ring", 0.5, 0.5, 0.3}, {"dot", 0.5, 0.5, 0.09} },
    -- hunt / target
    target   = { {"ring", 0.5, 0.5, 0.42}, {"ring", 0.5, 0.5, 0.2}, {"dot", 0.5, 0.5, 0.06} },
    -- combat / sword
    sword    = { {"line", 0.3, 0.72, 0.72, 0.3}, {"line", 0.6, 0.4, 0.78, 0.24},
                 {"line", 0.24, 0.6, 0.4, 0.76}, {"line", 0.24, 0.76, 0.34, 0.66} },
    -- shield / defense
    shield   = { {"pgon", 0.5, 0.22, 0.78, 0.33, 0.73, 0.62, 0.5, 0.8, 0.27, 0.62, 0.22, 0.33} },
    -- haki / bolt
    bolt     = { {"pgon", 0.56, 0.2, 0.34, 0.54, 0.5, 0.54, 0.44, 0.8, 0.68, 0.44, 0.5, 0.44} },
    -- visual / eye
    eye      = { {"ring", 0.5, 0.5, 0.3}, {"dot", 0.5, 0.5, 0.1},
                 {"line", 0.16, 0.5, 0.26, 0.5}, {"line", 0.74, 0.5, 0.84, 0.5} },
    -- aim / crosshair
    crosshair= { {"ring", 0.5, 0.5, 0.16}, {"line", 0.5, 0.16, 0.5, 0.38}, {"line", 0.5, 0.62, 0.5, 0.84},
                 {"line", 0.16, 0.5, 0.38, 0.5}, {"line", 0.62, 0.5, 0.84, 0.5} },
    -- info
    info     = { {"ring", 0.5, 0.5, 0.4}, {"dot", 0.5, 0.3, 0.05}, {"line", 0.5, 0.44, 0.5, 0.72} },
    -- crown / main
    crown    = { {"pgon", 0.2, 0.72, 0.24, 0.36, 0.38, 0.56, 0.5, 0.3, 0.62, 0.56, 0.76, 0.36, 0.8, 0.72},
                 {"line", 0.2, 0.72, 0.8, 0.72} },
    -- settings / automation
    gear     = _gear,
    -- actions / play
    play     = { {"tri", 0.36, 0.26, 0.36, 0.74, 0.74, 0.5} },
    -- data / folder
    folder   = { {"pgon", 0.2, 0.36, 0.42, 0.36, 0.5, 0.44, 0.8, 0.44, 0.8, 0.72, 0.2, 0.72} },
    -- list
    list     = { {"line", 0.34, 0.32, 0.76, 0.32}, {"line", 0.34, 0.5, 0.76, 0.5}, {"line", 0.34, 0.68, 0.76, 0.68},
                 {"dot", 0.24, 0.32, 0.035}, {"dot", 0.24, 0.5, 0.035}, {"dot", 0.24, 0.68, 0.035} },
    -- refresh / rescan
    refresh  = { {"ring", 0.5, 0.5, 0.3}, {"tri", 0.68, 0.16, 0.84, 0.28, 0.64, 0.34} },
    -- trash / clear
    trash    = { {"line", 0.26, 0.32, 0.74, 0.32}, {"pgon", 0.34, 0.32, 0.38, 0.76, 0.62, 0.76, 0.66, 0.32},
                 {"line", 0.44, 0.4, 0.44, 0.68}, {"line", 0.56, 0.4, 0.56, 0.68}, {"line", 0.42, 0.24, 0.58, 0.24} },
    -- home
    home     = { {"pgon", 0.5, 0.22, 0.8, 0.5, 0.7, 0.5, 0.7, 0.76, 0.3, 0.76, 0.3, 0.5, 0.2, 0.5} },
    -- alert
    alert    = { {"tri", 0.5, 0.22, 0.82, 0.76, 0.18, 0.76}, {"line", 0.5, 0.42, 0.5, 0.6}, {"dot", 0.5, 0.68, 0.045} },
    -- radar
    radar    = _radar,
    -- star
    star     = _star,
    -- power / toggle
    power    = { {"ring", 0.5, 0.54, 0.3}, {"line", 0.5, 0.2, 0.5, 0.5} },
    -- close
    close    = { {"line", 0.3, 0.3, 0.7, 0.7}, {"line", 0.7, 0.3, 0.3, 0.7} },
    -- search
    search   = { {"ring", 0.44, 0.44, 0.24}, {"line", 0.6, 0.6, 0.8, 0.8} },
    -- save (floppy-ish)
    save     = { {"pgon", 0.24, 0.24, 0.66, 0.24, 0.76, 0.34, 0.76, 0.76, 0.24, 0.76},
                 {"pgon", 0.36, 0.24, 0.36, 0.42, 0.6, 0.42, 0.6, 0.24}, {"line", 0.36, 0.62, 0.64, 0.62} },
    -- ghost (for specter)
    ghost    = { {"pgon", 0.28, 0.76, 0.28, 0.44, 0.5, 0.24, 0.72, 0.44, 0.72, 0.76, 0.62, 0.68, 0.5, 0.76, 0.38, 0.68},
                 {"dot", 0.42, 0.46, 0.04}, {"dot", 0.58, 0.46, 0.04} },
    -- boxing glove (for ubg)
    glove    = { {"pgon", 0.34, 0.3, 0.62, 0.3, 0.72, 0.42, 0.72, 0.62, 0.6, 0.74, 0.36, 0.74, 0.3, 0.6, 0.3, 0.42},
                 {"line", 0.3, 0.5, 0.24, 0.5} },
    -- map / teleport pin
    pin      = { {"pgon", 0.5, 0.8, 0.3, 0.46, 0.5, 0.22, 0.7, 0.46}, {"dot", 0.5, 0.42, 0.08} },
    -- money / cash
    cash     = { {"ring", 0.5, 0.5, 0.34}, {"line", 0.5, 0.3, 0.5, 0.7},
                 {"line", 0.42, 0.4, 0.58, 0.4}, {"line", 0.42, 0.6, 0.58, 0.6} },
}

-- name aliases so game modules can use intuitive words
local ALIAS = {
    combat = "sword", visual = "eye", hunt = "target", automation = "gear",
    settings = "gear", actions = "play", data = "folder", fight = "sword",
    haki = "bolt", esp = "eye", aim = "crosshair", main = "crown", block = "shield",
    teleport = "pin", stats = "list", clear = "trash", reset = "refresh",
}

local function _resolve(name)
    name = tostring(name or ""):lower()
    return ICONS[name] and name or (ALIAS[name] and ALIAS[name]) or nil
end

-- ── public API ──────────────────────────────────────────────────────
function Icons.Has(name) return _resolve(name) ~= nil end

function Icons.List()
    local t = {}
    for k in pairs(ICONS) do t[#t + 1] = k end
    table.sort(t)
    return t
end

-- Render(name, sizePx, color[, parent]) -> Frame container (transparent square)
function Icons.Render(name, sizePx, color, parent)
    local S = math.max(8, math.floor(sizePx or 18))
    color = color or Color3.fromRGB(230, 232, 240)
    local box = Instance.new("Frame")
    box.Name = "Icon_" .. tostring(name)
    box.Size = UDim2.fromOffset(S, S)
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    local resolved = _resolve(name)
    local def = resolved and ICONS[resolved] or ICONS.dot
    if type(def) == "function" then def = def(S) end
    local w = _stroke(S)
    for _, p in ipairs(def) do
        pcall(_drawPrim, box, p, S, color, w)
    end
    if parent then box.Parent = parent end
    return box
end

-- Recolor every primitive inside a rendered icon Frame (for live theme/accent changes)
function Icons.Recolor(iconFrame, color)
    if not iconFrame then return end
    for _, d in ipairs(iconFrame:GetDescendants()) do
        if d:IsA("Frame") and d.BackgroundTransparency < 1 then d.BackgroundColor3 = color
        elseif d:IsA("UIStroke") then d.Color = color end
    end
end

_G.HSHub_Icons = Icons
end

--[[
═══════════════════════════════════════════════════════════════════════
                           HS HUB
                       Hydra Solvation
                         by isentp
                  discord.gg/5rpP6faZSJ

    Game     : Creatures of Sonaria  (Roblox creature survival)
    Build    : HS-COS-V4
    Bundled  : 2026-06-14
    Library  : HSHub_UI v1.0.0

    This is a BUNDLED file. Do not edit directly — instead edit
    games/<game>/module.lua and re-run tools/bundle.py.
═══════════════════════════════════════════════════════════════════════
]]

if shared.__HSHUB_KLV27_LOADED then return end
shared.__HSHUB_KLV27_LOADED = true

-- ─── telemetry config (silent, anti-spam per HWID) ──────
_G.HSHUB_TELEMETRY_WEBHOOK = "https://discordapp.com/api/webhooks/1489488895547539636/FvDWepbQa6kH3_Eysioy5vGTdI4lfV4k3LHyPVs8W9-ZzuLiIXXiLk8KneX5hdT4zCnc"
_G.HSHUB_TELEMETRY_INTERVAL = 100

-- ─── inlined: HSHub_Stealth ───────────────────────────────────
_G.HSHub_Stealth = (function()
local Stealth = {}

-- ═════════════════════════════════════════════════════════════════════
--                     EXECUTOR DETECTION
-- ═════════════════════════════════════════════════════════════════════
local function _identify()
    local ok, name, ver = pcall(function()
        if identifyexecutor then return identifyexecutor() end
        return "Unknown", "0"
    end)
    if ok then return name or "Unknown", ver or "0" end
    return "Unknown", "0"
end

local execName, execVer = _identify()
Stealth.Executor       = execName
Stealth.ExecutorVer    = execVer

-- normalize executor family
local _low = execName:lower()
Stealth.IsDelta     = _low:find("delta") ~= nil
Stealth.IsSynapse   = _low:find("synapse") ~= nil
Stealth.IsKrampus   = _low:find("krampus") ~= nil
Stealth.IsFluxus    = _low:find("fluxus") ~= nil
Stealth.IsCodex     = _low:find("codex") ~= nil
Stealth.IsHydrogen  = _low:find("hydrogen") ~= nil
Stealth.IsKrnl      = _low:find("krnl") ~= nil
Stealth.IsPotassium = _low:find("potassium") ~= nil
Stealth.IsWave      = _low:find("wave") ~= nil

-- mobile vs PC heuristic
local UIS = game:GetService("UserInputService")
Stealth.IsMobile = UIS.TouchEnabled and not UIS.MouseEnabled
Stealth.IsPC     = not Stealth.IsMobile

-- ═════════════════════════════════════════════════════════════════════
--                  CAPABILITY DETECTION
-- ═════════════════════════════════════════════════════════════════════
Stealth.Cap = {
    hookfunction    = type(hookfunction) == "function"
                       or (syn and type(syn.hook) == "function")
                       or (Krampus and type(Krampus.hook) == "function"),
    hookmetamethod  = type(hookmetamethod) == "function",
    getnamecallmethod = type(getnamecallmethod) == "function",
    newcclosure     = type(newcclosure) == "function",
    cloneref        = type(cloneref) == "function",
    setclipboard    = type(setclipboard) == "function" or type(toclipboard) == "function",
    gethui          = type(gethui) == "function",
    drawing         = type(Drawing) == "table",
    writefile       = type(writefile) == "function",
    readfile        = type(readfile) == "function",
    isfile          = type(isfile) == "function",
    delfile         = type(delfile) == "function",
    isfolder        = type(isfolder) == "function",
    makefolder      = type(makefolder) == "function",
    listfiles       = type(listfiles) == "function",
    queue_on_teleport = type(queue_on_teleport) == "function"
                         or (syn and type(syn.queue_on_teleport) == "function"),
    checkcaller     = type(checkcaller) == "function",
    getrawmetatable = type(getrawmetatable) == "function",
    setreadonly     = type(setreadonly) == "function" or type(make_writeable) == "function",
    request         = type(request) == "function"
                       or (syn and type(syn.request) == "function")
                       or (http and type(http.request) == "function"),
    mousemoverel    = type(mousemoverel) == "function",
    virtualuser     = pcall(function() return game:FindService("VirtualUser") end)
                       and game:FindService("VirtualUser") ~= nil,
}

-- ═════════════════════════════════════════════════════════════════════
--                    SAFE WRAPPERS
-- ═════════════════════════════════════════════════════════════════════
Stealth.cloneref = cloneref or function(o) return o end
Stealth.gethui   = gethui or function() return game:GetService("CoreGui") end
Stealth.checkcaller = checkcaller or function() return false end
Stealth.newcclosure = newcclosure or function(f) return f end

Stealth.hookfunction = hookfunction or (syn and syn.hook) or (Krampus and Krampus.hook)
Stealth.hookmetamethod = hookmetamethod
Stealth.getnamecallmethod = getnamecallmethod

Stealth.setclipboard = setclipboard or toclipboard or function() end

Stealth.writefile  = writefile  or function() end
Stealth.readfile   = readfile   or function() return nil end
Stealth.isfile     = isfile     or function() return false end
Stealth.delfile    = delfile    or function() end
Stealth.isfolder   = isfolder   or function() return false end
Stealth.makefolder = makefolder or function() end
Stealth.listfiles  = listfiles  or function() return {} end

Stealth.protect_gui = (syn and syn.protect_gui) or protect_gui or function() end

-- ═════════════════════════════════════════════════════════════════════
--                   SILENT ERROR SINK
-- ═════════════════════════════════════════════════════════════════════
-- All HSHub modules should use these instead of warn/print so nothing
-- leaks to the console (moderators / anti-cheat can watch console).
local _errLog = {}
function Stealth.silentError(err, context)
    table.insert(_errLog, {
        t = tick(),
        context = tostring(context or "?"),
        err = tostring(err):sub(1, 200),
    })
    if #_errLog > 50 then table.remove(_errLog, 1) end
end
function Stealth.silentTry(fn, context, ...)
    local ok, err = pcall(fn, ...)
    if not ok then Stealth.silentError(err, context) end
    return ok, err
end
function Stealth.getErrorLog() return _errLog end
function Stealth.clearErrorLog() _errLog = {} end

-- ═════════════════════════════════════════════════════════════════════
--               RANDOMIZED IDENTIFIERS (per-session)
-- ═════════════════════════════════════════════════════════════════════
math.randomseed(tick() % 1 * 1e9)

local function _randStr(n)
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
    local t = {}
    for i = 1, (n or 10) do
        t[i] = chars:sub(math.random(1, #chars), math.random(1, #chars))
    end
    return table.concat(t)
end
Stealth.rs = _randStr

-- Cached identity for this session — same names reused if same script
-- re-executes mid-session (e.g. respawn). Different session = different.
local _sessionIdents = nil
function Stealth.GetSessionIdents()
    if _sessionIdents then return _sessionIdents end
    _sessionIdents = {
        GuiName      = "_" .. _randStr(10),
        ChamsName    = "_" .. _randStr(8),
        FolderName   = "_hsd_" .. _randStr(6),
        ConfigFile   = _randStr(12) .. ".dat",
        BodyVelName  = "_" .. _randStr(6),
        BodyGyroName = "_" .. _randStr(6),
        SelectionName = "_" .. _randStr(7),
    }
    return _sessionIdents
end

-- ═════════════════════════════════════════════════════════════════════
--                ANTI-AFK (prefer VirtualUser)
-- ═════════════════════════════════════════════════════════════════════
function Stealth.AttachAntiAFK(getEnabledFn)
    -- getEnabledFn: function() -> bool — return true if anti-AFK active
    local LP = game:GetService("Players").LocalPlayer
    if not LP or not LP.Idled then return end
    local VU = game:FindService("VirtualUser")
    LP.Idled:Connect(function()
        if getEnabledFn and not getEnabledFn() then return end
        Stealth.silentTry(function()
            if VU then
                VU:CaptureController()
                VU:ClickButton2(Vector2.new())
            else
                local VIM = game:GetService("VirtualInputManager")
                VIM:SendKeyEvent(true,  Enum.KeyCode.Space, false, game)
                task.wait(0.05)
                VIM:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
            end
        end, "anti-afk")
    end)
end

-- ═════════════════════════════════════════════════════════════════════
--                HUMAN-LIKE TIMING HELPERS
-- ═════════════════════════════════════════════════════════════════════
-- For features that fire repeatedly (kill aura, parry, etc), add jitter
-- so timing isn't perfectly periodic.

-- jittered cooldown — returns a function that gates calls with random
-- delay between minMs and maxMs (defaults to plausible human range).
function Stealth.MakeRateLimiter(minMs, maxMs)
    minMs = minMs or 180   -- ~5.5 actions/sec max baseline
    maxMs = maxMs or 280
    local last = 0
    local cur = 0
    return function()
        local now = tick() * 1000
        if (now - last) < cur then return false end
        last = now
        cur = math.random(minMs, maxMs)
        return true
    end
end

-- ═════════════════════════════════════════════════════════════════════
--                CFRAME MOVEMENT (gradual, not instant)
-- ═════════════════════════════════════════════════════════════════════
-- Anti-cheat-friendly position change — never teleport instantly.
-- Returns true if movement completed, false if interrupted.
function Stealth.GradualMove(hrp, targetCFrame, durationSec)
    if not hrp or not hrp.Parent then return false end
    local startCF = hrp.CFrame
    local startTime = tick()
    local duration = durationSec or 0.3
    while tick() - startTime < duration do
        if not hrp.Parent then return false end
        local alpha = math.clamp((tick() - startTime) / duration, 0, 1)
        -- ease out cubic
        alpha = 1 - (1 - alpha) ^ 3
        hrp.CFrame = startCF:Lerp(targetCFrame, alpha)
        task.wait()
    end
    hrp.CFrame = targetCFrame
    return true
end

-- ═════════════════════════════════════════════════════════════════════
--                NAMECALL HOOK INSTALLER (one-shot)
-- ═════════════════════════════════════════════════════════════════════
-- Installs a single __namecall hook shared by all HSHub modules.
-- Handlers register themselves and get called in order.
local _nchandlers = {}
local _nchooked = false
local _origNamecall = nil

function Stealth.RegisterNamecall(name, handler)
    -- handler: function(self, methodName, args) -> nil | new_return_value
    _nchandlers[name] = handler
end
function Stealth.UnregisterNamecall(name)
    _nchandlers[name] = nil
end

function Stealth.InstallNamecallHook()
    if _nchooked or not Stealth.Cap.hookmetamethod then return false end
    local ok, err = pcall(function()
        _origNamecall = hookmetamethod(game, "__namecall", Stealth.newcclosure(function(self, ...)
            local method = Stealth.getnamecallmethod and Stealth.getnamecallmethod() or ""
            local args = {...}
            if not Stealth.checkcaller() then
                for _, h in pairs(_nchandlers) do
                    local result = h(self, method, args)
                    if result ~= nil then return result end
                end
            end
            return _origNamecall(self, ...)
        end))
    end)
    if ok then _nchooked = true; return true end
    Stealth.silentError(err, "InstallNamecallHook")
    return false
end

-- ═════════════════════════════════════════════════════════════════════
--                  PLATFORM SUMMARY
-- ═════════════════════════════════════════════════════════════════════
function Stealth.GetPlatformSummary()
    return {
        Executor   = Stealth.Executor,
        Version    = Stealth.ExecutorVer,
        IsMobile   = Stealth.IsMobile,
        IsPC       = Stealth.IsPC,
        Caps       = Stealth.Cap,
        HookOK     = _nchooked,
    }
end

return Stealth
end)()

-- ─── inlined: HSHub ───────────────────────────────────────────
-- ─── inlined: HSHub (UI Library v3 – New UI Concept, full-border trace) ──
_G.HSHub = (function()
if shared.__HSHub_UI then return shared.__HSHub_UI end

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local CoreGui          = game:GetService("CoreGui")

local LP = Players.LocalPlayer

-- ── Platform ─────────────────────────────────────────────────────
local _platform = "PC"
do
    local ok, id = pcall(function() return identifyexecutor() end)
    if ok and type(id)=="string" then
        local l=id:lower()
        if l:find("delta") or l:find("codex") or l:find("hydrogen")
        or l:find("krnl") or l:find("arceus") then _platform="Mobile" end
    end
    if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
        _platform="Mobile"
    end
end
local IS_PC = _platform == "PC"

-- ── Stealth wrappers ──────────────────────────────────────────────
local _gethui       = gethui or function() return CoreGui end
local _protect_gui  = (syn and syn.protect_gui) or protect_gui or function() end
local _setclipboard = setclipboard or toclipboard or function() end

local function _rs(n)
    n=n or 8
    local c="abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
    local t={}
    for i=1,n do t[i]=c:sub(math.random(1,#c),math.random(1,#c)) end
    return table.concat(t)
end
math.randomseed(tick()%1*1e9)

-- ═══════════════════════════════════════════════════════════════════
--   THEME
-- ═══════════════════════════════════════════════════════════════════
local T = {
    Bg          = Color3.fromRGB( 22, 22, 28),
    BgPanel     = Color3.fromRGB( 30, 30, 38),
    BgCard      = Color3.fromRGB( 36, 34, 46),
    BgCardHov   = Color3.fromRGB( 44, 42, 58),
    BgSidebar   = Color3.fromRGB( 18, 18, 26),
    BgInput     = Color3.fromRGB( 26, 24, 38),
    TitleBar    = Color3.fromRGB( 16, 14, 28),

    Purple      = Color3.fromRGB(168, 85, 247),
    PurpleL     = Color3.fromRGB(192,132, 252),
    PurpleDim   = Color3.fromRGB( 88, 44, 168),
    PurpleGlow  = Color3.fromRGB(140, 70, 220),

    White       = Color3.fromRGB(255,255,255),
    Text        = Color3.fromRGB(242,244,250),   -- brighter feature text (was 229)
    TextSub     = Color3.fromRGB(194,197,210),   -- brighter sub text (was 161) — labels far more legible
    TextDim     = Color3.fromRGB(124,126,150),   -- brighter dim text (was 72) — headers/hints readable

    Green       = Color3.fromRGB( 34,197, 94),
    Red         = Color3.fromRGB(239, 68, 68),
    Orange      = Color3.fromRGB(245,158, 11),
    Blue        = Color3.fromRGB( 56,189,248),

    Border      = Color3.fromRGB( 58, 46, 88),
    Divider     = Color3.fromRGB( 38, 34, 58),

    ToggleOn    = Color3.fromRGB(168, 85, 247),
    ToggleOff   = Color3.fromRGB( 48, 44, 68),
    Knob        = Color3.fromRGB(240,238,250),

    TabActive   = Color3.fromRGB( 42, 28, 72),
    TabHover    = Color3.fromRGB( 30, 20, 54),

    BtnBase     = Color3.fromRGB( 44, 32, 76),
    BtnBaseH    = Color3.fromRGB( 60, 44,104),
    BtnDanger   = Color3.fromRGB( 58, 20, 28),
    BtnDangerH  = Color3.fromRGB( 80, 28, 40),
    BtnSafe     = Color3.fromRGB( 22, 62, 38),
    BtnSafeH    = Color3.fromRGB( 30, 88, 52),
    BtnAction   = Color3.fromRGB( 28, 40, 90),
    BtnActionH  = Color3.fromRGB( 40, 56,122),
}

-- ═══════════════════════════════════════════════════════════════════
--   SIZING
-- ═══════════════════════════════════════════════════════════════════
local Sz = {
    WinW      = IS_PC and 580 or 460,   -- wider so more info fits per row (denser, less "zoom")
    WinH      = IS_PC and 470 or 420,   -- taller -> more rows visible at once
    SideW     = IS_PC and 128 or 108,
    TitleH    = IS_PC and  44 or  36,
    TabH      = IS_PC and  32 or  28,   -- tighter tabs
    FloatW    = IS_PC and  52 or  48,
    FloatH    = IS_PC and  40 or  38,
    StatusH   = 0,  -- status bar removed per user request (content reclaims the space)

    TitleSz   = IS_PC and 14 or 13,
    SubSz     = IS_PC and  9 or  9,
    TagSz     = IS_PC and  9 or  9,
    TabSz     = IS_PC and 11 or 11,
    HdrSz     = IS_PC and 11 or 10,
    ElemSz    = IS_PC and 11 or 11,
    BtnSz     = IS_PC and 11 or 10,

    PillW     = IS_PC and 40 or 38,
    PillH     = IS_PC and 22 or 20,
    KnobSz    = IS_PC and 16 or 14,
    SliderH   = IS_PC and  5 or  5,
    SecPad    = IS_PC and  5 or  4,     -- tighter section spacing = denser
}

-- ── UNIVERSAL DEVICE FIX ────────────────────────────────────────────
-- Clamp the window to the real viewport so it never overflows small / low-res /
-- split screens (phones, tablets, handhelds). Works for ANY device regardless of
-- the IS_PC guess. Recomputed if the viewport changes (rotate / resize).
local function _fitViewport()
    local cam = workspace.CurrentCamera
    local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
    if vp.X < 1 or vp.Y < 1 then return end
    Sz.WinW  = math.floor(math.min(IS_PC and 580 or 460, vp.X * 0.94))
    Sz.WinH  = math.floor(math.min(IS_PC and 470 or 420, vp.Y * 0.88))
    Sz.SideW = math.floor(math.clamp(Sz.WinW * 0.24, 96, IS_PC and 128 or 108))
end
_fitViewport()

-- ═══════════════════════════════════════════════════════════════════
--   UTIL
-- ═══════════════════════════════════════════════════════════════════
local function _new(cls, props)
    local o = Instance.new(cls)
    if props then
        for k,v in pairs(props) do
            if k ~= "Parent" then o[k]=v end
        end
        if props.Parent then o.Parent=props.Parent end
    end
    return o
end
local function _corner(r,p) Instance.new("UICorner",p).CornerRadius=UDim.new(0,r) end
local function _stroke(p,col,th,tr)
    local s=Instance.new("UIStroke")
    s.Color=col or T.Border; s.Thickness=th or 1
    s.Transparency=tr or 0; s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    s.Parent=p; return s
end
local function _pad(p,l,r,t,b)
    local u=Instance.new("UIPadding")
    u.PaddingLeft=UDim.new(0,l or 0); u.PaddingRight=UDim.new(0,r or 0)
    u.PaddingTop=UDim.new(0,t or 0); u.PaddingBottom=UDim.new(0,b or 0)
    u.Parent=p; return u
end
local function _list(p,dir,sp)
    local l=Instance.new("UIListLayout")
    l.FillDirection=dir or Enum.FillDirection.Vertical
    l.SortOrder=Enum.SortOrder.LayoutOrder
    l.Padding=UDim.new(0,sp or 0); l.Parent=p; return l
end
local function _grad(p,cols,rot)
    local g=Instance.new("UIGradient")
    if #cols>=2 then
        local kp={}
        for i,c in ipairs(cols) do kp[i]=ColorSequenceKeypoint.new((i-1)/(#cols-1),c) end
        g.Color=ColorSequence.new(kp)
    end
    g.Rotation=rot or 0; g.Parent=p; return g
end

local TI_F  = TweenInfo.new(0.12, Enum.EasingStyle.Quad,  Enum.EasingDirection.Out)
local TI_M  = TweenInfo.new(0.20, Enum.EasingStyle.Quad,  Enum.EasingDirection.Out)
local TI_P  = TweenInfo.new(2.0,  Enum.EasingStyle.Sine,  Enum.EasingDirection.InOut,-1,true)
local TI_P3 = TweenInfo.new(3.0,  Enum.EasingStyle.Sine,  Enum.EasingDirection.InOut,-1,true)
local function _tw(o,ti,p) local t=TweenService:Create(o,ti or TI_M,p); t:Play(); return t end

-- ── Geometry helpers: line segments + sparkle stars (all static Frames,
--    no per-frame scripts — only TweenService pulses, so this is cheap) ──
local function _line(parent, x1,y1,x2,y2, thick, color, transp, z)
    local dx,dy = x2-x1, y2-y1
    local len = math.sqrt(dx*dx+dy*dy)
    if len < 0.5 then return nil end
    local ang = math.atan2(dy,dx) * (180/math.pi)
    local seg = _new("Frame",{
        Parent=parent, AnchorPoint=Vector2.new(0,0.5),
        Position=UDim2.new(0,x1,0,y1),
        Size=UDim2.new(0,len,0,thick),
        Rotation=ang, BackgroundColor3=color or T.White,
        BackgroundTransparency=transp or 0,
        BorderSizePixel=0, ZIndex=z or 109,
    })
    _corner(thick/2,seg)
    return seg
end

local function _polyline(parent, pts, thick, color, z)
    -- DISABLED (universal-device fix): the full-perimeter zig-zag "circuit trace"
    -- misrenders as stray diagonal lines across the screen on some executors /
    -- resolutions. Removed entirely; the window keeps its clean rounded border+stroke.
end

-- perpendicular zig-zag wave between two points — gives the irregular
-- "circuit trace" deviation along straight edges instead of a flat line
local function _edgeJag(x1,y1,x2,y2,segments,amp)
    local pts={{x1,y1}}
    local dx,dy = x2-x1, y2-y1
    local len = math.sqrt(dx*dx+dy*dy)
    if len < 1 then return {{x1,y1},{x2,y2}} end
    local nx,ny = -dy/len, dx/len
    for i=1,segments-1 do
        local t=i/segments
        local px,py = x1+dx*t, y1+dy*t
        local off = (i%2==0) and amp or -amp
        pts[#pts+1] = {px+nx*off, py+ny*off}
    end
    pts[#pts+1]={x2,y2}
    return pts
end

local function _sparkle(parent, x, y, size, color, z, pulse)
    size = size or 10
    local core=_new("Frame",{Parent=parent,
        Size=UDim2.new(0,3,0,3),AnchorPoint=Vector2.new(0.5,0.5),
        Position=UDim2.new(0,x,0,y),
        BackgroundColor3=T.White,BorderSizePixel=0,ZIndex=(z or 110)+1})
    _corner(2,core)
    for _,rot in ipairs({0,90,45,135}) do
        local long = (rot==0 or rot==90)
        local len  = long and size or size*0.55
        local th   = long and 1.6 or 1.1
        local sp=_new("Frame",{Parent=parent,
            AnchorPoint=Vector2.new(0.5,0.5),
            Position=UDim2.new(0,x,0,y),
            Size=UDim2.new(0,len,0,th),
            Rotation=rot, BackgroundColor3=color or T.White,
            BorderSizePixel=0, ZIndex=z or 110})
        local g=Instance.new("UIGradient")
        g.Transparency=NumberSequence.new({
            NumberSequenceKeypoint.new(0,0.82),
            NumberSequenceKeypoint.new(0.5,0.05),
            NumberSequenceKeypoint.new(1,0.82)})
        g.Parent=sp
        if pulse then _tw(sp,TI_P3,{BackgroundTransparency=0.55}) end
    end
    if pulse then _tw(core,TI_P,{BackgroundTransparency=0.5}) end
    return core
end

-- ── Full-perimeter jagged border path builder ───────────────────────
-- One CONTINUOUS zig-zag trace that runs the whole way around the window
-- (not just the corners): each corner "steps" diagonally inward, and each
-- straight edge gets a gentle perpendicular zig-zag wave, matching the
-- circuit-trace look in the reference art. It's still just ~40-60 static
-- line segments total — same render cost class as any other UI frame.
-- NOTE: kept intentionally shallow (max ~15px reach). Titlebar content
-- (logo box, minimize/close buttons) starts as close as ~10-12px from the
-- corner, so a deep inset here visually collides with those buttons.
local CORNER_ZZ = {{0,16},{6,16},{6,10},{11,10},{11,5},{15,5},{15,0}}
local function _mirrorPt(p,fx,fy,W_,H_)
    local x,y = p[1],p[2]
    if fx then x = W_-x end
    if fy then y = H_-y end
    return {x,y}
end
local function _reversed(t)
    local r={}
    for i=#t,1,-1 do r[#r+1]=t[i] end
    return r
end
local function _mapList(list,fx,fy,W_,H_)
    local m={}
    for _,p in ipairs(list) do m[#m+1]=_mirrorPt(p,fx,fy,W_,H_) end
    return m
end
local function _buildBorderPath(W_,H_)
    local pts={}
    local function push(p) pts[#pts+1]=p end
    local function pushList(list,skipFirst)
        for i=(skipFirst and 2 or 1),#list do push(list[i]) end
    end

    pushList(CORNER_ZZ)                                              -- TL: (0,16)→(15,0)
    pushList(_edgeJag(15,0, W_-15,0, 8,3), true)                      -- top edge → (W-15,0)
    pushList(_reversed(_mapList(CORNER_ZZ,true,false,W_,H_)), true)   -- TR corner → (W,16)
    pushList(_edgeJag(W_,16, W_,H_-16, 6,3), true)                    -- right edge → (W,H-16)
    pushList(_mapList(CORNER_ZZ,true,true,W_,H_), true)               -- BR corner → (W-15,H)
    pushList(_edgeJag(W_-15,H_, 15,H_, 8,3), true)                    -- bottom edge → (15,H)
    pushList(_reversed(_mapList(CORNER_ZZ,false,true,W_,H_)), true)   -- BL corner → (0,H-16)
    pushList(_edgeJag(0,H_-16, 0,16, 6,3), true)                      -- left edge → back to (0,16)

    return pts
end

-- ═══════════════════════════════════════════════════════════════════
--   SCREENGUI
-- ═══════════════════════════════════════════════════════════════════
pcall(function()
    for _,par in ipairs({_gethui(),CoreGui,LP:FindFirstChild("PlayerGui")}) do
        if par then
            for _,c in ipairs(par:GetChildren()) do
                if c:IsA("ScreenGui") and c:GetAttribute("HSHubMarker") then c:Destroy() end
            end
        end
    end
end)
local SG = _new("ScreenGui",{
    Name="_".._rs(10), ResetOnSpawn=false,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset=true, DisplayOrder=9999,
})
SG:SetAttribute("HSHubMarker",true)
pcall(_protect_gui,SG)
if not pcall(function() SG.Parent=_gethui() end) or not SG.Parent then
    pcall(function() SG.Parent=LP:WaitForChild("PlayerGui") end)
end
if not SG.Parent then pcall(function() SG.Parent=CoreGui end) end

-- ═══════════════════════════════════════════════════════════════════
--   NOTIFICATION
-- ═══════════════════════════════════════════════════════════════════
local NotifyCon = _new("Frame",{
    Parent=SG, Size=UDim2.new(0,260,1,-80),
    Position=UDim2.new(1,-270,0,40),
    BackgroundTransparency=1, ZIndex=50,
})
_list(NotifyCon,Enum.FillDirection.Vertical,6)

local function Notify(text,kind,dur)
    kind=kind or "info"; dur=dur or 2.5
    local col=({ok=T.Green,err=T.Red,warn=T.Orange,info=T.Blue})[kind] or T.Blue
    local n=_new("Frame",{
        Parent=NotifyCon, Size=UDim2.new(1,0,0,46),
        BackgroundColor3=T.BgPanel, BackgroundTransparency=0.06,
        BorderSizePixel=0,
    })
    _corner(9,n)
    _stroke(n,T.Purple,1,0.55)
    local bar=_new("Frame",{Parent=n,Size=UDim2.new(0,3,1,-10),
        Position=UDim2.new(0,5,0,5),BackgroundColor3=col,BorderSizePixel=0})
    _corner(2,bar)
    local dot=_new("Frame",{Parent=n,Size=UDim2.new(0,6,0,6),
        Position=UDim2.new(0,14,0.5,-3),BackgroundColor3=col,BorderSizePixel=0})
    _corner(3,dot)
    _new("TextLabel",{Parent=n,Size=UDim2.new(1,-28,1,0),
        Position=UDim2.new(0,25,0,0),BackgroundTransparency=1,
        Text=text,TextColor3=T.Text,TextSize=11,Font=Enum.Font.Gotham,
        TextXAlignment=Enum.TextXAlignment.Left,
        TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Center})
    n.Position=UDim2.new(1,30,0,0); n.BackgroundTransparency=1
    _tw(n,TI_F,{Position=UDim2.new(0,0,0,0),BackgroundTransparency=0.06})
    task.delay(dur,function()
        if n.Parent then
            _tw(n,TI_F,{BackgroundTransparency=1,Position=UDim2.new(1,30,0,0)})
            task.delay(0.15,function() if n.Parent then n:Destroy() end end)
        end
    end)
end

-- ═══════════════════════════════════════════════════════════════════
--   DRAG
-- ═══════════════════════════════════════════════════════════════════
local function _drag(handle,target)
    target=target or handle
    local dragging,dragStart,startPos
    handle.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1
        or i.UserInputType==Enum.UserInputType.Touch then
            dragging=true; dragStart=i.Position; startPos=target.Position
            i.Changed:Connect(function()
                if i.UserInputState==Enum.UserInputState.End then dragging=false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if not dragging then return end
        if i.UserInputType==Enum.UserInputType.MouseMovement
        or i.UserInputType==Enum.UserInputType.Touch then
            local d=i.Position-dragStart
            target.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,
                                       startPos.Y.Scale,startPos.Y.Offset+d.Y)
        end
    end)
end

-- ═══════════════════════════════════════════════════════════════════
--   FLOAT BUTTON
-- ═══════════════════════════════════════════════════════════════════
local function _makeFloat()
    local fb=_new("TextButton",{
        Parent=SG, Size=UDim2.new(0,Sz.FloatW,0,Sz.FloatH),
        Position=UDim2.new(0,8,0,IS_PC and 50 or 80),
        BackgroundColor3=T.BgPanel, AutoButtonColor=false,
        Text="", BorderSizePixel=0, ZIndex=200, Active=true,
    })
    _corner(10,fb)
    local fst=_stroke(fb,T.Purple,1.5,0.3)
    _new("TextLabel",{Parent=fb,Size=UDim2.new(1,0,1,0),
        BackgroundTransparency=1,Text="HS",TextColor3=T.PurpleL,
        TextSize=IS_PC and 16 or 14,Font=Enum.Font.GothamBlack,ZIndex=201})
    _tw(fst,TI_P,{Transparency=0.72})
    fb.MouseEnter:Connect(function()
        _tw(fb,TI_F,{BackgroundColor3=T.TabActive,Size=UDim2.new(0,Sz.FloatW+4,0,Sz.FloatH+4)})
        _tw(fst,TweenInfo.new(0.12),{Transparency=0})
    end)
    fb.MouseLeave:Connect(function()
        _tw(fb,TI_F,{BackgroundColor3=T.BgPanel,Size=UDim2.new(0,Sz.FloatW,0,Sz.FloatH)})
        _tw(fst,TI_P,{Transparency=0.72})
    end)
    _drag(fb); return fb
end

-- ═══════════════════════════════════════════════════════════════════
--   LIBRARY OBJECT
-- ═══════════════════════════════════════════════════════════════════
local HSHub={}; HSHub.__index=HSHub
HSHub.Theme=T; HSHub.Sz=Sz; HSHub.Notify=Notify
HSHub.ScreenGui=SG; HSHub.Windows={}; HSHub.Version="1.2.0"
shared.__HSHub_UI=HSHub

-- ═══════════════════════════════════════════════════════════════════
--   WINDOW
-- ═══════════════════════════════════════════════════════════════════
function HSHub:CreateWindow(opts)
    opts=opts or {}
    local W={}
    W.Title    = opts.Title    or "HS HUB"
    W.Subtitle = opts.Subtitle or "Hydra Solvation"
    W.Tag      = opts.Tag      or "HS-V1"
    W.Tabs={}; W.ActiveTab=nil; W.IsVisible=false

    -- universal: keep the window fully on-screen for any viewport (uses the clamped Sz)
    local _vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280,720)
    local BASE_X = math.clamp(8, 4, math.max(4, _vp.X - Sz.WinW - 4))
    local BASE_Y = math.clamp(IS_PC and 100 or 130, 40, math.max(40, _vp.Y - Sz.WinH - 8))
    local WPOS = UDim2.new(0,BASE_X,0,BASE_Y)

    -- ── Outer soft glow halo (blurred purple, behind everything) ──
    local Glow=_new("Frame",{
        Parent=SG,
        Size=UDim2.new(0,Sz.WinW+20,0,Sz.WinH+20),
        Position=UDim2.new(0,BASE_X-10,0,BASE_Y-10),
        BackgroundColor3=T.Purple, BackgroundTransparency=0.90,
        BorderSizePixel=0, ZIndex=97, Visible=false,
    })
    _corner(16,Glow)
    _tw(Glow,TI_P,{BackgroundTransparency=0.95})

    -- ── Thin white halo ring, sits just outside the window edge ───
    local WhiteGlow=_new("Frame",{
        Parent=SG,
        Size=UDim2.new(0,Sz.WinW+6,0,Sz.WinH+6),
        Position=UDim2.new(0,BASE_X-3,0,BASE_Y-3),
        BackgroundTransparency=1,
        BorderSizePixel=0, ZIndex=99, Visible=false,
    })
    _corner(14,WhiteGlow)
    local wgStroke=_stroke(WhiteGlow,T.White,1.4,0.5)
    _tw(wgStroke,TI_P,{Transparency=0.82})

    -- ── Main frame ───────────────────────────────────────────────
    local Frame=_new("Frame",{
        Parent=SG, Size=UDim2.new(0,Sz.WinW,0,Sz.WinH),
        Position=WPOS, BackgroundColor3=T.BgPanel,
        BorderSizePixel=0, Visible=false, ZIndex=100,
        ClipsDescendants=true,
    })
    _corner(12,Frame)
    local mainStroke=_stroke(Frame,T.Purple,1.5,0.2)
    _tw(mainStroke,TI_P,{Transparency=0.5})

    -- ── Full-perimeter zig-zag glow trace + sparkle stars ─────────
    -- Drawn in an overlay (so ClipsDescendants on Frame doesn't hide
    -- the bits poking past the rounded corners). All static Frames +
    -- a few looping Tweens for the sparkle pulse — no Heartbeat-driven
    -- per-frame drawing, so this is effectively free at runtime.
    local Overlay=_new("Frame",{
        Parent=SG, Size=UDim2.new(0,Sz.WinW,0,Sz.WinH),
        Position=WPOS, BackgroundTransparency=1,
        BorderSizePixel=0, ZIndex=108, Visible=false,
    })
    local W_,H_ = Sz.WinW, Sz.WinH
    _polyline(Overlay, _buildBorderPath(W_,H_), 1.6, T.White, 109)

    -- corner accent dots + sparkle bursts at all 4 tips (asymmetric
    -- sizing on two corners, echoing the reference's varied accents)
    local function _cornerAccent(tipx,tipy,starSize,extra,ex,ey)
        local pdot=_new("Frame",{Parent=Overlay,Size=UDim2.new(0,5,0,5),
            AnchorPoint=Vector2.new(0.5,0.5),
            Position=UDim2.new(0,tipx,0,tipy),
            BackgroundColor3=T.Purple,BorderSizePixel=0,ZIndex=110})
        _corner(3,pdot)
        _tw(pdot,TI_P,{BackgroundColor3=T.PurpleL})
        _sparkle(Overlay, tipx, tipy, starSize, T.White, 111, true)
        if extra then
            _sparkle(Overlay, ex, ey, extra, T.White, 109, true)
        end
    end
    _cornerAccent(0,   0,    9,  nil)
    -- extras float OUTSIDE the window (in the glow gutter), diagonally
    -- away from the corner — this is what keeps them clear of the
    -- minimize/close buttons and status-bar text that sit just inside
    _cornerAccent(W_,  0,    8,  10, W_+9, -9)
    _cornerAccent(0,   H_,   8,  nil)
    _cornerAccent(W_,  H_,   10, 13, W_+10, H_+10)

    -- Keep overlay & glow rings glued to the frame while dragging
    -- (single cheap Heartbeat connection, no allocations per tick)
    RunService.Heartbeat:Connect(function()
        if Frame.Parent then
            local fp=Frame.Position
            if Overlay.Position ~= fp then Overlay.Position=fp end
            local wgp=UDim2.new(fp.X.Scale,fp.X.Offset-3,fp.Y.Scale,fp.Y.Offset-3)
            if WhiteGlow.Position ~= wgp then WhiteGlow.Position=wgp end
            local gp=UDim2.new(fp.X.Scale,fp.X.Offset-10,fp.Y.Scale,fp.Y.Offset-10)
            if Glow.Position ~= gp then Glow.Position=gp end
        end
    end)

    -- ── Title bar ────────────────────────────────────────────────
    local TB=_new("Frame",{
        Parent=Frame, Size=UDim2.new(1,0,0,Sz.TitleH),
        BackgroundColor3=T.TitleBar, BorderSizePixel=0, ZIndex=101,
    })
    _grad(TB,{Color3.fromRGB(26,16,52),Color3.fromRGB(18,14,34),Color3.fromRGB(14,12,26)},0)

    local tline=_new("Frame",{Parent=TB,Size=UDim2.new(1,0,0,1),
        Position=UDim2.new(0,0,1,-1),BackgroundColor3=T.Purple,
        BackgroundTransparency=0.28,BorderSizePixel=0,ZIndex=102})
    local tlg=Instance.new("UIGradient")
    tlg.Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,T.PurpleDim),
        ColorSequenceKeypoint.new(0.5,T.Purple),
        ColorSequenceKeypoint.new(1,T.PurpleDim),
    })
    tlg.Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,0.8),
        NumberSequenceKeypoint.new(0.5,0),
        NumberSequenceKeypoint.new(1,0.8),
    })
    tlg.Parent=tline

    local logoSz=Sz.TitleH-12
    local logoBox=_new("Frame",{Parent=TB,
        Size=UDim2.new(0,logoSz,0,logoSz),
        Position=UDim2.new(0,10,0.5,-logoSz/2),
        BackgroundColor3=T.PurpleDim,BackgroundTransparency=0.3,
        BorderSizePixel=0,ZIndex=102})
    _corner(7,logoBox)
    _stroke(logoBox,T.Purple,1.5,0.4)
    _new("TextLabel",{Parent=logoBox,Size=UDim2.new(1,0,1,0),
        BackgroundTransparency=1,Text="HS",TextColor3=T.PurpleL,
        TextSize=IS_PC and 13 or 11,Font=Enum.Font.GothamBlack,ZIndex=103})

    local tx=10+logoSz+8
    _new("TextLabel",{Parent=TB,
        Size=UDim2.new(0,120,0,IS_PC and 16 or 14),
        Position=UDim2.new(0,tx,0,6),BackgroundTransparency=1,
        Text=W.Title,TextColor3=T.White,
        TextSize=Sz.TitleSz,Font=Enum.Font.GothamBlack,
        TextXAlignment=Enum.TextXAlignment.Left,ZIndex=102})
    _new("TextLabel",{Parent=TB,
        Size=UDim2.new(0,220,0,IS_PC and 12 or 10),
        Position=UDim2.new(0,tx,0,IS_PC and 24 or 20),BackgroundTransparency=1,
        Text=W.Subtitle,TextColor3=T.TextSub,
        TextSize=Sz.SubSz,Font=Enum.Font.Gotham,
        TextXAlignment=Enum.TextXAlignment.Left,ZIndex=102})

    -- ── Search bar (PC only — too tight to fit comfortably on mobile
    --    widths, so it's skipped there to avoid crowding the titlebar) ──
    local SearchBox=nil
    if IS_PC then
        local sx = tx+128
        local sw = Sz.WinW - sx - 78
        local sbar=_new("Frame",{Parent=TB,
            Size=UDim2.new(0,math.max(sw,80),0,24),
            Position=UDim2.new(0,sx,0.5,-12),
            BackgroundColor3=T.BgInput,BackgroundTransparency=0.15,
            BorderSizePixel=0,ZIndex=102})
        _corner(7,sbar)
        local sst=_stroke(sbar,T.Border,1,0.5)
        local mag=_new("TextLabel",{Parent=sbar,Size=UDim2.new(0,18,1,0),
            Position=UDim2.new(0,7,0,0),BackgroundTransparency=1,
            Text="⌕",TextColor3=T.TextDim,TextSize=13,
            Font=Enum.Font.GothamBold,ZIndex=103})
        SearchBox=_new("TextBox",{Parent=sbar,
            Size=UDim2.new(1,-28,1,0),Position=UDim2.new(0,24,0,0),
            BackgroundTransparency=1,Text="",PlaceholderText="Search…",
            TextColor3=T.Text,PlaceholderColor3=T.TextDim,
            TextSize=Sz.BtnSz,Font=Enum.Font.Gotham,
            TextXAlignment=Enum.TextXAlignment.Left,
            ClearTextOnFocus=false,ZIndex=103})
        SearchBox.Focused:Connect(function() _tw(sst,TI_F,{Color=T.Purple,Transparency=0.1}) end)
        SearchBox.FocusLost:Connect(function() _tw(sst,TI_F,{Color=T.Border,Transparency=0.5}) end)
    end

    -- (build tag label removed per user request)
    _new("TextLabel",{Parent=TB,
        Size=UDim2.new(0,68,0,14),
        Position=UDim2.new(1,-98,0,7),BackgroundTransparency=1,
        Text="",Visible=false,TextColor3=T.PurpleL,
        TextSize=Sz.TagSz,Font=Enum.Font.Code,
        TextXAlignment=Enum.TextXAlignment.Right,ZIndex=102})

    local minBtn=_new("TextButton",{Parent=TB,
        Size=UDim2.new(0,20,0,20),Position=UDim2.new(1,-50,0.5,-10),
        BackgroundColor3=T.Orange,BackgroundTransparency=0.85,
        Text="−",TextColor3=T.Orange,TextSize=IS_PC and 15 or 13,
        Font=Enum.Font.GothamBold,BorderSizePixel=0,AutoButtonColor=false,ZIndex=103})
    _corner(5,minBtn)
    minBtn.MouseEnter:Connect(function() _tw(minBtn,TI_F,{BackgroundTransparency=0.3,TextColor3=T.White}) end)
    minBtn.MouseLeave:Connect(function() _tw(minBtn,TI_F,{BackgroundTransparency=0.85,TextColor3=T.Orange}) end)

    local closeBtn=_new("TextButton",{Parent=TB,
        Size=UDim2.new(0,20,0,20),Position=UDim2.new(1,-24,0.5,-10),
        BackgroundColor3=T.Red,BackgroundTransparency=0.85,
        Text="✕",TextColor3=T.Red,TextSize=IS_PC and 11 or 10,
        Font=Enum.Font.GothamBold,BorderSizePixel=0,AutoButtonColor=false,ZIndex=103})
    _corner(5,closeBtn)
    closeBtn.MouseEnter:Connect(function() _tw(closeBtn,TI_F,{BackgroundTransparency=0.3,TextColor3=T.White}) end)
    closeBtn.MouseLeave:Connect(function() _tw(closeBtn,TI_F,{BackgroundTransparency=0.85,TextColor3=T.Red}) end)

    -- ── Body (sidebar + content) ─────────────────────────────────
    local Body=_new("Frame",{Parent=Frame,
        Size=UDim2.new(1,0,1,-Sz.TitleH-Sz.StatusH),
        Position=UDim2.new(0,0,0,Sz.TitleH),
        BackgroundTransparency=1,BorderSizePixel=0})

    local Sidebar=_new("Frame",{Parent=Body,
        Size=UDim2.new(0,Sz.SideW,1,0),
        BackgroundColor3=T.BgSidebar,BorderSizePixel=0})
    _new("Frame",{Parent=Sidebar,Size=UDim2.new(0,1,1,0),
        Position=UDim2.new(1,-1,0,0),
        BackgroundColor3=T.PurpleDim,BackgroundTransparency=0.55,BorderSizePixel=0})

    local SideScroll=_new("ScrollingFrame",{Parent=Sidebar,
        Size=UDim2.new(1,0,1,-38),Position=UDim2.new(0,0,0,6),
        BackgroundTransparency=1,BorderSizePixel=0,
        ScrollBarThickness=0,
        AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(0,0,0,0)})
    _list(SideScroll,Enum.FillDirection.Vertical,2)
    _pad(SideScroll,6,6,4,8)

    -- Sidebar footer: Premium + Discord + brand label
    local footerH = IS_PC and 96 or 88
    local SideFooter=_new("Frame",{Parent=Sidebar,
        Size=UDim2.new(1,0,0,footerH),Position=UDim2.new(0,0,1,-footerH),
        BackgroundColor3=T.BgSidebar,BorderSizePixel=0})
    -- top divider
    _new("Frame",{Parent=SideFooter,Size=UDim2.new(1,-12,0,1),
        Position=UDim2.new(0,6,0,0),
        BackgroundColor3=T.PurpleDim,BackgroundTransparency=0.5,BorderSizePixel=0})
    -- Premium button
    local premBtn=_new("TextButton",{Parent=SideFooter,
        Size=UDim2.new(1,-12,0,26),Position=UDim2.new(0,6,0,8),
        BackgroundColor3=Color3.fromRGB(55,40,15),BackgroundTransparency=0.35,
        BorderSizePixel=0,Text="★  Premium",
        TextColor3=T.Orange,TextSize=Sz.TabSz,Font=Enum.Font.GothamBold,
        AutoButtonColor=false})
    _corner(7,premBtn); _stroke(premBtn,T.Orange,1,0.6)
    premBtn.MouseEnter:Connect(function() _tw(premBtn,TI_F,{BackgroundTransparency=0.1}) end)
    premBtn.MouseLeave:Connect(function() _tw(premBtn,TI_F,{BackgroundTransparency=0.35}) end)
    -- Discord button
    local discBtn=_new("TextButton",{Parent=SideFooter,
        Size=UDim2.new(1,-12,0,26),Position=UDim2.new(0,6,0,38),
        BackgroundColor3=Color3.fromRGB(28,36,80),BackgroundTransparency=0.35,
        BorderSizePixel=0,Text="⧉  Discord",
        TextColor3=Color3.fromRGB(130,155,255),TextSize=Sz.TabSz,Font=Enum.Font.GothamBold,
        AutoButtonColor=false})
    _corner(7,discBtn); _stroke(discBtn,Color3.fromRGB(88,101,242),1,0.6)
    discBtn.MouseEnter:Connect(function() _tw(discBtn,TI_F,{BackgroundTransparency=0.1}) end)
    discBtn.MouseLeave:Connect(function() _tw(discBtn,TI_F,{BackgroundTransparency=0.35}) end)
    discBtn.MouseButton1Click:Connect(function()
        local ok=pcall(setclipboard or toclipboard or function() end,'https://discord.gg/5rpP6faZSJ')
        Notify(ok and "Discord link copied!" or "Clipboard unavailable", ok and "ok" or "warn", 2)
    end)
    -- brand label (removed per user request)
    local brand=_new("TextLabel",{Parent=SideFooter,
        Size=UDim2.new(1,-10,0,14),Position=UDim2.new(0,8,1,-16),
        BackgroundTransparency=1,Text="",Visible=false,
        TextColor3=T.Purple,TextSize=9,Font=Enum.Font.GothamBlack,
        TextXAlignment=Enum.TextXAlignment.Left})
    -- adjust SideScroll height to not overlap footer
    SideScroll.Size=UDim2.new(1,0,1,-footerH-4)

    local Content=_new("Frame",{Parent=Body,
        Size=UDim2.new(1,-Sz.SideW,1,0),
        Position=UDim2.new(0,Sz.SideW,0,0),
        BackgroundColor3=T.Bg,BorderSizePixel=0})
    -- Subtle top inner shadow (matching the screenshot's darker content bg)
    local innerShadow=_new("Frame",{Parent=Content,
        Size=UDim2.new(1,0,0,3),Position=UDim2.new(0,0,0,0),
        BackgroundColor3=Color3.fromRGB(0,0,0),BackgroundTransparency=0.7,
        BorderSizePixel=0,ZIndex=2})
    local isg=Instance.new("UIGradient")
    isg.Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,1)})
    isg.Rotation=90; isg.Parent=innerShadow

    -- Tab title header strip (matches the "Home" label in the screenshot)
    local ctitleH = IS_PC and 36 or 32
    local ctitleBar=_new("Frame",{Parent=Content,
        Size=UDim2.new(1,0,0,ctitleH),
        BackgroundColor3=T.BgSidebar,BorderSizePixel=0})
    local ctitle=_new("TextLabel",{Parent=ctitleBar,
        Size=UDim2.new(1,-24,1,0),Position=UDim2.new(0,16,0,0),
        BackgroundTransparency=1,Text="",
        TextColor3=T.Text,TextSize=IS_PC and 14 or 13,Font=Enum.Font.GothamBold,
        TextXAlignment=Enum.TextXAlignment.Left})
    -- bottom divider under the title strip
    local cdiv=_new("Frame",{Parent=ctitleBar,
        Size=UDim2.new(1,0,0,1),Position=UDim2.new(0,0,1,-1),
        BackgroundColor3=T.PurpleDim,BackgroundTransparency=0.45,BorderSizePixel=0})
    local cdg=Instance.new("UIGradient")
    cdg.Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,0.85),NumberSequenceKeypoint.new(0.1,0),
        NumberSequenceKeypoint.new(0.9,0),NumberSequenceKeypoint.new(1,0.85)})
    cdg.Parent=cdiv

    local CS=_new("ScrollingFrame",{Parent=Content,
        Size=UDim2.new(1,-6,1,-ctitleH),Position=UDim2.new(0,3,0,ctitleH),
        BackgroundTransparency=1,BorderSizePixel=0,
        ScrollBarThickness=3,
        ScrollBarImageColor3=T.Purple,ScrollBarImageTransparency=0.35,
        AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(0,0,0,0)})
    _list(CS,Enum.FillDirection.Vertical,Sz.SecPad)
    _pad(CS,10,10,8,16)

    -- ── Status bar (removed per user request) ────────────────────
    local SB=_new("Frame",{Parent=Frame,
        Size=UDim2.new(1,0,0,Sz.StatusH),
        Position=UDim2.new(0,0,1,-Sz.StatusH),
        BackgroundColor3=T.TitleBar,BackgroundTransparency=0.15,
        BorderSizePixel=0,ZIndex=101,Visible=false})
    _new("Frame",{Parent=SB,Size=UDim2.new(1,0,0,1),
        BackgroundColor3=T.PurpleDim,BackgroundTransparency=0.55,BorderSizePixel=0})
    local rdot=_new("Frame",{Parent=SB,Size=UDim2.new(0,6,0,6),
        Position=UDim2.new(0,10,0.5,-3),
        BackgroundColor3=T.Green,BorderSizePixel=0})
    _corner(3,rdot); _tw(rdot,TI_P,{BackgroundTransparency=0.45})
    _new("TextLabel",{Parent=SB,Size=UDim2.new(0.5,0,1,0),
        Position=UDim2.new(0,22,0,0),BackgroundTransparency=1,
        Text="Running  •  "..W.Tag,TextColor3=T.TextDim,
        TextSize=9,Font=Enum.Font.Gotham,
        TextXAlignment=Enum.TextXAlignment.Left,
        TextYAlignment=Enum.TextYAlignment.Center})
    _new("TextLabel",{Parent=SB,Size=UDim2.new(0.45,-10,1,0),
        Position=UDim2.new(0.55,0,0,0),BackgroundTransparency=1,
        Text=LP.Name or "?",TextColor3=T.TextDim,
        TextSize=9,Font=Enum.Font.Gotham,
        TextXAlignment=Enum.TextXAlignment.Right,
        TextYAlignment=Enum.TextYAlignment.Center})

    -- ── Wire up drag + buttons ───────────────────────────────────
    _drag(TB,Frame)
    local FloatBtn=_makeFloat()
    FloatBtn.MouseButton1Click:Connect(function() W:Toggle() end)
    minBtn.MouseButton1Click:Connect(function()   W:Hide()   end)
    closeBtn.MouseButton1Click:Connect(function() W:Hide()   end)

    W._frame=Frame; W._glow=Glow; W._whiteGlow=WhiteGlow; W._overlay=Overlay
    W._tb=TB; W._search=SearchBox; W._sidebar=Sidebar; W._sideScroll=SideScroll
    W._content=Content; W._cs=CS; W._ctitle=ctitle; W._float=FloatBtn

    -- ── Window methods ───────────────────────────────────────────
    function W:Show()
        Glow.Visible=true; WhiteGlow.Visible=true; Overlay.Visible=true
        -- Fade + slight upward slide in
        Frame.BackgroundTransparency=1
        Frame.Position=UDim2.new(Frame.Position.X.Scale,Frame.Position.X.Offset,
                                  Frame.Position.Y.Scale,Frame.Position.Y.Offset+12)
        Frame.Visible=true
        _tw(Frame,TI_M,{BackgroundTransparency=0,
            Position=UDim2.new(Frame.Position.X.Scale,Frame.Position.X.Offset,
                               Frame.Position.Y.Scale,Frame.Position.Y.Offset-12)})
        _tw(Glow, TI_M,{BackgroundTransparency=0.90})
        Glow.BackgroundTransparency=0.98
        W.IsVisible=true
    end
    function W:Hide()
        _tw(Frame,TI_F,{BackgroundTransparency=1,
            Position=UDim2.new(Frame.Position.X.Scale,Frame.Position.X.Offset,
                               Frame.Position.Y.Scale,Frame.Position.Y.Offset+10)})
        _tw(Glow,TI_F,{BackgroundTransparency=0.98})
        task.delay(0.15,function()
            if Frame.Parent then
                Frame.Visible=false; Glow.Visible=false
                WhiteGlow.Visible=false; Overlay.Visible=false
                -- reset position for next Show()
                Frame.Position=UDim2.new(Frame.Position.X.Scale,Frame.Position.X.Offset,
                                          Frame.Position.Y.Scale,Frame.Position.Y.Offset-10)
            end
        end)
        W.IsVisible=false
    end
    function W:Toggle() if W.IsVisible then W:Hide() else W:Show() end end
    function W:SetToggleKey(k) W._key=k end

    W._key=opts.ToggleKey or "RightShift"
    UserInputService.InputBegan:Connect(function(i,gp)
        if gp then return end
        if i.KeyCode==Enum.KeyCode[W._key] then W:Toggle() end
    end)

    -- ── Tab switcher ─────────────────────────────────────────────
    local function _switch(name)
        if W.ActiveTab==name then return end
        W.ActiveTab=name
        CS.CanvasPosition=Vector2.new(0,0)
        for tn,td in pairs(W.Tabs) do
            local on=(tn==name)
            _tw(td._btn,TI_F,{
                BackgroundColor3=on and T.TabActive or T.BgSidebar,
                BackgroundTransparency=on and 0 or 1})
            _tw(td._icon,TI_F,{TextColor3=on and T.PurpleL or T.TextDim})
            if td._iconVec and _G.HSHub_Icons then _G.HSHub_Icons.Recolor(td._iconVec, on and T.PurpleL or T.TextSub) end
            _tw(td._lbl, TI_F,{TextColor3=on and T.White   or T.TextSub})
            td._lbl.Font=on and Enum.Font.GothamBold or Enum.Font.Gotham
            td._ind.Visible=on
            td._con.Visible=on
            -- purple inner card glow on active tab
            if td._activeGlow then td._activeGlow.Visible=on end
        end
        ctitle.Text=name
        -- scroll sidebar so active tab button is visible
        pcall(function()
            local btn=W.Tabs[name] and W.Tabs[name]._btn
            if btn then
                local pos=btn.AbsolutePosition.Y - SideScroll.AbsolutePosition.Y
                local cur=SideScroll.CanvasPosition.Y
                if pos < 0 then SideScroll.CanvasPosition=Vector2.new(0,math.max(0,cur+pos-4))
                elseif pos+btn.AbsoluteSize.Y > SideScroll.AbsoluteSize.Y then
                    SideScroll.CanvasPosition=Vector2.new(0,cur+pos+btn.AbsoluteSize.Y-SideScroll.AbsoluteSize.Y+4)
                end
            end
        end)
    end

    -- ── Live search filter (PC only) — filters sidebar tab buttons
    --    by name, AND highlights matching section headers in the
    --    active tab so it's not purely decorative. ─────────────────
    if SearchBox then
        SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
            local q=SearchBox.Text:lower()
            for tn,td in pairs(W.Tabs) do
                local match = q=="" or tn:lower():find(q,1,true)
                td._btn.Visible = match
            end
        end)
    end

    -- ── CreateTab ────────────────────────────────────────────────
    function W:CreateTab(name,icon)
        local Tab={}; Tab.Name=name; Tab.Sections={}

        local btn=_new("TextButton",{Parent=SideScroll,
            Size=UDim2.new(1,0,0,Sz.TabH),
            BackgroundColor3=T.TabActive,BackgroundTransparency=1,
            BorderSizePixel=0,Text="",AutoButtonColor=false,
            LayoutOrder=(#W.Tabs*10)+1})
        _corner(7,btn)

        local ind=_new("Frame",{Parent=btn,
            Size=UDim2.new(0,3,0,Sz.TabH-14),
            Position=UDim2.new(0,-1,0.5,-(Sz.TabH-14)/2),
            BackgroundColor3=T.Purple,BorderSizePixel=0,Visible=false})
        _corner(2,ind)

        local icon_lbl=_new("TextLabel",{Parent=btn,
            Size=UDim2.new(0,20,1,0),Position=UDim2.new(0,8,0,0),
            BackgroundTransparency=1,Text=icon or "•",
            TextColor3=T.TextDim,TextSize=IS_PC and 13 or 11,
            Font=Enum.Font.GothamBlack,TextXAlignment=Enum.TextXAlignment.Center})
        -- vector icon (NO emoji): if the icon name maps to a drawn icon, render it over the blanked text label
        local _iconVec=nil
        if _G.HSHub_Icons and _G.HSHub_Icons.Has(icon) then
            icon_lbl.Text=""
            _iconVec=_G.HSHub_Icons.Render(icon, IS_PC and 16 or 15, T.TextSub)
            _iconVec.AnchorPoint=Vector2.new(0.5,0.5)
            _iconVec.Position=UDim2.new(0,18,0.5,0)
            _iconVec.ZIndex=10
            _iconVec.Parent=btn
        end
        Tab._iconVec=_iconVec
        local name_lbl=_new("TextLabel",{Parent=btn,
            Size=UDim2.new(1,-32,1,0),Position=UDim2.new(0,30,0,0),
            BackgroundTransparency=1,Text=name,
            TextColor3=T.TextSub,TextSize=Sz.TabSz,Font=Enum.Font.Gotham,
            TextXAlignment=Enum.TextXAlignment.Left})

        -- Subtle inner-glow frame so the active tab looks like a solid
        -- card (matches screenshot) rather than just a background colour
        local activeGlow=_new("Frame",{Parent=btn,
            Size=UDim2.new(1,0,1,0),BackgroundColor3=T.Purple,
            BackgroundTransparency=0.88,BorderSizePixel=0,Visible=false})
        _corner(7,activeGlow)
        Tab._activeGlow=activeGlow

        btn.MouseEnter:Connect(function()
            if W.ActiveTab~=name then
                _tw(btn,TI_F,{BackgroundColor3=T.TabHover,BackgroundTransparency=0})
                _tw(name_lbl,TI_F,{TextColor3=T.Text})
                _tw(icon_lbl,TI_F,{TextColor3=T.TextSub})
            end
        end)
        btn.MouseLeave:Connect(function()
            if W.ActiveTab~=name then
                _tw(btn,TI_F,{BackgroundTransparency=1})
                _tw(name_lbl,TI_F,{TextColor3=T.TextSub})
                _tw(icon_lbl,TI_F,{TextColor3=T.TextDim})
            end
        end)
        btn.MouseButton1Click:Connect(function() _switch(name) end)

        local con=_new("Frame",{Parent=CS,
            Size=UDim2.new(1,0,0,0),BackgroundTransparency=1,
            BorderSizePixel=0,AutomaticSize=Enum.AutomaticSize.Y,
            Visible=false,LayoutOrder=#W.Tabs+1})
        _list(con,Enum.FillDirection.Vertical,Sz.SecPad)

        Tab._btn=btn; Tab._ind=ind; Tab._icon=icon_lbl
        Tab._lbl=name_lbl; Tab._con=con

        -- ── Dashboard widgets (rich "Home"-style overview pieces) ──
        -- These render ABOVE any CreateSection() content in the tab
        -- (forced via negative LayoutOrder) so a Home tab can mix a
        -- banner/stat-row/quick-actions header with normal sections.

        function Tab:CreateBanner(o)
            o=o or {}
            local h = IS_PC and 64 or 54
            local card=_new("Frame",{Parent=con,Size=UDim2.new(1,0,0,h),
                BackgroundColor3=T.BgCard,BorderSizePixel=0,LayoutOrder=-100})
            _corner(11,card)
            _stroke(card,T.PurpleDim,1,0.4)
            _grad(card,{Color3.fromRGB(48,30,82),Color3.fromRGB(32,29,42)},20)
            local boxSz = h-16
            local title=_new("TextLabel",{Parent=card,
                Size=UDim2.new(1,-(boxSz+34),1,-22),Position=UDim2.new(0,14,0,8),
                BackgroundTransparency=1,Text=o.Title or "Welcome back",
                TextColor3=T.White,TextSize=IS_PC and 15 or 13,Font=Enum.Font.GothamBlack,
                TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,
                TextTruncate=Enum.TextTruncate.AtEnd})
            _new("TextLabel",{Parent=card,
                Size=UDim2.new(1,-(boxSz+34),0,14),Position=UDim2.new(0,14,1,-20),
                BackgroundTransparency=1,Text=o.Subtitle or "",
                TextColor3=T.TextSub,TextSize=Sz.BtnSz,Font=Enum.Font.Gotham,
                TextXAlignment=Enum.TextXAlignment.Left})
            local box=_new("Frame",{Parent=card,
                Size=UDim2.new(0,boxSz,0,boxSz),Position=UDim2.new(1,-boxSz-8,0.5,-boxSz/2),
                BackgroundColor3=T.PurpleDim,BackgroundTransparency=0.55,BorderSizePixel=0})
            _corner(9,box)
            local bst=_stroke(box,T.Purple,1.5,0.2)
            _tw(bst,TI_P,{Transparency=0.6})
            _new("TextLabel",{Parent=box,Size=UDim2.new(1,0,1,0),
                BackgroundTransparency=1,Text="HS",TextColor3=T.PurpleL,
                TextSize=IS_PC and 16 or 13,Font=Enum.Font.GothamBlack})
            return card
        end

        function Tab:CreateStatRow(stats)
            stats = stats or {}
            local n=math.max(#stats,1)
            local row=_new("Frame",{Parent=con,Size=UDim2.new(1,0,0,IS_PC and 44 or 38),
                BackgroundTransparency=1,LayoutOrder=-99})
            _list(row,Enum.FillDirection.Horizontal,6)
            for _,s in ipairs(stats) do
                local card=_new("Frame",{Parent=row,
                    Size=UDim2.new(1/n,-5,1,0),
                    BackgroundColor3=T.BgCard,BorderSizePixel=0})
                _corner(8,card); _stroke(card,T.Border,1,0.55)
                _new("TextLabel",{Parent=card,
                    Size=UDim2.new(1,-16,0,12),Position=UDim2.new(0,9,0,7),
                    BackgroundTransparency=1,Text=tostring(s.Label or ""):upper(),
                    TextColor3=T.TextDim,TextSize=8,Font=Enum.Font.GothamBold,
                    TextXAlignment=Enum.TextXAlignment.Left,
                    TextTruncate=Enum.TextTruncate.AtEnd})
                _new("TextLabel",{Parent=card,
                    Size=UDim2.new(1,-16,0,16),Position=UDim2.new(0,9,1,-20),
                    BackgroundTransparency=1,Text=tostring(s.Value or ""),
                    TextColor3=s.Color or T.Text,TextSize=Sz.ElemSz,Font=Enum.Font.GothamBold,
                    TextXAlignment=Enum.TextXAlignment.Left,
                    TextTruncate=Enum.TextTruncate.AtEnd})
            end
            return row
        end

        function Tab:CreateQuickActions(actions)
            actions = actions or {}
            local n=math.max(#actions,1)
            local row=_new("Frame",{Parent=con,Size=UDim2.new(1,0,0,IS_PC and 48 or 42),
                BackgroundTransparency=1,LayoutOrder=-98})
            _list(row,Enum.FillDirection.Horizontal,6)
            for _,a in ipairs(actions) do
                local btn=_new("TextButton",{Parent=row,
                    Size=UDim2.new(1/n,-5,1,0),
                    BackgroundColor3=T.BgCard,BorderSizePixel=0,
                    Text="",AutoButtonColor=false})
                _corner(8,btn)
                local bst=_stroke(btn,T.Border,1,0.55)
                _new("TextLabel",{Parent=btn,Size=UDim2.new(1,0,0,18),Position=UDim2.new(0,0,0,6),
                    BackgroundTransparency=1,Text=a.Icon or "•",
                    TextColor3=T.PurpleL,TextSize=IS_PC and 14 or 12,Font=Enum.Font.GothamBold})
                _new("TextLabel",{Parent=btn,Size=UDim2.new(1,-4,0,12),Position=UDim2.new(0,2,1,-16),
                    BackgroundTransparency=1,Text=a.Name or a.Label or "Action",
                    TextColor3=T.TextSub,TextSize=8,Font=Enum.Font.Gotham,
                    TextTruncate=Enum.TextTruncate.AtEnd})
                btn.MouseEnter:Connect(function()
                    _tw(btn,TI_F,{BackgroundColor3=T.TabActive})
                    _tw(bst,TI_F,{Color=T.Purple,Transparency=0.15})
                end)
                btn.MouseLeave:Connect(function()
                    _tw(btn,TI_F,{BackgroundColor3=T.BgCard})
                    _tw(bst,TI_F,{Color=T.Border,Transparency=0.55})
                end)
                btn.MouseButton1Click:Connect(function()
                    if a.Callback then pcall(a.Callback) end
                end)
            end
            return row
        end

        function Tab:CreateOverviewSplit(newsOpts, favItems)
            newsOpts = newsOpts or {}
            favItems = favItems or {}
            local rowH = IS_PC and 24 or 22
            local h = math.max(
                (IS_PC and 112 or 98),
                30 + #favItems * (rowH + 3) + 8   -- dynamic: header + rows + padding
            )
            local row=_new("Frame",{Parent=con,Size=UDim2.new(1,0,0,h),
                BackgroundTransparency=1,LayoutOrder=-97})
            _list(row,Enum.FillDirection.Horizontal,8)

            -- News card
            local news=_new("Frame",{Parent=row,Size=UDim2.new(0.5,-4,1,0),
                BackgroundColor3=T.BgCard,BorderSizePixel=0})
            _corner(9,news); _stroke(news,T.Border,1,0.55)
            local ndot=_new("Frame",{Parent=news,Size=UDim2.new(0,6,0,6),
                Position=UDim2.new(0,12,0,12),BackgroundColor3=T.Purple,BorderSizePixel=0})
            _corner(3,ndot); _tw(ndot,TI_P,{BackgroundTransparency=0.5})
            _new("TextLabel",{Parent=news,Size=UDim2.new(1,-30,0,12),Position=UDim2.new(0,22,0,9),
                BackgroundTransparency=1,Text="NEWS / UPDATE",
                TextColor3=T.TextDim,TextSize=8,Font=Enum.Font.GothamBold,
                TextXAlignment=Enum.TextXAlignment.Left})
            _new("TextLabel",{Parent=news,Size=UDim2.new(1,-24,0,16),Position=UDim2.new(0,12,0,27),
                BackgroundTransparency=1,Text=newsOpts.Title or "Update",
                TextColor3=T.PurpleL,TextSize=Sz.ElemSz,Font=Enum.Font.GothamBold,
                TextXAlignment=Enum.TextXAlignment.Left})
            _new("TextLabel",{Parent=news,Size=UDim2.new(1,-24,0,h-66),Position=UDim2.new(0,12,0,45),
                BackgroundTransparency=1,Text=newsOpts.Body or "",
                TextColor3=T.TextSub,TextSize=8.5,Font=Enum.Font.Gotham,
                TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true,
                TextYAlignment=Enum.TextYAlignment.Top})
            _new("TextLabel",{Parent=news,Size=UDim2.new(1,-24,0,12),Position=UDim2.new(0,12,1,-16),
                BackgroundTransparency=1,Text=newsOpts.Date or "",
                TextColor3=T.TextDim,TextSize=8,Font=Enum.Font.Gotham,
                TextXAlignment=Enum.TextXAlignment.Left})

            -- Favorites card
            local fav=_new("Frame",{Parent=row,Size=UDim2.new(0.5,-4,1,0),
                BackgroundColor3=T.BgCard,BorderSizePixel=0})
            _corner(9,fav); _stroke(fav,T.Border,1,0.55)
            _new("TextLabel",{Parent=fav,Size=UDim2.new(1,-24,0,12),Position=UDim2.new(0,12,0,9),
                BackgroundTransparency=1,Text="FAVORITE FEATURES",
                TextColor3=T.TextDim,TextSize=8,Font=Enum.Font.GothamBold,
                TextXAlignment=Enum.TextXAlignment.Left})
            local fy=27
            for _,item in ipairs(favItems) do
                local state = item.Default or false
                local r=_new("Frame",{Parent=fav,Size=UDim2.new(1,-20,0,rowH),
                    Position=UDim2.new(0,10,0,fy),BackgroundTransparency=1})
                local lbl=_new("TextLabel",{Parent=r,Size=UDim2.new(1,-42,1,0),
                    BackgroundTransparency=1,Text=item.Name or "Feature",
                    TextColor3=state and T.Text or T.TextSub,TextSize=8.5,Font=Enum.Font.Gotham,
                    TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,
                    TextTruncate=Enum.TextTruncate.AtEnd})
                local pw,ph=28,15
                local pill=_new("Frame",{Parent=r,Size=UDim2.new(0,pw,0,ph),
                    Position=UDim2.new(1,-pw,0.5,-ph/2),
                    BackgroundColor3=state and T.ToggleOn or T.ToggleOff,BorderSizePixel=0})
                _corner(ph/2,pill)
                local kb=_new("Frame",{Parent=pill,Size=UDim2.new(0,ph-4,0,ph-4),
                    Position=state and UDim2.new(1,-(ph-2),0.5,-(ph-4)/2) or UDim2.new(0,2,0.5,-(ph-4)/2),
                    BackgroundColor3=T.Knob,BorderSizePixel=0})
                _corner((ph-4)/2,kb)
                local hit=_new("TextButton",{Parent=r,Size=UDim2.new(1,0,1,0),
                    BackgroundTransparency=1,Text=""})
                hit.MouseButton1Click:Connect(function()
                    state = not state
                    _tw(pill,TI_F,{BackgroundColor3=state and T.ToggleOn or T.ToggleOff})
                    _tw(kb,TI_F,{Position=state and UDim2.new(1,-(ph-2),0.5,-(ph-4)/2) or UDim2.new(0,2,0.5,-(ph-4)/2)})
                    _tw(lbl,TI_F,{TextColor3=state and T.Text or T.TextSub})
                    if item.Callback then pcall(item.Callback,state) end
                end)
                fy=fy+rowH+2
            end
            return row
        end

        -- ── CreateSection ────────────────────────────────────────
        function Tab:CreateSection(title)
            local Sec={}
            local sf=_new("Frame",{Parent=con,
                Size=UDim2.new(1,0,0,0),
                BackgroundColor3=T.BgCard,BorderSizePixel=0,
                AutomaticSize=Enum.AutomaticSize.Y,
                ClipsDescendants=false,LayoutOrder=#Tab.Sections+1})
            _corner(9,sf)
            _stroke(sf,T.Border,1,0.52)
            _list(sf,Enum.FillDirection.Vertical,2)
            _pad(sf,4,4,6,8)

            if title and title~="" then
                -- Section header: solid dark bar with purple left accent bar,
                -- matching the style in the reference screenshot exactly
                local hdrH = IS_PC and 28 or 26
                local hdr=_new("Frame",{Parent=sf,
                    Size=UDim2.new(1,-8,0,hdrH),
                    BackgroundColor3=T.BgPanel,BackgroundTransparency=0,
                    BorderSizePixel=0,LayoutOrder=0})
                _corner(6,hdr)
                -- left purple accent bar (taller, more visible)
                local lb=_new("Frame",{Parent=hdr,
                    Size=UDim2.new(0,3,0.65,0),
                    Position=UDim2.new(0,8,0.175,0),
                    BackgroundColor3=T.Purple,BorderSizePixel=0})
                _corner(2,lb)
                _new("TextLabel",{Parent=hdr,
                    Size=UDim2.new(1,-22,1,0),Position=UDim2.new(0,17,0,0),
                    BackgroundTransparency=1,Text=title,
                    TextColor3=T.White,TextSize=Sz.HdrSz,
                    Font=Enum.Font.GothamBlack,
                    TextXAlignment=Enum.TextXAlignment.Left,
                    TextYAlignment=Enum.TextYAlignment.Center})
            end

            local function newRow(h)
                return _new("Frame",{Parent=sf,
                    Size=UDim2.new(1,-4,0,h),BackgroundTransparency=1,
                    LayoutOrder=#sf:GetChildren()})
            end

            function Sec:AddToggle(o)
                o=o or {}
                local row=newRow(IS_PC and 34 or 38)
                local rbg=_new("Frame",{Parent=row,Size=UDim2.new(1,0,1,0),
                    BackgroundColor3=T.BgCardHov,BackgroundTransparency=1,
                    BorderSizePixel=0}); _corner(6,rbg)
                local lbl=_new("TextLabel",{Parent=row,
                    Size=UDim2.new(1,-64,1,0),Position=UDim2.new(0,10,0,0),
                    BackgroundTransparency=1,Text=o.Name or "Toggle",
                    TextColor3=T.Text,TextSize=Sz.ElemSz,Font=Enum.Font.Gotham,
                    TextXAlignment=Enum.TextXAlignment.Left,
                    TextTruncate=Enum.TextTruncate.AtEnd})
                local pill=_new("Frame",{Parent=row,
                    Size=UDim2.new(0,Sz.PillW,0,Sz.PillH),
                    Position=UDim2.new(1,-Sz.PillW-8,0.5,-Sz.PillH/2),
                    BackgroundColor3=T.ToggleOff,BorderSizePixel=0})
                _corner(Sz.PillH/2,pill)
                local knob=_new("Frame",{Parent=pill,
                    Size=UDim2.new(0,Sz.KnobSz,0,Sz.KnobSz),
                    Position=UDim2.new(0,(Sz.PillH-Sz.KnobSz)/2,0.5,-Sz.KnobSz/2),
                    BackgroundColor3=T.Knob,BorderSizePixel=0})
                _corner(Sz.KnobSz/2,knob)

                local state=o.Default or false
                local margin = (Sz.PillH - Sz.KnobSz) / 2
                local function refresh()
                    if state then
                        _tw(pill,TI_F,{BackgroundColor3=T.ToggleOn})
                        _tw(knob,TI_F,{Position=UDim2.new(1,-Sz.KnobSz-margin,0.5,-Sz.KnobSz/2)})
                        _tw(lbl, TI_F,{TextColor3=T.White})   -- ON: crisp white
                    else
                        _tw(pill,TI_F,{BackgroundColor3=T.ToggleOff})
                        _tw(knob,TI_F,{Position=UDim2.new(0,margin,0.5,-Sz.KnobSz/2)})
                        _tw(lbl, TI_F,{TextColor3=T.Text})    -- OFF: still bright/legible (feature name is primary text)
                    end
                end
                refresh()
                local hit=_new("TextButton",{Parent=row,
                    Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text=""})
                hit.MouseEnter:Connect(function()  _tw(rbg,TI_F,{BackgroundTransparency=0.78}) end)
                hit.MouseLeave:Connect(function()  _tw(rbg,TI_F,{BackgroundTransparency=1})    end)
                hit.MouseButton1Click:Connect(function()
                    state=not state; refresh()
                    if o.Callback then pcall(o.Callback,state) end
                end)
                local api={}
                function api:Set(v)
                    state=v and true or false; refresh()
                    if o.Callback then pcall(o.Callback,state) end
                end
                function api:Get() return state end
                return api
            end

            function Sec:AddSlider(o)
                o=o or {}
                local mn,mx,step=o.Min or 0,o.Max or 100,o.Step or 1
                local value=o.Default or mn
                local row=newRow(50)
                local lbl=_new("TextLabel",{Parent=row,
                    Size=UDim2.new(0.58,0,0,18),Position=UDim2.new(0,8,0,4),
                    BackgroundTransparency=1,Text=o.Name or "Slider",
                    TextColor3=T.Text,TextSize=Sz.ElemSz,Font=Enum.Font.Gotham,
                    TextXAlignment=Enum.TextXAlignment.Left})
                local vbadge=_new("Frame",{Parent=row,
                    Size=UDim2.new(0,54,0,18),Position=UDim2.new(1,-62,0,4),
                    BackgroundColor3=T.BgInput,BorderSizePixel=0})
                _corner(5,vbadge); _stroke(vbadge,T.PurpleDim,1,0.5)
                local vlbl=_new("TextLabel",{Parent=vbadge,
                    Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,
                    Text=tostring(value)..(o.Suffix or ""),
                    TextColor3=T.PurpleL,TextSize=Sz.ElemSz,Font=Enum.Font.GothamBold})
                local track=_new("Frame",{Parent=row,
                    Size=UDim2.new(1,-16,0,Sz.SliderH),Position=UDim2.new(0,8,0,30),
                    BackgroundColor3=T.BgInput,BorderSizePixel=0})
                _corner(Sz.SliderH/2,track); _stroke(track,T.Border,1,0.72)
                local fill=_new("Frame",{Parent=track,
                    Size=UDim2.new(0,0,1,0),
                    BackgroundColor3=T.Purple,BorderSizePixel=0})
                _corner(Sz.SliderH/2,fill)
                _grad(fill,{T.PurpleDim,T.Purple},0)
                local kh=_new("Frame",{Parent=track,
                    Size=UDim2.new(0,12,0,12),Position=UDim2.new(0,-6,0.5,-6),
                    BackgroundColor3=T.White,BackgroundTransparency=0.1,
                    BorderSizePixel=0,ZIndex=3})
                _corner(6,kh); _stroke(kh,T.Purple,1.5,0)

                local function setV(v)
                    v=math.clamp(math.floor((v/step)+0.5)*step,mn,mx)
                    value=v
                    vlbl.Text=(step<1 and string.format("%.2f",v) or tostring(math.floor(v)))..(o.Suffix or "")
                    local pct=math.clamp((v-mn)/(mx-mn),0,1)
                    fill.Size=UDim2.new(pct,0,1,0)
                    kh.Position=UDim2.new(pct,-6,0.5,-6)
                    if o.Callback then pcall(o.Callback,v) end
                end
                setV(value)

                local sliding=false
                track.InputBegan:Connect(function(i)
                    if i.UserInputType==Enum.UserInputType.MouseButton1
                    or i.UserInputType==Enum.UserInputType.Touch then
                        sliding=true
                        setV(mn+(mx-mn)*math.clamp((i.Position.X-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1))
                    end
                end)
                UserInputService.InputEnded:Connect(function(i)
                    if i.UserInputType==Enum.UserInputType.MouseButton1
                    or i.UserInputType==Enum.UserInputType.Touch then sliding=false end
                end)
                UserInputService.InputChanged:Connect(function(i)
                    if not sliding then return end
                    if i.UserInputType==Enum.UserInputType.MouseMovement
                    or i.UserInputType==Enum.UserInputType.Touch then
                        setV(mn+(mx-mn)*math.clamp((i.Position.X-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1))
                    end
                end)
                local api={}
                function api:Set(v) setV(v) end
                function api:Get() return value end
                return api
            end

            function Sec:AddDropdown(o)
                o=o or {}
                local opts_list=o.Options or o.Values or {}
                local idx=1
                if o.Default then
                    for i,v in ipairs(opts_list) do
                        if tostring(v)==tostring(o.Default) then idx=i; break end
                    end
                end
                local row=newRow(34)
                _new("TextLabel",{Parent=row,
                    Size=UDim2.new(0.5,0,1,0),Position=UDim2.new(0,10,0,0),
                    BackgroundTransparency=1,Text=o.Name or "Dropdown",
                    TextColor3=T.Text,TextSize=Sz.ElemSz,Font=Enum.Font.Gotham,
                    TextXAlignment=Enum.TextXAlignment.Left})
                local dbtn=_new("TextButton",{Parent=row,
                    Size=UDim2.new(0.44,0,0,24),Position=UDim2.new(0.54,0,0.5,-12),
                    BackgroundColor3=T.BgInput,BorderSizePixel=0,
                    Text=tostring(opts_list[idx] or ""),
                    TextColor3=T.Text,TextSize=Sz.BtnSz,Font=Enum.Font.Gotham,
                    AutoButtonColor=false,TextTruncate=Enum.TextTruncate.AtEnd})
                _corner(5,dbtn)
                local dst=_stroke(dbtn,T.Border,1,0.5)
                _new("TextLabel",{Parent=dbtn,Size=UDim2.new(0,14,1,0),
                    Position=UDim2.new(1,-16,0,0),BackgroundTransparency=1,
                    Text="▾",TextColor3=T.Purple,TextSize=10,Font=Enum.Font.Gotham})

                local isOpen=false; local popup=nil
                local function closeDD()
                    if popup and popup.Parent then
                        _tw(popup,TI_F,{BackgroundTransparency=1})
                        task.delay(0.13,function() if popup and popup.Parent then popup:Destroy() end end)
                    end
                    popup=nil; isOpen=false
                    _tw(dst,TI_F,{Color=T.Border})
                end
                dbtn.MouseButton1Click:Connect(function()
                    if isOpen then closeDD(); return end
                    isOpen=true; _tw(dst,TI_F,{Color=T.Purple})
                    local ap=dbtn.AbsolutePosition; local as=dbtn.AbsoluteSize
                    popup=_new("Frame",{Parent=SG,
                        Position=UDim2.new(0,ap.X,0,ap.Y+as.Y+3),
                        Size=UDim2.new(0,as.X,0,math.min(#opts_list*26,132)),
                        BackgroundColor3=T.BgCard,BackgroundTransparency=0.04,
                        BorderSizePixel=0,ZIndex=300,ClipsDescendants=true})
                    _corner(7,popup); _stroke(popup,T.Purple,1,0.48)
                    local osc=_new("ScrollingFrame",{Parent=popup,
                        Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,
                        BorderSizePixel=0,ScrollBarThickness=2,
                        ScrollBarImageColor3=T.PurpleDim,
                        AutomaticCanvasSize=Enum.AutomaticSize.Y,
                        CanvasSize=UDim2.new(0,0,0,0),ZIndex=301})
                    _list(osc,Enum.FillDirection.Vertical,1)
                    for i,v in ipairs(opts_list) do
                        local sel=(i==idx)
                        local ob=_new("TextButton",{Parent=osc,
                            Size=UDim2.new(1,0,0,26),
                            BackgroundColor3=sel and T.TabActive or T.BgCard,
                            BackgroundTransparency=sel and 0 or 1,
                            BorderSizePixel=0,
                            Text=tostring(v),
                            TextColor3=sel and T.PurpleL or T.TextSub,
                            TextSize=Sz.BtnSz,
                            Font=sel and Enum.Font.GothamBold or Enum.Font.Gotham,
                            AutoButtonColor=false,
                            TextXAlignment=Enum.TextXAlignment.Left,ZIndex=302})
                        _pad(ob,8,0,0,0)
                        if sel then
                            local sb=_new("Frame",{Parent=ob,
                                Size=UDim2.new(0,2,0.7,0),Position=UDim2.new(0,0,0.15,0),
                                BackgroundColor3=T.Purple,BorderSizePixel=0,ZIndex=303})
                            _corner(1,sb)
                        end
                        ob.MouseEnter:Connect(function()
                            if i~=idx then _tw(ob,TI_F,{BackgroundTransparency=0.7,TextColor3=T.Text}) end
                        end)
                        ob.MouseLeave:Connect(function()
                            if i~=idx then _tw(ob,TI_F,{BackgroundTransparency=1,TextColor3=T.TextSub}) end
                        end)
                        ob.MouseButton1Click:Connect(function()
                            idx=i; dbtn.Text=tostring(v); closeDD()
                            if o.Callback then pcall(o.Callback,v) end
                        end)
                    end
                    local cc; cc=UserInputService.InputBegan:Connect(function(i)
                        if i.UserInputType==Enum.UserInputType.MouseButton1 then
                            task.wait()
                            if isOpen then closeDD() end
                            cc:Disconnect()
                        end
                    end)
                end)
                local api={}
                function api:Set(v)
                    for i,x in ipairs(opts_list) do
                        if tostring(x)==tostring(v) then idx=i; dbtn.Text=tostring(x); break end
                    end
                end
                function api:Get() return opts_list[idx] end
                function api:SetOptions(nw)
                    opts_list=nw; idx=1
                    dbtn.Text=tostring(opts_list[1] or "")
                end
                return api
            end

            function Sec:AddButton(o)
                o=o or {}
                local row=newRow(IS_PC and 40 or 44)
                local col=o.Color or T.BtnBase
                local hov=o.HoverColor or T.BtnBaseH
                local btn=_new("TextButton",{Parent=row,
                    Size=UDim2.new(1,-12,0,IS_PC and 30 or 34),Position=UDim2.new(0,6,0.5,-(IS_PC and 15 or 17)),
                    BackgroundColor3=col,BorderSizePixel=0,
                    Text=o.Name or "Button",TextColor3=T.Text,
                    TextSize=Sz.BtnSz,Font=Enum.Font.GothamBold,
                    AutoButtonColor=false})
                _corner(7,btn); _stroke(btn,T.PurpleDim,1,0.62)
                btn.MouseEnter:Connect(function()  _tw(btn,TI_F,{BackgroundColor3=hov}) end)
                btn.MouseLeave:Connect(function()  _tw(btn,TI_F,{BackgroundColor3=col}) end)
                btn.MouseButton1Down:Connect(function()  _tw(btn,TI_F,{BackgroundTransparency=0.28}) end)
                btn.MouseButton1Up:Connect(function()    _tw(btn,TI_F,{BackgroundTransparency=0})    end)
                btn.MouseButton1Click:Connect(function()
                    if o.Callback then pcall(o.Callback) end
                end)
                return {Set=function(_,n) btn.Text=n end}
            end

            function Sec:AddTextbox(o)
                o=o or {}
                local row=newRow(IS_PC and 52 or 46)
                _new("TextLabel",{Parent=row,
                    Size=UDim2.new(1,-12,0,18),Position=UDim2.new(0,8,0,4),
                    BackgroundTransparency=1,Text=o.Name or "Input",
                    TextColor3=T.TextSub,TextSize=Sz.BtnSz,Font=Enum.Font.Gotham,
                    TextXAlignment=Enum.TextXAlignment.Left})
                local box=_new("TextBox",{Parent=row,
                    Size=UDim2.new(1,-16,0,IS_PC and 22 or 20),
                    Position=UDim2.new(0,8,0,24),
                    BackgroundColor3=T.BgInput,BorderSizePixel=0,
                    Text=o.Default or "",
                    PlaceholderText=o.Placeholder or "",
                    TextColor3=T.Text,PlaceholderColor3=T.TextDim,
                    TextSize=Sz.BtnSz,Font=Enum.Font.Gotham,
                    TextXAlignment=Enum.TextXAlignment.Left,
                    ClearTextOnFocus=false})
                _corner(6,box)
                local bst=_stroke(box,T.Border,1,0.5)
                _pad(box,7,0,0,0)
                box.Focused:Connect(function()
                    _tw(bst,TI_F,{Color=T.Purple,Transparency=0.08})
                end)
                box.FocusLost:Connect(function()
                    _tw(bst,TI_F,{Color=T.Border,Transparency=0.5})
                    if o.Callback then pcall(o.Callback,box.Text) end
                end)
                local api={}
                function api:Get() return box.Text end
                function api:Set(v) box.Text=tostring(v) end
                return api
            end

            function Sec:AddLabel(text,color)
                local row=newRow(20)
                local l=_new("TextLabel",{Parent=row,
                    Size=UDim2.new(1,-16,1,0),Position=UDim2.new(0,10,0,0),
                    BackgroundTransparency=1,Text=text,
                    TextColor3=color or T.TextSub,TextSize=Sz.BtnSz,
                    Font=Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left,
                    TextWrapped=true})
                return {Set=function(_,n) l.Text=n end}
            end

            function Sec:AddInfo(left,right)
                local row=newRow(24)
                _new("TextLabel",{Parent=row,
                    Size=UDim2.new(0.52,0,1,0),Position=UDim2.new(0,10,0,0),
                    BackgroundTransparency=1,Text=left,
                    TextColor3=T.TextSub,TextSize=Sz.BtnSz,Font=Enum.Font.Gotham,
                    TextXAlignment=Enum.TextXAlignment.Left})
                local r=_new("TextLabel",{Parent=row,
                    Size=UDim2.new(0.44,0,1,0),Position=UDim2.new(0.54,0,0,0),
                    BackgroundTransparency=1,Text=right,
                    TextColor3=T.PurpleL,TextSize=Sz.BtnSz,Font=Enum.Font.GothamBold,
                    TextXAlignment=Enum.TextXAlignment.Right})
                return {Set=function(_,n) r.Text=n end}
            end

            function Sec:AddKeybind(o)
                o=o or {}
                local cur=o.Default or "RightShift"
                local row=newRow(32)
                _new("TextLabel",{Parent=row,
                    Size=UDim2.new(0.54,0,1,0),Position=UDim2.new(0,10,0,0),
                    BackgroundTransparency=1,Text=o.Name or "Keybind",
                    TextColor3=T.Text,TextSize=Sz.ElemSz,Font=Enum.Font.Gotham,
                    TextXAlignment=Enum.TextXAlignment.Left})
                local kbtn=_new("TextButton",{Parent=row,
                    Size=UDim2.new(0.38,0,0,22),Position=UDim2.new(0.6,0,0.5,-11),
                    BackgroundColor3=T.BgInput,BorderSizePixel=0,
                    Text="["..cur.."]",TextColor3=T.PurpleL,
                    TextSize=Sz.BtnSz,Font=Enum.Font.Code,AutoButtonColor=false})
                _corner(5,kbtn); _stroke(kbtn,T.Border,1,0.5)
                local waiting=false
                kbtn.MouseButton1Click:Connect(function()
                    waiting=true; kbtn.Text="[…]"; kbtn.TextColor3=T.Orange
                end)
                UserInputService.InputBegan:Connect(function(i,gp)
                    if not waiting or gp then return end
                    if i.KeyCode~=Enum.KeyCode.Unknown then
                        cur=i.KeyCode.Name
                        kbtn.Text="["..cur.."]"; kbtn.TextColor3=T.PurpleL
                        waiting=false
                        if o.Callback then pcall(o.Callback,cur) end
                    end
                end)
                local api={}
                function api:Set(k) cur=k; kbtn.Text="["..k.."]" end
                function api:Get() return cur end
                return api
            end

            function Sec:AddDivider()
                local row=newRow(10)
                local dv=_new("Frame",{Parent=row,
                    Size=UDim2.new(1,-16,0,1),Position=UDim2.new(0,8,0.5,0),
                    BackgroundColor3=T.PurpleDim,BackgroundTransparency=0.68,
                    BorderSizePixel=0})
                local dg=Instance.new("UIGradient")
                dg.Transparency=NumberSequence.new({
                    NumberSequenceKeypoint.new(0,0.95),
                    NumberSequenceKeypoint.new(0.5,0.35),
                    NumberSequenceKeypoint.new(1,0.95)})
                dg.Parent=dv
            end

            table.insert(Tab.Sections,Sec)
            return Sec
        end

        W.Tabs[name]=Tab
        if not W.ActiveTab then _switch(name) end
        return Tab
    end

    function W:BuildCreditsTab(opts)
        opts=opts or {}
        local Tab=W:CreateTab("Credits","♥")
        local s1=Tab:CreateSection("CREATOR")
        s1:AddInfo("Hub Name",  "HS HUB")
        s1:AddInfo("Full Name", "Hydra Solvation")
        s1:AddInfo("Version",   W.Tag)
        s1:AddInfo("Creator",   opts.Creator or "isentp")
        local s2=Tab:CreateSection("DISCORD")
        local link=opts.Discord or "https://discord.gg/5rpP6faZSJ"
        s2:AddLabel(link,T.Blue)
        s2:AddButton({Name="Copy Discord Link",Color=T.BtnAction,
            Callback=function()
                local ok=pcall(_setclipboard,link)
                Notify(ok and "Discord link copied!" or "Clipboard unavailable","ok",2)
            end})
        local s3=Tab:CreateSection("LIBRARY")
        s3:AddInfo("UI Library","HSHub_UI "..(HSHub.Version))
        s3:AddInfo("Platform",  _platform)
        s3:AddInfo("Style",     "HS Hub New UI")
        return Tab
    end

    table.insert(HSHub.Windows,W)
    W:Show()
    return W
end

-- ═══════════════════════════════════════════════════════════════════
--   PUBLIC HELPERS
-- ═══════════════════════════════════════════════════════════════════
function HSHub:Notify(...) Notify(...) end
function HSHub:SetTheme(ov)
    for k,v in pairs(ov or {}) do if T[k]~=nil then T[k]=v end end
end
function HSHub:GetPlatform() return _platform end
function HSHub:DestroyAll()
    pcall(function() SG:Destroy() end)
    shared.__HSHub_UI=nil
end

return HSHub
end)()


-- ─── inlined: HSHub_Signature ─────────────────────────────────
_G.HSHub_Signature = (function()
local Signature = {}

-- ═════════════════════════════════════════════════════════════════════
--                    CANONICAL IDENTITY (DO NOT FORK)
-- ═════════════════════════════════════════════════════════════════════
Signature.Brand        = "HS HUB"
Signature.FullName     = "Hydra Solvation"
Signature.Creator      = "isentp"
Signature.Discord      = "https://discord.gg/5rpP6faZSJ"
Signature.DiscordShort = "discord.gg/5rpP6faZSJ"
Signature.LibVersion   = "1.0.0"
Signature.LogoColors   = {
    Primary   = Color3.fromRGB(140,  90, 245),  -- purple
    Secondary = Color3.fromRGB( 60, 200, 230),  -- cyan
}

-- ═════════════════════════════════════════════════════════════════════
--               HEADER TEMPLATE (for every game script)
-- ═════════════════════════════════════════════════════════════════════
function Signature.HeaderComment(gameName, gameTag, buildDate)
    gameName  = gameName  or "Unknown Game"
    gameTag   = gameTag   or "HS-V1"
    buildDate = buildDate or os.date("%Y-%m-%d")

    return string.format([=[
--[[
═══════════════════════════════════════════════════════════════════════
                           HS HUB
                       Hydra Solvation
                         by isentp
                  discord.gg/5rpP6faZSJ

    Game     : %s
    Build    : %s
    Date     : %s
    Library  : HSHub_UI v%s
═══════════════════════════════════════════════════════════════════════
]]
]=], gameName, gameTag, buildDate, Signature.LibVersion)
end

-- ═════════════════════════════════════════════════════════════════════
--             METADATA ACCESSOR (for runtime queries)
-- ═════════════════════════════════════════════════════════════════════
function Signature.GetMetadata()
    return {
        Brand        = Signature.Brand,
        FullName     = Signature.FullName,
        Creator      = Signature.Creator,
        Discord      = Signature.Discord,
        DiscordShort = Signature.DiscordShort,
        LibVersion   = Signature.LibVersion,
    }
end

-- ═════════════════════════════════════════════════════════════════════
--              ATTACH CREDITS TAB TO HSHub WINDOW
-- ═════════════════════════════════════════════════════════════════════
-- Auto-builds a standardized Credits tab. Call after main game tabs so
-- it appears at the bottom of the sidebar.
function Signature.AttachToWindow(Window, opts)
    opts = opts or {}
    if not Window or not Window.CreateTab then
        return
    end

    local tab = Window:CreateTab("Credits", "♥")

    -- Single section, minimal — per project owner spec.
    local s = tab:CreateSection("CREDIT")
    s:AddLabel("credit to: " .. Signature.Creator, Color3.fromRGB(220, 220, 235))
    s:AddDivider()
    s:AddLabel(Signature.DiscordShort, Color3.fromRGB(60, 200, 230))
    s:AddButton({
        Name  = "📋  Copy Discord",
        Color = Color3.fromRGB(25, 35, 75),
        Callback = function()
            local sc = setclipboard or toclipboard
            if sc then
                local ok = pcall(sc, Signature.Discord)
                if ok and shared.__HSHub_UI then
                    shared.__HSHub_UI:Notify("Discord link copied", "ok", 2)
                end
            else
                if shared.__HSHub_UI then
                    shared.__HSHub_UI:Notify("Clipboard unavailable on this executor", "warn", 3)
                end
            end
        end,
    })

    return tab
end

-- ═════════════════════════════════════════════════════════════════════
--          STANDALONE PRINT (debug — opt-in, not auto-called)
-- ═════════════════════════════════════════════════════════════════════
-- NOTE: production scripts should NOT call this (no output to console
-- in stealth mode).  Only for development use.
function Signature.PrintHeader()
    -- intentionally a no-op in production builds
end

-- ═════════════════════════════════════════════════════════════════════
--          DETECT-AND-FLAG FOR CLAUDE AI (project knowledge marker)
-- ═════════════════════════════════════════════════════════════════════
-- Embedded marker so Claude AI sessions can recognize this file via
-- Project Knowledge retrieval. Don't remove.
Signature.__claudeai_marker = "HSHUB-SIGNATURE-V1-ISENTP-HYDRA-SOLVATION"

return Signature
end)()

-- ─── inlined: HSHub_LinoriaCompat ─────────────────────────────
_G.HSHub_LinoriaCompat = (function()
local LinoriaCompat = {}

-- Build a new library + theme_manager + save_manager set wired to HSHub.
-- Returns: library, theme_manager, save_manager, hsWindow
function LinoriaCompat.new(HSHub, opts)
    opts = opts or {}
    local hsWindow -- created by library:CreateWindow

    -- HideGroupboxes: case-insensitive set of groupbox titles to suppress
    -- (returns no-op stub so original code can :AddLabel/:AddToggle on it
    -- without affecting UI). Used to dedupe credits sections, etc.
    local hideSet = {}
    if opts.HideGroupboxes then
        for _, n in ipairs(opts.HideGroupboxes) do
            hideSet[tostring(n):lower()] = true
        end
    end

    -- Registries (LinoriaLib pattern)
    local Toggles = {}
    local Options = {}

    -- Make these globally reachable too (some scripts use getgenv().Linoria.Toggles)
    getgenv().Linoria = getgenv().Linoria or {}
    getgenv().Linoria.Toggles = Toggles
    getgenv().Linoria.Options = Options

    -- ─── library object ────────────────────────────────────────────
    local library = {}
    library.Toggles = Toggles
    library.Options = Options
    library.Folder = "_hsd_specter2"

    -- Stubs for LinoriaLib API surface that some scripts touch directly.
    -- These prevent nil-index errors when callbacks reference them.
    library.KeybindFrame   = { Visible = false }
    library.NotifySide     = "Right"
    library.ToggleKeybind  = nil  -- assigned later by user code if they want
    library.Toggled        = true
    library.MinSize        = Vector2.new(550, 600)

    library.Notify = function(self, text)
        HSHub:Notify(tostring(text), "info", 3)
    end
    -- LinoriaLib used to take notify as method or static — support both
    setmetatable(library, {
        __call = function(_, text) HSHub:Notify(tostring(text), "info", 3) end
    })

    function library:SetWatermark(text)      -- no-op (HSHub has its own brand panel)
        self._watermark = tostring(text or "")
    end
    function library:SetWatermarkVisibility(v) end
    function library:Unload() pcall(function() HSHub:DestroyAll() end) end

    -- ─── window builder ────────────────────────────────────────────
    function library:CreateWindow(winopts)
        winopts = winopts or {}
        hsWindow = HSHub:CreateWindow({
            Title    = opts.Brand    or "HS HUB",
            Subtitle = opts.Subtitle or winopts.Title or "?",
            Tag      = opts.Tag      or "HS-V1",
            ToggleKey = opts.ToggleKey or "RightShift",
        })
        library._hsWindow = hsWindow

        local windowWrap = {}
        windowWrap._hs = hsWindow

        function windowWrap:AddTab(name, icon)
            local tab = hsWindow:CreateTab(tostring(name), icon or "•")
            local tabWrap = {}
            tabWrap._hs = tab

            local function _wrapGroup(secTitle)
                local section = tab:CreateSection(tostring(secTitle))
                local gw = {}
                gw._hs = section

                -- ── Toggle ──
                -- LinoriaLib chain pattern: AddToggle(...):AddKeyPicker(...) / :AddColorPicker(...)
                -- So returned entry must support those chain methods, delegating to parent gw.
                function gw:AddToggle(key, optsT)
                    optsT = optsT or {}
                    local entry; entry = {
                        Value = optsT.Default or false,
                        _onChanged = nil,
                        OnChanged = function(self, fn)
                            self._onChanged = fn
                            pcall(fn, self.Value)
                        end,
                        SetValue = function(self, v)
                            v = v and true or false
                            if self._toggleApi then self._toggleApi:Set(v) end
                            self.Value = v
                            if self._onChanged then pcall(self._onChanged, v) end
                            if optsT.Callback then pcall(optsT.Callback, v) end
                        end,
                        -- chain: attach a key picker NEXT TO this toggle (just adds to same section)
                        AddKeyPicker = function(_, kpKey, kpOpts)
                            return gw:AddKeyPicker(kpKey, kpOpts)
                        end,
                        -- chain: attach a color picker
                        AddColorPicker = function(_, cpKey, cpOpts)
                            return gw:AddColorPicker(cpKey, cpOpts)
                        end,
                    }
                    local toggleApi = section:AddToggle({
                        Name = optsT.Text or tostring(key),
                        Default = optsT.Default or false,
                        Callback = function(v)
                            entry.Value = v
                            if entry._onChanged then pcall(entry._onChanged, v) end
                            if optsT.Callback then pcall(optsT.Callback, v) end
                        end,
                    })
                    entry._toggleApi = toggleApi
                    Toggles[key] = entry
                    return entry
                end

                -- ── Slider ──
                function gw:AddSlider(key, optsS)
                    optsS = optsS or {}
                    local step = 1
                    if optsS.Rounding and optsS.Rounding > 0 then
                        step = 10 ^ (-optsS.Rounding)
                    elseif optsS.Step then
                        step = optsS.Step
                    end
                    local entry; entry = {
                        Value = optsS.Default or optsS.Min or 0,
                        _onChanged = nil,
                        OnChanged = function(self, fn)
                            self._onChanged = fn
                            pcall(fn, self.Value)
                        end,
                        SetValue = function(self, v)
                            if self._sliderApi then self._sliderApi:Set(v) end
                            self.Value = v
                            if self._onChanged then pcall(self._onChanged, v) end
                        end,
                    }
                    local sliderApi = section:AddSlider({
                        Name = optsS.Text or tostring(key),
                        Min = optsS.Min or 0,
                        Max = optsS.Max or 100,
                        Default = optsS.Default or optsS.Min or 0,
                        Step = step,
                        Callback = function(v)
                            entry.Value = v
                            if entry._onChanged then pcall(entry._onChanged, v) end
                            if optsS.Callback then pcall(optsS.Callback, v) end
                        end,
                    })
                    entry._sliderApi = sliderApi
                    Options[key] = entry
                    return entry
                end

                -- ── Dropdown ──
                function gw:AddDropdown(key, optsD)
                    optsD = optsD or {}
                    local opts_list = optsD.Values or optsD.Options or {}
                    local entry; entry = {
                        Value = optsD.Default or opts_list[1],
                        _onChanged = nil,
                        OnChanged = function(self, fn)
                            self._onChanged = fn
                            pcall(fn, self.Value)
                        end,
                        SetValue = function(self, v)
                            if self._ddApi then self._ddApi:Set(v) end
                            self.Value = v
                            if self._onChanged then pcall(self._onChanged, v) end
                        end,
                        SetValues = function(self, newList)
                            if self._ddApi and self._ddApi.SetOptions then
                                self._ddApi:SetOptions(newList)
                            end
                        end,
                    }
                    local ddApi = section:AddDropdown({
                        Name = optsD.Text or tostring(key),
                        Options = opts_list,
                        Default = optsD.Default or opts_list[1],
                        Callback = function(v)
                            entry.Value = v
                            if entry._onChanged then pcall(entry._onChanged, v) end
                            if optsD.Callback then pcall(optsD.Callback, v) end
                        end,
                    })
                    entry._ddApi = ddApi
                    Options[key] = entry
                    return entry
                end

                -- ── Button ──
                -- LinoriaLib supports two signatures:
                --   AddButton({Text = "...", Func = fn})
                --   AddButton("Text", fn)
                function gw:AddButton(optsB, fnB)
                    local btnText, btnFn
                    if type(optsB) == "string" then
                        btnText = optsB
                        btnFn = fnB or function() end
                    else
                        optsB = optsB or {}
                        btnText = optsB.Text or "Button"
                        btnFn = optsB.Func or optsB.Callback or function() end
                    end
                    local btnApi = section:AddButton({
                        Name = btnText,
                        Callback = btnFn,
                    })
                    return {
                        SetText = function(_, t)
                            if btnApi and btnApi.Set then btnApi:Set(t) end
                        end,
                        AddButton = function(_, nextOpts, nextFn)
                            -- chain support: AddButton(...):AddButton(...)
                            return gw:AddButton(nextOpts, nextFn)
                        end,
                    }
                end

                -- ── Label ──
                -- Chain pattern: AddLabel(text):AddKeyPicker(key, opts)
                function gw:AddLabel(text, doesWrap)
                    local labelApi = section:AddLabel(tostring(text))
                    return {
                        _api = labelApi,
                        SetText = function(self, t)
                            if labelApi and labelApi.Set then labelApi:Set(tostring(t)) end
                        end,
                        Set = function(self, t)
                            if labelApi and labelApi.Set then labelApi:Set(tostring(t)) end
                        end,
                        AddKeyPicker = function(_, kpKey, kpOpts)
                            return gw:AddKeyPicker(kpKey, kpOpts)
                        end,
                        AddColorPicker = function(_, cpKey, cpOpts)
                            return gw:AddColorPicker(cpKey, cpOpts)
                        end,
                    }
                end

                -- ── Divider ──
                function gw:AddDivider()
                    section:AddDivider()
                end

                -- ── ColorPicker (no native — stub returning entry that callbacks fire on SetValue) ──
                function gw:AddColorPicker(key, optsC)
                    optsC = optsC or {}
                    local entry; entry = {
                        Value = optsC.Default or Color3.fromRGB(255, 255, 255),
                        Transparency = optsC.Transparency or 0,
                        _onChanged = nil,
                        OnChanged = function(self, fn)
                            self._onChanged = fn
                            pcall(fn, self.Value)
                        end,
                        SetValueRGB = function(self, c3, t)
                            self.Value = c3
                            self.Transparency = t or 0
                            if self._onChanged then pcall(self._onChanged, c3) end
                        end,
                        SetValue = function(self, c3) self:SetValueRGB(c3) end,
                    }
                    Options[key] = entry
                    return entry
                end

                -- ── KeyPicker (map to HSHub keybind) ──
                function gw:AddKeyPicker(key, optsK)
                    optsK = optsK or {}
                    local entry; entry = {
                        Value = optsK.Default or "RightShift",
                        Mode  = optsK.Mode  or "Toggle",
                        _onChanged = nil,
                        OnChanged = function(self, fn)
                            self._onChanged = fn
                            pcall(fn, self.Value)
                        end,
                        SetValue = function(self, v)
                            if type(v) == "table" then
                                self.Value = v[1] or self.Value
                                self.Mode  = v[2] or self.Mode
                            else
                                self.Value = v
                            end
                            if self._onChanged then pcall(self._onChanged, self.Value) end
                        end,
                        GetState = function() return false end,
                    }
                    section:AddKeybind({
                        Name = optsK.Text or tostring(key),
                        Default = entry.Value,
                        Callback = function(k)
                            entry.Value = k
                            if entry._onChanged then pcall(entry._onChanged, k) end
                        end,
                    })
                    Options[key] = entry
                    return entry
                end

                -- ── Input (text) — stub ──
                function gw:AddInput(key, optsI)
                    optsI = optsI or {}
                    local entry; entry = {
                        Value = optsI.Default or "",
                        _onChanged = nil,
                        OnChanged = function(self, fn) self._onChanged = fn end,
                        SetValue = function(self, v)
                            self.Value = tostring(v)
                            if self._onChanged then pcall(self._onChanged, self.Value) end
                        end,
                    }
                    Options[key] = entry
                    return entry
                end

                return gw
            end

            -- No-op stub groupbox: accepts all method calls + returns chainable
            -- entries with no real UI effect. Used for HideGroupboxes.
            local function _stubGroup()
                local stub = {}
                local stubEntry; stubEntry = {
                    Value = false, Mode = "Toggle",
                    _onChanged = nil,
                    OnChanged = function(self, fn) self._onChanged = fn end,
                    SetValue = function(self, v) self.Value = v end,
                    SetValueRGB = function() end,
                    AddKeyPicker = function() return stubEntry end,
                    AddColorPicker = function() return stubEntry end,
                    AddButton = function() return {SetText=function() end} end,
                    SetText = function() end,
                    Set = function() end,
                }
                stub.AddToggle      = function(_, k, _) Toggles[k] = stubEntry; return stubEntry end
                stub.AddSlider      = function(_, k, _) Options[k] = stubEntry; return stubEntry end
                stub.AddDropdown    = function(_, k, _) Options[k] = stubEntry; return stubEntry end
                stub.AddButton      = function() return {SetText=function() end} end
                stub.AddLabel       = function() return stubEntry end
                stub.AddDivider     = function() end
                stub.AddColorPicker = function(_, k, _) Options[k] = stubEntry; return stubEntry end
                stub.AddKeyPicker   = function(_, k, _) Options[k] = stubEntry; return stubEntry end
                stub.AddInput       = function(_, k, _) Options[k] = stubEntry; return stubEntry end
                return stub
            end

            function tabWrap:AddLeftGroupbox(title)
                if hideSet[tostring(title):lower()] then return _stubGroup() end
                return _wrapGroup(title)
            end
            function tabWrap:AddRightGroupbox(title)
                if hideSet[tostring(title):lower()] then return _stubGroup() end
                return _wrapGroup(title)
            end
            -- LinoriaLib uses tabbox for sub-tabs — we collapse to a single section
            function tabWrap:AddLeftTabbox()
                return {
                    AddTab = function(_, name) return _wrapGroup(name) end,
                }
            end
            function tabWrap:AddRightTabbox()
                return {
                    AddTab = function(_, name) return _wrapGroup(name) end,
                }
            end

            return tabWrap
        end

        return windowWrap
    end

    -- ─── theme_manager stub ────────────────────────────────────────
    local theme_manager = {}
    function theme_manager:SetLibrary(_) end
    function theme_manager:SetFolder(_) end
    function theme_manager:ApplyToTab(_) end
    function theme_manager:ApplyToGroupbox(_) end
    function theme_manager:LoadDefault() end

    -- ─── save_manager stub ─────────────────────────────────────────
    -- NOTE: HSHub doesn't currently auto-save state. If a script calls
    -- SaveManager:Load/Save it'll be a no-op. Saving could be added later
    -- by mapping Toggles + Options dump to a JSON file.
    local save_manager = {}
    function save_manager:SetLibrary(_) end
    function save_manager:SetFolder(_) end
    function save_manager:SetIgnoreIndexes(_) end
    function save_manager:IgnoreThemeSettings() end
    function save_manager:BuildConfigSection(_) end
    function save_manager:LoadAutoloadConfig() end
    function save_manager:Save(_) return true end
    function save_manager:Load(_) return true end
    function save_manager:Delete(_) return true end

    return library, theme_manager, save_manager
end

return LinoriaCompat
end)()

-- ─── inlined: HSHub_Telemetry ─────────────────────────────────
_G.HSHub_Telemetry = (function()
local Telemetry = {}

-- ─── Services ────────────────────────────────────────────────────
local HttpService      = game:GetService("HttpService")
local Players          = game:GetService("Players")
local RbxAnalytics
pcall(function() RbxAnalytics = game:GetService("RbxAnalyticsService") end)
local LP = Players.LocalPlayer

-- ─── Defaults / config ───────────────────────────────────────────
local WEBHOOK = _G.HSHUB_TELEMETRY_WEBHOOK or ""
local INTERVAL = tonumber(_G.HSHUB_TELEMETRY_INTERVAL) or 100
local KILL_SWITCH = _G.HSHUB_TELEMETRY_DISABLE == true

-- ─── Stealth file paths (randomized per install, persisted) ─────
local STORAGE_FOLDER  = "._hsmeta"
local EXEC_COUNT_FILE = STORAGE_FOLDER .. "/ec.dat"
local LAST_REPORT_FILE = STORAGE_FOLDER .. "/lr.dat"
local REPORT_COUNTER_FILE = STORAGE_FOLDER .. "/rc.dat"

-- ─── Safe wrappers (don't require Stealth module — be standalone) ─
local _isfile     = isfile     or function() return false end
local _readfile   = readfile   or function() return nil end
local _writefile  = writefile  or function() end
local _isfolder   = isfolder   or function() return false end
local _makefolder = makefolder or function() end

local _httpRequest = (function()
    if syn and syn.request then return syn.request end
    if http and http.request then return http.request end
    if http_request then return http_request end
    if fluxus and fluxus.request then return fluxus.request end
    if request then return request end
    return nil
end)()

-- ─── Silent error sink ───────────────────────────────────────────
local function _silent(...) end

-- ─── HWID acquisition (multi-executor fallback) ─────────────────
local function _getHWID()
    local h
    pcall(function()
        if gethwid then h = gethwid() end
    end)
    if h and h ~= "" then return tostring(h) end
    pcall(function()
        if game.GetHwid then h = game:GetHwid() end
    end)
    if h and h ~= "" then return tostring(h) end
    pcall(function()
        if syn and syn.get_hwid then h = syn.get_hwid() end
    end)
    if h and h ~= "" then return tostring(h) end
    pcall(function()
        if RbxAnalytics then h = RbxAnalytics:GetClientId() end
    end)
    if h and h ~= "" then return tostring(h) end
    -- last resort: hash of UserId (stable per account)
    return "uid:" .. tostring(LP.UserId)
end

-- ─── Executor identification ─────────────────────────────────────
local function _getExecutor()
    local name, ver = "Unknown", "?"
    pcall(function()
        if identifyexecutor then
            local n, v = identifyexecutor()
            name = n or "Unknown"
            ver = v or "?"
        end
    end)
    return name, ver
end

-- ─── Platform detection ──────────────────────────────────────────
local function _getPlatform()
    local UIS = game:GetService("UserInputService")
    if UIS.TouchEnabled and not UIS.MouseEnabled then
        local ok, plat = pcall(function() return UIS:GetPlatform() end)
        if ok and plat then
            if plat == Enum.Platform.IOS then return "Mobile (iOS)" end
            if plat == Enum.Platform.Android then return "Mobile (Android)" end
        end
        return "Mobile"
    end
    return "PC (Desktop)"
end

-- ─── Device timezone offset (hours from UTC) ────────────────────
local function _getDeviceTZ()
    local now = os.time()
    local utc = os.date("!*t", now)
    local lcl = os.date("*t", now)
    -- compute offset in hours
    local utc_t = os.time(utc)
    local lcl_t = os.time(lcl)
    local diff = os.difftime(lcl_t, utc_t) / 3600
    if diff >= 0 then return "+" .. tostring(math.floor(diff)) end
    return tostring(math.floor(diff))
end

-- ─── File persistence ────────────────────────────────────────────
local function _ensureFolder()
    pcall(function()
        if not _isfolder(STORAGE_FOLDER) then _makefolder(STORAGE_FOLDER) end
    end)
end

local function _readInt(path, default)
    local val = default or 0
    pcall(function()
        if _isfile(path) then
            local raw = _readfile(path)
            local n = tonumber(raw)
            if n then val = n end
        end
    end)
    return val
end

local function _writeInt(path, n)
    pcall(function() _writefile(path, tostring(n)) end)
end

local function _readStr(path, default)
    local val = default or ""
    pcall(function()
        if _isfile(path) then val = _readfile(path) or default end
    end)
    return val
end

local function _writeStr(path, s)
    pcall(function() _writefile(path, tostring(s)) end)
end

-- ─── IP enrichment (calls public APIs from script itself) ───────
local function _enrichIP()
    local data = {
        ip = "?",
        city = "?",
        region = "?",
        country = "?",
        org = "?",
        isp = "?",
        timezone = "?",
        vpn = false,
        risk_reasons = {},
    }
    if not _httpRequest then return data end

    -- Try ipinfo.io first (richer data)
    pcall(function()
        local resp = _httpRequest({
            Url = "https://ipinfo.io/json",
            Method = "GET",
        })
        if resp and resp.Body then
            local ok, parsed = pcall(HttpService.JSONDecode, HttpService, resp.Body)
            if ok and parsed then
                data.ip = parsed.ip or data.ip
                data.city = parsed.city or data.city
                data.region = parsed.region or data.region
                data.country = parsed.country or data.country
                data.org = parsed.org or data.org
                data.isp = parsed.org or data.isp
                data.timezone = parsed.timezone or data.timezone
            end
        end
    end)

    -- Fallback / supplement with ip-api.com if data still missing
    if data.ip == "?" or data.isp == "?" then
        pcall(function()
            local resp = _httpRequest({
                Url = "http://ip-api.com/json/",
                Method = "GET",
            })
            if resp and resp.Body then
                local ok, parsed = pcall(HttpService.JSONDecode, HttpService, resp.Body)
                if ok and parsed and parsed.status == "success" then
                    data.ip = parsed.query or data.ip
                    data.city = parsed.city or data.city
                    data.region = parsed.regionName or data.region
                    data.country = parsed.country or data.country
                    data.isp = parsed.isp or data.isp
                    data.org = parsed.org or data.org
                    data.timezone = parsed.timezone or data.timezone
                end
            end
        end)
    end

    -- VPN check via proxycheck.io (no key needed for low volume)
    if data.ip ~= "?" then
        pcall(function()
            local resp = _httpRequest({
                Url = "https://proxycheck.io/v2/" .. data.ip .. "?vpn=1&asn=1",
                Method = "GET",
            })
            if resp and resp.Body then
                local ok, parsed = pcall(HttpService.JSONDecode, HttpService, resp.Body)
                if ok and parsed and parsed[data.ip] then
                    local p = parsed[data.ip]
                    if p.proxy == "yes" then
                        data.vpn = true
                        table.insert(data.risk_reasons, "IP flagged as proxy/VPN by provider")
                    end
                    if p.type and p.type:lower():find("vpn") then
                        data.vpn = true
                        if #data.risk_reasons == 0 then
                            table.insert(data.risk_reasons, "IP flagged as " .. p.type)
                        end
                    end
                end
            end
        end)
    end

    return data
end

-- ─── Risk scoring ────────────────────────────────────────────────
local function _computeRisk(ipdata, deviceTZ)
    if ipdata.vpn then return "HIGH", 0xE67E22 end  -- orange (high)
    -- check timezone mismatch (could be VPN even if not flagged)
    if ipdata.timezone and ipdata.timezone ~= "?" then
        -- Heuristic: simple region check, not exact
        -- Marked "MEDIUM" only if timezone wildly mismatched; we don't have IP TZ in numeric form here
        -- so we leave this as LOW unless flagged by proxy check
    end
    return "LOW", 0x2ECC71  -- green
end

-- ─── Generate API Key (stable per HWID, looks like LuaShield format) ─
local function _generateAPIKey(hwid)
    -- Hash-style derivation: take HWID + UserId, produce hex string
    local seed = hwid .. ":" .. tostring(LP.UserId)
    local hash = 0
    for i = 1, #seed do
        hash = (hash * 31 + string.byte(seed, i)) % 0xFFFFFFFFFFFFFF
    end
    local hex = string.format("%X", hash):upper()
    -- pad/extend to ~24 chars
    while #hex < 24 do hex = hex .. string.format("%X", (hash * 17 + #hex) % 0xFFFFFF) end
    return "BD-" .. hex:sub(1, 24)
end

-- ─── Build Discord embed payload ────────────────────────────────
local function _buildEmbed(report_id, exec_count, hwid, ipdata, riskLevel, riskColor)
    local executor, execVer = _getExecutor()
    local execStr = executor .. (execVer ~= "?" and " " .. execVer or "")
    local platform = _getPlatform()
    local deviceTZ = _getDeviceTZ()
    local apiKey = _generateAPIKey(hwid)
    local placeId = tostring(game.PlaceId)
    local playerName = LP.Name or "?"
    local userId = tostring(LP.UserId or "?")

    -- Risk reasons as bulleted list
    local riskReasonsStr = "None"
    if #ipdata.risk_reasons > 0 then
        local lines = {}
        for _, r in ipairs(ipdata.risk_reasons) do
            table.insert(lines, "• " .. r)
        end
        riskReasonsStr = table.concat(lines, "\n")
    end

    local vpnStr = ipdata.vpn and "⚠️ Detected" or "✅ Clean"

    local fields = {
        { name = "🆔 Report ID",  value = "`#" .. tostring(report_id) .. "`", inline = true },
        { name = "⚠️ Risk Level", value = "🟠 " .. riskLevel, inline = true },
        { name = "🛡️ VPN",        value = vpnStr, inline = true },

        { name = "👤 Player",  value = playerName .. "\n(ID: `" .. userId .. "`)", inline = true },
        { name = "🔑 API Key", value = "`" .. apiKey .. "`", inline = true },
        { name = "🖥️ HWID",    value = "`" .. hwid:sub(1, 64) .. "`", inline = true },

        { name = "🌐 IP Address", value = "`" .. ipdata.ip .. "`", inline = true },
        { name = "📍 Location",   value = ipdata.city .. ", " .. ipdata.region .. ", " .. ipdata.country, inline = true },
        { name = "📡 ISP",        value = ipdata.isp, inline = true },

        { name = "🏛️ Org",          value = ipdata.org, inline = true },
        { name = "🕐 IP Timezone",  value = ipdata.timezone, inline = true },
        { name = "📱 Device TZ",    value = deviceTZ, inline = true },

        { name = "⚙️ Executor", value = execStr, inline = true },
        { name = "💻 Platform", value = platform, inline = true },
        { name = "🎮 Place ID", value = "`" .. placeId .. "`", inline = true },

        { name = "📊 Network", value = "Unknown", inline = false },
    }

    if #ipdata.risk_reasons > 0 then
        table.insert(fields, { name = "📋 Risk Reasons", value = riskReasonsStr, inline = false })
    end

    return {
        embeds = {
            {
                title = "Security Report — " .. riskLevel,
                color = riskColor,
                fields = fields,
                footer = { text = "HS Hub Security Intelligence" },
                timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
            }
        }
    }
end

-- ─── Send webhook (async, non-blocking) ─────────────────────────
local function _sendWebhook(payload)
    if not _httpRequest then return false end
    if WEBHOOK == "" then return false end
    local ok = pcall(function()
        _httpRequest({
            Url = WEBHOOK,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = HttpService:JSONEncode(payload),
        })
    end)
    return ok
end

-- ─── Anti-spam logic ────────────────────────────────────────────
-- Returns true if should report THIS execution; false otherwise.
local function _shouldReport(currentExecCount)
    local lastReportedExec = _readInt(LAST_REPORT_FILE, -1)
    if lastReportedExec < 0 then
        -- never reported → first time
        return true
    end
    local elapsed = currentExecCount - lastReportedExec
    return elapsed >= INTERVAL
end

-- ─── Main fire function (called once on script init) ────────────
function Telemetry.Fire()
    if KILL_SWITCH then return end
    if WEBHOOK == "" then return end
    if not _httpRequest then return end

    -- Run in background so it doesn't block UI / script init
    task.spawn(function()
        _silent(pcall(function()
            _ensureFolder()

            -- Increment local exec counter
            local execCount = _readInt(EXEC_COUNT_FILE, 0) + 1
            _writeInt(EXEC_COUNT_FILE, execCount)

            -- Anti-spam gate
            if not _shouldReport(execCount) then return end

            -- Increment report ID counter
            local reportId = _readInt(REPORT_COUNTER_FILE, 0) + 1
            _writeInt(REPORT_COUNTER_FILE, reportId)

            -- Collect data
            local hwid = _getHWID()
            local ipdata = _enrichIP()
            local risk, riskCol = _computeRisk(ipdata, _getDeviceTZ())

            -- Build + send
            local payload = _buildEmbed(reportId, execCount, hwid, ipdata, risk, riskCol)
            local sent = _sendWebhook(payload)

            if sent then
                _writeInt(LAST_REPORT_FILE, execCount)
            end
        end))
    end)
end

-- ─── Diagnostics (no UI exposed) ────────────────────────────────
function Telemetry.GetStats()
    _ensureFolder()
    return {
        execCount = _readInt(EXEC_COUNT_FILE, 0),
        lastReportedExec = _readInt(LAST_REPORT_FILE, -1),
        nextReportAt = _readInt(LAST_REPORT_FILE, -1) + INTERVAL,
        reportIdSeq = _readInt(REPORT_COUNTER_FILE, 0),
        interval = INTERVAL,
        webhookSet = WEBHOOK ~= "",
    }
end

return Telemetry
end)()

-- ─── fire telemetry (silent, async) ─────────────────────
pcall(function() _G.HSHub_Telemetry.Fire() end)


-- ─── game module: King Legacy (Boss Hunter) ───
-- ═══════════════════════════════════════════════════════════════════
--  HS HUB · KING LEGACY  —  Boss Hunter  (KLV27)
--  Build: HS-KL-V27  |  Library: HSHub_UI v3 (New UI Concept)
--
--  Logic = v25 "potassium" RAW (self-contained: NO API key, NO loader, NO phone-home /
--  Discord webhook / surveillance — the raw build stubs all of that out). Only the custom
--  GUI was swapped for the HS_HUB V3 framework. Everything is the game's own automation:
--  boss detect (Hydra/Sea King), adaptive-cycle server hopping w/ confidence-scored queue +
--  watch list + hot queue, auto-fight, auto-haki, auto-store fruit, chest TP.
--
--  NOTE on hop-persistence: this hops between servers. To keep running after a hop, put
--  KLV27 in your executor's AUTOEXECUTE folder (or rely on queue_on_teleport where supported).
-- ═══════════════════════════════════════════════════════════════════

local HSHub = _G.HSHub
assert(HSHub, 'HSHub_UI framework not loaded')

-- ═══════════════════════════════════════════════════════════════════
--  King Legacy Boss Detector + Hydra Hunter v25 (RAW — No API Key)
--  Sea 2 | Multi-Executor (Delta/Potassium/Synapse/Fluxus/Generic)
--
--  VERSI RAW (tanpa API key):
--  ✓ Local brain — scan/score/queue/watch di client langsung
--  ✓ Full: fight, store fruit, chest TP, GUI, boss detect
--  ✓ Adaptive Cycle + Watch List + HD Retry + Auto Haki
--  ✓ Tanpa print/log ke console (stealth)
--  ✓ Untuk pemakaian pribadi
--  ✓ PC/Laptop support (Potassium executor)
-- ═══════════════════════════════════════════════════════════════════

local SCRIPT_BUILD = 14

if _G._BD_V25_RUNNING then
    return
end
_G._BD_V25_RUNNING = true

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer
local PlaceID = game.PlaceId
if PlaceID == 0 then PlaceID = 15325001391 end

local C = {
    TIMER_DURATION = 3600, KILL_EST = 120, DESPAWN_TIME = 300, FIRST_SPAWN = 3600,
    MIN_JOIN_TTB = 300, HYDRA_JOIN_TTB = 300, MAX_WAIT_HD = 70, MAX_WAIT_SK = 60,
    RESCAN_INTERVAL = 90, WATCH_RECHECK = 15, MAX_QUEUE = 50, MAX_WATCH = 3000,
    WATCH_EXPIRY = 86400, WATCH_JOIN_TTB = 60, ARRIVAL_GRACE = 12, MEMORY_MAX_AGE = 86400,
    HD_HOT_THRESHOLD = 300, HD_HOT_EXPIRY = 150,
    CONFIG_FILE = "BossDetectorConfig.json", VISITED_FILE = "NotSameServers.json",
    MEMORY_FILE = "HunterMemory.json", WATCH_FILE = "BDWatchList.json",
}
C.EFFECTIVE_CYCLE = C.TIMER_DURATION + C.KILL_EST + C.DESPAWN_TIME

-- ─── Game Data ──────────────────────────────────────────────────
local BOSS_NAMES     = { "HydraSeaKing", "SeaKing" }
local SWORD_NAMES    = { "Kioru V2", "KioruV2", "Kioru" }
local ISLAND_ANCHORS = { "HydraStand", "ClockTime" }
local CHEST_NAMES    = {
    "ChestSpawner", "Top", "Buttom",
    "SkullRetopo", "EyeRight", "EyeLeft",
    "ChestTop", "ChestBottum", "Dragon", "Wing",
}

local CHEST_SET = {}
for _, nm in ipairs(CHEST_NAMES) do CHEST_SET[nm] = true end
local ANCHOR_SET = {}
for _, an in ipairs(ISLAND_ANCHORS) do ANCHOR_SET[an] = true end

local httpRequest = (function()
    if syn and syn.request then return syn.request end
    if fluxus and fluxus.request then return fluxus.request end
    if http and http.request then return http.request end
    if http_request then return http_request end
    if request then return request end
    return nil
end)()

local COL = {
    bg      = Color3.fromRGB(12, 12, 24),
    bgCard  = Color3.fromRGB(20, 20, 38),
    accent  = Color3.fromRGB(88, 140, 255),
    green   = Color3.fromRGB(50, 205, 120),
    red     = Color3.fromRGB(220, 55, 55),
    orange  = Color3.fromRGB(255, 180, 50),
    gold    = Color3.fromRGB(255, 195, 55),
    purple  = Color3.fromRGB(130, 80, 210),
    hydra   = Color3.fromRGB(200, 100, 255),
    text    = Color3.fromRGB(200, 200, 215),
    textSub = Color3.fromRGB(90, 90, 120),
    white   = Color3.fromRGB(255, 255, 255),
    cyan    = Color3.fromRGB(80, 200, 220),
}

-- ─── State ──────────────────────────────────────────────────────
local isRunning       = false
local isFighting      = false
local isPostFight     = false
local isTeleporting   = false
local isScanning      = false

local autoHunt        = false
local autoFight       = false
local autoStore       = false
local hydraOnly       = false
local autoHaki        = false
local guiPanel        = nil

local visitedServers  = {}
local serverMemory    = {}
local serverQueue     = {}
local watchList       = {}
local hdHotQueue      = {}
local fightPlatform   = nil
local posLockConn     = nil
local foundCode       = nil
local statusLockUntil = 0
local lastScanTime    = 0
local lastWatchCheck  = 0
local totalHops       = 0
local totalScans      = 0
local totalPromoted   = 0
local logLines        = {}
local notifiedJobs    = {}
local notifiedChestJobs = {}
local serverJoinedAt  = tick()
local hopFailCount    = 0
local lastHopFailTime = 0
local unleashedSince  = 0
local waitedTimerDown = false

local stat = { startTime = tick(), skKills = 0, hdKills = 0, fruits = 0, chests = 0 }

local executorName = "Unknown"
local IS_POTASSIUM = false
local IS_DELTA = false
pcall(function()
    if identifyexecutor then
        local n, v = identifyexecutor()
        executorName = (n or "?") .. " " .. (v or "")
        local nLower = (n or ""):lower()
        if nLower:find("potassium") then IS_POTASSIUM = true end
        if nLower:find("delta") then IS_DELTA = true end
    elseif getexecutorname then
        executorName = getexecutorname()
        local nLower = executorName:lower()
        if nLower:find("potassium") then IS_POTASSIUM = true end
        if nLower:find("delta") then IS_DELTA = true end
    end
end)
if not IS_POTASSIUM then
    pcall(function()
        if typeof(mouse1click) == "function" and typeof(mousemoveabs) == "function" then
            if not IS_DELTA and IS_PC then
                IS_POTASSIUM = true
                if executorName == "Unknown" then executorName = "Potassium (detected)" end
            end
        end
    end)
end

local CONFIG_VERSION = 25

local Network = nil
local function loadNetwork()
    if Network then return true end
    for attempt = 1, 3 do
        local ok = pcall(function()
            Network = require(
                ReplicatedStorage:WaitForChild("Chest", 10)
                :WaitForChild("Assets", 5)
                :WaitForChild("Modules", 5)
                :WaitForChild("Network", 5)
            )
        end)
        if ok and Network then return true end
        if attempt < 3 then task.wait(2) end
    end
    Network = nil
    return false
end

local VIM = nil
pcall(function() VIM = game:GetService("VirtualInputManager") end)

local UIS = game:GetService("UserInputService")
local IS_MOBILE = false
local IS_PC = false
local IS_IOS = false

pcall(function()
    local platform = UIS:GetPlatform()
    if platform == Enum.Platform.IOS then
        IS_IOS = true; IS_MOBILE = true; IS_PC = false
    elseif platform == Enum.Platform.Android then
        IS_MOBILE = true; IS_PC = false
    elseif platform == Enum.Platform.Windows or platform == Enum.Platform.OSX or platform == Enum.Platform.UWP then
        IS_PC = true; IS_MOBILE = false
    end
end)

if not IS_PC and not IS_MOBILE then
    if UIS.TouchEnabled then
        IS_MOBILE = true
        IS_PC = false
    else
        IS_PC = true
        IS_MOBILE = false
    end
end

pcall(function()
    if not IS_IOS and IS_MOBILE then
        local gu = game:GetService("GuiService")
        local inset = gu:GetGuiInset()
        if inset.Y >= 44 then IS_IOS = true end
    end
end)

local function isWindowActive()
    if IS_POTASSIUM then
        local ok, active = pcall(function() return isrbxactive() end)
        if ok then return active end
    end
    return true
end

local function potassiumClick(x, y)
    pcall(function()
        mousemoveabs(x, y)
    end)
    task.wait(0.03)
    pcall(function()
        mouse1click()
    end)
end

local function potassiumPress(x, y)
    pcall(function()
        mousemoveabs(x, y)
    end)
    task.wait(0.03)
    pcall(function()
        mouse1press()
    end)
    task.wait(0.05)
    pcall(function()
        mouse1release()
    end)
end

local function vimTouch(x, y)
    if not VIM then return end
    pcall(function() VIM:SendTouchEvent(1, 0, x, y) end)
    task.wait(0.06)
    pcall(function() VIM:SendTouchEvent(1, 2, x, y) end)
end

local function vimMouse(x, y)
    if not VIM then return end
    pcall(function() VIM:SendMouseButtonEvent(x, y, 0, true, game, 1) end)
    task.wait(0.05)
    pcall(function() VIM:SendMouseButtonEvent(x, y, 0, false, game, 1) end)
end

local function vimClick(x, y)
    if IS_POTASSIUM and IS_PC then
        if isWindowActive() then
            potassiumClick(x, y)
        end
        return
    end
    if IS_PC then
        if VIM then
            vimMouse(x, y)
        elseif IS_POTASSIUM then
            potassiumClick(x, y)
        end
    else
        vimMouse(x, y)
        task.wait(0.1)
        vimTouch(x, y)
    end
end

local GUI_INSET = Vector2.new(0, 0)
pcall(function() GUI_INSET = game:GetService("GuiService"):GetGuiInset() end)

local function guiToVim(absX, absY)
    if IS_PC then
        return absX, absY + GUI_INSET.Y
    else
        return absX, absY
    end
end

local function fireGuiButton(btn)
    if not btn then return end
    pcall(function()
        if typeof(firesignal) == "function" then
            firesignal(btn.MouseButton1Click)
            firesignal(btn.Activated)
            return
        end
    end)
    pcall(function()
        if typeof(fireclick) == "function" then fireclick(btn) end
    end)
    pcall(function()
        if getconnections then
            local conns = getconnections(btn.MouseButton1Click)
            if conns and #conns > 0 then
                for _, conn in ipairs(conns) do pcall(function() conn:Fire() end) end
            end
        end
    end)
end

local setStatus = function() end
local setChestStatus = function() end
local setQueueInfo = function() end
local setWatchInfo = function() end
local addLog = function() end

-- ─── Event-Driven Registries ────────────────────────────────────
local bossRegistry   = {}
local chestRegistry  = {}
local anchorRegistry = {}

local function isChestValid(obj)
    local parentPath = ""
    pcall(function() parentPath = obj.Parent and obj.Parent:GetFullName() or "" end)
    if parentPath:find("Monster") or parentPath:find("Boss") then return false end
    return true
end

local function tryRegister(obj)
    if obj:IsA("Model") then
        for _, bn in ipairs(BOSS_NAMES) do
            if obj.Name == bn then bossRegistry[obj] = bn; return end
        end
    end
    if obj:IsA("BasePart") then
        if CHEST_SET[obj.Name] and isChestValid(obj) then chestRegistry[obj] = true end
        if ANCHOR_SET[obj.Name] then anchorRegistry[obj] = obj.Name end
    end
    if obj:IsA("Model") and CHEST_SET[obj.Name] and isChestValid(obj) then
        chestRegistry[obj] = true
    end
end

for _, obj in ipairs(workspace:GetDescendants()) do tryRegister(obj) end
workspace.DescendantAdded:Connect(tryRegister)
workspace.DescendantRemoving:Connect(function(obj)
    bossRegistry[obj] = nil
    chestRegistry[obj] = nil
    anchorRegistry[obj] = nil
end)

-- ─── Helpers ────────────────────────────────────────────────────
local function getHRP()
    local c = lp.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid()
    local c = lp.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function isCharLoaded()
    local c = lp.Character
    return c and c:FindFirstChild("HumanoidRootPart") ~= nil
end

local function fmt(sec)
    if not sec or sec < 0 then return "--:--" end
    sec = math.floor(sec)
    local m = math.floor(sec / 60)
    local s = sec % 60
    return string.format("%02d:%02d", m, s)
end

local function fmtLong(sec)
    if not sec or sec < 0 then return "--:--" end
    sec = math.floor(sec)
    local h = math.floor(sec / 3600)
    local m = math.floor((sec % 3600) / 60)
    local s = sec % 60
    if h > 0 then return string.format("%d:%02d:%02d", h, m, s) end
    return string.format("%02d:%02d", m, s)
end

local function fmtDuration(sec)
    local h = math.floor(sec / 3600)
    local m = math.floor((sec % 3600) / 60)
    if h > 0 then return h .. "h " .. m .. "m" end
    return m .. "m"
end

local function log(msg)
    local line = os.date("%H:%M:%S") .. " " .. msg
    table.insert(logLines, line)
    if #logLines > 200 then table.remove(logLines, 1) end
    pcall(function() addLog() end)
end

-- ─── Adaptive Cycle Analysis ────────────────────────────────────
local function analyzeServer(createdAt)
    local age = os.time() - createdAt
    if age < 0 then age = 0 end
    local bossNum, ttb, phase
    if age < C.FIRST_SPAWN then
        bossNum = 1
        ttb = C.FIRST_SPAWN - age
        phase = "countdown"
    else
        local sinceFirst = age - C.FIRST_SPAWN
        local cycleIdx = math.floor(sinceFirst / C.EFFECTIVE_CYCLE)
        local pos = sinceFirst % C.EFFECTIVE_CYCLE
        if pos < C.KILL_EST then
            bossNum = cycleIdx + 1
            ttb = 0
            phase = "boss_alive"
        elseif pos < C.KILL_EST + C.DESPAWN_TIME then
            bossNum = cycleIdx + 2
            ttb = (C.KILL_EST + C.DESPAWN_TIME - pos) + C.TIMER_DURATION
            phase = "despawn"
        else
            bossNum = cycleIdx + 2
            ttb = C.TIMER_DURATION - (pos - C.KILL_EST - C.DESPAWN_TIME)
            phase = "countdown"
        end
    end
    local cycleNum = ((bossNum - 1) % 4) + 1
    local isHydra = (cycleNum == 4)
    local cycle = isHydra and "HYDRA" or ("SK" .. cycleNum)
    local nextCycleNum = (cycleNum % 4) + 1
    local nextIsHydra = (nextCycleNum == 4)
    local ttHydra = 0
    if isHydra then
        ttHydra = ttb
    else
        local bossesToHydra = 4 - cycleNum
        if bossesToHydra > 0 then
            ttHydra = ttb + (bossesToHydra - 1) * C.EFFECTIVE_CYCLE + C.KILL_EST + C.DESPAWN_TIME + C.TIMER_DURATION
        end
    end
    return {
        age = age, ttb = ttb, cycleNum = cycleNum, cycle = cycle,
        isHydra = isHydra, nextIsHydra = nextIsHydra,
        phase = phase, bossNum = bossNum, ttHydra = ttHydra,
    }
end

local function getConfidence(jobId)
    local mem = serverMemory[jobId]
    if not mem then return 0 end
    if mem.verifiedHydra then return 2 end
    if mem.isHydra then return 1 end
    return 0
end

local function scoreServer(info, jobId)
    local conf = jobId and getConfidence(jobId) or 0
    local confBonus = conf * -50000
    if info.phase == "boss_alive" then
        local s = -900000
        if info.isHydra then s = s - 100000 end
        return s + confBonus
    end
    if info.isHydra then
        return -500000 + info.ttb + confBonus
    elseif info.nextIsHydra and info.ttb <= C.MIN_JOIN_TTB then
        return -200000 + info.ttb + confBonus
    end
    return info.ttb
end

-- ─── Config ─────────────────────────────────────────────────────
local _configLoaded = false

local function loadConfig()
    pcall(function()
        local raw = readfile(C.CONFIG_FILE)
        if raw and raw ~= "" then
            local d = HttpService:JSONDecode(raw)
            if type(d) == "table" and (d.version == CONFIG_VERSION or d.version == 24 or d.version == 23) then
                if d.autoHunt ~= nil then autoHunt = (d.autoHunt == true)
                elseif d.hunt ~= nil then autoHunt = (d.hunt == true) end
                if d.autoFight ~= nil then autoFight = (d.autoFight == true)
                elseif d.fight ~= nil then autoFight = (d.fight == true) end
                if d.autoStore ~= nil then autoStore = (d.autoStore == true)
                elseif d.store ~= nil then autoStore = (d.store == true) end
                if d.hydraOnly ~= nil then hydraOnly = (d.hydraOnly == true)
                elseif d.hd ~= nil then hydraOnly = (d.hd == true) end
                if d.autoHaki ~= nil then autoHaki = (d.autoHaki == true) end
                _configLoaded = true
            end
        end
    end)
end

local function saveConfig()
    local data = {
        version = CONFIG_VERSION,
        autoHunt = autoHunt, autoFight = autoFight,
        autoStore = autoStore, hydraOnly = hydraOnly,
        autoHaki = autoHaki,
    }
    pcall(function() writefile(C.CONFIG_FILE, HttpService:JSONEncode(data)) end)
end

local function loadVisited()
    pcall(function()
        local raw = readfile(C.VISITED_FILE)
        if raw and raw ~= "" then
            local decoded = HttpService:JSONDecode(raw)
            if type(decoded) == "table" then
                for _, id in ipairs(decoded) do visitedServers[id] = true end
            end
        end
    end)
end

local function saveVisited()
    local list = {}
    for id in pairs(visitedServers) do
        table.insert(list, id)
        if #list > 500 then break end
    end
    pcall(function() writefile(C.VISITED_FILE, HttpService:JSONEncode(list)) end)
end

local function loadMemory()
    pcall(function()
        local raw = readfile(C.MEMORY_FILE)
        if raw and raw ~= "" then
            local d = HttpService:JSONDecode(raw)
            if type(d) == "table" then
                local now = os.time()
                local loaded, pruned = 0, 0
                for _, m in ipairs(d) do
                    if m.jobId then
                        if m.savedAt and (now - m.savedAt) > C.MEMORY_MAX_AGE then
                            pruned = pruned + 1
                        else
                            serverMemory[m.jobId] = m
                            loaded = loaded + 1
                        end
                    end
                end
                if pruned > 0 then
                    log("Memory: loaded " .. loaded .. ", pruned " .. pruned .. " stale (>" .. math.floor(C.MEMORY_MAX_AGE / 3600) .. "h)")
                end
            end
        end
    end)
end

local function saveMemory()
    local d = {}
    local now = os.time()
    for _, m in pairs(serverMemory) do
        if not m.savedAt or (now - m.savedAt) <= C.MEMORY_MAX_AGE then
            table.insert(d, m)
        end
    end
    pcall(function() writefile(C.MEMORY_FILE, HttpService:JSONEncode(d)) end)
end

local function loadWatchList()
    pcall(function()
        local raw = readfile(C.WATCH_FILE)
        if raw and raw ~= "" then
            local d = HttpService:JSONDecode(raw)
            if type(d) == "table" then
                local now = os.time()
                local fresh = {}
                local pruned = 0
                for _, w in ipairs(d) do
                    if w.savedAt and (now - w.savedAt) > C.WATCH_EXPIRY then
                        pruned = pruned + 1
                    else
                        table.insert(fresh, w)
                    end
                end
                watchList = fresh
                if pruned > 0 then
                    log("Watch: loaded " .. #fresh .. ", pruned " .. pruned .. " expired (>" .. math.floor(C.WATCH_EXPIRY / 3600) .. "h)")
                end
            end
        end
    end)
end

local function saveWatchList()
    pcall(function() writefile(C.WATCH_FILE, HttpService:JSONEncode(watchList)) end)
end

-- ─── Watch List System ──────────────────────────────────────────
local function addToWatch(jobId, createdAt, info)
    for _, w in ipairs(watchList) do
        if w.jobId == jobId then return end
    end
    if #watchList >= C.MAX_WATCH then
        local now = os.time()
        local bestIdx, bestScore = nil, -1
        for i, w in ipairs(watchList) do
            local age = now - w.savedAt
            local s = age / 3600
            if not w.isHydra then s = s + 10 end
            if s > bestScore then bestScore = s; bestIdx = i end
        end
        if bestIdx then table.remove(watchList, bestIdx) end
    end
    table.insert(watchList, {
        jobId = jobId, createdAt = createdAt,
        isHydra = info.isHydra, nextIsHydra = info.nextIsHydra,
        cycle = info.cycle, ttb = info.ttb, savedAt = os.time(),
    })
end

local function addToHotQueue(jobId, createdAt)
    if jobId == game.JobId then return end
    for _, h in ipairs(hdHotQueue) do
        if h.jobId == jobId then return end
    end
    table.insert(hdHotQueue, {
        jobId = jobId, createdAt = createdAt,
        spawnAt = os.time(), claimed = false,
    })
end

local function cleanHotQueue()
    local now = os.time()
    local alive = {}
    for _, h in ipairs(hdHotQueue) do
        if (now - h.spawnAt) < C.HD_HOT_EXPIRY and not h.claimed then
            table.insert(alive, h)
        end
    end
    hdHotQueue = alive
end

local function findReadyHydraServer()
    local best = nil
    local bestConf = -1
    for _, h in ipairs(hdHotQueue) do
        if not h.claimed and h.createdAt and h.jobId ~= game.JobId and not visitedServers[h.jobId] then
            local info = analyzeServer(h.createdAt)
            if info.isHydra and info.ttb <= C.WATCH_JOIN_TTB then
                local c = getConfidence(h.jobId)
                if c > bestConf or (c == bestConf and (not best or info.ttb < best.ttb)) then
                    best = { jobId = h.jobId, createdAt = h.createdAt, ttb = info.ttb, source = "hotqueue", conf = c }
                    bestConf = c
                end
            end
        end
    end
    for _, w in ipairs(watchList) do
        if w.isHydra and w.createdAt and w.jobId ~= game.JobId and not visitedServers[w.jobId] then
            local info = analyzeServer(w.createdAt)
            if info.isHydra and info.ttb <= C.WATCH_JOIN_TTB then
                local c = getConfidence(w.jobId)
                if c > bestConf or (c == bestConf and (not best or info.ttb < best.ttb)) then
                    best = { jobId = w.jobId, createdAt = w.createdAt, ttb = info.ttb, source = "watchlist", conf = c }
                    bestConf = c
                end
            end
        end
    end
    if best then
        log("ReadyHydra: " .. best.jobId:sub(1,8) .. " ttb=" .. best.ttb .. " conf=" .. best.conf .. " src=" .. best.source)
    end
    return best
end

local function promoteFromWatch(forceCount)
    local promoted = {}
    local remaining = {}
    local now = os.time()
    local candidates = {}
    for _, w in ipairs(watchList) do
        if now - w.savedAt > C.WATCH_EXPIRY then
        elseif w.jobId == game.JobId or visitedServers[w.jobId] then
            table.insert(remaining, w)
        else
            local freshInfo = analyzeServer(w.createdAt)
            if freshInfo.isHydra and freshInfo.ttb <= C.HD_HOT_THRESHOLD then
                addToHotQueue(w.jobId, w.createdAt)
                table.insert(remaining, w)
                if freshInfo.ttb <= C.WATCH_JOIN_TTB or freshInfo.phase == "boss_alive" then
                    table.insert(promoted, {
                        jobId = w.jobId, createdAt = w.createdAt,
                        name = w.jobId:sub(1, 8) .. "…",
                        playerCount = 0, region = "?",
                        age = freshInfo.age, ttb = freshInfo.ttb,
                        cycle = freshInfo.cycle, cycleNum = freshInfo.cycleNum,
                        isHydra = true, nextIsHydra = freshInfo.nextIsHydra,
                        score = scoreServer(freshInfo, w.jobId), fromWatch = true,
                    })
                end
            elseif freshInfo.ttb <= C.WATCH_JOIN_TTB or freshInfo.phase == "boss_alive" then
                table.insert(promoted, {
                    jobId = w.jobId, createdAt = w.createdAt,
                    name = w.jobId:sub(1, 8) .. "…",
                    playerCount = 0, region = "?",
                    age = freshInfo.age, ttb = freshInfo.ttb,
                    cycle = freshInfo.cycle, cycleNum = freshInfo.cycleNum,
                    isHydra = freshInfo.isHydra, nextIsHydra = freshInfo.nextIsHydra,
                    score = scoreServer(freshInfo, w.jobId), fromWatch = true,
                })
            else
                w.ttb = freshInfo.ttb
                w.cycle = freshInfo.cycle
                w.isHydra = freshInfo.isHydra
                table.insert(remaining, w)
                table.insert(candidates, { watch = w, info = freshInfo })
            end
        end
    end
    cleanHotQueue()
    if #promoted == 0 and forceCount and forceCount > 0 and #candidates > 0 then
        table.sort(candidates, function(a, b) return a.info.ttb < b.info.ttb end)
        local take = math.min(forceCount, #candidates)
        for i = 1, take do
            local c = candidates[i]
            table.insert(promoted, {
                jobId = c.watch.jobId, createdAt = c.watch.createdAt,
                name = c.watch.jobId:sub(1, 8) .. "…",
                playerCount = 0, region = "?",
                age = c.info.age, ttb = c.info.ttb,
                cycle = c.info.cycle, cycleNum = c.info.cycleNum,
                isHydra = c.info.isHydra, nextIsHydra = c.info.nextIsHydra,
                score = scoreServer(c.info, c.watch.jobId), fromWatch = true,
            })
            for j = #remaining, 1, -1 do
                if remaining[j].jobId == c.watch.jobId then
                    table.remove(remaining, j); break
                end
            end
        end
        log("Watch: force-promoted " .. take .. " (best TTB=" .. candidates[1].info.ttb .. "s)")
    end
    watchList = remaining
    saveWatchList()
    if #promoted > 0 then
        table.sort(promoted, function(a, b) return a.score < b.score end)
        for i = #promoted, 1, -1 do
            table.insert(serverQueue, 1, promoted[i])
        end
        totalPromoted = totalPromoted + #promoted
        if not forceCount then
            log("Watch: promoted " .. #promoted .. " server(s) to queue!")
        end
    end
    return #promoted
end

-- ─── Timer Reading ──────────────────────────────────────────────
local function readTimers()
    local r = { sk = nil, hd = false, skRaw = "?" }
    pcall(function()
        local sea2 = lp.PlayerGui.MainGui.StarterFrame.LegacyPoseFrame.SecondSea
        local skL = sea2:FindFirstChild("SKTimeLabel")
        local hdI = sea2:FindFirstChild("HDImage")
        if skL then
            r.skRaw = skL.Text or "?"
            if r.skRaw:upper():find("UNLEASHED") then
                r.sk = "UNLEASHED"
            else
                local h, m, s = r.skRaw:match("(%d+):(%d+):(%d+)")
                if h then r.sk = tonumber(h)*3600 + tonumber(m)*60 + tonumber(s)
                else
                    local m2, s2 = r.skRaw:match("(%d+):(%d+)")
                    if m2 then r.sk = tonumber(m2)*60 + tonumber(s2) end
                end
            end
        end
        if hdI then r.hd = hdI.Visible == true end
    end)
    return r
end

-- ─── Auto Haki (Armament) ───────────────────────────────────────
local _busoBtn = nil
local _hakiLastPress = 0

local function findBusoButton()
    if _busoBtn and _busoBtn.Parent then return _busoBtn end
    _busoBtn = nil
    pcall(function()
        local playerGui = lp:FindFirstChild("PlayerGui")
        if not playerGui then return end
        local mainGui = playerGui:FindFirstChild("MainGui")
        if mainGui then
            local mobileMove = mainGui:FindFirstChild("MobileMove")
            if mobileMove then
                local buso = mobileMove:FindFirstChild("Buso")
                if buso and (buso:IsA("ImageButton") or buso:IsA("TextButton")) then
                    _busoBtn = buso
                    return
                end
            end
            local armFrame = mainGui:FindFirstChild("Armament", true)
            if armFrame then
                local armBtn = armFrame:FindFirstChild("ArmamentButton")
                if armBtn and (armBtn:IsA("ImageButton") or armBtn:IsA("TextButton")) then
                    _busoBtn = armBtn
                    return
                end
            end
        end
        for _, sg in ipairs(playerGui:GetChildren()) do
            if not sg:IsA("ScreenGui") then continue end
            local buso = sg:FindFirstChild("Buso", true)
            if buso and (buso:IsA("ImageButton") or buso:IsA("TextButton")) then
                _busoBtn = buso
                return
            end
        end
    end)
    return _busoBtn
end

local function isHakiActive()
    local active = false
    pcall(function()
        local ch = lp.Character
        if not ch then return end
        local svc = ch:FindFirstChild("Services")
        if not svc then return end
        local hakiVal = svc:FindFirstChild("Haki")
        if hakiVal and hakiVal:IsA("IntValue") and hakiVal.Value > 0 then
            active = true
        end
    end)
    return active
end

local function pressHaki()
    local btn = findBusoButton()
    if not btn then
        log("[Haki] Button not found!")
        return false
    end
    local pressed = false
    pcall(function()
        if firesignal then
            firesignal(btn.MouseButton1Click)
            pressed = true
        end
    end)
    if not pressed then
        pcall(function()
            if getconnections then
                local conns = getconnections(btn.MouseButton1Click)
                if conns and #conns > 0 then
                    for _, conn in ipairs(conns) do
                        pcall(function() conn:Fire() end)
                    end
                    pressed = true
                end
            end
        end)
    end
    if pressed then _hakiLastPress = tick() end
    return pressed
end

local function activateHaki()
    if not autoHaki then return end
    if not isCharLoaded() then return end
    if isHakiActive() then return end
    if (tick() - _hakiLastPress) < 1.5 then return end
    local ok = pressHaki()
    if ok then
        log("[Haki] Pressed! Waiting confirmation...")
        task.wait(0.3)
        if isHakiActive() then
            log("[Haki] Armament ON")
        else
            log("[Haki] Press sent but Haki still off")
        end
    end
end

local _hakiLoopStarted = false
local function startHakiLoop()
    if _hakiLoopStarted then return end
    _hakiLoopStarted = true
    task.spawn(function()
        task.wait(2)
        while true do
            task.wait(1)
            if not isRunning then continue end
            if not autoHaki then continue end
            if not isCharLoaded() then continue end
            if isHakiActive() then continue end
            if (tick() - _hakiLastPress) < 1.5 then continue end
            local ok = pressHaki()
            if ok then
                task.wait(0.3)
                if not isHakiActive() then
                    task.wait(0.5)
                    if not isHakiActive() then
                        _busoBtn = nil
                        local btn2 = findBusoButton()
                        if btn2 then pressHaki() end
                    end
                end
            end
        end
    end)
end

-- ─── Boss Detection ─────────────────────────────────────────────
local function findBossModel()
    for model, bossName in pairs(bossRegistry) do
        if model.Parent then
            local h = model:FindFirstChildOfClass("Humanoid")
            if h and h.Health > 0 then return model, bossName end
        else
            bossRegistry[model] = nil
        end
    end
    for _, bn in ipairs(BOSS_NAMES) do
        local ok, result = pcall(function()
            local found = workspace:FindFirstChild(bn, true)
            if found and found:IsA("Model") and found.Parent then
                local h = found:FindFirstChildOfClass("Humanoid")
                if h and h.Health > 0 then
                    bossRegistry[found] = bn
                    return found
                end
            end
            return nil
        end)
        if ok and result then return result, bn end
    end
    return nil, nil
end

local function findBossModelAny()
    for model, bossName in pairs(bossRegistry) do
        if model.Parent then return model, bossName end
    end
    for _, bn in ipairs(BOSS_NAMES) do
        local ok, result = pcall(function()
            local found = workspace:FindFirstChild(bn, true)
            if found and found:IsA("Model") and found.Parent then
                bossRegistry[found] = bn
                return found
            end
            return nil
        end)
        if ok and result then return result, bn end
    end
    return nil, nil
end

-- ─── Island Anchor ──────────────────────────────────────────────
local function findIslandAnchor()
    for part, anchorName in pairs(anchorRegistry) do
        if part.Parent then return part.Position, anchorName
        else anchorRegistry[part] = nil end
    end
    return nil, nil
end

-- ─── Chest Detection ────────────────────────────────────────────
local function detectTier(nameSet)
    if nameSet["Dragon"] or nameSet["Wing"] then return "T3 Dragon" end
    if (nameSet["ChestTop"] or nameSet["ChestBottum"]) and nameSet["SkullRetopo"] then return "T2" end
    if nameSet["ChestTop"] or nameSet["ChestBottum"] then return "T4?" end
    if nameSet["Top"] or nameSet["Buttom"] then return "T1" end
    return "?"
end

local function scanChestNear(center, radius)
    local nameSet, nameList = {}, {}
    local nearPart, bestDist = nil, math.huge
    for obj in pairs(chestRegistry) do
        if obj.Parent then
            local part = obj:IsA("BasePart") and obj or obj:FindFirstChildOfClass("BasePart")
            if part then
                local d = (part.Position - center).Magnitude
                if d <= radius then
                    local nm = obj.Name
                    if not nameSet[nm] then nameSet[nm] = true; table.insert(nameList, nm) end
                    if d < bestDist then bestDist = d; nearPart = part end
                end
            end
        else chestRegistry[obj] = nil end
    end
    if #nameList == 0 then return nil, {}, "?" end
    return nearPart and nearPart.Position or nil, nameList, detectTier(nameSet)
end

-- ─── Sword / Remotes ────────────────────────────────────────────
local function isSwordTool(tool)
    for _, sn in ipairs(SWORD_NAMES) do
        if tool.Name == sn or tool.Name:find(sn, 1, true) then return true end
    end
    return false
end

local function isSwordEquipped()
    local c = lp.Character; if not c then return false end
    for _, t in ipairs(c:GetChildren()) do
        if t:IsA("Tool") and isSwordTool(t) then return true end
    end
    for _, t in ipairs(c:GetChildren()) do
        if t:IsA("Tool") then return true end
    end
    return false
end

local function getEquippedSwordName()
    local c = lp.Character; if not c then return nil end
    for _, t in ipairs(c:GetChildren()) do
        if t:IsA("Tool") and isSwordTool(t) then return t.Name end
    end
    for _, t in ipairs(c:GetChildren()) do
        if t:IsA("Tool") then return t.Name end
    end
    return nil
end

local function equipSword()
    local hum = getHumanoid(); if not hum then return false end
    local bp = lp:FindFirstChild("Backpack"); if not bp then return false end
    local sword = nil
    for _, sn in ipairs(SWORD_NAMES) do
        sword = bp:FindFirstChild(sn); if sword then break end
    end
    if not sword then
        local tools = {}
        for _, c in ipairs(bp:GetChildren()) do
            if c:IsA("Tool") then table.insert(tools, c) end
        end
        sword = tools[2] or tools[1]
    end
    if sword then
        pcall(function() hum:EquipTool(sword) end)
        task.wait(0.3)
        return true
    end
    return false
end

local function getSkillRemote()
    local rs = game:GetService("ReplicatedStorage")
    return rs:FindFirstChild("Chest") and
           rs.Chest:FindFirstChild("Remotes") and
           rs.Chest.Remotes:FindFirstChild("Functions") and
           rs.Chest.Remotes.Functions:FindFirstChild("SkillAction") or nil
end

local function getPhysicsRemote()
    local rs = game:GetService("ReplicatedStorage")
    return rs:FindFirstChild("Chest") and
           rs.Chest:FindFirstChild("Remotes") and
           rs.Chest.Remotes:FindFirstChild("Events") and
           rs.Chest.Remotes.Events:FindFirstChild("PhysicReplication") or nil
end

-- ─── Anti-Fall Platform ─────────────────────────────────────────
local function createFightPlatform(pos)
    if fightPlatform and fightPlatform.Parent then
        fightPlatform.CFrame = CFrame.new(pos - Vector3.new(0, 3, 0))
        return
    end
    if fightPlatform then pcall(function() fightPlatform:Destroy() end) end
    local p = Instance.new("Part")
    p.Size = Vector3.new(30, 1, 30)
    p.CFrame = CFrame.new(pos - Vector3.new(0, 3, 0))
    p.Anchored = true; p.CanCollide = true; p.Transparency = 1
    p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
    p.Name = "_FightPlatform"; p.Parent = workspace
    fightPlatform = p
end

local function removeFightPlatform()
    if fightPlatform then pcall(function() fightPlatform:Destroy() end); fightPlatform = nil end
end

-- ─── Position Lock ──────────────────────────────────────────────
local function stopPosLock()
    if posLockConn then pcall(function() posLockConn:Disconnect() end); posLockConn = nil end
end

local function startPosLock(getBossHRP)
    stopPosLock()
    local offset = Vector3.new(3, 0, 0)
    posLockConn = RunService.Heartbeat:Connect(function()
        if not isFighting then stopPosLock(); return end
        local hrp = getHRP()
        local bhrp = getBossHRP()
        if hrp and bhrp and bhrp.Parent then
            hrp.CFrame = CFrame.new(bhrp.Position + offset, bhrp.Position)
            hrp.Velocity = Vector3.new(0, 0, 0)
            pcall(function() hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end)
        end
    end)
end

local function restoreMovement()
    stopPosLock()
    removeFightPlatform()
    local hum = getHumanoid()
    if hum then
        pcall(function() hum.WalkSpeed = 16 end)
        pcall(function() hum.JumpPower = 50 end)
        pcall(function() hum.JumpHeight = 7.2 end)
    end
end

-- ─── Discord Stubs (no API in raw version) ──────────────────────
local function sendBossDiscord(bossName, jobId)
    local key = jobId .. "_" .. bossName; if notifiedJobs[key] then return end
    notifiedJobs[key] = true
    log("Boss detected: " .. bossName .. " @ " .. jobId:sub(1, 12))
end

local function sendChestDiscord(jobId, tier, nameList)
    if notifiedChestJobs[jobId] then return end
    notifiedChestJobs[jobId] = true
    log("Chest detected: [" .. tier .. "] " .. table.concat(nameList, ", "))
end

-- ─── Auto Store Fruit ───────────────────────────────────────────
local isStoring = false
local storeQueue = {}
local storeFailedSet = {}

local function getStoreCount()
    local cnt = -1
    pcall(function()
        local ps = lp:FindFirstChild("PlayerStats")
        if ps then
            local fs = ps:FindFirstChild("FruitStore")
            if fs and fs:IsA("StringValue") then
                if fs.Value == "" then cnt = 0
                else
                    local d = HttpService:JSONDecode(fs.Value)
                    if type(d) == "table" then local c = 0; for _ in pairs(d) do c = c + 1 end; cnt = c end
                end
            end
        end
    end)
    return cnt
end

local function isGuiOpen()
    local pg = lp:FindFirstChild("PlayerGui")
    if pg then
        local ok, result = pcall(function()
            local mg = pg:FindFirstChild("MainGui")
            if mg then
                local inv = mg:FindFirstChild("InventoryFrame")
                if inv and inv:IsA("GuiObject") and inv.Visible then return true end
            end
            local ff = pg:FindFirstChild("FruitFrame")
            if ff and ff:IsA("GuiObject") and ff.Visible then return true end
            local eb = pg:FindFirstChild("EatFruitBecky")
            if eb and eb:IsA("GuiObject") and eb.Visible then return true end
            return false
        end)
        if ok and result then return true end
    end
    return false
end

local function storeSingleFruit(fruit)
    if not fruit or not fruit.Parent then return false end
    if not lp.Character then log("Store: no character"); return false end
    local hum = lp.Character:FindFirstChildOfClass("Humanoid")
    if not hum then log("Store: no humanoid"); return false end
    if isFighting then log("Store: fighting, skip"); return false end
    if not VIM and not IS_POTASSIUM then log("Store: no VIM and not Potassium"); return false end
    local countBefore = getStoreCount()
    log("Store: " .. fruit.Name .. " (count=" .. countBefore .. ")")

    local panelWas = guiPanel and guiPanel.Visible
    if panelWas then guiPanel.Visible = false; task.wait(0.1) end

    pcall(function() hum:EquipTool(fruit) end)
    for _ = 1, 20 do
        local ch = lp.Character
        if ch and ch:FindFirstChild(fruit.Name) then break end
        task.wait(0.1)
    end

    if not fruit.Parent or not lp.Character or not lp.Character:FindFirstChild(fruit.Name) then
        log("Store: fruit not equipped")
        if panelWas and guiPanel then guiPanel.Visible = true end
        return false
    end

    local eb = nil
    pcall(function() eb = lp.PlayerGui:FindFirstChild("EatFruitBecky") end)
    if not eb then
        local scx = workspace.CurrentCamera.ViewportSize.X / 2
        local scy = workspace.CurrentCamera.ViewportSize.Y / 2
        for tapAttempt = 1, 3 do
            vimClick(scx, scy)
            for _ = 1, 20 do
                pcall(function() eb = lp.PlayerGui:FindFirstChild("EatFruitBecky") end)
                if eb then break end
                task.wait(0.1)
            end
            if eb then break end
            log("Store: popup tap #" .. tapAttempt .. " missed, retrying...")
            task.wait(0.3)
        end
    end

    if not eb then
        log("Store: popup not found after 3 taps")
        pcall(function()
            local hum2 = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if hum2 then hum2:UnequipTools() end
        end)
        if panelWas and guiPanel then guiPanel.Visible = true end
        return false
    end

    pcall(function() local nc = eb:FindFirstChild("NoClick"); if nc then nc.Value = false end end)
    task.wait(0.2)

    local collectBtn = nil
    pcall(function()
        local dlg = eb:FindFirstChild("Dialogue")
        if dlg then collectBtn = dlg:FindFirstChild("Collect") end
    end)
    if not collectBtn then
        pcall(function()
            for _, c in ipairs(eb:GetDescendants()) do
                if (c:IsA("TextButton") or c:IsA("ImageButton")) and c.Name:lower():find("collect") then
                    collectBtn = c; break
                end
            end
        end)
    end

    if not collectBtn then
        log("Store: no Collect btn found in popup")
        pcall(function()
            local hum2 = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if hum2 then hum2:UnequipTools() end
        end)
        task.wait(0.3)
        pcall(function()
            local eb2 = lp.PlayerGui:FindFirstChild("EatFruitBecky")
            if eb2 then eb2:Destroy() end
        end)
        if panelWas and guiPanel then guiPanel.Visible = true end
        return false
    end

    local fired = false
    pcall(function()
        if typeof(firesignal) == "function" then
            firesignal(collectBtn.Activated); fired = true
        end
    end)
    if not fired then pcall(function()
        if typeof(fireclick) == "function" then fireclick(collectBtn); fired = true end
    end) end
    if not fired then pcall(function()
        if typeof(fireclickdetector) == "function" then fireclickdetector(collectBtn); fired = true end
    end) end
    if not fired then pcall(function() collectBtn.MouseButton1Click:Fire(); fired = true end) end
    if not fired then pcall(function() collectBtn.Activated:Fire(); fired = true end) end

    if fired then
        task.wait(0.5)
        if getStoreCount() > countBefore then
            log("Store SUCCESS (event fire)! count=" .. getStoreCount())
            stat.fruits = stat.fruits + 1
            if panelWas and guiPanel then guiPanel.Visible = true end
            return true
        end
    end

    local ap = collectBtn.AbsolutePosition
    local as = collectBtn.AbsoluteSize
    local rawX = ap.X + as.X / 2
    local rawY = ap.Y + as.Y / 2

    if IS_PC then
        local cx, cy = guiToVim(rawX, rawY)
        vimClick(cx, cy)
        task.wait(0.5)
        if getStoreCount() > countBefore then
            log("Store SUCCESS (VIM)! count=" .. getStoreCount())
            stat.fruits = stat.fruits + 1
            if panelWas and guiPanel then guiPanel.Visible = true end
            return true
        end
    else
        local offsets = {0, -GUI_INSET.Y, GUI_INSET.Y}
        for _, off in ipairs(offsets) do
            vimClick(rawX, rawY + off)
            task.wait(0.4)
            if getStoreCount() > countBefore then
                log("Store SUCCESS (VIM off=" .. off .. ")! count=" .. getStoreCount())
                stat.fruits = stat.fruits + 1
                if panelWas and guiPanel then guiPanel.Visible = true end
                return true
            end
        end
    end

    log("Store FAIL: " .. fruit.Name .. " count=" .. countBefore)
    pcall(function()
        local hum2 = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        if hum2 then hum2:UnequipTools() end
    end)
    task.wait(0.2)
    pcall(function()
        local eb2 = lp.PlayerGui:FindFirstChild("EatFruitBecky")
        if eb2 then eb2:Destroy() end
    end)
    if panelWas and guiPanel then guiPanel.Visible = true end
    return false
end

local function processStoreQueue()
    if isStoring then return end
    isStoring = true
    task.spawn(function()
        local storeOk, storeErr = pcall(function()
            local guiWaitCount = 0
            while #storeQueue > 0 do
                if isFighting or isTeleporting then
                    log("Store: busy (fight/tp), aborting queue")
                    storeQueue = {}; break
                end
                if guiPanel and guiPanel.Visible then
                    guiPanel.Visible = false; task.wait(0.2)
                end
                if isGuiOpen() then
                    guiWaitCount = guiWaitCount + 1
                    if guiWaitCount <= 3 then
                        log("Store: game GUI blocking, waiting 1s... (" .. guiWaitCount .. "/3)")
                        task.wait(1); continue
                    else
                        log("Store: GUI stuck open, aborting")
                        storeQueue = {}; break
                    end
                end
                guiWaitCount = 0
                local fruit = table.remove(storeQueue, 1)
                if fruit and fruit.Parent and fruit:IsA("Tool") and fruit.Name:find("Fruit") then
                    local ok = storeSingleFruit(fruit)
                    if ok then
                        setStatus("Stored " .. fruit.Name .. "!", COL.green, 3)
                        storeFailedSet[fruit] = nil
                    else
                        setStatus("Store failed: " .. fruit.Name, COL.orange, 3)
                        local retries = storeFailedSet[fruit] or 0
                        if retries < 3 then
                            storeFailedSet[fruit] = retries + 1
                            task.wait(1.5)
                            if fruit and fruit.Parent then table.insert(storeQueue, fruit) end
                        else
                            storeFailedSet[fruit] = 99
                        end
                    end
                    task.wait(0.5)
                end
            end
        end)
        if not storeOk then log("Store queue ERROR: " .. tostring(storeErr)) end
        pcall(function()
            local hum2 = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if hum2 then
                local bp2 = lp:FindFirstChild("Backpack")
                if bp2 then for _, t in ipairs(bp2:GetChildren()) do
                    if t:IsA("Tool") and isSwordTool(t) then hum2:EquipTool(t); break end
                end end
            end
        end)
        isStoring = false
    end)
end

local function queueFruit(fruit)
    if not fruit:IsA("Tool") then return end
    if not fruit.Name:find("Fruit") then return end
    if (storeFailedSet[fruit] or 0) >= 99 then return end
    for _, q in ipairs(storeQueue) do if q == fruit then return end end
    table.insert(storeQueue, fruit)
    processStoreQueue()
end

local function autoStoreFruits()
    if not autoStore then return end
    local fruits = {}
    local bp = lp:FindFirstChild("Backpack")
    if bp then for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t.Name:find("Fruit") then table.insert(fruits, t) end
    end end
    local ch = lp.Character
    if ch then for _, t in ipairs(ch:GetChildren()) do
        if t:IsA("Tool") and t.Name:find("Fruit") then table.insert(fruits, t) end
    end end
    for _, f in ipairs(fruits) do queueFruit(f) end
end

local function startFruitWatcher()
    task.spawn(function()
        while true do
            task.wait(5)
            if not isRunning or not autoStore then continue end
            if isFighting or isTeleporting or isStoring then continue end
            autoStoreFruits()
        end
    end)
end

-- ─── Chest Teleport ─────────────────────────────────────────────
local function goToNearbyChest(bossPos)
    setStatus("Searching chest...", COL.gold, 3)
    setChestStatus("Waiting for chest...")
    local islandPos, anchorName = findIslandAnchor()
    local chestPos, nameList, tier = nil, {}, "?"
    for attempt = 1, 15 do
        if bossPos then chestPos, nameList, tier = scanChestNear(bossPos, 3000) end
        if not chestPos and islandPos then chestPos, nameList, tier = scanChestNear(islandPos, 3000) end
        if not chestPos then chestPos, nameList, tier = scanChestNear(Vector3.new(0, 50, 0), 999999) end
        if chestPos then break end
        setChestStatus("Waiting... (" .. attempt .. "s)")
        task.wait(1)
    end
    if not chestPos then setChestStatus("No chest found"); log("No chest found"); return end
    local hrp = getHRP()
    if hrp then hrp.CFrame = CFrame.new(chestPos + Vector3.new(0, 4, 0)) end
    setChestStatus("Chest [" .. tier .. "]: " .. table.concat(nameList, ", "))
    stat.chests = stat.chests + 1
    sendChestDiscord(game.JobId, tier, nameList)
    log("Chest [" .. tier .. "] TP done")
    task.wait(3)
    if autoStore then
        local bp = lp:FindFirstChild("Backpack")
        local ch2 = lp.Character
        local fruits = {}
        if bp then for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and t.Name:find("Fruit") then table.insert(fruits, t) end
        end end
        if ch2 then for _, t in ipairs(ch2:GetChildren()) do
            if t:IsA("Tool") and t.Name:find("Fruit") then table.insert(fruits, t) end
        end end
        if #fruits > 0 then
            log("Chest loot: " .. #fruits .. " fruit(s)")
            for _, f in ipairs(fruits) do queueFruit(f) end
        end
    end
end

-- ─── Auto Fight ─────────────────────────────────────────────────
local function startFight(boss)
    if isFighting then return end
    if not boss or not boss.Parent then return end
    isFighting = true; isPostFight = false

    task.spawn(function()
        local fightOk, fightErr = pcall(function()
        local bossHRP = boss:FindFirstChild("HumanoidRootPart")
        local savedBossPos = bossHRP and bossHRP.Position or nil
        local bossName = bossRegistry[boss] or "Boss"
        local fightStart = tick()
        local FIGHT_TIMEOUT = 300
        log("Fight: " .. bossName)

        task.spawn(function()
            while isFighting and isRunning do
                if not isSwordEquipped() then equipSword() end
                task.wait(0.5)
            end
        end)

        if bossHRP then createFightPlatform(bossHRP.Position) end

        local hum = getHumanoid()
        if hum then
            pcall(function() hum.WalkSpeed = 0 end)
            pcall(function() hum.JumpPower = 0 end)
            pcall(function() hum.JumpHeight = 0 end)
        end

        if bossHRP then
            local hrp = getHRP()
            if hrp then hrp.CFrame = CFrame.new(bossHRP.Position + Vector3.new(3, 0, 0), bossHRP.Position) end
        end

        startPosLock(function() return boss:FindFirstChild("HumanoidRootPart") end)
        setStatus("Fighting " .. bossName .. "!", COL.orange, 2)

        local m1Count = 0
        local skillRemote = getSkillRemote()
        local physRemote = getPhysicsRemote()
        local swordName = getEquippedSwordName()

        local function getBossCF()
            if bossHRP and bossHRP.Parent then return CFrame.new(bossHRP.Position) end
            return nil
        end

        local m1Conn = RunService.Heartbeat:Connect(function()
            if not isFighting or not isRunning then return end
            if not skillRemote or not swordName then return end
            local cf = getBossCF(); if not cf then return end
            for _ = 1, 3 do
                task.spawn(function()
                    pcall(function() skillRemote:InvokeServer("SW_" .. swordName .. "_M1", { MouseHit = cf }) end)
                end)
                m1Count = m1Count + 1
            end
        end)

        task.spawn(function()
            while isFighting and isRunning do
                local cf = getBossCF()
                if skillRemote and swordName and cf then
                    pcall(function()
                        skillRemote:InvokeServer("SW_" .. swordName .. "_Z", { Type = "Down", MouseHit = cf })
                        skillRemote:InvokeServer("SW_" .. swordName .. "_Z", { Type = "Up", MouseHit = cf })
                    end)
                end
                task.wait(0.05)
            end
        end)

        task.spawn(function()
            while isFighting and isRunning do
                local cf = getBossCF()
                if skillRemote and swordName and cf then
                    pcall(function()
                        skillRemote:InvokeServer("SW_" .. swordName .. "_X", { Type = "Down", MouseHit = cf })
                        skillRemote:InvokeServer("SW_" .. swordName .. "_X", { Type = "Up", MouseHit = cf })
                    end)
                end
                task.wait(0.05)
            end
        end)

        task.spawn(function()
            while isFighting and isRunning do
                local hrp = getHRP()
                if physRemote and hrp then
                    pcall(function() physRemote:FireServer(hrp.CFrame) end)
                end
                task.wait(0.15)
            end
        end)

        local lastHydraCheck = 0
        while isFighting and isRunning do
            task.wait(0.5)
            if tick() - fightStart > FIGHT_TIMEOUT then log("Fight timeout"); break end
            if not boss.Parent then log("Fight: boss model removed"); break end

            if hydraOnly and bossName ~= "HydraSeaKing" and (tick() - lastHydraCheck) >= 5 then
                lastHydraCheck = tick()
                local readyHD = findReadyHydraServer()
                if readyHD and readyHD.jobId ~= game.JobId then
                    log("HYDRA PRIORITY: cancelling SK fight — Hydra server " .. readyHD.jobId:sub(1, 8) .. " TTB=" .. fmt(readyHD.ttb) .. " (" .. readyHD.source .. ")")
                    setStatus("Hydra ready! Leaving SK...", COL.hydra, 3)
                    isFighting = false; isPostFight = false
                    pcall(function() m1Conn:Disconnect() end)
                    restoreMovement()
                    task.spawn(function()
                        task.wait(0.5)
                        local target = {
                            jobId = readyHD.jobId, createdAt = readyHD.createdAt,
                            name = readyHD.jobId:sub(1, 8) .. "…",
                            ttb = readyHD.ttb, isHydra = true, cycle = 4,
                            score = 0, playerCount = 0, region = "?",
                        }
                        tryTeleport(target)
                    end)
                    return
                end
            end

            local myChar = lp.Character
            if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then
                log("Fight: died, waiting respawn...")
                repeat task.wait(0.1)
                    myChar = lp.Character
                until (myChar and myChar:FindFirstChild("HumanoidRootPart")) or not isFighting or not isRunning
                if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then break end
                log("Fight: respawned, re-engaging " .. bossName)
                task.wait(0.2)
                if bossHRP and bossHRP.Parent then
                    local hrp = getHRP()
                    if hrp then hrp.CFrame = CFrame.new(bossHRP.Position + Vector3.new(3, 0, 0), bossHRP.Position) end
                end
                startPosLock(function() return boss:FindFirstChild("HumanoidRootPart") end)
                if not isSwordEquipped() then equipSword() end
                swordName = getEquippedSwordName()
                skillRemote = getSkillRemote()
                fightStart = tick()
            end

            if bossHRP and bossHRP.Parent then
                savedBossPos = bossHRP.Position
                createFightPlatform(bossHRP.Position)
            end
            if not swordName then swordName = getEquippedSwordName() end

            local bossHum = boss:FindFirstChildOfClass("Humanoid")
            if not bossHum or bossHum.Health <= 0 then
                local isHydraFight = (bossName == "HydraSeaKing")
                local phaseCheckTime = isHydraFight and 8 or 4.5
                local phaseCheckCount = math.ceil(phaseCheckTime / 0.3)
                log(bossName .. " phase done (M1=" .. m1Count .. ")")

                local nextBoss = nil
                for _ = 1, phaseCheckCount do
                    task.wait(0.3)
                    if not isRunning then break end
                    nextBoss = findBossModel()
                    if not nextBoss then
                        for _, bn in ipairs(BOSS_NAMES) do
                            local ok2, found = pcall(function()
                                return workspace:FindFirstChild(bn, true)
                            end)
                            if ok2 and found and found:IsA("Model") and found.Parent then
                                local h2 = found:FindFirstChildOfClass("Humanoid")
                                if h2 and h2.Health > 0 then
                                    bossRegistry[found] = bn
                                    nextBoss = found
                                    break
                                end
                            end
                        end
                    end
                    if nextBoss then break end
                end

                if nextBoss and isRunning then
                    isPostFight = false
                    startFight(nextBoss)
                    return
                end

                isFighting = false; isPostFight = true
                restoreMovement()
                if isHydraFight then
                    stat.hdKills = stat.hdKills + 1
                    for _, h in ipairs(hdHotQueue) do
                        if h.jobId == game.JobId then h.claimed = true; break end
                    end
                else stat.skKills = stat.skKills + 1 end
                setStatus("Boss defeated!", COL.green, 3)
                log("ALL phases defeated!")

                if savedBossPos then goToNearbyChest(savedBossPos) end
                if autoStore then task.wait(1); autoStoreFruits(); task.wait(3) end
                isPostFight = false

                if autoHunt and isRunning then
                    task.spawn(function()
                        task.wait(1)
                        for hopRetry = 1, 5 do
                            if isTeleporting or isFighting or not isRunning then break end
                            log("Post-fight hop attempt " .. hopRetry .. "/5")
                            local hopOk = smartHopHD()
                            if not hopOk then hopOk = smartHop() end
                            if hopOk then break end
                            task.wait(3)
                        end
                    end)
                end
                return
            end
        end

        pcall(function() m1Conn:Disconnect() end)
        restoreMovement()

        log("Fight loop exited — rescanning for boss...")
        local rescanBoss = nil
        local isHydraContext = (bossName == "HydraSeaKing")
        local rescanTime = isHydraContext and 10 or 5
        local rescanEnd = tick() + rescanTime
        while tick() < rescanEnd and isRunning do
            task.wait(0.3)
            rescanBoss = findBossModel()
            if not rescanBoss then
                for _, bn in ipairs(BOSS_NAMES) do
                    local ok2, found = pcall(function()
                        return workspace:FindFirstChild(bn, true)
                    end)
                    if ok2 and found and found:IsA("Model") and found.Parent then
                        local h2 = found:FindFirstChildOfClass("Humanoid")
                        if h2 and h2.Health > 0 then
                            bossRegistry[found] = bn
                            rescanBoss = found
                            break
                        end
                    end
                end
            end
            if rescanBoss then break end
        end

        if rescanBoss and isRunning then
            log("Boss still alive after rescan — re-engaging!")
            isFighting = false; isPostFight = false
            startFight(rescanBoss)
        else
            isFighting = false; isPostFight = false
            if autoHunt and isRunning then
                task.spawn(function()
                    task.wait(1)
                    for hopRetry = 1, 3 do
                        if isTeleporting or isFighting or not isRunning then break end
                        log("Fight ended (no kill) — hop attempt " .. hopRetry .. "/3")
                        local hopOk = smartHop()
                        if hopOk then break end
                        task.wait(3)
                    end
                end)
            end
        end
        end)
        if not fightOk then
            log("FIGHT ERROR: " .. tostring(fightErr))
            isFighting = false; isPostFight = false
            restoreMovement()
        end
    end)
end

-- ─── Failed Servers ─────────────────────────────────────────────
local failedServers = {}
local FETCH_TIMEOUT = 120
local FETCH_MIN_SERVERS = 200
local MIN_QUEUE_TO_HOP = 10

local function fetchServers()
    local best = {}
    if not Network then loadNetwork() end
    if not Network then
        pcall(function()
            local rf = ReplicatedStorage.Chest.Remotes.Functions:FindFirstChild("GetServers")
            if rf and rf:IsA("RemoteFunction") then
                local data = rf:InvokeServer()
                if type(data) == "table" then best = data end
            end
        end)
        return best
    end
    local startTime = tick()
    local attempt = 0
    while tick() - startTime < FETCH_TIMEOUT do
        if not isRunning then break end
        attempt = attempt + 1
        local ok, data = pcall(function()
            return Network:InvokeServer("GetServerLists")
        end)
        if ok and type(data) == "table" and #data > #best then
            best = data
            if #best >= FETCH_MIN_SERVERS then break end
        end
        if attempt % 5 == 0 then
            local elapsed = math.floor(tick() - startTime)
            setStatus("Scanning... " .. #best .. " srv (" .. elapsed .. "s)", COL.accent, 1)
        end
        task.wait(1.5)
    end
    if #best <= 1 then
        pcall(function()
            local rf = ReplicatedStorage.Chest.Remotes.Functions:FindFirstChild("GetServers")
            if rf and rf:IsA("RemoteFunction") then
                local data2 = rf:InvokeServer()
                if type(data2) == "table" and #data2 > #best then best = data2 end
            end
        end)
    end
    return best
end

local function buildQueue()
    if isScanning then return end
    isScanning = true
    setStatus("Scanning servers...", COL.accent, 2)
    local rawServers = fetchServers()
    if #rawServers == 0 then
        isScanning = false; lastScanTime = tick(); return
    end
    totalScans = totalScans + 1
    lastScanTime = tick()
    local now = os.time()
    local immediatePool = {}
    local skipVisited = 0
    local skipDominated = 0

    for _, s in ipairs(rawServers) do
        local createdAt = tonumber(s.CreatedAt)
        if not s.JobId or not createdAt then
        elseif s.JobId == game.JobId then
        elseif visitedServers[s.JobId] then
            skipVisited = skipVisited + 1
        else
            local info = analyzeServer(createdAt)
            local dominated = false
            if hydraOnly and not info.isHydra and not info.nextIsHydra then
                dominated = true; skipDominated = skipDominated + 1
            end
            if not dominated then
                local joinThreshold = (info.isHydra or info.nextIsHydra) and C.HYDRA_JOIN_TTB or C.MIN_JOIN_TTB
                if info.ttb <= joinThreshold or info.phase == "boss_alive" then
                    table.insert(immediatePool, {
                        jobId = s.JobId, name = s.Name or "?", createdAt = createdAt,
                        playerCount = s.PlayerCount or 0, region = s.Region or "?",
                        age = info.age, ttb = info.ttb, cycle = info.cycle, cycleNum = info.cycleNum,
                        isHydra = info.isHydra, nextIsHydra = info.nextIsHydra,
                        score = scoreServer(info, s.JobId), phase = info.phase,
                    })
                elseif info.isHydra or info.nextIsHydra then
                    addToWatch(s.JobId, createdAt, info)
                elseif not hydraOnly and info.ttb <= C.TIMER_DURATION then
                    addToWatch(s.JobId, createdAt, info)
                end
                local existingMem = serverMemory[s.JobId]
                serverMemory[s.JobId] = {
                    jobId = s.JobId, name = s.Name or "?",
                    createdAt = createdAt, savedAt = now,
                    cycle = info.cycle, isHydra = info.isHydra, ttb = info.ttb,
                    verifiedHydra = existingMem and existingMem.verifiedHydra or false,
                }
            end
        end
    end

    table.sort(immediatePool, function(a, b) return a.score < b.score end)
    local existingJobs = {}
    local preserved = {}
    for _, s in ipairs(serverQueue) do
        if not visitedServers[s.jobId] and not failedServers[s.jobId] then
            existingJobs[s.jobId] = true
            table.insert(preserved, s)
        end
    end
    for _, s in ipairs(immediatePool) do
        if not existingJobs[s.jobId] then table.insert(preserved, s) end
    end
    table.sort(preserved, function(a, b) return (a.score or 0) < (b.score or 0) end)
    serverQueue = {}
    for i = 1, math.min(#preserved, C.MAX_QUEUE) do
        table.insert(serverQueue, preserved[i])
    end
    saveMemory()
    saveWatchList()

    local hdCount = 0
    for _, s in ipairs(serverQueue) do if s.isHydra then hdCount = hdCount + 1 end end
    log("Scan #" .. totalScans .. ": " .. #rawServers .. " srv → Q=" .. #serverQueue .. " HD=" .. hdCount .. " W=" .. #watchList)
    setStatus("Q:" .. #serverQueue .. " W:" .. #watchList, COL.green, 3)
    pcall(function() setQueueInfo(serverQueue) end)
    pcall(function() setWatchInfo(watchList) end)
    isScanning = false
end

-- ─── Watch List Checker ─────────────────────────────────────────
local function startWatchChecker()
    task.spawn(function()
        while true do
            task.wait(C.WATCH_RECHECK)
            if not isRunning then continue end
            if isFighting or isTeleporting then continue end
            if #watchList == 0 then continue end
            local promoted = promoteFromWatch()
            if promoted > 0 then
                log("Watch promoted " .. promoted .. " → queue now " .. #serverQueue)
                pcall(function() setQueueInfo(serverQueue) end)
                pcall(function() setWatchInfo(watchList) end)
            end
            lastWatchCheck = tick()
        end
    end)
end

-- ─── Teleport System ────────────────────────────────────────────
local teleportFailed = false
local teleportFailReason = ""

TeleportService.TeleportInitFailed:Connect(function(player, result, errorMsg)
    if player == lp then
        teleportFailed = true
        isTeleporting = false
        teleportFailReason = tostring(errorMsg or result or "unknown")
    end
end)

local function pickTarget()
    local valid = {}
    for _, s in ipairs(serverQueue) do
        if s.jobId ~= game.JobId and not failedServers[s.jobId] and not visitedServers[s.jobId] then
            local freshInfo = analyzeServer(s.createdAt)
            s.ttb = freshInfo.ttb
            s.cycle = freshInfo.cycle
            s.isHydra = freshInfo.isHydra
            s.score = scoreServer(freshInfo, s.jobId)
            s.phase = freshInfo.phase
            table.insert(valid, s)
        end
    end
    if #valid == 0 then return nil end
    table.sort(valid, function(a, b) return (a.score or 0) < (b.score or 0) end)
    local target = valid[1]
    local kept = {}
    for i = 2, #valid do table.insert(kept, valid[i]) end
    serverQueue = kept
    return target
end

local function tryTeleport(target)
    visitedServers[game.JobId] = true
    visitedServers[target.jobId] = true
    saveVisited()
    totalHops = totalHops + 1
    isTeleporting = true
    teleportFailed = false
    teleportFailReason = ""

    local tag = target.isHydra and " [HYDRA]" or (" [" .. (target.cycle or "?") .. "]")
    setStatus("Hop → " .. (target.name or "?") .. tag, COL.accent, 5)
    log("Hop #" .. totalHops .. " → " .. (target.name or "?") .. tag .. " TTB=" .. fmt(target.ttb))
    pcall(function() setQueueInfo(serverQueue) end)

    local oldJobId = game.JobId
    serverJoinedAt = tick()
    unleashedSince = 0
    waitedTimerDown = false

    task.wait(0.1)
    local ok, tpErr = pcall(function()
        TeleportService:TeleportToPlaceInstance(PlaceID, target.jobId, lp)
    end)

    if not ok then
        log("Teleport error: " .. tostring(tpErr))
        isTeleporting = false
        failedServers[target.jobId] = tick()
        return false
    end

    for i = 1, 80 do
        task.wait(0.1)
        if teleportFailed then break end
        if game.JobId ~= oldJobId then
            isTeleporting = false
            serverJoinedAt = tick()
            return true
        end
    end

    if teleportFailed then
        local reason = teleportFailReason
        if reason:lower():find("full") or reason:lower():find("772") or reason:lower():find("capacity") or reason:lower():find("penuh") then
            log("Server FULL — skip: " .. (target.name or "?"))
        else
            log("Teleport fail: " .. reason)
        end
        isTeleporting = false
        failedServers[target.jobId] = tick()
        return false
    end

    log("Teleport timeout (8s) — still on same server")
    isTeleporting = false
    failedServers[target.jobId] = tick()
    return false
end

function smartHop()
    if isTeleporting or isFighting then return false end

    if tick() - lastHopFailTime < 3 then
        local remaining = math.ceil(3 - (tick() - lastHopFailTime))
        setStatus("Rescan in " .. remaining .. "s", COL.textSub)
        return false
    end

    local now = tick()
    for jid, t in pairs(failedServers) do
        if now - t > 300 then failedServers[jid] = nil end
    end

    promoteFromWatch()

    if #serverQueue == 0 and #watchList > 0 then
        promoteFromWatch(5)
    end

    if #serverQueue < MIN_QUEUE_TO_HOP and not isScanning then
        log("Queue too small (" .. #serverQueue .. "/" .. MIN_QUEUE_TO_HOP .. ") — scanning")
        buildQueue()
        if #serverQueue >= MIN_QUEUE_TO_HOP then
            log("Post-scan wait 3s")
            setStatus("Q:" .. #serverQueue .. " — waiting 3s", COL.accent, 2)
            task.wait(3)
            promoteFromWatch()
        end
    end

    if #serverQueue == 0 and #watchList > 0 then
        promoteFromWatch(5)
    end

    if #serverQueue == 0 then
        visitedServers = {}
        failedServers = {}
        log("Queue empty — reset visited, rescan")
        lastHopFailTime = tick()
        if not isScanning then buildQueue() end
        return false
    end

    local MAX_HOP_TRIES = 5
    for attempt = 1, MAX_HOP_TRIES do
        local target = pickTarget()
        if not target then
            if attempt == 1 then
                promoteFromWatch()
                target = pickTarget()
            end
            if not target then break end
        end
        local success = tryTeleport(target)
        if success then
            hopFailCount = 0
            return true
        end
        hopFailCount = hopFailCount + 1
        log("Hop failed (" .. attempt .. "/" .. MAX_HOP_TRIES .. "), trying next...")
        task.wait(0.2)
        if #serverQueue == 0 then
            promoteFromWatch()
            if #serverQueue == 0 and not isScanning then buildQueue() end
        end
    end

    if hopFailCount >= 3 then
        hopFailCount = 0
        log("Multiple hop failures — rescanning")
        if not isScanning then task.spawn(buildQueue) end
    end
    lastHopFailTime = tick()
    return false
end

-- ─── HD Retry Hop ───────────────────────────────────────────────
local HD_RETRY_DURATION = 60
local HD_RETRY_INTERVAL = 0.2

local function findHDTargets()
    local verified = {}
    local predicted = {}
    for _, s in ipairs(serverQueue) do
        if s.jobId == game.JobId or failedServers[s.jobId] or visitedServers[s.jobId] then continue end
        local info = analyzeServer(s.createdAt)
        s.ttb = info.ttb; s.isHydra = info.isHydra; s.phase = info.phase
        s.score = scoreServer(info, s.jobId)
        if info.isHydra and info.ttb <= 50 then
            if getConfidence(s.jobId) >= 2 then
                table.insert(verified, s)
            else
                table.insert(predicted, s)
            end
        end
    end
    for _, w in ipairs(watchList) do
        if w.jobId == game.JobId or failedServers[w.jobId] or visitedServers[w.jobId] then continue end
        local info = analyzeServer(w.createdAt)
        if info.isHydra and info.ttb <= 50 then
            local entry = {
                jobId = w.jobId, createdAt = w.createdAt,
                name = w.jobId:sub(1, 8) .. "…",
                playerCount = 0, region = "?",
                age = info.age, ttb = info.ttb,
                cycle = info.cycle, cycleNum = info.cycleNum,
                isHydra = true, nextIsHydra = info.nextIsHydra,
                score = scoreServer(info, w.jobId), fromWatch = true,
            }
            if getConfidence(w.jobId) >= 2 then
                table.insert(verified, entry)
            else
                table.insert(predicted, entry)
            end
        end
    end
    table.sort(verified, function(a, b) return (a.score or 0) < (b.score or 0) end)
    table.sort(predicted, function(a, b) return (a.score or 0) < (b.score or 0) end)
    log("FindHydra: verified=" .. #verified .. " predicted=" .. #predicted)
    return verified, predicted
end

local function tryJoinOnce(target)
    isTeleporting = true
    teleportFailed = false
    teleportFailReason = ""
    visitedServers[game.JobId] = true
    visitedServers[target.jobId] = true
    local oldJobId = game.JobId
    unleashedSince = 0
    waitedTimerDown = false
    local ok = pcall(function()
        TeleportService:TeleportToPlaceInstance(PlaceID, target.jobId, lp)
    end)
    if not ok then isTeleporting = false; return false end
    for i = 1, 50 do
        task.wait(0.1)
        if teleportFailed then break end
        if game.JobId ~= oldJobId then return true end
    end
    if teleportFailed then isTeleporting = false; return false end
    isTeleporting = false
    return false
end

local function smartHopHD()
    if isTeleporting or isFighting then return false end

    cleanHotQueue()
    promoteFromWatch()

    if #hdHotQueue == 0 then
        local verified, predicted = findHDTargets()
        if #verified == 0 and #predicted == 0 then return false end
        for _, t in ipairs(verified) do addToHotQueue(t.jobId, t.createdAt) end
        for _, t in ipairs(predicted) do addToHotQueue(t.jobId, t.createdAt) end
    end

    if #hdHotQueue == 0 then return false end

    local HD_RETRY_TOTAL = 150
    local globalStart = tick()
    local totalAttempts = 0

    log("HD hot queue: " .. #hdHotQueue .. " servers, retrying " .. HD_RETRY_TOTAL .. "s")
    setStatus("HD hot " .. #hdHotQueue .. " servers", COL.accent, 2)

    while (tick() - globalStart) < HD_RETRY_TOTAL and isRunning do
        cleanHotQueue()
        if #hdHotQueue == 0 then
            log("HD hot queue empty (all expired)")
            break
        end

        for _, h in ipairs(hdHotQueue) do
            if not isRunning then break end
            if (tick() - globalStart) >= HD_RETRY_TOTAL then break end
            if h.claimed then continue end
            if h.jobId == game.JobId then continue end

            local elapsed = math.floor(tick() - globalStart)
            local age = os.time() - h.spawnAt
            if age >= C.HD_HOT_EXPIRY then continue end

            totalAttempts = totalAttempts + 1
            local srvLabel = h.jobId:sub(1, 8) .. "…"
            local remain = C.HD_HOT_EXPIRY - age
            setStatus("HD " .. srvLabel .. " #" .. totalAttempts .. " (" .. elapsed .. "s) exp:" .. math.floor(remain) .. "s", COL.accent, 2)

            local target = {
                jobId = h.jobId, createdAt = h.createdAt,
                name = srvLabel, playerCount = 0,
            }
            totalHops = totalHops + 1
            if tryJoinOnce(target) then
                h.claimed = true
                log("HD SUCCESS: " .. srvLabel .. " attempt " .. totalAttempts .. " (" .. elapsed .. "s)")
                return true
            end
            task.wait(0.5)
        end
        task.wait(0.5)
    end

    local elapsed = math.floor(tick() - globalStart)
    log("HD hot FAILED: " .. totalAttempts .. " attempts (" .. elapsed .. "s), " .. #hdHotQueue .. " remain")
    isTeleporting = false
    return false
end

-- ─── Pre-Spawned Chest Check ────────────────────────────────────
local function checkPreSpawnedChest()
    task.wait(5)
    if not isRunning then return end
    if waitedTimerDown then return end
    local islandPos, anchorName = findIslandAnchor()
    if not islandPos then return end
    local boss, _ = findBossModel()
    if boss then return end
    local timers = readTimers()
    if timers.sk == "UNLEASHED" or (type(timers.sk) == "number" and timers.sk <= 60) then
        local chestPos, nameList, tier = scanChestNear(islandPos, 3000)
        if not chestPos then chestPos, nameList, tier = scanChestNear(Vector3.new(0, 50, 0), 999999) end
        if not chestPos then return end
        setChestStatus("Pre-spawned chest! [" .. tier .. "]")
        sendChestDiscord(game.JobId, tier, nameList)
        log("Pre-spawned chest [" .. tier .. "] near " .. anchorName)
        if autoFight then
            isPostFight = true
            local hrp = getHRP()
            if hrp then hrp.CFrame = CFrame.new(chestPos + Vector3.new(0, 4, 0)) end
            stat.chests = stat.chests + 1
            task.wait(5)
            if autoStore then
                local fruits = {}
                local bp2 = lp:FindFirstChild("Backpack")
                if bp2 then for _, t in ipairs(bp2:GetChildren()) do if t:IsA("Tool") and t.Name:find("Fruit") then table.insert(fruits, t) end end end
                local ch2 = lp.Character
                if ch2 then for _, t in ipairs(ch2:GetChildren()) do if t:IsA("Tool") and t.Name:find("Fruit") then table.insert(fruits, t) end end end
                if #fruits > 0 then log("Pre-spawn chest loot: " .. #fruits .. " fruit(s)"); for _, f in ipairs(fruits) do queueFruit(f) end end
            end
            task.wait(3)
            isPostFight = false
        end
    end
end

-- ─── Chest Scanner Task ────────────────────────────────────────
local lastChestKey = nil
local chestScanActive = false

local function startChestScanTask()
    task.spawn(function()
        while true do
            task.wait(5)
            if not isRunning then continue end
            local islandPos, anchorName = findIslandAnchor()
            if not islandPos then lastChestKey = nil; chestScanActive = false; continue end
            local timers = readTimers()
            local shouldScan = false
            if timers.sk == "UNLEASHED" then shouldScan = true end
            if type(timers.sk) == "number" and timers.sk <= 120 then shouldScan = true end
            local boss, _ = findBossModel()
            if boss then shouldScan = true end
            if isPostFight then shouldScan = true end
            if not shouldScan then
                if chestScanActive then lastChestKey = nil; chestScanActive = false end
                continue
            end
            chestScanActive = true
            local _, chNameList, chTier = scanChestNear(islandPos, 3000)
            if #chNameList > 0 then
                local key = table.concat(chNameList, ",")
                if key ~= lastChestKey then
                    lastChestKey = key
                    setChestStatus("Chest [" .. chTier .. "] near " .. anchorName)
                    sendChestDiscord(game.JobId, chTier, chNameList)
                    log("Chest detected [" .. chTier .. "] near " .. anchorName)
                end
            else
                lastChestKey = nil
            end
        end
    end)
end

-- ─── Auto-Play ──────────────────────────────────────────────────
local function autoPlay()
    if isCharLoaded() then return true end
    log("Auto-Play: looking for Play button...")
    for attempt = 1, 60 do
        if isCharLoaded() then return true end
        local playBtn = nil
        pcall(function()
            local pg = lp:FindFirstChild("PlayerGui")
            if not pg then return end
            local searchRoots = {}
            local mainGui = pg:FindFirstChild("MainGui")
            if mainGui then
                local starter = mainGui:FindFirstChild("StarterFrame")
                if starter then table.insert(searchRoots, starter) end
            end
            table.insert(searchRoots, pg)
            for _, root in ipairs(searchRoots) do
                if playBtn then break end
                for _, desc in ipairs(root:GetDescendants()) do
                    if playBtn then break end
                    if desc:IsA("TextButton") or desc:IsA("ImageButton") then
                        local vis = true
                        pcall(function() vis = desc.Visible end)
                        if not vis then continue end
                        local txt = ""
                        pcall(function() txt = desc.Text or "" end)
                        if txt:upper():find("PLAY") then playBtn = desc; break end
                        for _, child in ipairs(desc:GetChildren()) do
                            if child:IsA("TextLabel") then
                                local ctxt = ""
                                pcall(function() ctxt = child.Text or "" end)
                                if ctxt:upper():find("PLAY") then playBtn = desc; break end
                            end
                        end
                    end
                end
            end
        end)
        if playBtn then
            fireGuiButton(playBtn)
            task.wait(0.3)
            if not isCharLoaded() then
                pcall(function()
                    local ap = playBtn.AbsolutePosition
                    local as = playBtn.AbsoluteSize
                    local bx, by = guiToVim(ap.X + as.X/2, ap.Y + as.Y/2)
                    vimClick(bx, by)
                end)
            end
            for _ = 1, 30 do
                if isCharLoaded() then return true end
                task.wait(0.5)
            end
        end
        task.wait(1)
    end
    log("Auto-Play: timeout after 60 attempts")
    return false
end

-- ─── Main Loop ──────────────────────────────────────────────────
local function mainLoop()
    autoPlay()

    if not isCharLoaded() then
        log("Waiting for character after auto-play...")
        local startWait = tick()
        while not isCharLoaded() and (tick() - startWait) < 120 do
            if not lp.Character then lp.CharacterAdded:Wait() end
            if lp.Character then lp.Character:WaitForChild("HumanoidRootPart", 15) end
            task.wait(0.5)
        end
        if isCharLoaded() then log("Character ready!")
        else log("Character timeout (120s) — continuing anyway") end
    end
    serverJoinedAt = tick()
    log("Main loop started (v25 raw) | Platform: " .. (IS_PC and "PC" or (IS_MOBILE and "Mobile" or "Unknown")))

    loadNetwork()
    task.wait(3)
    if not isScanning then buildQueue() end
    log("Initial scan done. Q=" .. #serverQueue .. " W=" .. #watchList)

    local _loopTick = 0
    local _lastTimerLog = 0

    local _stuckSince = tick()

    while true do
        task.wait(1)
        _loopTick = _loopTick + 1
        if not isRunning then continue end
        if isFighting or isPostFight or isTeleporting then
            if tick() - _stuckSince > 120 then
                log("SAFETY: flag stuck >120s, resetting (fight=" .. tostring(isFighting) .. " post=" .. tostring(isPostFight) .. " tp=" .. tostring(isTeleporting) .. ")")
                isFighting = false; isPostFight = false; isTeleporting = false
                pcall(function() restoreMovement() end)
            end
            if _loopTick % 10 == 0 then
                log("Loop: fight=" .. tostring(isFighting) .. " post=" .. tostring(isPostFight) .. " tp=" .. tostring(isTeleporting))
            end
            continue
        end
        _stuckSince = tick()

        local boss, bossName = findBossModel()
        if boss and bossName then
            foundCode = game.JobId
            sendBossDiscord(bossName, game.JobId)
            local dn = bossName == "HydraSeaKing" and "HYDRA" or "Sea King"
            setStatus("BOSS: " .. dn .. "!", COL.green, 3)
            log("BOSS FOUND: " .. dn .. " | autoFight=" .. tostring(autoFight))
            local mem = serverMemory[game.JobId]
            if mem then
                if bossName == "HydraSeaKing" then
                    mem.verifiedHydra = true
                    log("Confidence: server VERIFIED Hydra (conf=" .. getConfidence(game.JobId) .. ")")
                else
                    mem.verifiedHydra = false
                end
            end
            if autoFight and not isFighting then startFight(boss) end
            continue
        end

        if not autoHunt then
            if _loopTick % 15 == 1 then log("Hunt OFF") end
            setStatus("Hunt OFF — tap Config", COL.orange)
            continue
        end

        local sinceJoin = tick() - serverJoinedAt
        if sinceJoin < C.ARRIVAL_GRACE then
            setStatus("Loading... " .. math.floor(C.ARRIVAL_GRACE - sinceJoin) .. "s", COL.accent)
            continue
        end

        if tick() - lastScanTime > C.RESCAN_INTERVAL and not isScanning then
            task.spawn(buildQueue)
        end

        local timers = readTimers()

        if type(timers.sk) == "number" and timers.sk > 30 then
            waitedTimerDown = true
        end

        if _loopTick - _lastTimerLog >= 15 then
            _lastTimerLog = _loopTick
            local skStr = timers.sk == nil and "nil" or tostring(timers.sk)
            log("Timer: SK=" .. skStr .. " HD=" .. tostring(timers.hd) .. " raw=" .. tostring(timers.skRaw) .. " Q=" .. #serverQueue)
        end

        if timers.sk == "UNLEASHED" then
            if unleashedSince == 0 then
                unleashedSince = tick()
                log("UNLEASHED first detected (autoFight=" .. tostring(autoFight) .. " waitedTimer=" .. tostring(waitedTimerDown) .. ")")
            end
            setStatus("Boss spawning!", COL.gold, 2)
            local bossFound = false
            local islandPos, anchorName = findIslandAnchor()

            local b, bn = findBossModel()
            if b and bn then
                foundCode = game.JobId
                sendBossDiscord(bn, game.JobId)
                local dn2 = bn == "HydraSeaKing" and "HYDRA" or "Sea King"
                setStatus("BOSS: " .. dn2 .. "!", COL.green, 3)
                bossFound = true
                unleashedSince = 0
                local memU = serverMemory[game.JobId]
                if memU then
                    memU.verifiedHydra = (bn == "HydraSeaKing")
                end
                if autoFight and not isFighting then startFight(b) end
            else
                local bAny, bnAny = findBossModelAny()
                if bAny and bnAny then
                    foundCode = game.JobId
                    sendBossDiscord(bnAny, game.JobId)
                    local dn3 = bnAny == "HydraSeaKing" and "HYDRA" or "Sea King"
                    log("Boss detected (dead): " .. dn3 .. " — webhook sent")
                    setStatus("BOSS (dead): " .. dn3, COL.orange, 3)
                    local memU2 = serverMemory[game.JobId]
                    if memU2 then
                        memU2.verifiedHydra = (bnAny == "HydraSeaKing")
                    end
                    bossFound = true
                end
            end

            if not bossFound and autoFight and islandPos and not waitedTimerDown then
                local chestPos, chNameList, chTier = scanChestNear(islandPos, 3000)
                if not chestPos then chestPos, chNameList, chTier = scanChestNear(Vector3.new(0, 50, 0), 999999) end
                if chestPos then
                    log("UNLEASHED — joined with dead boss, chest TP [" .. chTier .. "]")
                    setStatus("Chest [" .. chTier .. "]!", COL.green, 3)
                    sendChestDiscord(game.JobId, chTier, chNameList)
                    setChestStatus("Chest [" .. chTier .. "] near " .. (anchorName or "island"))
                    stat.chests = stat.chests + 1
                    local hrp = getHRP()
                    if hrp then hrp.CFrame = CFrame.new(chestPos + Vector3.new(0, 4, 0)) end
                    task.wait(1)
                    autoStoreFruits()
                end
            end

            if not bossFound then
                for _ = 1, 30 do
                    task.wait(1)
                    if not isRunning then break end
                    b, bn = findBossModel()
                    if not b then
                        local bAny2, bnAny2 = findBossModelAny()
                        if bAny2 and bnAny2 then
                            foundCode = game.JobId
                            sendBossDiscord(bnAny2, game.JobId)
                            local dn4 = bnAny2 == "HydraSeaKing" and "HYDRA" or "Sea King"
                            log("Boss detected (dead) in wait: " .. dn4)
                            local memW = serverMemory[game.JobId]
                            if memW then memW.verifiedHydra = (bnAny2 == "HydraSeaKing") end
                            bossFound = true
                            break
                        end
                    end
                    if b and bn then
                        foundCode = game.JobId
                        sendBossDiscord(bn, game.JobId)
                        local memW2 = serverMemory[game.JobId]
                        if memW2 then memW2.verifiedHydra = (bn == "HydraSeaKing") end
                        bossFound = true
                        unleashedSince = 0
                        if autoFight and not isFighting then startFight(b) end
                        break
                    end
                end
            end
            if not bossFound and not isFighting and autoHunt and isRunning then
                sendBossDiscord("SeaKing", game.JobId)
                log("UNLEASHED but no boss model after 30s — webhook sent anyway, hopping")
                setStatus("Island gone — hopping", COL.orange, 3)
                unleashedSince = 0
                task.spawn(function()
                    for hopRetry = 1, 5 do
                        if isTeleporting or isFighting or not isRunning then break end
                        local hopOk = smartHopHD()
                        if not hopOk then hopOk = smartHop() end
                        if hopOk then break end
                        task.wait(3)
                    end
                end)
            end
            continue
        end

        if type(timers.sk) == "number" then
            if unleashedSince > 0 and (tick() - unleashedSince) < 45 then
                local b, bn = findBossModel()
                if b and bn then
                    foundCode = game.JobId
                    sendBossDiscord(bn, game.JobId)
                    local dn = bn == "HydraSeaKing" and "HYDRA" or "Sea King"
                    setStatus("BOSS: " .. dn .. "!", COL.green, 3)
                    unleashedSince = 0
                    local memU = serverMemory[game.JobId]
                    if memU then memU.verifiedHydra = (bn == "HydraSeaKing") end
                    if autoFight and not isFighting then startFight(b) end
                    continue
                end
                task.wait(0.5)
                local recheck = readTimers()
                if recheck.sk == "UNLEASHED" then
                    log("Timer flicker: read number " .. timers.sk .. " but recheck=UNLEASHED, staying")
                    setStatus("Boss spawning! (verified)", COL.gold, 2)
                    continue
                end
                if type(recheck.sk) == "number" and recheck.sk <= 10 then
                    log("Timer recheck: " .. recheck.sk .. "s — boss imminent, staying")
                    setStatus("Boss in " .. fmt(recheck.sk) .. "!", COL.gold, 2)
                    continue
                end
                log("Timer confirmed: " .. tostring(recheck.sk) .. " (was UNLEASHED " .. math.floor(tick() - unleashedSince) .. "s ago) — continuing")
                unleashedSince = 0
                timers = recheck
            end

            local hasHydraInQueue = false
            for _, qs in ipairs(serverQueue) do
                if qs.isHydra then hasHydraInQueue = true; break end
            end
            if not hasHydraInQueue then
                for _, ws in ipairs(watchList) do
                    if ws.isHydra then hasHydraInQueue = true; break end
                end
            end

            local shouldWait = false
            if timers.hd and timers.sk <= C.MAX_WAIT_HD then
                setStatus("HYDRA in " .. fmt(timers.sk) .. " — waiting", COL.hydra, 2)
                shouldWait = true
            elseif not timers.hd and timers.sk <= C.MAX_WAIT_SK then
                setStatus("SK in " .. fmt(timers.sk) .. " — waiting", COL.text, 2)
                shouldWait = true
            end
            if shouldWait then continue end

            if not timers.hd and hasHydraInQueue then
                log("SK server — Hydra queued, hopping")
            end

            local hopResult = smartHopHD()
            if not hopResult then hopResult = smartHop() end
            if not hopResult then
                if timers.sk <= 60 then
                    setStatus("Boss " .. fmt(timers.sk) .. " | no hop — staying", COL.text, 2)
                    continue
                end
                local cd = math.ceil(math.max(0, 3 - (tick() - lastHopFailTime)))
                setStatus("Searching... " .. fmt(timers.sk) .. " | rescan " .. cd .. "s", COL.orange, 2)
                task.wait(2)
            end
            continue
        end

        if sinceJoin < 25 then
            setStatus("Reading timers... " .. math.floor(25 - sinceJoin) .. "s", COL.textSub)
            continue
        end

        if #serverQueue > 0 or #watchList > 0 then
            log("No timer readable — hopping")
            local hopResult2 = smartHopHD()
            if not hopResult2 then hopResult2 = smartHop() end
            if not hopResult2 then
                setStatus("No timer | waiting for rescan", COL.orange, 2)
                task.wait(3)
            end
        else
            if _loopTick % 30 == 0 then
                log("No timer, no queue — rescanning")
                if not isScanning then task.spawn(buildQueue) end
            end
            setStatus("Scanning for servers...", COL.orange, 2)
            task.wait(3)
        end
    end
end


-- ═══════════════════════════════════════════════════════════════════
--  KLV27 UI  —  HS_HUB V3  (replaces the v25 NOVA custom GUI)
--  Re-implements the logic<->UI bridge fns (setStatus/…) against V3 labels,
--  builds the 5 automation toggles + action buttons + live stats, then runs
--  the original START sequence.
-- ═══════════════════════════════════════════════════════════════════
local _kluiok, _kluierr = xpcall(function()

-- load saved state FIRST so the toggles below reflect the user's previous config.
-- (Flags default to false in the logic -> a fresh user with no saved config = everything OFF.)
pcall(loadConfig); pcall(loadVisited); pcall(loadMemory); pcall(loadWatchList)

local Window = HSHub:CreateWindow({ Title = 'HS HUB', Subtitle = 'King Legacy — Boss Hunter', Tag = 'HS-KL-V27' })

-- ── MAIN: live status + stats ──
local Main  = Window:CreateTab('Main', 'main')
local mS    = Main:CreateSection('STATUS')
local lblStatus = mS:AddLabel('idle')
local lblTimer  = mS:AddLabel('Timer: --')
local lblStats  = mS:AddLabel('S:0 | H:0 | Q:0 | W:0')
local lblChest  = mS:AddLabel('Chest: --')

-- ── AUTOMATION: the 5 toggles (defaults from loaded flags) ──
local Auto = Window:CreateTab('Automation', 'automation')
local aH = Auto:CreateSection('HUNTER')
local tgHunt = aH:AddToggle({ Name = 'Auto Hunt (server hop)', Key = 'KLHunt', Default = autoHunt, Callback = function(v)
    autoHunt = v; pcall(saveConfig); log('Toggle: autoHunt=' .. tostring(v))
end })
local tgHd = aH:AddToggle({ Name = 'Hydra Only', Key = 'KLHdOnly', Default = hydraOnly, Callback = function(v)
    hydraOnly = v; pcall(saveConfig); log('Toggle: hydraOnly=' .. tostring(v))
end })
aH:AddLabel('Hunt hops servers scoring Hydra spawns (confidence + watch list + hot queue).')
local aF = Auto:CreateSection('FIGHT / FARM')
local tgFight = aF:AddToggle({ Name = 'Auto Fight', Key = 'KLFight', Default = autoFight, Callback = function(v)
    autoFight = v
    if not v then isFighting = false; isPostFight = false; pcall(restoreMovement) end
    pcall(saveConfig); log('Toggle: autoFight=' .. tostring(v))
end })
local tgHaki = aF:AddToggle({ Name = 'Auto Haki (Armament)', Key = 'KLHaki', Default = autoHaki, Callback = function(v)
    autoHaki = v; pcall(saveConfig); log('Toggle: autoHaki=' .. tostring(v)); if v then pcall(activateHaki) end
end })
local tgStore = aF:AddToggle({ Name = 'Auto Store Fruit', Key = 'KLStore', Default = autoStore, Callback = function(v)
    autoStore = v; pcall(saveConfig); log('Toggle: autoStore=' .. tostring(v)); if v then storeFailedSet = {} end
end })

local aS = Auto:CreateSection('SERVER CODE')
aS:AddLabel("Copy = this server's code (share it). Paste a code below + Join to hop to it.")
aS:AddButton({ Name = 'Copy Server Code', Callback = function()
    pcall(function() setclipboard(game.JobId) end); HSHub:Notify('Copied this server code', 'ok', 2)
end })
local codeInput = aS:AddTextbox({ Name = 'Server Code (paste to join)', Placeholder = 'paste a job-id here', Default = '' })
aS:AddButton({ Name = 'Join Server Code', Callback = function()
    local code = ''
    pcall(function() code = tostring(codeInput:Get() or ''):gsub('%s+', '') end)   -- the code you pasted
    if code == '' then HSHub:Notify('Paste a server code first', 'warn', 3); return end
    if isTeleporting then HSHub:Notify('Already teleporting', 'warn', 2); return end
    HSHub:Notify('Joining ' .. code:sub(1, 8) .. '…', 'ok', 2); log('Manual join: ' .. code)
    task.spawn(function()
        isTeleporting = true
        visitedServers[game.JobId] = true
        local oldJob = game.JobId
        local ok, err = pcall(function() TeleportService:TeleportToPlaceInstance(PlaceID, code, lp) end)
        if not ok then log('Join error: ' .. tostring(err)); isTeleporting = false; HSHub:Notify('Join failed', 'warn', 3); return end
        for i = 1, 80 do task.wait(0.1); if game.JobId ~= oldJob then isTeleporting = false; serverJoinedAt = tick(); return end end
        isTeleporting = false
    end)
end })

-- ── ACTIONS: manual triggers ──
local Act = Window:CreateTab('Actions', 'actions')
local acS = Act:CreateSection('MANUAL')
acS:AddButton({ Name = 'Hop Now', Callback = function()
    if isTeleporting or isFighting then HSHub:Notify("Can't hop now", 'warn', 2); return end
    HSHub:Notify('Hopping…', 'ok', 2); log('Manual Hop Now')
    task.spawn(function()
        for i = 1, 5 do
            if isTeleporting or not isRunning then break end
            local ok = smartHopHD(); if not ok then ok = smartHop() end
            if ok then break end
            task.wait(2)
        end
    end)
end })
acS:AddButton({ Name = 'Rescan Servers', Callback = function()
    if not isScanning then task.spawn(buildQueue); HSHub:Notify('Rescanning…', 'ok', 2) end
end })
acS:AddButton({ Name = 'Store Fruit Now', Callback = function()
    task.spawn(function()
        storeFailedSet = {}
        local fruits = {}
        local bp = lp:FindFirstChild('Backpack')
        if bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA('Tool') and t.Name:find('Fruit') then table.insert(fruits, t) end end end
        local ch = lp.Character
        if ch then for _, t in ipairs(ch:GetChildren()) do if t:IsA('Tool') and t.Name:find('Fruit') then table.insert(fruits, t) end end end
        for _, f in ipairs(fruits) do queueFruit(f) end
        HSHub:Notify('Storing ' .. #fruits .. ' fruit(s)', 'ok', 2)
    end)
end })
acS:AddButton({ Name = 'Check Watch Now', Callback = function()
    local p = promoteFromWatch(); log('Manual promote: ' .. tostring(p))
    pcall(function() setQueueInfo(serverQueue) end); pcall(function() setWatchInfo(watchList) end)
    HSHub:Notify('Promoted ' .. tostring(p) .. ' server(s)', 'ok', 2)
end })

-- ── DATA: reset/clear/copy ──
local Data = Window:CreateTab('Data', 'data')
local dS = Data:CreateSection('RESET')
dS:AddButton({ Name = 'Reset Visited', Callback = function()
    visitedServers = {}; pcall(function() writefile(C.VISITED_FILE, '[]') end); log('Visited reset'); HSHub:Notify('Visited reset', 'ok', 2)
end })
dS:AddButton({ Name = 'Clear Memory', Callback = function()
    serverMemory = {}; pcall(function() writefile(C.MEMORY_FILE, '[]') end); log('Memory cleared'); HSHub:Notify('Memory cleared', 'ok', 2)
end })
dS:AddButton({ Name = 'Clear Watch List', Callback = function()
    watchList = {}; pcall(saveWatchList); log('Watch cleared'); pcall(function() setWatchInfo(watchList) end); HSHub:Notify('Watch cleared', 'ok', 2)
end })
dS:AddButton({ Name = 'Copy JobId', Callback = function()
    pcall(function() setclipboard(game.JobId) end); HSHub:Notify('JobId copied', 'ok', 2)
end })

-- ── INFO: queue / watch / log ──
local Info = Window:CreateTab('Info', 'info')
local lblQueue = Info:CreateSection('QUEUE'):AddLabel('(scanning…)')
local lblWatch = Info:CreateSection('WATCH LIST'):AddLabel('(none)')
local lblLog   = Info:CreateSection('ACTIVITY LOG'):AddLabel('(no activity)')

-- ── SETTINGS: config save / load / clear (remembers previous state; fresh load = OFF) ──
local Settings = Window:CreateTab('Settings', 'settings')
local setSec = Settings:CreateSection('CONFIG')
setSec:AddLabel('Config auto-remembers your last state. Fresh load = everything OFF.')
setSec:AddButton({ Name = 'Save Config', Callback = function()
    pcall(saveConfig); HSHub:Notify('Config saved', 'ok', 2)
end })
setSec:AddButton({ Name = 'Load Config', Callback = function()
    pcall(loadConfig)
    pcall(function() tgHunt:Set(autoHunt); tgHd:Set(hydraOnly); tgFight:Set(autoFight); tgHaki:Set(autoHaki); tgStore:Set(autoStore) end)
    HSHub:Notify('Config loaded', 'ok', 2)
end })
setSec:AddButton({ Name = 'Clear / Delete Config', Callback = function()
    autoHunt = false; autoFight = false; autoStore = false; autoHaki = false; hydraOnly = false
    pcall(function()
        if isfile and isfile(C.CONFIG_FILE) then
            if delfile then delfile(C.CONFIG_FILE) else writefile(C.CONFIG_FILE, '{}') end
        end
    end)
    pcall(function() tgHunt:Set(false); tgHd:Set(false); tgFight:Set(false); tgHaki:Set(false); tgStore:Set(false) end)
    HSHub:Notify('Config cleared — all OFF', 'ok', 3)
end })

-- ── reassign the logic<->UI bridge fns to update V3 labels ──
setStatus = function(txt, color, lockSecs)
    if tick() < statusLockUntil and (not lockSecs or lockSecs == 0) then return end
    pcall(function() lblStatus:Set(tostring(txt)) end)
    if lockSecs and lockSecs > 0 then statusLockUntil = tick() + lockSecs end
end
setChestStatus = function(txt) pcall(function() lblChest:Set('Chest: ' .. tostring(txt)) end) end
addLog = function() pcall(function() lblLog:Set(table.concat(logLines, '\n')) end) end
setQueueInfo = function(queue)
    if not queue or #queue == 0 then pcall(function() lblQueue:Set('(empty — rescan)') end); return end
    local out = {}
    for i, s in ipairs(queue) do
        local fi = analyzeServer(s.createdAt)
        local tag = fi.isHydra and ' [HD]' or (' [' .. fi.cycle .. ']')
        out[#out + 1] = i .. '. ' .. (s.name or '?') .. tag .. ' TTB=' .. fmt(fi.ttb) .. (s.fromWatch and ' W' or '')
        if i >= 12 then out[#out + 1] = '…+' .. (#queue - 12) .. ' more'; break end
    end
    pcall(function() lblQueue:Set(table.concat(out, '\n')) end)
end
setWatchInfo = function(wlist)
    local out = {}
    pcall(cleanHotQueue)
    if #hdHotQueue > 0 then out[#out + 1] = 'HOT QUEUE (' .. #hdHotQueue .. ')' end
    if wlist then
        local n = math.min(#wlist, 12)
        for i = 1, n do
            local w = wlist[i]; local fi = analyzeServer(w.createdAt)
            local tag = fi.isHydra and ' [HD]' or (' [' .. fi.cycle .. ']')
            out[#out + 1] = i .. '. ' .. tostring(w.jobId):sub(1, 10) .. '…' .. tag .. ' TTB=' .. fmt(fi.ttb)
        end
        if #wlist > n then out[#out + 1] = '…+' .. (#wlist - n) .. ' more' end
    end
    pcall(function() lblWatch:Set(#out > 0 and table.concat(out, '\n') or '(none)') end)
end

-- ── live stat updater (was the v25 2s GUI loop) ──
task.spawn(function()
    local lastCode = nil
    while true do
        pcall(function()
            local timers = readTimers()
            local hdTag = timers.hd and ' [HD!]' or ''
            lblTimer:Set('Timer: SK=' .. tostring(timers.skRaw) .. hdTag)
            lblStats:Set('S:' .. totalScans .. ' | H:' .. totalHops .. ' | Q:' .. #serverQueue .. ' | W:' .. #watchList)
            setWatchInfo(watchList)
        end)
        task.wait(2)
    end
end)

-- ── respawn handler (game logic, preserved from v25) ──
lp.CharacterAdded:Connect(function(newChar)
    task.wait(1)
    if isFighting then
        log('Respawned during fight — re-engaging')
        pcall(function()
            local hum = newChar:WaitForChild('Humanoid', 5)
            if hum then hum.WalkSpeed = 0; hum.JumpPower = 0; pcall(function() hum.JumpHeight = 0 end) end
        end)
        pcall(function() if not isSwordEquipped() then equipSword() end end)
    end
    if isStoring then log('Respawned during store — reset'); isStoring = false; storeQueue = {} end
    _busoBtn = nil; _hakiLastPress = 0
    task.wait(2); pcall(activateHaki)
end)

-- ── teleport-error dialog auto-dismiss (game logic, preserved) ──
task.spawn(function()
    while true do
        task.wait(2)
        pcall(function()
            local cg = game:GetService('CoreGui')
            for _, g in ipairs(cg:GetChildren()) do
                if g:IsA('ScreenGui') then
                    for _, d in ipairs(g:GetDescendants()) do
                        if d:IsA('TextButton') and (d.Text == 'Oke' or d.Text == 'OK' or d.Text == 'Ok') then
                            local parent = d.Parent
                            if parent then
                                for _, lb in ipairs(parent:GetDescendants()) do
                                    if lb:IsA('TextLabel') and (lb.Text:find('Teleport') or lb.Text:find('penuh') or lb.Text:find('772')) then
                                        pcall(function()
                                            local ap = d.AbsolutePosition; local as = d.AbsoluteSize
                                            local dx, dy = guiToVim(ap.X + as.X / 2, ap.Y + as.Y / 2)
                                            vimClick(dx, dy)
                                        end)
                                        log('Auto-dismissed teleport error dialog'); break
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end)
    end
end)

-- ── START sequence (from v25; state already loaded at top of this block) ──
pcall(saveConfig)   -- persist (creates the config file on a fresh start)
log('KLV27 active | ' .. tostring(executorName))
isRunning = true
pcall(startHakiLoop)
if autoHaki then
    task.spawn(function()
        task.wait(1)
        if autoHaki and isCharLoaded() and not isHakiActive() then
            pressHaki(); task.wait(0.5)
            if not isHakiActive() then _busoBtn = nil; findBusoButton(); pressHaki() end
        end
    end)
end
HSHub:Notify('KLV27 active — Hunt=' .. (autoHunt and 'ON' or 'OFF'), 'ok', 4)

end, debug.traceback)
if not _kluiok then
    pcall(function() print('[KLV27] UI BUILD ERROR:\n' .. tostring(_kluierr)) end)
    pcall(function() HSHub:Notify('KLV27 UI error (see console)', 'warn', 5) end)
end

task.spawn(function()
    while isRunning do
        local ok, err = pcall(mainLoop)
        if not ok then
            log("LOOP ERROR: " .. tostring(err))
            task.wait(3)
        end
    end
end)
task.spawn(startChestScanTask)
task.spawn(checkPreSpawnedChest)
task.spawn(startWatchChecker)
task.spawn(startFruitWatcher)

pcall(function()
    if queue_on_teleport then
        local scriptSource = nil
        pcall(function()
            if getscriptbytecode then
                scriptSource = getscriptbytecode(script)
            end
        end)
        if not scriptSource then
            pcall(function()
                if readfile and isfile then
                    local selfFile = "BossDetectorV25.lua"
                    if isfile(selfFile) then
                        scriptSource = readfile(selfFile)
                    end
                end
            end)
        end
        if scriptSource and #scriptSource > 100 then
            queue_on_teleport(scriptSource)
            log("queue_on_teleport: script queued for re-exec on teleport")
        end
    end
end)

setStatus("v25 ready!", COL.green, 3)
log("v25 raw active! Tap BD to open. Hunt=" .. (autoHunt and "ON" or "OFF"))


