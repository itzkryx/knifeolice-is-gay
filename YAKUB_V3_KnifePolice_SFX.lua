--// YAKUB V3 + KNIFEPolice SFX
--// FAST LOAD | PERSISTENT SKY | CUSTOM TEXTURE | KNIFEPolice SFX
--// iPad / Delta
--// No GUI

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local G = (getgenv and getgenv()) or _G

if G.YAKUB_V3_STOP then
    pcall(G.YAKUB_V3_STOP)
end

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")

local write = rawget(G, "writefile") or writefile
local custom = rawget(G, "getcustomasset") or getcustomasset or getsynasset

if not (write and custom) then
    warn("[YAKUB V3] writefile/getcustomasset unavailable")
    return
end

local requestFn = request or http_request or (syn and syn.request)

local stopped = false
local connections = {}
local objectConnections = {}
local skyOriginals = {}
local textureOriginals = {}
local soundOriginals = {}
local assetCache = {}
local soundMap = {}
local pending = {}

local function connect(c)
    connections[#connections + 1] = c
    return c
end

local function disconnectAll()
    for _, c in ipairs(connections) do
        pcall(function() c:Disconnect() end)
    end
    for obj, list in pairs(objectConnections) do
        for _, c in ipairs(list) do
            pcall(function() c:Disconnect() end)
        end
        objectConnections[obj] = nil
    end
    table.clear(connections)
end

local function getId(v)
    if type(v) ~= "string" then return nil end
    return v:match("rbxassetid://(%d+)")
        or v:match("[?&]id=(%d+)")
        or v:match("(%d+)")
end

local function safeName(s)
    return tostring(s):gsub("[^%w%._%-]", "_")
end

local function fetchAsset(name, url, ext)
    if assetCache[name] then
        return assetCache[name]
    end

    local file = "yakub_v3_" .. safeName(name) .. "." .. (ext or "dat")

    local ok, result = pcall(function()
        local body

        if requestFn then
            local r = requestFn({
                Url = url,
                Method = "GET"
            })
            if r and r.Body then
                body = r.Body
            end
        end

        if not body then
            body = game:HttpGet(url)
        end

        write(file, body)
        return custom(file)
    end)

    if ok and result then
        assetCache[name] = result
        return result
    end

    warn("[YAKUB V3] failed asset: " .. tostring(name))
    return nil
end

--// SKY
local SKY = {
    bk = "https://raw.githubusercontent.com/louisvilleabsalon8-hue/knifepolice/refs/heads/main/sky512_bk.jpg",
    dn = "https://raw.githubusercontent.com/louisvilleabsalon8-hue/knifepolice/refs/heads/main/sky512_dn.jpg",
    ft = "https://raw.githubusercontent.com/louisvilleabsalon8-hue/knifepolice/refs/heads/main/sky512_ft.jpg",
    lf = "https://raw.githubusercontent.com/louisvilleabsalon8-hue/knifepolice/refs/heads/main/sky512_lf.jpg",
    rt = "https://raw.githubusercontent.com/louisvilleabsalon8-hue/knifepolice/refs/heads/main/sky512_rt.jpg",
    up = "https://raw.githubusercontent.com/louisvilleabsalon8-hue/knifepolice/refs/heads/main/sky512_up.jpg"
}

local skyAssets = {}

for side, url in pairs(SKY) do
    pending[#pending + 1] = task.spawn(function()
        skyAssets[side] = fetchAsset("sky_" .. side, url, "jpg")
    end)
end

--// TEXTURE
local TEXTURE_URL =
    "https://raw.githubusercontent.com/jakub7-svg/Fleasion-texture/main/flower_texture_2.0-removebg-preview.png"

local CUSTOM_TEXTURE_ID = "7658055825"
local CUSTOM_TEXTURE = "rbxassetid://81061271479254"

pending[#pending + 1] = task.spawn(function()
    fetchAsset("main_texture", TEXTURE_URL, "png")
end)

--// KNIFEPolice SFX
local SFX = {
    ["6384899588"] = {
        name = "load_in",
        url = "https://files.catbox.moe/ufjhxz.mp3",
        ext = "mp3"
    },

    ["16530229616"] = {
        name = "kill",
        url = "https://files.catbox.moe/jdntvt.mp3",
        ext = "mp3"
    },
    ["16530229541"] = {
        name = "kill",
        url = "https://files.catbox.moe/jdntvt.mp3",
        ext = "mp3"
    },
    ["16530229695"] = {
        name = "kill",
        url = "https://files.catbox.moe/jdntvt.mp3",
        ext = "mp3"
    },

    ["16770456156"] = {
        name = "double_jump",
        url = "https://files.catbox.moe/0ut9pd.wav",
        ext = "wav"
    },

    ["13158734943"] = {
        name = "weapon_switch",
        url = "https://files.catbox.moe/tjjhtd.mp3",
        ext = "mp3"
    },
    ["13158735106"] = {
        name = "weapon_switch",
        url = "https://files.catbox.moe/tjjhtd.mp3",
        ext = "mp3"
    },
    ["13158735037"] = {
        name = "weapon_switch",
        url = "https://files.catbox.moe/tjjhtd.mp3",
        ext = "mp3"
    },

    ["177266782"] = {
        name = "click_ui",
        url = "https://files.catbox.moe/d7x6vx.mp3",
        ext = "mp3"
    },

    ["17016581922"] = {
        name = "round_loss",
        url = "https://files.catbox.moe/7b1g1u.mp3",
        ext = "mp3"
    },

    ["17026600996"] = {
        name = "matchpoint",
        url = "https://files.catbox.moe/ipbe38.mp3",
        ext = "mp3"
    },

    ["17467242617"] = {
        name = "sudden_death",
        url = "https://files.catbox.moe/g39j91.mp3",
        ext = "mp3"
    },

    ["17697682466"] = {
        name = "lobby_music",
        url = "https://files.catbox.moe/f8wr4p.mp3",
        ext = "mp3"
    },
    ["17733314783"] = {
        name = "lobby_music",
        url = "https://files.catbox.moe/f8wr4p.mp3",
        ext = "mp3"
    },
    ["120824068504773"] = {
        name = "lobby_music",
        url = "https://files.catbox.moe/f8wr4p.mp3",
        ext = "mp3"
    },
    ["114306049661290"] = {
        name = "lobby_music",
        url = "https://files.catbox.moe/f8wr4p.mp3",
        ext = "mp3"
    },

    ["16810041280"] = {
        name = "round_win",
        url = "https://files.catbox.moe/oid7n6.mp3",
        ext = "mp3"
    },

    ["18221725850"] = {
        name = "win_theme",
        url = "https://files.catbox.moe/3nk8yt.mp3",
        ext = "mp3"
    },
    ["18239670056"] = {
        name = "win_theme",
        url = "https://files.catbox.moe/3nk8yt.mp3",
        ext = "mp3"
    },
    ["18221726246"] = {
        name = "win_theme",
        url = "https://files.catbox.moe/3nk8yt.mp3",
        ext = "mp3"
    },

    ["18525513345"] = {
        name = "matchmaking",
        url = "https://files.catbox.moe/iddabj.mp3",
        ext = "mp3"
    },

    ["16737738420"] = {
        name = "profile_35",
        url = "https://github.com/leitopatatua-lab/imaen/raw/refs/heads/main/sparkle.wav",
        ext = "wav"
    }
}

local uniqueSFX = {}

for id, data in pairs(SFX) do
    uniqueSFX[data.name] = data
end

for name, data in pairs(uniqueSFX) do
    pending[#pending + 1] = task.spawn(function()
        local asset = fetchAsset("sfx_" .. name, data.url, data.ext)
        if asset then
            for id, info in pairs(SFX) do
                if info.name == name then
                    soundMap[id] = asset
                end
            end
        end
    end)
end

--// WAIT FOR ALL INITIAL ASSETS
for _, thread in ipairs(pending) do
    pcall(function()
        task.wait()
    end)
end

task.wait(0.05)

--// SKY APPLY
local function applySky()
    if stopped then return end

    local sky
    for _, obj in ipairs(Lighting:GetChildren()) do
        if obj:IsA("Sky") then
            sky = obj
            break
        end
    end

    if not sky then
        sky = Instance.new("Sky")
        sky.Name = "YAKUB_V3_SKY"
        sky.Parent = Lighting
    end

    local faces = {
        SkyboxBk = skyAssets.bk,
        SkyboxDn = skyAssets.dn,
        SkyboxFt = skyAssets.ft,
        SkyboxLf = skyAssets.lf,
        SkyboxRt = skyAssets.rt,
        SkyboxUp = skyAssets.up
    }

    for prop, asset in pairs(faces) do
        if asset then
            pcall(function()
                sky[prop] = asset
            end)
        end
    end

    return sky
end

--// TEXTURE APPLY
local function patchTexture(obj)
    if stopped then return end
    if not obj:IsA("Decal") and not obj:IsA("Texture") then
        return
    end

    local id = getId(obj.Texture)
    if id == CUSTOM_TEXTURE_ID then
        textureOriginals[obj] = textureOriginals[obj] or obj.Texture
        pcall(function()
            obj.Texture = CUSTOM_TEXTURE
        end)
    end
end

--// SOUND APPLY
local watchedSounds = setmetatable({}, {__mode = "k"})

local function patchSound(obj)
    if stopped or not obj:IsA("Sound") then
        return
    end

    local originalId = getId(obj.SoundId)
    local replacement = originalId and soundMap[originalId]

    if replacement then
        soundOriginals[obj] = soundOriginals[obj] or obj.SoundId
        pcall(function()
            obj.SoundId = replacement
        end)
    end

    if not watchedSounds[obj] then
        watchedSounds[obj] = true

        local c = obj:GetPropertyChangedSignal("SoundId"):Connect(function()
            if stopped then return end

            local id = getId(obj.SoundId)
            local replacement2 = id and soundMap[id]

            if replacement2 then
                task.defer(function()
                    if obj.Parent and not stopped then
                        soundOriginals[obj] = soundOriginals[obj] or obj.SoundId
                        pcall(function()
                            obj.SoundId = replacement2
                        end)
                    end
                end)
            end
        end)

        objectConnections[obj] = objectConnections[obj] or {}
        table.insert(objectConnections[obj], c)
    end
end

local function patchObject(obj)
    if stopped then return end

    if obj:IsA("Sound") then
        patchSound(obj)
    elseif obj:IsA("Decal") or obj:IsA("Texture") then
        patchTexture(obj)
    end
end

--// INITIAL SCAN
local descendants = game:GetDescendants()

for i = 1, #descendants do
    patchObject(descendants[i])

    if i % 500 == 0 then
        task.wait()
    end
end

local currentSky = applySky()

--// SKY MONITOR
connect(Lighting.ChildAdded:Connect(function(obj)
    if stopped then return end

    if obj:IsA("Sky") then
        task.defer(applySky)
    end
end))

connect(Lighting.ChildRemoved:Connect(function(obj)
    if stopped then return end

    if obj:IsA("Sky") then
        task.defer(applySky)
    end
end))

--// OBJECT MONITOR
connect(game.DescendantAdded:Connect(function(obj)
    if stopped then return end

    task.defer(function()
        if obj.Parent then
            patchObject(obj)

            if obj:IsA("Sky") and obj.Parent == Lighting then
                applySky()
            end
        end
    end)
end))

--// PERIODIC SKY PERSISTENCE
task.spawn(function()
    while not stopped do
        task.wait(1)

        if stopped then
            break
        end

        pcall(applySky)
    end
end)

--// STOP / RESTORE
G.YAKUB_V3_STOP = function()
    if stopped then return end
    stopped = true

    disconnectAll()

    for obj, original in pairs(textureOriginals) do
        if obj and obj.Parent then
            pcall(function()
                obj.Texture = original
            end)
        end
    end

    for obj, original in pairs(soundOriginals) do
        if obj and obj.Parent then
            pcall(function()
                obj.SoundId = original
            end)
        end
    end

    for obj, originals in pairs(skyOriginals) do
        if obj and obj.Parent then
            for prop, value in pairs(originals) do
                pcall(function()
                    obj[prop] = value
                end)
            end
        end
    end

    table.clear(textureOriginals)
    table.clear(soundOriginals)
    table.clear(skyOriginals)
    table.clear(soundMap)
    table.clear(assetCache)
end

G.YAKUB_V3_REAPPLY = function()
    if stopped then return end

    applySky()

    for obj in pairs(textureOriginals) do
        if obj and obj.Parent then
            patchTexture(obj)
        end
    end

    for obj in pairs(soundOriginals) do
        if obj and obj.Parent then
            patchSound(obj)
        end
    end

    for _, obj in ipairs(game:GetDescendants()) do
        patchObject(obj)
    end
end

pcall(function()
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "YAKUB V3",
        Text = "Fast Sky + Texture + KnifePolice SFX loaded",
        Duration = 5
    })
end)
