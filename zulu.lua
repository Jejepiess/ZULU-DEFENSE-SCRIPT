--==============================================================
--  Zulu Defense | Silent aim via Shoot-arg rewrite (v2.8)
--  Single-file build with Platoboost key verification
--
--  LeftAlt = toggle aim      RightShift = unload
--  Platoboost service: 40453
--==============================================================
if type(getgenv) == "table" and getgenv().ZSA_Unload then pcall(getgenv().ZSA_Unload) end

local SG      = game:GetService("StarterGui")
local UIS     = game:GetService("UserInputService")
local Players = game:GetService("Players")

--! configuration -------------------------------------------------
local SERVICE   = 40453
local SECRET    = "b3e8a889-97ef-475f-84b5-7d2671e611a0"
local KEYFILE   = "ZSA_key.txt"
local USE_NONCE = true
local SKIP_SAVED_KEY = false   -- true = always ask for a key

local fRequest = request or http_request or syn_request
local fSetClip = setclipboard or toclipboard or (syn and syn.write_clipboard)
local fHwid    = gethwid or function() return tostring(Players.LocalPlayer.UserId) end
local fChar, fSub, fTime = string.char, string.sub, os.time
local fRandom, fFloor, fTostr = math.random, math.floor, tostring

if not fRequest then warn("[ZSA] executor has no request/http_request - key check will fail") end

local function notify(text)
    pcall(function()
        SG:SetCore("SendNotification", { Title = "ZSA", Text = tostring(text), Duration = 4 })
    end)
end

--! json library / cryptography library ----------------------------
local a=2^32;local b=a-1;local function c(d,e)local f,g=0,1;while d~=0 or e~=0 do local h,i=d%2,e%2;local j=(h+i)%2;f=f+j*g;d=math.floor(d/2)e=math.floor(e/2)g=g*2 end;return f%a end;local function k(d,e,l,...)local m;if e then d=d%a;e=e%a;m=c(d,e)if l then m=k(m,l,...)end;return m elseif d then return d%a else return 0 end end;local function n(d,e,l,...)local m;if e then d=d%a;e=e%a;m=(d+e-c(d,e))/2;if l then m=n(m,l,...)end;return m elseif d then return d%a else return b end end;local function o(p)return b-p end;local function q(d,r)if r<0 then return lshift(d,-r)end;return math.floor(d%2^32/2^r)end;local function s(p,r)if r>31 or r<-31 then return 0 end;return q(p%a,r)end;local function lshift(d,r)if r<0 then return s(d,-r)end;return d*2^r%2^32 end;local function t(p,r)p=p%a;r=r%32;local u=n(p,2^r-1)return s(p,r)+lshift(u,32-r)end;local v={0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2}local function w(x)return string.gsub(x,".",function(l)return string.format("%02x",string.byte(l))end)end;local function y(z,A)local x=""for B=1,A do local C=z%256;x=string.char(C)..x;z=(z-C)/256 end;return x end;local function D(x,B)local A=0;for B=B,B+3 do A=A*256+string.byte(x,B)end;return A end;local function E(F,G)local H=64-(G+9)%64;G=y(8*G,8)F=F.."\128"..string.rep("\0",H)..G;assert(#F%64==0)return F end;local function I(J)J[1]=0x6a09e667;J[2]=0xbb67ae85;J[3]=0x3c6ef372;J[4]=0xa54ff53a;J[5]=0x510e527f;J[6]=0x9b05688c;J[7]=0x1f83d9ab;J[8]=0x5be0cd19;return J end;local function K(F,B,J)local L={}for M=1,16 do L[M]=D(F,B+(M-1)*4)end;for M=17,64 do local N=L[M-15]local O=k(t(N,7),t(N,18),s(N,3))N=L[M-2]L[M]=(L[M-16]+O+L[M-7]+k(t(N,17),t(N,19),s(N,10)))%a end;local d,e,l,P,Q,R,S,T=J[1],J[2],J[3],J[4],J[5],J[6],J[7],J[8]for B=1,64 do local O=k(t(d,2),t(d,13),t(d,22))local U=k(n(d,e),n(d,l),n(e,l))local V=(O+U)%a;local W=k(t(Q,6),t(Q,11),t(Q,25))local X=k(n(Q,R),n(o(Q),S))local Y=(T+W+X+v[B]+L[B])%a;T=S;S=R;R=Q;Q=(P+Y)%a;P=l;l=e;e=d;d=(Y+V)%a end;J[1]=(J[1]+d)%a;J[2]=(J[2]+e)%a;J[3]=(J[3]+l)%a;J[4]=(J[4]+P)%a;J[5]=(J[5]+Q)%a;J[6]=(J[6]+R)%a;J[7]=(J[7]+S)%a;J[8]=(J[8]+T)%a end;local function Z(F)F=E(F,#F)local J=I({})for B=1,#F,64 do K(F,B,J)end;return w(y(J[1],4)..y(J[2],4)..y(J[3],4)..y(J[4],4)..y(J[5],4)..y(J[6],4)..y(J[7],4)..y(J[8],4))end;local e;local l={["\\"]="\\",["\""]="\"",["\b"]="b",["\f"]="f",["\n"]="n",["\r"]="r",["\t"]="t"}local P={["/"]="/"}for Q,R in pairs(l)do P[R]=Q end;local S=function(T)return"\\"..(l[T]or string.format("u%04x",T:byte()))end;local B=function(M)return"null"end;local v=function(M,z)local _={}z=z or{}if z[M]then error("circular reference")end;z[M]=true;if rawget(M,1)~=nil or next(M)==nil then local A=0;for Q in pairs(M)do if type(Q)~="number"then error("invalid table: mixed or invalid key types")end;A=A+1 end;if A~=#M then error("invalid table: sparse array")end;for a0,R in ipairs(M)do table.insert(_,e(R,z))end;z[M]=nil;return"["..table.concat(_,",").."]"else for Q,R in pairs(M)do if type(Q)~="string"then error("invalid table: mixed or invalid key types")end;table.insert(_,e(Q,z)..":"..e(R,z))end;z[M]=nil;return"{"..table.concat(_,",").."}"end end;local g=function(M)return'"'..M:gsub('[%z\1-\31\\"]',S)..'"'end;local a1=function(M)if M~=M or M<=-math.huge or M>=math.huge then error("unexpected number value '"..tostring(M).."'")end;return string.format("%.14g",M)end;local j={["nil"]=B,["table"]=v,["string"]=g,["number"]=a1,["boolean"]=tostring}e=function(M,z)local x=type(M)local a2=j[x]if a2 then return a2(M,z)end;error("unexpected type '"..x.."'")end;local a3=function(M)return e(M)end;local a4;local N=function(...)local _={}for a0=1,select("#",...)do _[select(a0,...)]=true end;return _ end;local L=N(" ","\t","\r","\n")local p=N(" ","\t","\r","\n","]","}",",")local a5=N("\\","/",'"',"b","f","n","r","t","u")local m=N("true","false","null")local a6={["true"]=true,["false"]=false,["null"]=nil}local a7=function(a8,a9,aa,ab)for a0=a9,#a8 do if aa[a8:sub(a0,a0)]~=ab then return a0 end end;return#a8+1 end;local ac=function(a8,a9,J)local ad=1;local ae=1;for a0=1,a9-1 do ae=ae+1;if a8:sub(a0,a0)=="\n"then ad=ad+1;ae=1 end end;error(string.format("%s at line %d col %d",J,ad,ae))end;local af=function(A)local a2=math.floor;if A<=0x7f then return string.char(A)elseif A<=0x7ff then return string.char(a2(A/64)+192,A%64+128)elseif A<=0xffff then return string.char(a2(A/4096)+224,a2(A%4096/64)+128,A%64+128)elseif A<=0x10ffff then return string.char(a2(A/262144)+240,a2(A%262144/4096)+128,a2(A%4096/64)+128,A%64+128)end;error(string.format("invalid unicode codepoint '%x'",A))end;local ag=function(ah)local ai=tonumber(ah:sub(1,4),16)local aj=tonumber(ah:sub(7,10),16)if aj then return af((ai-0xd800)*0x400+aj-0xdc00+0x10000)else return af(ai)end end;local ak=function(a8,a0)local _=""local al=a0+1;local Q=al;while al<=#a8 do local am=a8:byte(al)if am<32 then ac(a8,al,"control character in string")elseif am==92 then _=_..a8:sub(Q,al-1)al=al+1;local T=a8:sub(al,al)if T=="u"then local an=a8:match("^[dD][89aAbB]%x%x\\u%x%x%x%x",al+1)or a8:match("^%x%x%x%x",al+1)or ac(a8,al-1,"invalid unicode escape in string")_=_..ag(an)al=al+#an else if not a5[T]then ac(a8,al-1,"invalid escape char '"..T.."' in string")end;_=_..P[T]end;Q=al+1 elseif am==34 then _=_..a8:sub(Q,al-1)return _,al+1 end;al=al+1 end;ac(a8,a0,"expected closing quote for string")end;local ao=function(a8,a0)local am=a7(a8,a0,p)local ah=a8:sub(a0,am-1)local A=tonumber(ah)if not A then ac(a8,a0,"invalid number '"..ah.."'")end;return A,am end;local ap=function(a8,a0)local am=a7(a8,a0,p)local aq=a8:sub(a0,am-1)if not m[aq]then ac(a8,a0,"invalid literal '"..aq.."'")end;return a6[aq],am end;local ar=function(a8,a0)local _={}local A=1;a0=a0+1;while 1 do local am;a0=a7(a8,a0,L,true)if a8:sub(a0,a0)=="]"then a0=a0+1;break end;am,a0=a4(a8,a0)_[A]=am;A=A+1;a0=a7(a8,a0,L,true)local as=a8:sub(a0,a0)a0=a0+1;if as=="]"then break end;if as~=","then ac(a8,a0,"expected ']' or ','")end end;return _,a0 end;local at=function(a8,a0)local _={}a0=a0+1;while 1 do local au,M;a0=a7(a8,a0,L,true)if a8:sub(a0,a0)=="}"then a0=a0+1;break end;if a8:sub(a0,a0)~='"'then ac(a8,a0,"expected string for key")end;au,a0=a4(a8,a0)a0=a7(a8,a0,L,true)if a8:sub(a0,a0)~=":"then ac(a8,a0,"expected ':' after key")end;a0=a7(a8,a0+1,L,true)M,a0=a4(a8,a0)_[au]=M;a0=a7(a8,a0,L,true)local as=a8:sub(a0,a0)a0=a0+1;if as=="}"then break end;if as~=","then ac(a8,a0,"expected '}' or ','")end end;return _,a0 end;local av={['"']=ak,["0"]=ao,["1"]=ao,["2"]=ao,["3"]=ao,["4"]=ao,["5"]=ao,["6"]=ao,["7"]=ao,["8"]=ao,["9"]=ao,["-"]=ao,["t"]=ap,["f"]=ap,["n"]=ap,["["]=ar,["{"]=at}a4=function(a8,a9)local as=a8:sub(a9,a9)local a2=av[as]if a2 then return a2(a8,a9)end;ac(a8,a9,"unexpected character '"..as.."'")end;local aw=function(a8)if type(a8)~="string"then error("expected argument of type string, got "..type(a8))end;local _,a9=a4(a8,a7(a8,1,L,true))a9=a7(a8,a9,L,true)if a9<=#a8 then ac(a8,a9,"trailing garbage")end;return _ end;
local lEncode, lDecode, lDigest = a3, aw, Z

--! platoboost core -----------------------------------------------
local cachedLink, cachedAt = "", 0
local host = "https://api.platoboost.com"
do
    local okR, r = pcall(fRequest, { Url = host .. "/public/connectivity", Method = "GET" })
    if not okR or not r or (r.StatusCode ~= 200 and r.StatusCode ~= 429) then
        host = "https://api.platoboost.net"
    end
end

local function cacheLink()
    if cachedLink ~= "" and cachedAt + 600 > fTime() then return true, cachedLink end
    local ok, r = pcall(fRequest, {
        Url = host .. "/public/start",
        Method = "POST",
        Body = lEncode({ service = SERVICE, identifier = lDigest(fTostr(fHwid())) }),
        Headers = { ["Content-Type"] = "application/json" },
    })
    if not ok or not r then return false, "network error" end
    if r.StatusCode == 429 then return false, "rate limited, wait 20s" end
    if r.StatusCode ~= 200 then return false, "server error " .. fTostr(r.StatusCode) end
    local okD, d = pcall(lDecode, r.Body)
    if not okD or not d.success then return false, "failed to cache link" end
    cachedLink, cachedAt = d.data.url, fTime()
    return true, cachedLink
end

local function genNonce()
    local s = ""
    for _ = 1, 16 do s = s .. fChar(fFloor(fRandom() * 26) + 97) end
    return s
end

local function redeemKey(key)
    local nonce = genNonce()
    local body = { identifier = lDigest(fTostr(fHwid())), key = key }
    if USE_NONCE then body.nonce = nonce end
    local ok, r = pcall(fRequest, {
        Url = host .. "/public/redeem/" .. fTostr(SERVICE),
        Method = "POST",
        Body = lEncode(body),
        Headers = { ["Content-Type"] = "application/json" },
    })
    if not ok or not r then return false, "network error" end
    if r.StatusCode == 429 then return false, "rate limited, wait 20s" end
    if r.StatusCode ~= 200 then return false, "server error " .. fTostr(r.StatusCode) end
    local okD, d = pcall(lDecode, r.Body)
    if not okD then return false, "bad response" end
    if d.success then
        if d.data.valid then
            if USE_NONCE and d.data.hash ~= lDigest("true-" .. nonce .. "-" .. SECRET) then
                return false, "integrity fail"
            end
            return true
        end
        return false, "key invalid"
    end
    if fSub(d.message or "", 1, 27) == "unique constraint violation" then
        return false, "key already active, wait for expiry"
    end
    return false, d.message or "rejected"
end

local inFlight = false
local function verifyKey(key)
    if inFlight then return false, "slow down" end
    inFlight = true
    local nonce = genNonce()
    local url = host .. "/public/whitelist/" .. fTostr(SERVICE)
        .. "?identifier=" .. lDigest(fTostr(fHwid())) .. "&key=" .. key
    if USE_NONCE then url = url .. "&nonce=" .. nonce end
    local ok, r = pcall(fRequest, { Url = url, Method = "GET" })
    inFlight = false
    if not ok or not r then return false, "network error" end
    if r.StatusCode == 429 then return false, "rate limited, wait 20s" end
    if r.StatusCode ~= 200 then return false, "server error " .. fTostr(r.StatusCode) end
    local okD, d = pcall(lDecode, r.Body)
    if not okD then return false, "bad response" end
    if not d.success then return false, d.message or "rejected" end
    if d.data.valid then
        if USE_NONCE and d.data.hash ~= lDigest("true-" .. nonce .. "-" .. SECRET) then
            return false, "integrity fail"
        end
        return true
    end
    if fSub(key, 1, 4) == "KEY_" then return redeemKey(key) end
    return false, "key invalid"
end

--! ===============================================================
--!  PAYLOAD — runs only after a valid key
--! ===============================================================
local booted = false

local function boot()
--==============================================================
--  Zulu Defense | Silent aim via Shoot-arg rewrite  (v2.8)
--  LeftAlt = toggle. RightShift or UNLOAD = unload.
--==============================================================
if type(getgenv) == "table" and getgenv().ZSA_Unload then pcall(getgenv().ZSA_Unload) end

local Players = game:GetService("Players")
local UIS     = game:GetService("UserInputService")
local RS      = game:GetService("ReplicatedStorage")
local WS      = game:GetService("Workspace")
local RunSvc  = game:GetService("RunService")
local Stats   = game:GetService("Stats")
local LP      = Players.LocalPlayer

local CFG = {
    enabled = false, key = Enum.KeyCode.LeftAlt, toggleMode = true,
    fov = 90, range = 900, maxAng = 60,
    aimPart = "TORSO", originMode = "HANDLE",
    centerBias = 0.6, verify = true, bypass = false,
    argMode = "POINT", snapChar = true,
    forceHit = true, missFlag = true,
    extend = 0, minCast = 0, endpointCap = 2000,
    pinOrigin = true, deep = true,
    pingLead = true, pingFactor = 0.7, leadMax = 20, bulletSpeed = 600,
    wallCheck = false, autoReload = false, reloadAfter = 6,
    holdTime = 0.14,
    log = true, dump = true, sigAll = false,
}

local S = { shots = 0, rewritten = 0, fallbacks = 0, suppressed = 0, skipped = 0, reverified = 0,
            errors = 0, built = 0, flagged = 0, last = "-", lastRewrite = 0,
            dump = {}, awaitingKey = false, sigCount = 0 }

local dead = false
local conns = {}
local function track(c) table.insert(conns, c); return c end

local unload

local function char() local c = LP.Character; return c end
local function hrp() local c = char(); return c and c:FindFirstChild("HumanoidRootPart") end
local function head() local c = char(); return c and (c:FindFirstChild("Head") or c:FindFirstChild("HumanoidRootPart")) end
local function ping()
    local ok, v = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    return (ok and tonumber(v)) or 0
end
local function log(...) if CFG.log then print("[ZSA]", ...) end end
local function record(s)
    if not CFG.dump then return end
    table.insert(S.dump, s)
    if #S.dump > 320 then table.remove(S.dump, 1) end
end

local MUZZLE_NAMES = { "Muzzle", "FirePoint", "MuzzlePoint", "Tip", "Barrel" }

local function findMuzzle(tool)
    if not tool then return nil end
    for _, name in ipairs(MUZZLE_NAMES) do
        local ok, a = pcall(function() return tool:FindFirstChild(name, true) end)
        if ok and a then
            if a:IsA("Attachment") then return a.WorldPosition, "att:" .. name end
            if a:IsA("BasePart") then return a.Position, "part:" .. name end
        end
    end
    local okH, h = pcall(function() return tool:FindFirstChild("Handle", true) end)
    if okH and h and h:IsA("BasePart") then return h.Position, "handle" end
    if tool.PrimaryPart then return tool.PrimaryPart.Position, "primary" end
    local okD, desc = pcall(function() return tool:GetDescendants() end)
    if okD then
        for _, d in ipairs(desc) do
            if d:IsA("BasePart") then return d.Position, "part:" .. d.Name end
        end
    end
end

local function equippedTool()
    local c = char(); if not c then return nil end
    for _, ch in ipairs(c:GetChildren()) do
        if ch:IsA("Tool") then return ch end
    end
end

local function pickOrigin(tbl)
    local mode = CFG.originMode
    if mode == "HANDLE" then
        local p, name = findMuzzle(tbl and tbl.Tool)
        if not p then p, name = findMuzzle(equippedTool()) end
        if p then return p, name end
    elseif mode == "HRP" then
        local h = hrp(); if h then return h.Position, "hrp" end
    elseif mode == "CAMERA" then
        local cam = WS.CurrentCamera; if cam then return cam.CFrame.Position, "cam" end
    end
    local hd = head()
    if hd then return hd.Position + Vector3.new(0, 0.2, 0), "head" end
end

local function describe(v, h, depth)
    local t = typeof(v)
    if t == "Vector3" then
        return ("V3(%.1f,%.1f,%.1f d=%.1f)"):format(v.X, v.Y, v.Z, h and (v - h.Position).Magnitude or 0)
    elseif t == "CFrame" then
        local lv = v.LookVector
        return ("CF(p=%.1f,%.1f,%.1f l=%.2f,%.2f,%.2f)"):format(v.X, v.Y, v.Z, lv.X, lv.Y, lv.Z)
    elseif t == "table" and (depth or 0) < 2 then
        local bits = {}
        pcall(function()
            for k, val in pairs(v) do
                if #bits >= 12 then bits[#bits + 1] = "…" break end
                bits[#bits + 1] = tostring(k) .. "=" .. describe(val, h, (depth or 0) + 1)
            end
        end)
        return "{" .. table.concat(bits, " ") .. "}"
    elseif t == "Instance" then
        local ok, nm = pcall(function() return v:GetFullName() end)
        return "I:" .. (ok and nm or "?")
    end
    return t .. ":" .. tostring(v)
end

local function argSig(...)
    local n = select("#", ...)
    local h = hrp()
    local parts = {}
    for i = 1, n do parts[i] = describe((select(i, ...)), h, 0) end
    return table.concat(parts, "  ")
end

local function probe(cam, v)
    local cp = cam.CFrame.Position
    local lv = cam.CFrame.LookVector
    local d = v - cp
    local ang = 999
    if d.Magnitude > 0.1 then
        ang = math.deg(math.acos(math.clamp(lv:Dot(d.Unit), -1, 1)))
    end
    return d.Magnitude, v.Magnitude, ang
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

-- ---------- target cache ----------
local cache = {}
local cacheAt = 0

local function rebuildCache()
    local list = {}
    local ok = pcall(function()
        for _, m in ipairs(WS:GetDescendants()) do
            if m:IsA("Model") then
                local hum = m:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 and not Players:GetPlayerFromCharacter(m) then
                    list[#list + 1] = m
                end
            end
        end
    end)
    if ok then cache = list end
end

-- ---------- target ----------
local function pickPart(model, o, look)
    if CFG.aimPart == "HEAD" then
        return model:FindFirstChild("Head") or model.PrimaryPart
    elseif CFG.aimPart == "TORSO" then
        return model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
            or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    end
    local best, bd = nil, -2
    for _, p in ipairs(model:GetChildren()) do
        if p:IsA("BasePart") then
            local dot = look:Dot((p.Position - o).Unit)
            if dot > bd then bd, best = dot, p end
        end
    end
    return best or model.PrimaryPart
end

local function scanTarget(o, look)
    local cosHalf = math.cos(math.rad(CFG.fov * 0.5))
    local best, bestScore = nil, -math.huge
    local my = char()
    for _, m in ipairs(cache) do
        if m.Parent and m ~= my then
            local hum = m:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local part = pickPart(m, o, look)
                if part then
                    local d = part.Position - o
                    local dist = d.Magnitude
                    if dist > 0.5 and dist <= CFG.range then
                        local dot = look:Dot(d / dist)
                        if dot >= cosHalf then
                            local score = dot * 1000 - dist * 0.05
                            if score > bestScore then bestScore, best = score, m end
                        end
                    end
                end
            end
        end
    end
    return best
end

local function aimPoint(o, model, look)
    local part = pickPart(model, o, look)
    if not part then return nil end
    local target = part.Position
    local d = target - o

    rayParams.FilterDescendantsInstances = { char() }
    local hit = WS:Raycast(o, d, rayParams)
    local hitOk = hit and hit.Instance:IsDescendantOf(model)

    if hitOk then
        target = hit.Position:Lerp(part.Position, CFG.centerBias)
    elseif CFG.wallCheck then
        return nil
    end

    local dist = (target - o).Magnitude
    if CFG.pingLead then
        local vel = part.AssemblyLinearVelocity
        if vel and vel.Magnitude > 1 then
            local tof = dist / math.max(CFG.bulletSpeed, 1) + ping() / 1000
            local lead = vel * tof * CFG.pingFactor
            if lead.Magnitude > CFG.leadMax then lead = lead.Unit * CFG.leadMax end
            target = target + lead
        end
    end
    return target, part, hitOk
end

-- ---------- character snap ----------
local snapConn, snapToken = nil, 0
local function aimCharacter(pos)
    local h, c = hrp(), char(); if not h then return end
    local hum = c:FindFirstChildOfClass("Humanoid")
    snapToken = snapToken + 1
    local my = snapToken
    local origRot = h.CFrame.Rotation
    local origAuto = hum and hum.AutoRotate
    if hum then hum.AutoRotate = false end

    local function set()
        local cur = h.Position
        h.CFrame = CFrame.lookAt(cur, Vector3.new(pos.X, cur.Y, pos.Z))
    end
    set()

    if snapConn then snapConn:Disconnect() end
    snapConn = RunSvc.Heartbeat:Connect(function()
        if my ~= snapToken or dead then return end
        if h.Parent then set() end
    end)

    task.delay(CFG.holdTime, function()
        if my ~= snapToken then return end
        if snapConn then snapConn:Disconnect(); snapConn = nil end
        if hum then hum.AutoRotate = origAuto end
        if h and h.Parent then h.CFrame = CFrame.new(h.Position) * origRot end
    end)
end

-- ---------- rewrite ----------
local unpack = table.unpack or unpack

local function classify(a, anchor)
    local mag = a.Magnitude
    if mag <= 2 then return "DIR" end
    if anchor and (a - anchor).Magnitude < 15 then return "ORG" end
    return "POS"
end

local function argRange(v, castFrom)
    local mag
    if CFG.argMode == "OFFSET" then
        mag = v.Magnitude
    else
        mag = (v - castFrom).Magnitude
    end
    mag = math.max(mag + CFG.extend, 1)
    return math.min(mag, CFG.endpointCap)
end

local function rewriteValue(v, ctx, touched, path)
    local t = typeof(v)
    if t == "Vector3" then
        local kind = classify(v, ctx.anchor)
        if kind == "DIR" then
            table.insert(touched, path .. "=dir"); return ctx.dir * v.Magnitude
        elseif kind == "POS" then
            local mag = argRange(v, ctx.castFrom)
            table.insert(touched, ("%s=pos%d"):format(path, math.floor(mag)))
            if CFG.argMode == "OFFSET" then return ctx.dir * mag end
            return ctx.castFrom + ctx.dir * mag
        elseif kind == "ORG" and CFG.pinOrigin then
            table.insert(touched, path .. "=org"); return ctx.castFrom
        end
    elseif t == "CFrame" then
        local mag = argRange(v.Position, ctx.castFrom)
        table.insert(touched, ("%s=cf%d"):format(path, math.floor(mag)))
        return CFrame.lookAt(ctx.castFrom, ctx.castFrom + ctx.dir * mag)
    end
    return nil
end

local function walkTable(tbl, ctx, touched, path, depth)
    if depth > 3 then return end
    pcall(function()
        for k, v in pairs(tbl) do
            if #touched >= 20 then return end
            local p = path .. "." .. tostring(k)
            local nv = rewriteValue(v, ctx, touched, p)
            if nv ~= nil then
                pcall(function() tbl[k] = nv end)
            elseif typeof(v) == "table" then
                walkTable(v, ctx, touched, p, depth + 1)
            end
        end
    end)
end

-- ---------- hit table ----------
local function findHitArg(args)
    for i = 1, #args do
        local a = args[i]
        if typeof(a) == "table" then
            for _, e in pairs(a) do
                if typeof(e) == "table" and e.Instance ~= nil and e.Position ~= nil then
                    return i, e
                end
            end
        end
    end
end

-- returns "none" | "empty" | "pop" | "build"
local function applyHit(args, idx, entry, part, point, dir)
    if not idx then return "none" end
    local t = args[idx]
    if typeof(t) ~= "table" then return "none" end
    local e = entry
    local built = false
    if not e then
        if not CFG.forceHit then return "empty" end
        e = {}
        t[1] = e
        built = true
    end
    pcall(function()
        e.Instance = part
        e.Material = part.Material
        e.Normal = dir
        e.Position = point
    end)
    if built then S.built = S.built + 1; return "build" end
    return "pop"
end

local function setVerdict(args, hitIdx, built)
    if not (CFG.missFlag and built) then return false end
    local flipped = false
    for i = 1, #args do
        if i ~= hitIdx then
            local v = args[i]
            if type(v) == "number" and v == 1 then
                args[i] = 0
                flipped = true
            end
        end
    end
    if flipped then S.flagged = S.flagged + 1 end
    return flipped
end

local function flagsOf(tbl)
    local f = ""
    if typeof(tbl) == "table" then
        if tbl.clientCanFire == false then f = f .. "ccf " end
        if tbl.Cycle == true then f = f .. "cyc " end
    end
    return f
end

local function noteSig(args, cam, castFrom, originName)
    if not (CFG.sigAll or S.sigCount < 8) then return end
    S.sigCount = S.sigCount + 1
    local probeStr = ""
    for i = 1, #args do
        local a = args[i]
        if typeof(a) == "Vector3" then
            local fromCam, raw, ang = probe(cam, a)
            probeStr = ("ARG%d fromCam=%.1f raw=%.1f angCam=%.2f"):format(i, fromCam, raw, ang)
            break
        end
    end
    local okS, sig = pcall(argSig, unpack(args))
    if okS then
        record(("SIG %.2f %s  [%s origin=%s]"):format(os.clock() % 100, probeStr, originName, sig))
    end
end

local function handleShoot(self, ...)
    local t0 = os.clock()
    local args = { ... }
    local h = hrp(); if not h then S.fallbacks = S.fallbacks + 1; return nil end
    local cam = WS.CurrentCamera; if not cam then S.fallbacks = S.fallbacks + 1; return nil end
    local look = cam.CFrame.LookVector

    local flags = flagsOf(args[1])
    local castFrom, originName = pickOrigin(args[1])
    if not castFrom then S.fallbacks = S.fallbacks + 1; return nil end

    local hd = head()
    local off = hd and (castFrom - hd.Position).Magnitude or 0

    noteSig(args, cam, castFrom, tostring(originName))

    local hitIdx, hitEntry = findHitArg(args)

    local model = scanTarget(castFrom, look)
    if not model then S.fallbacks = S.fallbacks + 1; return nil end
    local target, part, hitOk = aimPoint(castFrom, model, look)
    if not target then S.fallbacks = S.fallbacks + 1; return nil end

    local delta = target - castFrom
    local dist = delta.Magnitude
    if dist < 1 then S.fallbacks = S.fallbacks + 1; return nil end
    local dir = delta / dist

    local reverified = false
    if CFG.verify and not hitOk then
        reverified = true
        target = part.Position
        delta = target - castFrom
        dist = delta.Magnitude
        if dist < 1 then S.fallbacks = S.fallbacks + 1; return nil end
        dir = delta / dist
    end

    local ang = math.deg(math.acos(math.clamp(look:Dot(dir), -1, 1)))
    local stamp = ("%.2f argc=%d"):format(os.clock() % 100, select("#", ...))

    if ang > CFG.maxAng then
        S.skipped = S.skipped + 1
        S.last = ("%s skip %.0fdeg %.0fm"):format(model.Name, ang, dist)
        record(stamp .. ("  SKIP ang=%.1f dist=%.0f %s"):format(ang, dist, model.Name))
        return nil
    end

    local ctx = { castFrom = castFrom, dir = dir, anchor = h.Position }
    local touched = {}
    for i = 1, #args do
        if i ~= hitIdx then
            local a = args[i]
            local nv = rewriteValue(a, ctx, touched, tostring(i))
            if nv ~= nil then
                args[i] = nv
            elseif CFG.deep and typeof(a) == "table" then
                walkTable(a, ctx, touched, tostring(i), 0)
            end
        end
    end

    local hitMode = "none"
    local mf = false
    if hitIdx then
        hitMode = applyHit(args, hitIdx, hitEntry, part, target, dir)
        mf = setVerdict(args, hitIdx, hitMode == "build")
    end

    if #touched == 0 then S.suppressed = S.suppressed + 1 end

    local ms = (os.clock() - t0) * 1000
    S.shots = S.shots + 1
    S.rewritten = S.rewritten + 1
    if reverified then S.reverified = S.reverified + 1 end
    S.lastRewrite = os.clock()
    S.last = ("%s/%s %.1fdeg %.0fm"):format(model.Name, part and part.Name or "?", ang, dist)
    record(stamp .. "  REWRITE " .. table.concat(touched, ",")
        .. (" %s off=%.2f%s%s ms=%.1f hit=%s%s -> "):format(
            originName, off, reverified and " REV" or "", flags, ms, hitMode, mf and "+mf" or "")
        .. model.Name .. "/" .. (part and part.Name or "?")
        .. (" ang=%.1f dist=%.0f"):format(ang, dist))

    if CFG.snapChar then aimCharacter(target) end

    if CFG.autoReload and S.shots % CFG.reloadAfter == 0 then task.defer(function()
        local ev = RS:FindFirstChild("ServerEvents")
        local r = ev and ev:FindFirstChild("Reload")
        if r then pcall(function() r:InvokeServer() end) end
    end) end

    if CFG.bypass then return nil end
    return args
end

-- ---------- hook ----------
local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall
setreadonly(mt, false)
mt.__namecall = newcclosure(function(self, ...)
    if dead then return oldNamecall(self, ...) end
    local method = getnamecallmethod()
    if CFG.enabled and (method == "FireServer" or method == "InvokeServer") and typeof(self) == "Instance" then
        local ok, full = pcall(function() return self:GetFullName() end)
        if ok and full and full:match("ServerEvents%.Shoot$") then
            local okH, outArgs = pcall(handleShoot, self, ...)
            if okH and outArgs then
                return oldNamecall(self, unpack(outArgs))
            elseif not okH then
                S.errors = S.errors + 1
                record("HOOKERR " .. tostring(outArgs))
            end
        end
    end
    return oldNamecall(self, ...)
end)
setreadonly(mt, true)

-- ---------- ring ----------
local ringGui = Instance.new("ScreenGui")
ringGui.Name = "ZSA_ring"; ringGui.ResetOnSpawn = false; ringGui.IgnoreGuiInset = true
ringGui.Parent = (gethui and gethui()) or game:GetService("CoreGui")

local ring = Instance.new("Frame")
ring.AnchorPoint = Vector2.new(0.5, 0.5); ring.Position = UDim2.fromScale(0.5, 0.5)
ring.BackgroundTransparency = 1; ring.BorderSizePixel = 0; ring.Visible = false
ring.Parent = ringGui
Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
local ringStroke = Instance.new("UIStroke", ring)
ringStroke.Color = Color3.fromRGB(120, 190, 255); ringStroke.Thickness = 1.5; ringStroke.Transparency = 0.35

track(RunSvc.RenderStepped:Connect(function()
    local cam = WS.CurrentCamera
    if not cam then return end
    ring.Visible = CFG.enabled
    if not CFG.enabled then return end
    local vh = cam.ViewportSize.Y
    local r = math.tan(math.rad(CFG.fov * 0.5)) / math.tan(math.rad(cam.FieldOfView * 0.5)) * (vh * 0.5)
    ring.Size = UDim2.fromOffset(r * 2, r * 2)
end))

-- ---------- gui ----------
local gui = Instance.new("ScreenGui")
gui.Name = "ZSA"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true
gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")

local f = Instance.new("Frame")
f.Size = UDim2.fromOffset(240, 590); f.Position = UDim2.new(0, 20, 0.1, 0)
f.BackgroundColor3 = Color3.fromRGB(20, 22, 26); f.BorderSizePixel = 0; f.Active = true
f.Parent = gui
Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
local st = Instance.new("UIStroke", f); st.Color = Color3.fromRGB(120, 190, 255)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 28); title.BackgroundColor3 = Color3.fromRGB(32, 36, 42)
title.BorderSizePixel = 0; title.Text = "  SILENT AIM v2.8"
title.Font, title.TextSize = Enum.Font.GothamBold, 12
title.TextColor3 = Color3.fromRGB(120, 190, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = f
Instance.new("UICorner", title).CornerRadius = UDim.new(0, 8)

local list = Instance.new("Frame")
list.Size = UDim2.new(1, -16, 1, -122); list.Position = UDim2.new(0, 8, 0, 34)
list.BackgroundTransparency = 1; list.Parent = f
local lay = Instance.new("UIListLayout", list); lay.Padding = UDim.new(0, 5)

local info = Instance.new("TextLabel")
info.Size = UDim2.new(1, -16, 0, 44); info.Position = UDim2.new(0, 8, 1, -50)
info.BackgroundTransparency = 1; info.Font, info.TextSize = Enum.Font.Code, 10
info.TextWrapped = true; info.TextXAlignment = Enum.TextXAlignment.Left
info.TextColor3 = Color3.fromRGB(140, 150, 160); info.Text = "idle"
info.Parent = f

local function btn(text, order, col, cb, h)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, h or 24); b.BackgroundColor3 = col; b.BorderSizePixel = 0
    b.Font, b.TextSize = Enum.Font.GothamSemibold, 11
    b.TextColor3 = Color3.fromRGB(230, 235, 240); b.Text = text; b.LayoutOrder = order
    b.Parent = list
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    b.MouseButton1Click:Connect(cb)
    return b
end

local aimBtn
local function paintAim()
    aimBtn.Text = CFG.enabled and "AIM: ON" or "AIM: OFF"
    aimBtn.BackgroundColor3 = CFG.enabled and Color3.fromRGB(45, 150, 90) or Color3.fromRGB(45, 55, 70)
end
aimBtn = btn("AIM: OFF", 1, Color3.fromRGB(45, 55, 70), function()
    CFG.enabled = not CFG.enabled; paintAim()
end, 28)

local partBtn
partBtn = btn("PART: TORSO", 2, Color3.fromRGB(45, 90, 150), function()
    CFG.aimPart = ({ HEAD = "TORSO", TORSO = "NEAREST", NEAREST = "HEAD" })[CFG.aimPart]
    partBtn.Text = "PART: " .. CFG.aimPart
end)

local orgBtn
orgBtn = btn("ORIGIN: HANDLE", 3, Color3.fromRGB(45, 90, 150), function()
    CFG.originMode = ({ HANDLE = "HRP", HRP = "HEAD", HEAD = "CAMERA", CAMERA = "HANDLE" })[CFG.originMode]
    orgBtn.Text = "ORIGIN: " .. CFG.originMode
end)

local leadBtn
leadBtn = btn("PING LEAD: ON", 4, Color3.fromRGB(45, 120, 90), function()
    CFG.pingLead = not CFG.pingLead
    leadBtn.Text = "PING LEAD: " .. (CFG.pingLead and "ON" or "OFF")
    leadBtn.BackgroundColor3 = CFG.pingLead and Color3.fromRGB(45, 120, 90) or Color3.fromRGB(45, 55, 70)
end)

local verBtn
verBtn = btn("VERIFY: ON", 5, Color3.fromRGB(45, 120, 90), function()
    CFG.verify = not CFG.verify
    verBtn.Text = "VERIFY: " .. (CFG.verify and "ON" or "OFF")
    verBtn.BackgroundColor3 = CFG.verify and Color3.fromRGB(45, 120, 90) or Color3.fromRGB(45, 55, 70)
end)

local bypBtn
bypBtn = btn("BYPASS: OFF", 6, Color3.fromRGB(45, 55, 70), function()
    CFG.bypass = not CFG.bypass
    bypBtn.Text = "BYPASS: " .. (CFG.bypass and "ON" or "OFF")
    bypBtn.BackgroundColor3 = CFG.bypass and Color3.fromRGB(160, 120, 45) or Color3.fromRGB(45, 55, 70)
end)

local wallBtn
wallBtn = btn("WALLCHECK: OFF", 7, Color3.fromRGB(45, 55, 70), function()
    CFG.wallCheck = not CFG.wallCheck
    wallBtn.Text = "WALLCHECK: " .. (CFG.wallCheck and "ON" or "OFF")
    wallBtn.BackgroundColor3 = CFG.wallCheck and Color3.fromRGB(45, 120, 90) or Color3.fromRGB(45, 55, 70)
end)

local reloadBtn
reloadBtn = btn("AUTORELOAD: OFF", 8, Color3.fromRGB(45, 55, 70), function()
    CFG.autoReload = not CFG.autoReload
    reloadBtn.Text = "AUTORELOAD: " .. (CFG.autoReload and "ON" or "OFF")
    reloadBtn.BackgroundColor3 = CFG.autoReload and Color3.fromRGB(45, 120, 90) or Color3.fromRGB(45, 55, 70)
end)

local hitBtn
hitBtn = btn("HITFIX: ON", 20, Color3.fromRGB(45, 120, 90), function()
    CFG.forceHit = not CFG.forceHit
    hitBtn.Text = "HITFIX: " .. (CFG.forceHit and "ON" or "OFF")
    hitBtn.BackgroundColor3 = CFG.forceHit and Color3.fromRGB(45, 120, 90) or Color3.fromRGB(45, 55, 70)
end)

local mfBtn
mfBtn = btn("VERDICT: ON", 21, Color3.fromRGB(45, 120, 90), function()
    CFG.missFlag = not CFG.missFlag
    mfBtn.Text = "VERDICT: " .. (CFG.missFlag and "ON" or "OFF")
    mfBtn.BackgroundColor3 = CFG.missFlag and Color3.fromRGB(45, 120, 90) or Color3.fromRGB(45, 55, 70)
end)

local argBtn
argBtn = btn("ARG: POINT", 22, Color3.fromRGB(45, 90, 150), function()
    CFG.argMode = (CFG.argMode == "POINT") and "OFFSET" or "POINT"
    argBtn.Text = "ARG: " .. CFG.argMode
    argBtn.BackgroundColor3 = (CFG.argMode == "POINT") and Color3.fromRGB(45, 90, 150) or Color3.fromRGB(150, 90, 45)
end)

local snapBtn
snapBtn = btn("SNAP: ON", 23, Color3.fromRGB(45, 120, 90), function()
    CFG.snapChar = not CFG.snapChar
    snapBtn.Text = "SNAP: " .. (CFG.snapChar and "ON" or "OFF")
    snapBtn.BackgroundColor3 = CFG.snapChar and Color3.fromRGB(45, 120, 90) or Color3.fromRGB(45, 55, 70)
end)

local sigBtn
sigBtn = btn("SIG ALL: OFF", 24, Color3.fromRGB(45, 55, 70), function()
    CFG.sigAll = not CFG.sigAll
    sigBtn.Text = "SIG ALL: " .. (CFG.sigAll and "ON" or "OFF")
    sigBtn.BackgroundColor3 = CFG.sigAll and Color3.fromRGB(45, 120, 90) or Color3.fromRGB(45, 55, 70)
end)

local function row(order, label, init, step, lo, hi, apply)
    local fr = Instance.new("Frame")
    fr.Size = UDim2.new(1, 0, 0, 24); fr.BackgroundTransparency = 1; fr.LayoutOrder = order
    fr.Parent = list
    local rl = Instance.new("UIListLayout", fr)
    rl.FillDirection = Enum.FillDirection.Horizontal; rl.Padding = UDim.new(0, 4)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -52, 1, 0); lbl.BackgroundTransparency = 1
    lbl.Font, lbl.TextSize = Enum.Font.Code, 11; lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Color3.fromRGB(170, 180, 190); lbl.Text = label .. " " .. init
    lbl.Parent = fr
    local function mk(txt, d)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(24, 24); b.BackgroundColor3 = Color3.fromRGB(45, 55, 70)
        b.BorderSizePixel = 0; b.Font, b.TextSize = Enum.Font.GothamBold, 12
        b.TextColor3 = Color3.fromRGB(230, 235, 240); b.Text = txt; b.Parent = fr
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
        b.MouseButton1Click:Connect(function()
            apply(d); lbl.Text = label .. " " .. init
        end)
    end
    mk("+", step); mk("-", -step)
    return lbl
end

local fovVal, rangeVal, extVal, angVal, leadVal = CFG.fov, CFG.range, CFG.extend, CFG.maxAng, CFG.leadMax
local fovLbl = row(9, "FOV", fovVal, 10, 10, 350, function(d)
    fovVal = math.clamp(fovVal + d, 10, 350); CFG.fov = fovVal
end)
fovLbl.Text = "FOV " .. fovVal
local rangeLbl = row(10, "RANGE", rangeVal, 100, 50, 5000, function(d)
    rangeVal = math.clamp(rangeVal + d, 50, 5000); CFG.range = rangeVal
end)
rangeLbl.Text = "RANGE " .. rangeVal
local extLbl = row(11, "EXTEND", extVal, 50, 0, 1000, function(d)
    extVal = math.clamp(extVal + d, 0, 1000); CFG.extend = extVal
end)
extLbl.Text = "EXTEND " .. extVal
local angLbl = row(12, "MAXANG", angVal, 5, 5, 90, function(d)
    angVal = math.clamp(angVal + d, 5, 90); CFG.maxAng = angVal
end)
angLbl.Text = "MAXANG " .. angVal
local leadLbl = row(13, "LEADMAX", leadVal, 5, 0, 60, function(d)
    leadVal = math.clamp(leadVal + d, 0, 60); CFG.leadMax = leadVal
end)
leadLbl.Text = "LEADMAX " .. leadVal

local keyBtn
keyBtn = btn("KEY: LALT", 14, Color3.fromRGB(45, 55, 70), function()
    S.awaitingKey = true; keyBtn.Text = "press a key..."
end)

btn("COPY DUMP", 15, Color3.fromRGB(45, 55, 70), function()
    local head_ = ("shots=%d rewritten=%d fallback=%d suppressed=%d skip=%d rev=%d err=%d hit=%d mf=%d last=%s")
        :format(S.shots, S.rewritten, S.fallbacks, S.suppressed, S.skipped, S.reverified, S.errors, S.built, S.flagged, S.last)
    local out = head_ .. "\n--- dump ---\n" .. table.concat(S.dump, "\n")
    if setclipboard then pcall(setclipboard, out) end
    print("[ZSA]\n" .. out)
    info.Text = "copied " .. #S.dump .. " lines"
end)

btn("CLEAR DUMP", 16, Color3.fromRGB(45, 55, 70), function()
    S.dump = {}
    S.shots, S.rewritten, S.fallbacks, S.suppressed, S.skipped, S.reverified, S.errors, S.sigCount = 0, 0, 0, 0, 0, 0, 0, 0
    S.built, S.flagged = 0, 0
    info.Text = "cleared"
end)

btn("UNLOAD", 17, Color3.fromRGB(200, 70, 70), function()
    if unload then unload() end
end)

local dragging, dStart, sPos
title.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging, dStart, sPos = true, i.Position, f.Position
        i.Changed:Connect(function()
            if i.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
track(UIS.InputChanged:Connect(function(i)
    if not dragging then return end
    if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
        local d = i.Position - dStart
        f.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
    end
end))

track(UIS.InputBegan:Connect(function(i, g)
    if S.awaitingKey and i.KeyCode ~= Enum.KeyCode.Unknown then
        S.awaitingKey = false; CFG.key = i.KeyCode
        keyBtn.Text = "KEY: " .. i.KeyCode.Name; return
    end
    if g then return end
    if i.KeyCode == Enum.KeyCode.RightShift then
        if unload then unload() end
        return
    end
    if i.KeyCode == CFG.key then
        CFG.enabled = CFG.toggleMode and not CFG.enabled or true
        paintAim()
    end
end))

track(UIS.InputEnded:Connect(function(i)
    if i.KeyCode == CFG.key and not CFG.toggleMode then CFG.enabled = false; paintAim() end
end))

track(RunSvc.Heartbeat:Connect(function()
    if os.clock() - cacheAt > 1.0 then
        cacheAt = os.clock()
        rebuildCache()
    end
    if S.awaitingKey then info.Text = "awaiting keybind"
    elseif CFG.enabled then
        info.Text = ("s %d | rw %d | fb %d | sk %d | rev %d | err %d | hit %d | mf %d | tgt %d\nlast %s"):format(
            S.shots, S.rewritten, S.fallbacks, S.skipped, S.reverified, S.errors, S.built, S.flagged, #cache, S.last)
    else info.Text = "idle" end
end))

rebuildCache()

unload = function()
    if dead then return end
    dead = true
    CFG.enabled = false
    S.awaitingKey = false
    snapToken = snapToken + 1
    if snapConn then pcall(function() snapConn:Disconnect() end); snapConn = nil end
    local c = char()
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if h then pcall(function() h.AutoRotate = true end) end
    for _, k in ipairs(conns) do pcall(function() k:Disconnect() end) end
    conns = {}
    pcall(function() setreadonly(mt, false); mt.__namecall = oldNamecall; setreadonly(mt, true) end)
    if ring then ring.Visible = false end
    if gui then gui:Destroy() end
    if ringGui then ringGui:Destroy() end
    if getgenv().ZSA_Unload == unload then getgenv().ZSA_Unload = nil end
    print("[ZSA] unloaded")
end
getgenv().ZSA_Unload = unload

log("loaded v2.8 - hit table and verdict are now written. Fire 10, COPY DUMP, paste")
end
--! end of payload

--! ===============================================================
--!  KEY UI
--! ===============================================================
local keyGui

local function runPayload()
    if booted then return end
    booted = true
    if keyGui then keyGui:Destroy() end
    local ok, err = pcall(boot)
    if not ok then
        warn("[ZSA] boot error: " .. tostring(err))
        notify("boot error - check console")
    end
end

keyGui = Instance.new("ScreenGui")
keyGui.Name = "ZSA_key"; keyGui.ResetOnSpawn = false; keyGui.IgnoreGuiInset = true
keyGui.DisplayOrder = 99
keyGui.Parent = (gethui and gethui()) or game:GetService("CoreGui")

local kf = Instance.new("Frame")
kf.Size = UDim2.fromOffset(270, 186); kf.Position = UDim2.new(0.5, -135, 0.35, 0)
kf.BackgroundColor3 = Color3.fromRGB(20, 22, 26); kf.BorderSizePixel = 0; kf.Active = true
kf.Parent = keyGui
Instance.new("UICorner", kf).CornerRadius = UDim.new(0, 8)
local kStroke = Instance.new("UIStroke", kf); kStroke.Color = Color3.fromRGB(120, 190, 255)

local bar = Instance.new("TextLabel")
bar.Size = UDim2.new(1, 0, 0, 28); bar.BackgroundColor3 = Color3.fromRGB(32, 36, 42)
bar.BorderSizePixel = 0; bar.Text = "  ZULU DEFENSE - KEY"
bar.Font, bar.TextSize = Enum.Font.GothamBold, 12
bar.TextColor3 = Color3.fromRGB(120, 190, 255); bar.TextXAlignment = Enum.TextXAlignment.Left
bar.Parent = kf
Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 8)

local function kBtn(text, pos, size, col, cb)
    local b = Instance.new("TextButton")
    b.Position, b.Size = pos, size; b.BackgroundColor3 = col; b.BorderSizePixel = 0
    b.Font, b.TextSize = Enum.Font.GothamSemibold, 11
    b.TextColor3 = Color3.fromRGB(230, 235, 240); b.Text = text; b.Parent = kf
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    b.MouseButton1Click:Connect(cb)
    return b
end

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 16); status.Position = UDim2.new(0, 10, 0, 34)
status.BackgroundTransparency = 1; status.Font, status.TextSize = Enum.Font.Code, 11
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextColor3 = Color3.fromRGB(140, 150, 160); status.Text = "loading..."
status.Parent = kf

local box = Instance.new("TextBox")
box.Size = UDim2.new(1, -20, 0, 30); box.Position = UDim2.new(0, 10, 0, 56)
box.BackgroundColor3 = Color3.fromRGB(30, 34, 40); box.BorderSizePixel = 0
box.Font, box.TextSize = Enum.Font.Code, 12; box.TextColor3 = Color3.fromRGB(230, 235, 240)
box.PlaceholderText = "paste your key"; box.PlaceholderColor3 = Color3.fromRGB(110, 120, 130)
box.Text = ""; box.ClearTextOnFocus = false; box.Parent = kf
Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

kBtn("VERIFY", UDim2.new(0, 10, 0, 94), UDim2.new(0.5, -15, 0, 30),
    Color3.fromRGB(45, 150, 90), function() end)
kBtn("GET KEY", UDim2.new(0.5, 5, 0, 94), UDim2.new(0.5, -15, 0, 30),
    Color3.fromRGB(45, 90, 150), function() end)

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -20, 0, 28); hint.Position = UDim2.new(0, 10, 0, 132)
hint.BackgroundTransparency = 1; hint.Font, hint.TextSize = Enum.Font.Code, 10
hint.TextWrapped = true; hint.TextXAlignment = Enum.TextXAlignment.Left
hint.TextColor3 = Color3.fromRGB(120, 130, 140)
hint.Text = "click GET KEY, finish the ad page, paste the key, press Enter."
hint.Parent = kf

local kClose = Instance.new("TextButton")
kClose.Size = UDim2.fromOffset(22, 22); kClose.Position = UDim2.new(1, -28, 0, 3)
kClose.BackgroundTransparency = 1; kClose.Text = "x"; kClose.Font = Enum.Font.GothamBold
kClose.TextSize = 13; kClose.TextColor3 = Color3.fromRGB(160, 170, 180); kClose.Parent = kf
kClose.MouseButton1Click:Connect(function() keyGui:Destroy() end)

local verifyBtn, getBtn = kf:GetChildren()[5], kf:GetChildren()[6]
for _, ch in ipairs(kf:GetChildren()) do
    if ch:IsA("TextButton") and ch.Text == "VERIFY" then verifyBtn = ch end
    if ch:IsA("TextButton") and ch.Text == "GET KEY" then getBtn = ch end
end

local function setStatus(t, col)
    status.Text = t
    status.TextColor3 = col or Color3.fromRGB(140, 150, 160)
end

getBtn.MouseButton1Click:Connect(function()
    local ok, link = cacheLink()
    if ok and link then
        if fSetClip then pcall(fSetClip, link) end
        setStatus("link copied - open it in your browser", Color3.fromRGB(120, 190, 255))
        print("[ZSA] key link: " .. link)
    else
        setStatus(fTostr(link), Color3.fromRGB(200, 90, 90))
    end
end)

local function attempt()
    local key = (box.Text or ""):gsub("%s+", "")
    if #key < 4 then setStatus("enter a key", Color3.fromRGB(200, 90, 90)) return end
    setStatus("checking...", Color3.fromRGB(180, 180, 180))
    local ok, why = verifyKey(key)
    if ok then
        setStatus("valid", Color3.fromRGB(90, 200, 120))
        if writefile then pcall(writefile, KEYFILE, key) end
        task.wait(0.4)
        runPayload()
    else
        setStatus(fTostr(why), Color3.fromRGB(200, 90, 90))
    end
end

verifyBtn.MouseButton1Click:Connect(attempt)
box.FocusLost:Connect(function(enter) if enter then attempt() end end)

local kDrag, kStart, kPos
bar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        kDrag, kStart, kPos = true, i.Position, kf.Position
        i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then kDrag = false end end)
    end
end)
UIS.InputChanged:Connect(function(i)
    if not kDrag then return end
    if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
        local d = i.Position - kStart
        kf.Position = UDim2.new(kPos.X.Scale, kPos.X.Offset + d.X, kPos.Y.Scale, kPos.Y.Offset + d.Y)
    end
end)

--! saved key auto-check -------------------------------------------
task.spawn(function()
    if not SKIP_SAVED_KEY and isfile and isfile(KEYFILE) then
        local saved = readfile and readfile(KEYFILE)
        if saved and #saved > 3 then
            setStatus("checking saved key...", Color3.fromRGB(180, 180, 180))
            if verifyKey(saved) then
                setStatus("valid", Color3.fromRGB(90, 200, 120))
                task.wait(0.3)
                runPayload()
                return
            end
            setStatus("saved key expired - get a new one", Color3.fromRGB(200, 90, 90))
            return
        end
    end
    setStatus("paste your key", Color3.fromRGB(140, 150, 160))
end)