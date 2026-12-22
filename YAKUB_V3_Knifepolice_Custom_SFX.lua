--// YAKUB V3 + KNIFEPOLICE CUSTOM SFX
--// YAKUB sky + textures, with original YAKUB SFX replaced
--// Fast cached asset loading | Persistent replacements
--// Generated from the YAKUB V3 source

local Rules = {
    {name="Skybox bk", url="https://raw.githubusercontent.com/louisvilleabsalon8-hue/knifepolice/refs/heads/main/sky512_bk.jpg", enabled=true, ids={}},
    {name="Skybox dn", url="https://raw.githubusercontent.com/louisvilleabsalon8-hue/knifepolice/refs/heads/main/sky512_dn.jpg", enabled=true, ids={}},
    {name="Skybox ft", url="https://raw.githubusercontent.com/louisvilleabsalon8-hue/knifepolice/refs/heads/main/sky512_ft.jpg", enabled=true, ids={}},
    {name="skybox lf", url="https://raw.githubusercontent.com/louisvilleabsalon8-hue/knifepolice/refs/heads/main/sky512_lf.jpg", enabled=true, ids={}},
    {name="Skybox rt", url="https://raw.githubusercontent.com/louisvilleabsalon8-hue/knifepolice/refs/heads/main/sky512_rt.jpg", enabled=true, ids={}},
    {name="Skybox up", url="https://raw.githubusercontent.com/louisvilleabsalon8-hue/knifepolice/refs/heads/main/sky512_up.jpg", enabled=true, ids={}},

    {name="Main textures", url="https://raw.githubusercontent.com/jakub7-svg/Fleasion-texture/main/flower_texture_2.0-removebg-preview.png", enabled=true, ids={"7658055825"}},
    {name="weapon background", url="https://raw.githubusercontent.com/jakub7-svg/fleasion-custom-bg/main/flower%20gun%20cosmetic.png", enabled=true, ids={"13220167337","13188242420","13220167472","13188153054","13188242287"}},

    {name="Slide", url="https://files.catbox.moe/d7x6vx.mp3", enabled=true, ids={"16737738420"}}
}

-- Custom SFX you supplied
local SFX = {
    {name="load in sound", url="https://files.catbox.moe/ufjhxz.mp3", ids={"6384899588"}},
    {name="Kill Sound", url="https://files.catbox.moe/jdntvt.mp3", ids={"16530229616","16530229541","16530229695"}},
    {name="Double Jump Sound", url="https://files.catbox.moe/0ut9pd.wav", ids={"16770456156"}},
    {name="Weapon Switch Sound", url="https://files.catbox.moe/tjjhtd.mp3", ids={"13158734943","13158735106","13158735037"}},
    {name="Click UI Sound", url="https://files.catbox.moe/d7x6vx.mp3", ids={"177266782"}},
    {name="Round Loss Sound", url="https://files.catbox.moe/7b1g1u.mp3", ids={"17016581922"}},
    {name="Matchpoint Sound", url="https://files.catbox.moe/ipbe38.mp3", ids={"17026600996"}},
    {name="Sudden Death Sound", url="https://files.catbox.moe/g39j91.mp3", ids={"17467242617"}},
    {name="Lobby Music", url="https://files.catbox.moe/f8wr4p.mp3", ids={"17697682466","17733314783","120824068504773","114306049661290"}},
    {name="Round Win Sound", url="https://files.catbox.moe/oid7n6.mp3", ids={"16810041280"}},
    {name="win theme", url="https://files.catbox.moe/3nk8yt.mp3", ids={"18221725850","18239670056","18221726246"}},
    {name="matchmaking", url="https://files.catbox.moe/iddabj.mp3", ids={"18525513345"}},
    {name="Profile 35", url="https://github.com/leitopatatua-lab/imaen/raw/refs/heads/main/sparkle.wav", ids={"16737738420"}}
}

local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local assetFn = getcustomasset or getsynasset
local requestFn = (syn and syn.request) or http_request or request
local G = (getgenv and getgenv()) or _G

if not (writefile and assetFn) then
    warn("[YAKUB V3] writefile + getcustomasset/getsynasset required")
    return
end

pcall(function()
    if G.YAKUB_V3_STOP then G.YAKUB_V3_STOP() end
end)

local cache, originals, connections, objectConnections, skyOriginals = {}, {}, {}, {}, {}
local active, disposed = false, false
local skyName = "YakubV3Sky"

local faces = {
    ["Skybox bk"]="SkyboxBk", ["Skybox dn"]="SkyboxDn", ["Skybox ft"]="SkyboxFt",
    ["skybox lf"]="SkyboxLf", ["Skybox rt"]="SkyboxRt", ["Skybox up"]="SkyboxUp"
}

local map = {}
for _, r in ipairs(Rules) do
    for _, id in ipairs(r.ids) do map[id] = r end
end
for _, r in ipairs(SFX) do
    for _, id in ipairs(r.ids) do map[id] = r end
end

local function id(v)
    local s=tostring(v or "")
    return s:match("[?&]id=(%d+)") or s:match("rbxassetid://(%d+)") or s:match("/(%d+)") or s:match("^(%d+)$")
end

local function fetch(url)
    if requestFn then
        local r=requestFn({Url=url,Method="GET"})
        assert(r and (r.Success or r.StatusCode==200), "HTTP error")
        return r.Body
    end
    return game:HttpGet(url)
end

local function asset(r)
    if cache[r.url] then return cache[r.url] end
    local ext=r.url:lower():match("%.([%w]+)$") or "dat"
    local fn="yakub_fast_"..HttpService:GenerateGUID(false).."."..ext
    local body=fetch(r.url)
    assert(type(body)=="string" and #body>0, "empty asset")
    writefile(fn,body)
    local a=assetFn(fn)
    assert(type(a)=="string" and #a>0, "asset registration failed")
    cache[r.url]=a
    return a
end

local function prop(o)
    if o:IsA("Sound") then return "SoundId" end
    if o:IsA("Decal") or o:IsA("Texture") then return "Texture" end
    if o:IsA("ImageLabel") or o:IsA("ImageButton") then return "Image" end
    if o:IsA("MeshPart") then return "TextureID" end
    if o:IsA("SpecialMesh") then return "TextureId" end
end

local function replace(o,p)
    if not active or disposed or not o or not o.Parent then return end
    local ok,cur=pcall(function() return o[p] end)
    if not ok then return end
    local r=map[id(cur)]
    if not r then return end
    local a=asset(r)
    if not originals[o] then originals[o]={prop=p,value=cur} end
    if o[p]~=a then o[p]=a end
end

local function watch(o)
    local p=prop(o)
    if not p then return end
    if not objectConnections[o] then
        local ok,c=pcall(function()
            return o:GetPropertyChangedSignal(p):Connect(function()
                task.defer(function() replace(o,p) end)
            end)
        end)
        if ok and c then objectConnections[o]=c end
    end
    task.defer(function() replace(o,p) end)
end

local function applySky()
    local sky=Lighting:FindFirstChild(skyName)
    if not sky then sky=Instance.new("Sky"); sky.Name=skyName end
    for _,o in ipairs(Lighting:GetChildren()) do
        if o:IsA("Sky") and o~=sky then
            skyOriginals[o]=true
            o.Parent=nil
        end
    end
    for _,r in ipairs(Rules) do
        local f=faces[r.name]
        if f then pcall(function() sky[f]=asset(r) end) end
    end
    sky.Parent=Lighting
end

local function restore()
    for o,e in pairs(originals) do
        if o and o.Parent then pcall(function() o[e.prop]=e.value end) end
    end
    originals={}
    local sky=Lighting:FindFirstChild(skyName)
    if sky then pcall(function() sky:Destroy() end) end
    for o in pairs(skyOriginals) do if o then pcall(function() o.Parent=Lighting end) end end
    skyOriginals={}
end

local function stop()
    if disposed then return end
    disposed=true; active=false
    for _,c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    for _,c in pairs(objectConnections) do pcall(function() c:Disconnect() end) end
    restore()
end
G.YAKUB_V3_STOP=stop

task.spawn(function()
    -- Download all assets once, in parallel tasks for faster startup.
    local pending={}
    for _,r in ipairs(Rules) do pending[#pending+1]=r end
    for _,r in ipairs(SFX) do pending[#pending+1]=r end
    local remaining=#pending
    for _,r in ipairs(pending) do
        task.spawn(function()
            pcall(asset,r)
            remaining-=1
        end)
    end
    while remaining>0 do task.wait() end

    active=true
    applySky()

    for _,o in ipairs(game:GetDescendants()) do
        if not active then break end
        watch(o)
    end

    connections[#connections+1]=game.DescendantAdded:Connect(function(o)
        task.defer(function() if active and o.Parent then watch(o) end end)
    end)

    connections[#connections+1]=Lighting.ChildAdded:Connect(function(o)
        if active and o:IsA("Sky") and o.Name~=skyName then task.defer(applySky) end
    end)

    connections[#connections+1]=Lighting.ChildRemoved:Connect(function(o)
        if active and o:IsA("Sky") and o.Name~=skyName then task.defer(applySky) end
    end)

    local p=Players.LocalPlayer
    if p then
        connections[#connections+1]=p.CharacterAdded:Connect(function()
            task.delay(.5,function() if active then applySky() end end)
        end)
    end

    warn("[YAKUB V3] Loaded with custom KnifePolice SFX.")
end)
