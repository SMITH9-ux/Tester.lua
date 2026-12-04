--[[
    ╔═══════════════════════════════════════════════════════════════╗
    ║                 ⚡ INDO-KOST ULTRA HUB v2.5 ⚡                 ║
    ║                    👑 SMITH GANTENG 👑                        ║
    ║       Modern Cyber Dark Edition - All-In-One Automation       ║
    ║  - Auto Plant: Multi-Plot Selection + Auto TP ke Plot         ║
    ║  - Auto Clean: Remote Signal + Auto Prompt + TP Jarak Jauh    ║
    ║  - Anti-AFK: Cegah Kick Idle 20 Menit (Tombol Terpisah)       ║
    ║  - Alur Clean: Bersih > Tunggu Sampah > Ambil > Buang         ║
    ║  - Anti-Detect: Jitter TP + Random Delay + Rate Limit         ║
    ║  - Kompatibel multi-executor (fallback otomatis)              ║
    ║  - Auto Acc Penyewa + Spin Gratis saat 10 Penyewa (Terpisah)  ║
    ║  - High-End Glassmorphism UI with UIGradient & Micro-Tweens   ║
    ╚═══════════════════════════════════════════════════════════════╝
--]]

-- SERVICES
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local okCoreGui, CoreGui = pcall(function() return game:GetService("CoreGui") end)
if not okCoreGui then CoreGui = nil end

local okVirtualUser, VirtualUser = pcall(function() return game:GetService("VirtualUser") end)
if not okVirtualUser then VirtualUser = nil end

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- ========================================================
-- CONFIGURATION & STATE
-- ========================================================
local isScriptRunning = true
local Connections = {}

-- 1. Auto Plant Configuration
local PlantConfig = {
    CROP_NAME = "Cabai",
    BUY_COUNT = 100,
    INTER_ACTION_DELAY = 0.15,
    CYCLE_COOLDOWN = 0.10,
    DEFAULT_LAHAN = "Semua Lahan",
    USE_TELEPORT = true, -- Auto TP: teleport ke tiap plot sebelum menanam
    TP_SETTLE_DELAY = 0.05, -- jeda singkat setelah teleport sebelum tanam
    PLOT4_RADIUS = 1000 -- radius (studs) auto plant khusus Plot 4; plot di luar radius dilewati
}

local LAHAN_LIST = {
    ["Plot 4 Kanan 1"] = {
        Vector3.new(-524.1873168945312, 15.5, -308.36993408203125),
        Vector3.new(-539.720703125, 15.5, -309.0425720214844),
        Vector3.new(-557.5257568359375, 15.5, -310.53521728515625),
        Vector3.new(-575.1414794921875, 15.5, -312.2712097167969),
        Vector3.new(-594.4540405273438, 15.5, -311.93402099609375),
        Vector3.new(-627.4417114257812, 15.499998092651367, -313.681640625),
        Vector3.new(-610.0003662109375, 15.5, -309.58355712890625),
    },
    ["Plot 4 Kanan 2"] = {
        Vector3.new(-481.1759033203125, 15.5, -312.5938720703125),
        Vector3.new(-447.9565734863281, 15.500000953674316, -313.7166748046875),
        Vector3.new(-429.1582946777344, 15.500000953674316, -313.7612609863281),
        Vector3.new(-413.0259094238281, 15.5, -314.4434814453125),
        Vector3.new(-395.03643798828125, 15.5, -314.36480712890625),
        Vector3.new(-378.6339111328125, 15.500000953674316, -315.72528076171875),
    },
    ["Plot 4 Kiri A"] = {
        Vector3.new(-376.51953125, 15.499998092651367, -238.30813598632812),
        Vector3.new(-395.7886657714844, 15.5, -238.7544403076172),
        Vector3.new(-411.9199523925781, 15.5, -238.71746826171875),
        Vector3.new(-430.12469482421875, 15.5, -238.633544921875),
        Vector3.new(-446.92437744140625, 15.5, -238.82785034179688),
        Vector3.new(-464.1773986816406, 15.5, -238.52267456054688),
        Vector3.new(-479.4200439453125, 15.5, -237.79177856445312),
    },
    ["Plot 4 Kiri B"] = {
        Vector3.new(-626.8344116210938, 15.5, -230.7158660888672),
        Vector3.new(-523.2505493164062, 15.5, -229.5054931640625),
        Vector3.new(-540.0543823242188, 15.5, -229.42343139648438),
        Vector3.new(-558.4065551757812, 15.5, -228.7265167236328),
        Vector3.new(-574.9323120117188, 15.5, -229.35032653808594),
        Vector3.new(-592.9701538085938, 15.5, -228.72628784179688),
        Vector3.new(-609.5208740234375, 15.5, -228.6973114013672),
    },
    ["Lahan Kanan 1"] = {
        Vector3.new(-618.5881958007812, 15.499999046325684, -252.45172119140625),
        Vector3.new(-632.3125, 15.499999046325684, -253.161865234375),
        Vector3.new(-590.6769409179688, 15.500000953674316, -247.18519592285156),
        Vector3.new(-603.5460815429688, 15.500000953674316, -251.08877563476562),
    },
    ["Lahan Kanan 2"] = {
        Vector3.new(-517.0890502929688, 15.5, -250.7201690673828),
        Vector3.new(-531.0599975585938, 15.500000953674316, -252.03182983398438),
        Vector3.new(-544.1796264648438, 15.5, -251.0286407470703),
        Vector3.new(-556.2644653320312, 15.5, -244.6540069580078),
    },
    ["Lahan Kanan 3"] = {
        Vector3.new(-482.7235107421875, 15.499999046325684, -248.57882690429688),
        Vector3.new(-470.6371765136719, 15.5, -249.12124633789062),
        Vector3.new(-456.2996520996094, 15.5, -248.90750122070312),
        Vector3.new(-443.5169982910156, 15.5, -249.10556030273438),
    },
    ["Lahan Kanan 4"] = {
        Vector3.new(-408.9349060058594, 15.5, -252.46971130371094),
        Vector3.new(-397.1911315917969, 15.5, -249.8361358642578),
        Vector3.new(-382.33148193359375, 15.5, -242.9317626953125),
        Vector3.new(-370.10791015625, 15.5, -239.33607482910156),
    },
    ["Lahan Kiri 1"] = {
        Vector3.new(-630.9166259765625, 15.5, -321.91656494140625),
        Vector3.new(-618.759521484375, 15.5, -324.889892578125),
        Vector3.new(-604.3545532226562, 15.5, -323.1783752441406),
        Vector3.new(-590.7984619140625, 15.5, -320.9075012207031),
    },
    ["Lahan Kiri 2"] = {
        Vector3.new(-557.5001831054688, 15.5, -314.1703186035156),
        Vector3.new(-544.183837890625, 15.5, -316.4648132324219),
        Vector3.new(-530.4700927734375, 15.5, -317.07122802734375),
        Vector3.new(-516.580322265625, 15.500000953674316, -316.50634765625),
    },
    ["Lahan Kiri 3"] = {
        Vector3.new(-516.580322265625, 15.500000953674316, -316.50634765625),
        Vector3.new(-470.6393127441406, 15.5, -326.2953186035156),
        Vector3.new(-456.388916015625, 15.500000953674316, -322.6510925292969),
        Vector3.new(-443.1785888671875, 15.5, -319.5091247558594),
    },
    ["Lahan Kiri 4"] = {
        Vector3.new(-410.2164306640625, 15.5, -298.1622619628906),
        Vector3.new(-396.0249938964844, 15.499999046325684, -300.63201904296875),
        Vector3.new(-382.8375244140625, 15.5, -301.8544006347656),
        Vector3.new(-368.1260070800781, 15.5, -305.3680419921875),
    },
}

local function mergePlotGroups(names)
    local combined = {}
    for _, name in ipairs(names) do
        local plots = LAHAN_LIST[name]
        if plots then
            for _, pos in ipairs(plots) do
                table.insert(combined, pos)
            end
        end
    end
    return combined
end

local LAHAN_CATEGORIES = {
    "Semua Lahan",
    "Semua Kanan",
    "Semua Kiri",
    "Lahan Kanan 1",
    "Lahan Kanan 2",
    "Lahan Kanan 3",
    "Lahan Kanan 4",
    "Lahan Kiri 1",
    "Lahan Kiri 2",
    "Lahan Kiri 3",
    "Lahan Kiri 4",
    "Semua Plot 4",
    "Plot 4 Kanan 1",
    "Plot 4 Kanan 2",
    "Plot 4 Kiri A",
    "Plot 4 Kiri B"
}

local LAHAN_PRESETS = {
    ["Semua Lahan"] = mergePlotGroups({
        "Lahan Kanan 1", "Lahan Kanan 2", "Lahan Kanan 3", "Lahan Kanan 4",
        "Lahan Kiri 1", "Lahan Kiri 2", "Lahan Kiri 3", "Lahan Kiri 4"
    }),
    ["Semua Kanan"] = mergePlotGroups({"Lahan Kanan 1", "Lahan Kanan 2", "Lahan Kanan 3", "Lahan Kanan 4"}),
    ["Semua Kiri"]  = mergePlotGroups({"Lahan Kiri 1", "Lahan Kiri 2", "Lahan Kiri 3", "Lahan Kiri 4"}),
    ["Lahan Kanan 1"] = LAHAN_LIST["Lahan Kanan 1"],
    ["Lahan Kanan 2"] = LAHAN_LIST["Lahan Kanan 2"],
    ["Lahan Kanan 3"] = LAHAN_LIST["Lahan Kanan 3"],
    ["Lahan Kanan 4"] = LAHAN_LIST["Lahan Kanan 4"],
    ["Lahan Kiri 1"]  = LAHAN_LIST["Lahan Kiri 1"],
    ["Lahan Kiri 2"]  = LAHAN_LIST["Lahan Kiri 2"],
    ["Lahan Kiri 3"]  = LAHAN_LIST["Lahan Kiri 3"],
    ["Lahan Kiri 4"]  = LAHAN_LIST["Lahan Kiri 4"],
    -- Plot 4: terpisah, tidak masuk "Semua Lahan"
    ["Semua Plot 4"]  = mergePlotGroups({"Plot 4 Kanan 1", "Plot 4 Kanan 2", "Plot 4 Kiri A", "Plot 4 Kiri B"}),
    ["Plot 4 Kanan 1"] = LAHAN_LIST["Plot 4 Kanan 1"],
    ["Plot 4 Kanan 2"] = LAHAN_LIST["Plot 4 Kanan 2"],
    ["Plot 4 Kiri A"]  = LAHAN_LIST["Plot 4 Kiri A"],
    ["Plot 4 Kiri B"]  = LAHAN_LIST["Plot 4 Kiri B"],
}

local currentLahanIndex = 1
for idx, name in ipairs(LAHAN_CATEGORIES) do
    if name == PlantConfig.DEFAULT_LAHAN then
        currentLahanIndex = idx
        break
    end
end

local function getActivePlots()
    local name = LAHAN_CATEGORIES[currentLahanIndex]
    return LAHAN_PRESETS[name] or {}
end

-- 2. Auto Clean Configuration
local CleanConfig = {
    TargetName = "kotoran",
    TargetMaterial = Enum.Material.Plastic,
    DefaultKosanID = "8833771934_19",
    DefaultRadius = 9999, -- Default Jarak Jauh (9999 studs untuk jangkauan global)
    DefaultLoop = 0.1, -- Dipercepat dari 0.5s ke 0.1s
    MinLoopInterval = 0.02,
}

local CleanState = {
    CurrentKosanID = CleanConfig.DefaultKosanID,
    KosanOwner = "",
    RoomNumber = "",
    Radius = CleanConfig.DefaultRadius,
    LoopInterval = CleanConfig.DefaultLoop,
    USE_TELEPORT = true -- Mode Jarak Jauh (Auto TP ke kotoran)
}

local function parseKosanID(idString)
    local parts = string.split(tostring(idString), "_")
    return parts[1] or "-", parts[2] or "-"
end
CleanState.KosanOwner, CleanState.RoomNumber = parseKosanID(CleanState.CurrentKosanID)

-- ========================================================
-- AUTO-DETECT KOSAN SENDIRI (berdasarkan UserId, tanpa input manual)
-- ========================================================
-- Mencari model/folder kosan di Workspace yang ID atau attribute-nya cocok
-- dengan UserId milik kita sendiri (format umum game ini: "UserID_RoomID",
-- contoh "8833771934_19"), lalu mengisi CleanState otomatis.
-- CATATAN: ini pencarian berdasarkan pola nama/attribute yang sudah dipakai
-- di bagian lain script (lihat extractKosanId & isOwnedByMe). Kalau struktur
-- kosan di game berbeda dari dugaan, hasilnya bisa tidak ketemu — di situasi
-- itu silakan isi manual seperti biasa lewat kotak ID KOSAN.
local function autoDetectOwnKosan()
    local myId = tostring(LocalPlayer.UserId)
    local myName = string.lower(LocalPlayer.Name)

    local function attrMatchesMe(obj)
        local ok, attrs = pcall(function() return obj:GetAttributes() end)
        if not ok or not attrs then return nil end
        -- Cek field umum pemilik lebih dulu
        local ownerVal = attrs.Owner or attrs.OwnerId or attrs.UserId or attrs.PemilikId or attrs.Pemilik
        if ownerVal and tostring(ownerVal) == myId then
            local id = attrs.KosanID or attrs.kosanId or attrs.Id or attrs.ID or attrs.RoomId or attrs.RoomNumber
            if id then return tostring(id) end
            return nil, true -- owner cocok tapi ID eksplisit tidak ada
        end
        -- Kadang ID lengkap langsung ada sebagai attribute
        local idVal = attrs.KosanID or attrs.kosanId
        if idVal and string.find(tostring(idVal), myId, 1, true) then
            return tostring(idVal)
        end
        return nil
    end

    local function nameMatchesMe(obj)
        -- Pola persis "UserID_RoomID", contoh "8833771934_19"
        if string.match(obj.Name, "^" .. myId .. "_%d+$") then
            return obj.Name
        end
        return nil
    end

    local best, bestOwnerOnly = nil, nil

    local function scanFolder(container)
        for _, obj in ipairs(container:GetChildren()) do
            if obj:IsA("Model") or obj:IsA("Folder") or obj:IsA("BasePart") then
                local byName = nameMatchesMe(obj)
                if byName then return byName end

                local byAttr, ownerOnlyHit = attrMatchesMe(obj)
                if byAttr then return byAttr end
                if ownerOnlyHit and not bestOwnerOnly then
                    bestOwnerOnly = obj.Name -- simpan sebagai cadangan kalau tidak ada ID eksplisit
                end

                -- Cek satu level ke dalam (mis. folder "Kosan" -> model per pemain)
                for _, sub in ipairs(obj:GetChildren()) do
                    if sub:IsA("Model") or sub:IsA("BasePart") then
                        local subByName = nameMatchesMe(sub)
                        if subByName then return subByName end
                        local subByAttr = attrMatchesMe(sub)
                        if subByAttr then return subByAttr end
                    end
                end
            end
        end
        return nil
    end

    -- 1. Prioritaskan folder yang namanya mengandung kata kosan/kamar/room/plot
    for _, child in ipairs(Workspace:GetChildren()) do
        local lname = string.lower(child.Name)
        if string.find(lname, "kosan", 1, true) or string.find(lname, "kamar", 1, true)
            or string.find(lname, "room", 1, true) or string.find(lname, "plot", 1, true) then
            best = scanFolder(child)
            if best then break end
        end
    end

    -- 2. Fallback: pindai langsung semua descendant Workspace (lebih lambat, dipakai kalau cara 1 gagal)
    if not best then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") or obj:IsA("BasePart") then
                local byName = nameMatchesMe(obj)
                if byName then best = byName break end
            end
        end
    end

    best = best or bestOwnerOnly
    if best then
        return true, best
    end
    return false, nil
end

-- Terapkan hasil deteksi ke CleanState (dipanggil saat start & lewat tombol GUI)
local function applyDetectedKosan(showLog)
    local ok, id = autoDetectOwnKosan()
    if ok and id and id ~= "" then
        CleanState.CurrentKosanID = id
        CleanState.KosanOwner, CleanState.RoomNumber = parseKosanID(id)
        if showLog then
            print("[IndoKost] Kosan sendiri terdeteksi otomatis: " .. id)
        end
        return true, id
    end
    if showLog then
        warn("[IndoKost] Kosan sendiri tidak terdeteksi otomatis, silakan isi manual di kotak ID KOSAN.")
    end
    return false, nil
end

-- Coba deteksi otomatis sekali saat script dimuat (diam-diam, tidak mengganggu kalau gagal)
pcall(function() applyDetectedKosan(false) end)

-- ========================================================
-- HELPER: SAFE TELEPORT (JARAK JAUH)
-- ========================================================
local function safeTeleport(targetPos: Vector3)
    local char = LocalPlayer.Character
    if not char then return end

    local hum = char:FindFirstChildWhichIsA("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")

    if hum and hum.Sit then
        hum.Sit = false
    end

    if hrp then
        pcall(function()
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end)
        local _adPos = (AntiDetect and AntiDetect.cfg.Enabled) and AntiDetect.jitterPos(targetPos) or targetPos
        hrp.CFrame = CFrame.new(_adPos + Vector3.new(0, 3, 0))
    end
end

-- ========================================================
-- COMPAT LAYER (MULTI-EXECUTOR)
-- ========================================================
-- Menekan ProximityPrompt: pakai fireproximityprompt bila ada,
-- jika tidak ada pakai simulasi tahan tombol (InputHoldBegin/End)
local function firePrompt(prompt)
    if typeof(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, prompt)
        if ok then return true end
    end

    local ok = pcall(function()
        prompt:InputHoldBegin()
        task.wait((prompt.HoldDuration or 0) + 0.05)
        prompt:InputHoldEnd()
    end)
    return ok
end

local function getExecutorName()
    if typeof(identifyexecutor) == "function" then
        local ok, name, version = pcall(identifyexecutor)
        if ok and name then
            return tostring(name) .. (version and (" " .. tostring(version)) or "")
        end
    end
    return "Unknown"
end

print(string.format("[IndoKost] Executor: %s | fireproximityprompt: %s | firesignal: %s | gethui: %s",
    getExecutorName(),
    typeof(fireproximityprompt) == "function" and "ya" or "fallback",
    typeof(firesignal) == "function" and "ya" or "fallback",
    typeof(gethui) == "function" and "ya" or "CoreGui/PlayerGui"))

-- ========================================================
-- NETWORK RESOLVERS
-- ========================================================
-- Knit Tanam Service
local function resolvePlantRemote(remoteName: string)
    local success, remote = pcall(function()
        return ReplicatedStorage
            :WaitForChild("NKSystem", 5)
            :WaitForChild("Packages", 5)
            :WaitForChild("Knit", 5)
            :WaitForChild("Services", 5)
            :WaitForChild("TanamService", 5)
            :WaitForChild("RF", 5)
            :WaitForChild(remoteName, 5)
    end)
    return if success then remote else nil
end

local beliBibitRF = resolvePlantRemote("BeliBibit")
local tanamRF = resolvePlantRemote("Tanam")

-- Kosan Clean Remote
local CleanEvent = nil
pcall(function()
    CleanEvent = ReplicatedStorage
        :WaitForChild("NKSystem", 5)
        :WaitForChild("Packages", 5)
        :WaitForChild("Knit", 5)
        :WaitForChild("Services", 5)
        :WaitForChild("KosanStateService", 5)
        :WaitForChild("RE", 5)
        :WaitForChild("CleanProgress", 5)
end)

local function fireCleanSignal(targetId)
    if not CleanEvent then return end
    if typeof(firesignal) == "function" then
        firesignal(CleanEvent.OnClientEvent, targetId, "Kotor", true)
    else
        pcall(function() CleanEvent:FireServer(targetId, "Kotor", true) end)
    end
end

local function findNearestDirt()
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    local rootPos = char.HumanoidRootPart.Position

    local nearest, minDist = nil, CleanState.Radius
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:lower() == CleanConfig.TargetName:lower() then
            if obj.Material == CleanConfig.TargetMaterial then
                local dist = (obj.Position - rootPos).Magnitude
                if dist <= minDist then
                    minDist = dist
                    nearest = obj
                end
            end
        end
    end
    return nearest
end

-- ========================================================
-- AUTO SAMPAH (BAGIAN DARI AUTO CLEAN): AMBIL + BUANG
-- ========================================================
local TrashConfig = {
    -- Kata kunci (huruf kecil). Dicocokkan dengan nama/teks ProximityPrompt
    -- dan nama 3 parent di atasnya. Sesuaikan dengan nama objek di game.
    PickupKeywords  = { "sampah", "trash", "garbage", "litter" },
    DisposeKeywords = { "tong sampah", "tempat sampah", "trashcan", "trash can", "trash bin", "dustbin", "buang", "dispose" },
    CleanDoneStreak = 3, -- berapa kali cek berturut-turut tanpa kotoran sebelum cek persen kebersihan

    -- Tunggu kebersihan rumah 100% sebelum lanjut ke sampah
    RequireFullClean = true,
    CleanPercentKeywords = { "bersih", "clean", "kebersihan", "kotor" }, -- teks/nama UI persen kebersihan
    CleanPercentTimeout = 0, -- detik. 0 = tunggu 100% tanpa batas waktu; isi mis. 120 agar tidak macet

    -- Deteksi "penuh" (mode gabungan: ambil sampai penuh dulu, baru buang)
    MaxCarry = 5, -- kapasitas bawa sampah. SESUAIKAN dengan game
    FullKeywords = { "penuh", "inventory full", "backpack full", "bag full" },
    NoPromptLimit = 3,        -- berapa kali berturut-turut tidak ada target sebelum ganti fase
    DisposePhaseTimeout = 20, -- detik, batas maksimal fase buang sebelum balik ambil

    -- Kecepatan buang sampah (burst: 1x cari tong + 1x TP, lalu tembak berturut-turut)
    DisposeSettleDelay = 0.03,  -- jeda setelah TP ke tong sebelum mulai buang
    DisposeFireDelay = 0.04,    -- jeda antar buang sampah di tong yang sama
    DisposeLoopInterval = 0.1,  -- jeda antar loop selama fase BUANG (menggantikan LoopInterval)

    -- Buang hanya ke tong milik kosan sendiri
    OwnBinOnly = true,          -- true = hanya tong yang cocok dengan ID kosan / owner kita
    DisposeFallbackRadius = 150 -- studs. Bila tidak ada tong yang cocok owner, pakai tong terdekat
                                -- dari lokasi ambil sampah dalam radius ini. 0 = tanpa fallback
}

local TrashState = {
    Enabled = true,         -- ikut alur sampah setelah rumah bersih
    Phase = "BERSIH",       -- "BERSIH" > "TUNGGU" > "AMBIL" > "BUANG"
    PickupCount = 0,
    DisposeCount = 0,
    PickedSinceDispose = 0,
    DisposedThisPhase = 0,
    ToolDetected = false,   -- true bila sampah terdeteksi sebagai Tool di Backpack
    NoticeCached = false,
    HomePos = nil,          -- lokasi terakhir ambil sampah (jangkar kosan sendiri)
    LastBinLogged = nil
}

local onTrashUpdate = function() end -- diisi oleh GUI

local function hasKeyword(text, list)
    for _, kw in ipairs(list) do
        if string.find(text, kw, 1, true) then
            return true
        end
    end
    return false
end

local function promptSignature(prompt)
    local parts = { prompt.Name, prompt.ActionText, prompt.ObjectText }
    local inst = prompt.Parent
    for _ = 1, 3 do
        if not inst or inst == Workspace then break end
        table.insert(parts, inst.Name)
        inst = inst.Parent
    end
    return string.lower(table.concat(parts, " "))
end

local function promptPosition(prompt)
    local parent = prompt.Parent
    if not parent then return nil end
    if parent:IsA("BasePart") then
        return parent.Position
    elseif parent:IsA("Attachment") then
        return parent.WorldPosition
    elseif parent:IsA("Model") then
        local ok, pivot = pcall(function() return parent:GetPivot() end)
        if ok then return pivot.Position end
    end
    return nil
end

-- Token identitas kosan sendiri (huruf kecil, minimal 4 karakter agar tidak salah cocok)
local function ownerTokens()
    local tokens = {}
    local function add(v)
        v = string.lower(tostring(v or ""))
        if #v >= 4 and v ~= "-" then table.insert(tokens, v) end
    end
    add(CleanState.CurrentKosanID) -- UserID_RoomID lengkap
    add(CleanState.KosanOwner)     -- UserID pemilik
    add(LocalPlayer.UserId)
    add(LocalPlayer.Name)
    add(LocalPlayer.DisplayName)
    return tokens
end

-- Apakah objek (atau salah satu parent-nya sampai Workspace) milik kosan kita?
-- Dicek lewat nama dan Attribute (mis. Owner / UserId / KosanID).
local function isOwnedByMe(inst, tokens)
    local node = inst
    while node and node ~= Workspace and node ~= game do
        local lname = string.lower(node.Name)
        for _, tk in ipairs(tokens) do
            if string.find(lname, tk, 1, true) then return true end
        end

        local okAttr, attrs = pcall(function() return node:GetAttributes() end)
        if okAttr and attrs then
            for _, value in pairs(attrs) do
                local sv = string.lower(tostring(value))
                for _, tk in ipairs(tokens) do
                    if sv == tk or string.find(sv, tk, 1, true) then return true end
                end
            end
        end

        node = node.Parent
    end
    return false
end

local function logBinChoice(prompt, owned)
    if prompt == TrashState.LastBinLogged then return end
    TrashState.LastBinLogged = prompt
    if prompt then
        print(string.format("[IndoKost] Tong dipilih (%s): %s",
            owned and "cocok owner" or "fallback terdekat", prompt:GetFullName()))
    else
        warn("[IndoKost] Tidak ada tong milik kosan sendiri yang ditemukan (cek ID kosan / DisposeFallbackRadius)")
    end
end

local function findNearestTrashPrompt(isDispose)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end

    local ownOnly = isDispose and TrashConfig.OwnBinOnly
    local tokens = ownOnly and ownerTokens() or nil
    local anchor = TrashState.HomePos or hrp.Position

    local best, bestDist = nil, math.huge   -- terdekat (atau terdekat milik sendiri)
    local fb, fbDist = nil, math.huge       -- cadangan: terdekat dari jangkar kosan

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Enabled then
            local sig = promptSignature(obj)
            local isBin = hasKeyword(sig, TrashConfig.DisposeKeywords)
            local match
            if isDispose then
                match = isBin
            else
                -- Pick up: cocok "sampah" tapi BUKAN tempat sampah
                match = (not isBin) and hasKeyword(sig, TrashConfig.PickupKeywords)
            end

            if match then
                local pos = promptPosition(obj)
                if pos then
                    local dist = (pos - hrp.Position).Magnitude
                    if ownOnly then
                        if isOwnedByMe(obj, tokens) then
                            if dist < bestDist then
                                bestDist = dist
                                best = obj
                            end
                        elseif TrashConfig.DisposeFallbackRadius > 0 then
                            local d2 = (pos - anchor).Magnitude
                            if d2 <= TrashConfig.DisposeFallbackRadius and d2 < fbDist then
                                fbDist = d2
                                fb = obj
                            end
                        end
                    elseif dist < bestDist then
                        bestDist = dist
                        best = obj
                    end
                end
            end
        end
    end

    if ownOnly then
        local chosen = best or fb
        logBinChoice(chosen, best ~= nil)
        return chosen
    end
    return best
end

-- Hitung sampah yang sedang dibawa (Tool di Backpack / Character)
local function getCarriedTrash()
    local n = 0
    local function scan(container)
        if not container then return end
        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") and hasKeyword(string.lower(item.Name), TrashConfig.PickupKeywords) then
                n += 1
            end
        end
    end
    scan(LocalPlayer:FindFirstChildOfClass("Backpack"))
    scan(LocalPlayer.Character)
    return n
end

-- Cek notifikasi "penuh" yang tampil di layar
local function guiShown(obj)
    local inst = obj
    while inst and inst ~= PlayerGui do
        if inst.Name == "IndoKostUltraHub" then return false end
        if inst:IsA("GuiObject") and not inst.Visible then return false end
        if inst:IsA("ScreenGui") and not inst.Enabled then return false end
        inst = inst.Parent
    end
    return true
end

local lastNoticeScan = 0
local function fullNoticeVisible()
    if os.clock() - lastNoticeScan < 1 then
        return TrashState.NoticeCached
    end
    lastNoticeScan = os.clock()

    local found = false
    for _, obj in ipairs(PlayerGui:GetDescendants()) do
        if obj:IsA("TextLabel") and obj.Text ~= "" and obj.TextTransparency < 1 and guiShown(obj) then
            if hasKeyword(string.lower(obj.Text), TrashConfig.FullKeywords) then
                found = true
                break
            end
        end
    end
    TrashState.NoticeCached = found
    return found
end

local function isTrashFull()
    local carried = getCarriedTrash()
    if carried > 0 then TrashState.ToolDetected = true end

    -- 1) Jumlah sampah di tas mencapai kapasitas
    if carried >= TrashConfig.MaxCarry then return true end
    -- 2) Muncul notifikasi tas penuh di layar
    if fullNoticeVisible() then return true end
    -- 3) Cadangan (sampah bukan Tool): hitung jumlah pick up
    if not TrashState.ToolDetected and TrashState.PickedSinceDispose >= TrashConfig.MaxCarry then
        return true
    end
    return false
end

local function isTrashEmpty()
    if TrashState.DisposedThisPhase < 1 then return false end
    if TrashState.ToolDetected then
        return getCarriedTrash() == 0
    end
    local need = math.clamp(TrashState.PickedSinceDispose, 1, TrashConfig.MaxCarry)
    return TrashState.DisposedThisPhase >= need
end

-- Baca persen kebersihan rumah dari UI game (teks berisi angka + "%")
-- Return: angka 0-100, atau nil bila tidak ditemukan
local lastPctScan = 0
local cachedPct = nil
local function readCleanPercent()
    if os.clock() - lastPctScan < 0.5 then
        return cachedPct
    end
    lastPctScan = os.clock()

    local found = nil
    for _, obj in ipairs(PlayerGui:GetDescendants()) do
        if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Text ~= "" and guiShown(obj) then
            local text = string.lower(obj.Text)
            local num = string.match(text, "(%d+%.?%d*)%s*%%")
            if num then
                -- Cocokkan teks + nama objek & 3 parent dengan kata kunci kebersihan
                local parts = { text, obj.Name }
                local inst = obj.Parent
                for _ = 1, 3 do
                    if not inst or inst == PlayerGui then break end
                    table.insert(parts, string.lower(inst.Name))
                    inst = inst.Parent
                end
                if hasKeyword(table.concat(parts, " "), TrashConfig.CleanPercentKeywords) then
                    found = tonumber(num)
                    break
                end
            end
        end
    end

    cachedPct = found
    return found
end

-- Return: "noprompt" | "nofire" | "ok"
local function trashStep(isDispose)
    local prompt = findNearestTrashPrompt(isDispose)
    if not prompt then return "noprompt" end

    if CleanState.USE_TELEPORT then
        local pos = promptPosition(prompt)
        if pos then
            safeTeleport(pos)
            task.wait(0.06)
        end
    end

    local ok = pcall(function()
        prompt.RequiresLineOfSight = false
        prompt.MaxActivationDistance = 999999
        prompt.HoldDuration = 0
        if not firePrompt(prompt) then error("firePrompt gagal") end
    end)

    if not ok then return "nofire" end

    if isDispose then
        TrashState.DisposeCount += 1
        TrashState.DisposedThisPhase += 1
    else
        local hp = promptPosition(prompt)
        if hp then TrashState.HomePos = hp end
        TrashState.PickupCount += 1
        TrashState.PickedSinceDispose += 1
    end
    return "ok"
end

local isCleanRunning = false
local cleanThread = nil

-- Buang cepat: cari tong 1x, TP 1x, lalu buang semua sampah berturut-turut
-- Return: "noprompt" | "nofire" | "ok"
local function disposeBurst()
    local prompt = findNearestTrashPrompt(true)
    if not prompt then return "noprompt" end

    if CleanState.USE_TELEPORT then
        local pos = promptPosition(prompt)
        if pos then
            safeTeleport(pos)
            task.wait(TrashConfig.DisposeSettleDelay)
        end
    end

    pcall(function()
        prompt.RequiresLineOfSight = false
        prompt.MaxActivationDistance = 999999
        prompt.HoldDuration = 0
    end)

    local shots
    if TrashState.ToolDetected then
        shots = math.max(getCarriedTrash(), 1)
    else
        shots = math.clamp(TrashState.PickedSinceDispose, 1, TrashConfig.MaxCarry)
    end

    local fired = 0
    for _ = 1, shots do
        if not isCleanRunning or not isScriptRunning then break end
        if not prompt.Parent or not prompt.Enabled then break end

        if not firePrompt(prompt) then break end
        fired += 1
        TrashState.DisposeCount += 1
        TrashState.DisposedThisPhase += 1

        if TrashState.ToolDetected and getCarriedTrash() == 0 then break end
        task.wait(TrashConfig.DisposeFireDelay)
    end

    return fired > 0 and "ok" or "nofire"
end

local function setCleanPhase(phase)
    local prev = TrashState.Phase
    TrashState.Phase = phase
    if phase == "BUANG" then
        TrashState.DisposedThisPhase = 0
    elseif phase == "BERSIH" and prev == "BUANG" then
        TrashState.PickedSinceDispose = 0
    end
    onTrashUpdate()
end

-- ========================================================
-- BACKGROUND WORKERS (DILENGKAPI JARAK JAUH)
-- ========================================================
local isPlantRunning = false
local plantThread = nil

local function executePlantCycle()
    local activePlots = getActivePlots()
    if #activePlots == 0 then return end

    -- Radius khusus Plot 4: hanya tanam plot yang berjarak <= PLOT4_RADIUS dari karakter
    local lahanName = LAHAN_CATEGORIES[currentLahanIndex] or ""
    -- (dilewati bila Auto TP aktif, karena karakter akan teleport ke plotnya sendiri)
    if not PlantConfig.USE_TELEPORT and string.sub(lahanName, 1, 6) == "Plot 4" then
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local inRange = {}
            for _, plotPos in ipairs(activePlots) do
                if (plotPos - hrp.Position).Magnitude <= PlantConfig.PLOT4_RADIUS then
                    table.insert(inRange, plotPos)
                end
            end
            activePlots = inRange
        end

        if #activePlots == 0 then
            task.wait(1) -- tidak ada plot dalam radius, cek lagi sebentar
            return
        end
    end

    if beliBibitRF then
        local buySuccess, buyErr = pcall(function()
            return beliBibitRF:InvokeServer(PlantConfig.CROP_NAME, PlantConfig.BUY_COUNT)
        end)
        if not buySuccess then
            warn("[AutoFarm Error]: Beli bibit gagal:", buyErr)
        end
    end

    task.wait((AntiDetect and AntiDetect.cfg.Enabled) and AntiDetect.jitterDelay(PlantConfig.INTER_ACTION_DELAY) or PlantConfig.INTER_ACTION_DELAY)

    for index, plotPos in ipairs(activePlots) do
        if not isPlantRunning or not isScriptRunning then break end

        if PlantConfig.USE_TELEPORT then
            safeTeleport(plotPos)
            task.wait(PlantConfig.TP_SETTLE_DELAY)
            if not isPlantRunning or not isScriptRunning then break end
        end

        if tanamRF then
            local plantSuccess, plantErr = pcall(function()
                return tanamRF:InvokeServer(PlantConfig.CROP_NAME, plotPos)
            end)
            if not plantSuccess then
                warn(string.format("[AutoFarm Error]: Plot #%d gagal: %s", index, tostring(plantErr)))
            end
        end

        task.wait(PlantConfig.INTER_ACTION_DELAY)
    end
end

local function startPlantingLoop()
    plantThread = task.spawn(function()
        while isPlantRunning and isScriptRunning do
            executePlantCycle()
            task.wait(PlantConfig.CYCLE_COOLDOWN)
        end
    end)
end

local function stopPlantingLoop()
    isPlantRunning = false
    if plantThread then
        task.cancel(plantThread)
        plantThread = nil
    end
end

local function cleanDirtStep(target)
    -- Mode Jarak Jauh: Teleport ke dekat kotoran
    if CleanState.USE_TELEPORT then
        safeTeleport(target.Position)
        task.wait((AntiDetect and AntiDetect.cfg.Enabled) and AntiDetect.jitterDelay(0.02) or 0.02)
    end

    fireCleanSignal(CleanState.CurrentKosanID)

    -- Bypass jarak ProximityPrompt kotoran
    local prompt = target:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt then
        prompt.RequiresLineOfSight = false
        prompt.MaxActivationDistance = 999999
        prompt.HoldDuration = 0
        if prompt.Enabled then
            pcall(firePrompt, prompt)
        end
    end
end

-- Alur: BERSIH (kotoran) > TUNGGU (sampah muncul) > AMBIL (sampai penuh) > BUANG > BERSIH ...
local function startCleaningLoop()
    cleanThread = task.spawn(function()
        local noDirtStreak = 0
        local noPromptStreak = 0
        local disposeStart = 0
        local waitFullStart = nil

        setCleanPhase("BERSIH")

        while isCleanRunning and isScriptRunning do
            local phase = TrashState.Phase

            if not TrashState.Enabled then
                -- Mode sampah dimatikan: hanya bersihkan kotoran seperti biasa
                phase = "BERSIH"
                if TrashState.Phase ~= "BERSIH" then setCleanPhase("BERSIH") end
            end

            if phase == "BERSIH" then
                if TrashState.Enabled then
                    TrashState.CleanPercent = readCleanPercent()
                end

                local target = findNearestDirt()
                if target then
                    noDirtStreak = 0
                    waitFullStart = nil
                    cleanDirtStep(target)
                else
                    noDirtStreak += 1
                    if TrashState.Enabled and noDirtStreak >= TrashConfig.CleanDoneStreak then
                        -- Tidak ada kotoran: pastikan kebersihan sudah 100% dulu
                        local pct = TrashConfig.RequireFullClean and TrashState.CleanPercent or nil
                        local done = (pct == nil) or (pct >= 100)

                        if not done and TrashConfig.CleanPercentTimeout > 0 then
                            waitFullStart = waitFullStart or os.clock()
                            if os.clock() - waitFullStart >= TrashConfig.CleanPercentTimeout then
                                done = true
                            end
                        end

                        if done then
                            noDirtStreak = 0
                            waitFullStart = nil
                            -- Rumah 100% bersih -> tunggu sampah muncul
                            setCleanPhase("TUNGGU")
                        end
                    end
                end

            elseif phase == "TUNGGU" then
                if findNearestDirt() then
                    -- Ada kotoran baru: bersihkan dulu
                    setCleanPhase("BERSIH")
                elseif findNearestTrashPrompt(false) then
                    -- Sampah sudah muncul: mulai ambil
                    noPromptStreak = 0
                    setCleanPhase("AMBIL")
                end

            elseif phase == "AMBIL" then
                local result = trashStep(false)
                noPromptStreak = (result == "ok") and 0 or (noPromptStreak + 1)

                local full = isTrashFull()
                local noMore = noPromptStreak >= TrashConfig.NoPromptLimit
                local carrying = getCarriedTrash() > 0 or TrashState.PickedSinceDispose > 0

                if full or (noMore and carrying) then
                    -- Penuh (atau sampah habis tapi masih bawa) -> buang
                    noPromptStreak = 0
                    disposeStart = os.clock()
                    setCleanPhase("BUANG")
                elseif noMore then
                    -- Tidak ada sampah lagi dan tidak membawa apa-apa -> tunggu lagi
                    noPromptStreak = 0
                    setCleanPhase("TUNGGU")
                end

            elseif phase == "BUANG" then
                local result = disposeBurst()
                noPromptStreak = (result == "ok") and 0 or (noPromptStreak + 1)

                local timedOut = (os.clock() - disposeStart) >= TrashConfig.DisposePhaseTimeout
                local noBin = noPromptStreak >= TrashConfig.NoPromptLimit
                if isTrashEmpty() or timedOut or noBin then
                    noPromptStreak = 0
                    noDirtStreak = 0
                    setCleanPhase("BERSIH")
                end
            end

            onTrashUpdate()
            if TrashState.Phase == "BUANG" then
                task.wait(math.min(CleanState.LoopInterval, TrashConfig.DisposeLoopInterval))
            else
                task.wait(CleanState.LoopInterval)
            end
        end
    end)
end

local function stopCleaningLoop()
    isCleanRunning = false
    if cleanThread then
        task.cancel(cleanThread)
        cleanThread = nil
    end
    TrashState.Phase = "BERSIH"
    TrashState.PickedSinceDispose = 0
    TrashState.DisposedThisPhase = 0
    TrashState.CleanPercent = nil
    onTrashUpdate()
end

-- ========================================================
-- AUTO ACC PENYEWA
-- ========================================================
local TenantConfig = {
    Interval = 1,          -- detik antar permintaan terima penyewa
    SpinAt = 10,           -- spin gratis saat jumlah penyewa mencapai angka ini
    SpinPollInterval = 2,  -- detik antar pengecekan jumlah penyewa
    -- Kata kunci untuk mencari jumlah penyewa di UI / attribute (huruf kecil)
    TenantKeywords = { "penyewa", "tenant" }
}

local TenantState = {
    Running = false,
    CallCount = 0,
    AcceptCount = 0,
    SpinEnabled = false,
    SpinArmed = true,      -- siap spin; aktif lagi setelah jumlah penyewa turun di bawah SpinAt
    SpinBaseline = 0,      -- cadangan: jumlah penyewa diterima yang sudah dipakai untuk spin
    SpinCount = 0,
    DetectedTenants = nil, -- jumlah penyewa terdeteksi
    DetectSource = "-"
}

local tenantRF = nil
local tenantThread = nil
local onTenantUpdate = function() end -- diisi oleh GUI

local function getTenantRemote()
    if tenantRF and tenantRF.Parent then return tenantRF end
    pcall(function()
        tenantRF = ReplicatedStorage
            :WaitForChild("NKSystem", 5)
            :WaitForChild("Packages", 5)
            :WaitForChild("Knit", 5)
            :WaitForChild("Services", 5)
            :WaitForChild("PenyewaService", 5)
            :WaitForChild("RF", 5)
            :WaitForChild("Respond", 5)
    end)
    return tenantRF
end

local spinRF = nil
local function getSpinRemote()
    if spinRF and spinRF.Parent then return spinRF end
    pcall(function()
        spinRF = ReplicatedStorage
            :WaitForChild("NKSystem", 5)
            :WaitForChild("Packages", 5)
            :WaitForChild("Knit", 5)
            :WaitForChild("Services", 5)
            :WaitForChild("GachaService", 5)
            :WaitForChild("RF", 5)
            :WaitForChild("SpinX10WithFree", 5)
    end)
    return spinRF
end

-- Deteksi jumlah penyewa saat ini.
-- Return: jumlah (angka), sumber ("UI" / "Attr"), atau nil bila tidak ditemukan
local function readTenantCount()
    -- 1) UI: teks seperti "Penyewa: 10/10" atau "Penyewa 10"
    for _, obj in ipairs(PlayerGui:GetDescendants()) do
        if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Text ~= "" and guiShown(obj) then
            local text = string.lower(obj.Text)

            local parts = { text, string.lower(obj.Name) }
            local inst = obj.Parent
            for _ = 1, 3 do
                if not inst or inst == PlayerGui then break end
                table.insert(parts, string.lower(inst.Name))
                inst = inst.Parent
            end

            if hasKeyword(table.concat(parts, " "), TenantConfig.TenantKeywords) then
                -- Format "x/y" (mis. 10/10)
                local cur = string.match(text, "(%d+)%s*/%s*%d+")
                if cur then return tonumber(cur), "UI" end

                -- Format "penyewa: 10"
                for _, kw in ipairs(TenantConfig.TenantKeywords) do
                    local n = string.match(text, kw .. "%D*(%d+)")
                    if n then return tonumber(n), "UI" end
                end
            end
        end
    end

    -- 2) Attribute pemain
    local okAttr, attrs = pcall(function() return LocalPlayer:GetAttributes() end)
    if okAttr and attrs then
        for name, value in pairs(attrs) do
            if type(value) == "number" and hasKeyword(string.lower(name), TenantConfig.TenantKeywords) then
                return value, "Attr"
            end
        end
    end

    -- 3) leaderstats / Value di dalam pemain
    for _, child in ipairs(LocalPlayer:GetDescendants()) do
        if (child:IsA("NumberValue") or child:IsA("IntValue"))
            and hasKeyword(string.lower(child.Name), TenantConfig.TenantKeywords) then
            return child.Value, "Value"
        end
    end

    return nil, "-"
end

local spinRF = nil
local function getSpinRemote()
    if spinRF and spinRF.Parent then return spinRF end
    pcall(function()
        spinRF = ReplicatedStorage
            :WaitForChild("NKSystem", 5)
            :WaitForChild("Packages", 5)
            :WaitForChild("Knit", 5)
            :WaitForChild("Services", 5)
            :WaitForChild("GachaService", 5)
            :WaitForChild("RF", 5)
            :WaitForChild("SpinX10WithFree", 5)
    end)
    return spinRF
end

local function doSpin()
    local rf = getSpinRemote()
    if not rf then
        warn("[AutoSpin]: Remote GachaService.SpinX10WithFree tidak ditemukan")
        return false
    end

    local ok, result = pcall(function()
        return rf:InvokeServer()
    end)
    if ok then
        TenantState.SpinCount += 1
    else
        warn("[AutoSpin Error]:", result)
    end
    return ok
end

-- Watcher: spin gacha otomatis saat penyewa sudah 10
local spinWatcher = nil

local function startSpinWatcher()
    if spinWatcher then return end
    spinWatcher = task.spawn(function()
        while TenantState.SpinEnabled and isScriptRunning do
            local count, source = readTenantCount()
            TenantState.DetectedTenants = count
            TenantState.DetectSource = source

            if count ~= nil then
                if count >= TenantConfig.SpinAt then
                    if TenantState.SpinArmed then
                        TenantState.SpinArmed = false -- cegah spin berulang selama penyewa masih >= 10
                        doSpin()
                    end
                else
                    TenantState.SpinArmed = true -- penyewa turun: siap spin lagi saat mencapai 10
                end
            else
                -- Cadangan: jumlah penyewa tidak terbaca -> hitung dari yang diterima script
                if TenantState.AcceptCount - TenantState.SpinBaseline >= TenantConfig.SpinAt then
                    TenantState.SpinBaseline += TenantConfig.SpinAt
                    doSpin()
                end
            end

            onTenantUpdate()
            task.wait(TenantConfig.SpinPollInterval)
        end
        spinWatcher = nil
    end)
end

local function stopSpinWatcher()
    TenantState.SpinEnabled = false
    if spinWatcher then
        task.cancel(spinWatcher)
        spinWatcher = nil
    end
end

local function startTenantWorker()
    if tenantThread then return end
    tenantThread = task.spawn(function()
        while TenantState.Running and isScriptRunning do
            local rf = getTenantRemote()
            if rf then
                local ok, result = pcall(function()
                    return rf:InvokeServer(true) -- true = terima penyewa
                end)
                if ok then
                    TenantState.CallCount += 1
                    if result == true then
                        TenantState.AcceptCount += 1
                    end
                    onTenantUpdate()
                else
                    warn("[AutoAccPenyewa Error]:", result)
                end
            else
                warn("[AutoAccPenyewa]: Remote PenyewaService.Respond tidak ditemukan")
            end
            task.wait(TenantConfig.Interval)
        end
        tenantThread = nil
    end)
end

local function stopTenantWorker()
    TenantState.Running = false
    if tenantThread then
        task.cancel(tenantThread)
        tenantThread = nil
    end
end

-- ========================================================
-- ANTI-AFK (CEGAH KICK IDLE 20 MENIT)
-- ========================================================
local isAntiAfkRunning = false
local antiAfkConn = nil
local antiAfkThread = nil
local ANTI_AFK_INTERVAL = 55 -- detik, sinyal cadangan berkala

local function antiAfkPulse()
    local ok = pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end)

    if not ok then
        -- Cadangan bila VirtualUser tidak tersedia di executor
        pcall(function()
            local vim = game:GetService("VirtualInputManager")
            vim:SendMouseButtonEvent(0, 0, 1, true, game, 0)
            task.wait(0.05)
            vim:SendMouseButtonEvent(0, 0, 1, false, game, 0)
        end)
    end
end

local function startAntiAfk()
    if antiAfkConn then return end

    -- Respon saat Roblox mendeteksi karakter idle
    antiAfkConn = LocalPlayer.Idled:Connect(antiAfkPulse)

    -- Sinyal cadangan berkala
    antiAfkThread = task.spawn(function()
        while isAntiAfkRunning and isScriptRunning do
            task.wait(ANTI_AFK_INTERVAL)
            if not isAntiAfkRunning or not isScriptRunning then break end
            antiAfkPulse()
        end
    end)
end

local function stopAntiAfk()
    isAntiAfkRunning = false
    if antiAfkConn then
        antiAfkConn:Disconnect()
        antiAfkConn = nil
    end
    if antiAfkThread then
        task.cancel(antiAfkThread)
        antiAfkThread = nil
    end
end

-- ========================================================
-- ANTI-DETECT MODULE
-- ========================================================
local AntiDetect = (function()
    local cfg = {
        Enabled         = true,
        TpJitter        = true,
        JitterRange     = 0.6,
        JitterY         = 0.0,
        DelayJitter     = true,
        DelayJitterMin  = 0.02,
        DelayJitterMax  = 0.08,
        RateLimit       = true,
        MinRateInterval = 0.08,
    }
    local state = { LastInvoke = 0, BlockCount = 0, JitterCount = 0 }

    local function jitterPos(pos)
        if not cfg.Enabled or not cfg.TpJitter then return pos end
        local rx = (math.random() * 2 - 1) * cfg.JitterRange
        local rz = (math.random() * 2 - 1) * cfg.JitterRange
        local ry = (math.random() * 2 - 1) * cfg.JitterY
        state.JitterCount += 1
        return Vector3.new(pos.X + rx, pos.Y + ry, pos.Z + rz)
    end

    local function jitterDelay(base)
        if not cfg.Enabled or not cfg.DelayJitter then return base end
        local noise = cfg.DelayJitterMin + math.random() * (cfg.DelayJitterMax - cfg.DelayJitterMin)
        return base + noise
    end

    local function checkRate()
        if not cfg.Enabled or not cfg.RateLimit then return end
        local now = os.clock()
        local gap = now - state.LastInvoke
        if gap < cfg.MinRateInterval then
            state.BlockCount += 1
            task.wait(cfg.MinRateInterval - gap + 0.005)
        end
        state.LastInvoke = os.clock()
    end

    local function safeInvoke(rf, ...)
        checkRate()
        return pcall(function(...) return rf:InvokeServer(...) end, ...)
    end

    local function safeFire(re, ...)
        checkRate()
        pcall(function(...) re:FireServer(...) end, ...)
    end

    return { cfg = cfg, state = state, jitterPos = jitterPos, jitterDelay = jitterDelay, checkRate = checkRate, safeInvoke = safeInvoke, safeFire = safeFire }
end)()

-- Semua logika ternak/traktor/kotoran/rute dibungkus satu fungsi agar tidak
-- melebihi batas 200 variabel local di tingkat atas. Antarmuka lewat tabel TernakHub.
local TernakHub = (function()
    local cb = {
        traktor = function() end,
        dung = function() end,
        route = function() end,
        masukkan = function() end,
        pakan = function() end
    }
    local RunService = game:GetService("RunService")

    -- ========================================================
    -- AUTO SPAWN & MENGEMUDI TRAKTOR (TraktorService)
    -- Dua fitur terpisah: Auto Spawn dan Auto Mengemudi punya tombol ON/OFF masing-masing
    -- ========================================================
    local TraktorConfig = {
        VehicleType = "Traktor",  -- argumen pertama Spawn
        SpawnInterval = 5,        -- detik cek traktor sudah ada atau belum
        SpawnWaitTimeout = 5,     -- detik menunggu traktor muncul setelah Spawn
        DriveInterval = 3,        -- detik cek perlu mulai mengemudi atau tidak
        AutoBoard = true,         -- TP ke traktor lalu duduk di kursinya sebelum MulaiMengemudi
        BoardSettleDelay = 0.3,   -- jeda setelah TP / mencoba duduk sebelum dicek
        BoardRetries = 3          -- jumlah percobaan naik per traktor
    }

    local TraktorState = {
        SpawnRunning = false,
        DriveRunning = false,
        SpawnCount = 0,
        DriveCount = 0,
        LastDrivenModel = nil,   -- traktor terakhir yang sudah dikemudikan
        LastDrivenChar = nil     -- karakter saat itu (bila respawn, mengemudi diulang)
    }

    local traktorSpawnThread = nil
    local traktorDriveThread = nil
    local traktorRemotes = {}

    local function getTraktorRemote(kind, name)
        local key = kind .. "." .. name
        local cached = traktorRemotes[key]
        if cached and cached.Parent then return cached end

        local ok, remote = pcall(function()
            return ReplicatedStorage
                :WaitForChild("NKSystem", 5)
                :WaitForChild("Packages", 5)
                :WaitForChild("Knit", 5)
                :WaitForChild("Services", 5)
                :WaitForChild("TraktorService", 5)
                :WaitForChild(kind, 5)
                :WaitForChild(name, 5)
        end)
        if ok and remote then
            traktorRemotes[key] = remote
            return remote
        end
        return nil
    end

    -- Traktor milik sendiri: workspace.KendaraanTraktor.Traktor_<UserId>
    local function findMyTraktor()
        local folder = Workspace:FindFirstChild("KendaraanTraktor")
        if not folder then return nil end

        local exact = folder:FindFirstChild("Traktor_" .. tostring(LocalPlayer.UserId))
        if exact then return exact end

        local tokens = ownerTokens()
        for _, child in ipairs(folder:GetChildren()) do
            local lname = string.lower(child.Name)
            for _, tk in ipairs(tokens) do
                if string.find(lname, tk, 1, true) then return child end
            end
        end
        return nil
    end

    -- Pengaturan rute menyetir + nama model traktor yang dikemudikan
    local RouteConfig = {
        ModelName = "Traktor_Kotoran", -- nama/id model di workspace.KendaraanTraktor (nama persis, atau awalan + ID kita)
        -- Profil rute (satu aktif sekali waktu karena memakai traktor yang sama):
        Profiles = {
            { -- 1: rute Plot 8 (Kandang_1 .. Kandang_8)
                Name = "Plot 8",
                KandangNames = { "Kandang_1", "Kandang_2", "Kandang_3", "Kandang_4",
                                 "Kandang_5", "Kandang_6", "Kandang_7", "Kandang_8" },
                KandangSelected = { true, true, true, true, true, true, true, true },
                -- Bila nama Kandang_N sama di beberapa plot: utamakan yang berada di bawah objek
                -- bernama mengandung kata kunci ini (huruf kecil). Hanya preferensi, bukan syarat.
                PlotKeywords = { "plot 8", "plot_8", "plot8" }
            },
            { -- 3: Rute Pakan, palung_1 -> palung_2 (kasih pakan saat tiba di tiap palung)
                Name = "Pakan",
                KandangNames = { "palung_1", "palung_2" },
                KandangSelected = { true, true },
                PlotKeywords = {},
                StartAtNearest = false, -- selalu mulai dari palung_1 (urutan tetap: palung_1 lalu palung_2)
                DwellTime = 0.3,        -- detik diam di tiap palung (setelah isi pakan) sebelum lanjut (dipercepat ke 0.3 detik)
                LockTargets = true,     -- kunci tujuan ke palung satu kandang saja (abaikan palung kandang sebelah)
                FeedArgs = { 1, 2 } -- argumen IsiPakan untuk tiap tujuan (palung_1 -> 1, palung_2 -> 2)
            }
        },
        Speed = 45,             -- studs/detik (dipercepat dari 25 untuk mengejar kotoran lebih cepat)
        TurnSpeed = 12,         -- kecepatan menghadap arah jalan (makin besar makin cepat)
        ArriveDistance = 4,     -- jarak (studs) dianggap sudah sampai di kandang
        DwellTime = 1.5,        -- detik berhenti di tiap kandang sebelum lanjut
        Loop = true,            -- true = ulangi terus (kandang terakhir -> pertama)
        StartAtNearest = true,  -- mulai dari kandang terpilih yang terdekat
        UseTargetY = false,     -- true = ikuti Y tujuan; false = pertahankan tinggi traktor sekarang
        HeightOffset = 0,       -- tambahan tinggi bila UseTargetY = true
        RequireSeated = true,   -- hanya gerak bila karakter duduk di traktor (agar posisi tersinkron ke server)
        AutoStartDrive = true   -- bila belum duduk, jalankan MulaiMengemudi otomatis (sekali per traktor)
    }

    -- Traktor yang dikemudikan: milik sendiri berawalan ModelName > nama persis ModelName > Traktor_<UserId>
    local function findDriveTraktor()
        local folder = Workspace:FindFirstChild("KendaraanTraktor")
        if not folder then return nil end

        local want = string.lower(RouteConfig.ModelName)
        local tokens = ownerTokens()
        local exactMatch, ownedMatch = nil, nil

        for _, child in ipairs(folder:GetChildren()) do
            local lname = string.lower(child.Name)
            if lname == want then
                exactMatch = child
            elseif string.find(lname, want, 1, true) == 1 and isOwnedByMe(child, tokens) then
                ownedMatch = child
            end
        end

        return ownedMatch or exactMatch or findMyTraktor()
    end

    local function spawnTraktor()
        local rf = getTraktorRemote("RF", "Spawn")
        if not rf then
            warn("[Traktor] Remote TraktorService.Spawn tidak ditemukan")
            return false
        end

        local okCall, result = pcall(function()
            return rf:InvokeServer(TraktorConfig.VehicleType, nil)
        end)

        if okCall and type(result) == "table" and result.ok then
            TraktorState.SpawnCount += 1
            print("[Traktor] Spawn OK")
            return true
        end

        warn("[Traktor] Spawn gagal/ditolak server")
        return false
    end

    local function driveTraktor(model)
        if typeof(firesignal) ~= "function" then
            warn("[Traktor] Executor tidak mendukung firesignal, mengemudi otomatis tidak bisa dijalankan")
            return false
        end

        local re = getTraktorRemote("RE", "MulaiMengemudi")
        if not re then
            warn("[Traktor] Remote TraktorService.MulaiMengemudi tidak ditemukan")
            return false
        end

        local okFire, err = pcall(function()
            firesignal(re.OnClientEvent, model, {})
        end)
        if not okFire then
            warn("[Traktor Error]:", err)
            return false
        end

        TraktorState.DriveCount += 1
        print("[Traktor] Mulai mengemudi: " .. model.Name)
        return true
    end

    -- TP ke traktor yang di-spawn lalu duduk di kursinya.
    -- Return true bila sudah duduk (atau bila tidak ada kursi/prompt yang bisa dicek)
    local function boardTraktor(model)
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return false end

        local function seated()
            return hum.SeatPart ~= nil and hum.SeatPart:IsDescendantOf(model)
        end
        if seated() then return true end -- sudah duduk, jangan TP (TP melepas dari kursi)

        local seat = model:FindFirstChildWhichIsA("VehicleSeat", true) or model:FindFirstChildWhichIsA("Seat", true)
        local prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true)
        local basePos = seat and seat.Position or model:GetPivot().Position

        if not seat and not prompt then
            -- Kursi/prompt tidak terdeteksi: cukup TP ke traktor, sisanya ditangani MulaiMengemudi
            safeTeleport(basePos)
            task.wait(TraktorConfig.BoardSettleDelay)
            return true
        end

        for _ = 1, TraktorConfig.BoardRetries do
            if not isScriptRunning then return false end

            safeTeleport(basePos)
            task.wait(TraktorConfig.BoardSettleDelay)

            if seat then
                pcall(function() seat:Sit(hum) end) -- bila API tersedia di executor/game
                pcall(function() hrp.CFrame = seat.CFrame * CFrame.new(0, 2, 0) end) -- menyentuh kursi -> duduk otomatis
                task.wait(TraktorConfig.BoardSettleDelay)
                if seated() then break end
            end

            if prompt and prompt.Enabled then
                pcall(function()
                    prompt.RequiresLineOfSight = false
                    prompt.MaxActivationDistance = 999999
                    prompt.HoldDuration = 0
                end)
                pcall(firePrompt, prompt)
                task.wait(TraktorConfig.BoardSettleDelay)
                if seated() then break end
            end
        end

        if seated() then
            print("[Traktor] Duduk di traktor: " .. model.Name)
            return true
        end
        warn("[Traktor] Gagal naik ke traktor " .. model.Name .. " (kursi/prompt tidak merespons)")
        return false
    end

    -- Naik traktor (bila AutoBoard) lalu mulai mengemudi
    local function startDriving(model)
        if TraktorConfig.AutoBoard and not boardTraktor(model) then
            return false
        end
        return driveTraktor(model)
    end

    local function startTraktorSpawnWorker()
        if traktorSpawnThread then return end
        traktorSpawnThread = task.spawn(function()
            while TraktorState.SpawnRunning and isScriptRunning do
                if not findDriveTraktor() then
                    if spawnTraktor() then
                        local waited = 0
                        while TraktorState.SpawnRunning and waited < TraktorConfig.SpawnWaitTimeout and not findDriveTraktor() do
                            task.wait(0.25)
                            waited += 0.25
                        end
                    end
                    cb.traktor()
                end
                task.wait(TraktorConfig.SpawnInterval)
            end
            traktorSpawnThread = nil
        end)
    end

    local function stopTraktorSpawnWorker()
        TraktorState.SpawnRunning = false
        if traktorSpawnThread then
            task.cancel(traktorSpawnThread)
            traktorSpawnThread = nil
        end
    end

    local function startTraktorDriveWorker()
        if traktorDriveThread then return end
        traktorDriveThread = task.spawn(function()
            while TraktorState.DriveRunning and isScriptRunning do
                local model = findDriveTraktor()
                local char = LocalPlayer.Character
                -- Mengemudi sekali per traktor / per karakter (hindari memicu event berulang)
                if model and char and (model ~= TraktorState.LastDrivenModel or char ~= TraktorState.LastDrivenChar) then
                    if startDriving(model) then
                        TraktorState.LastDrivenModel = model
                        TraktorState.LastDrivenChar = char
                        cb.traktor()
                    end
                end
                task.wait(TraktorConfig.DriveInterval)
            end
            traktorDriveThread = nil
        end)
    end

    local function stopTraktorDriveWorker()
        TraktorState.DriveRunning = false
        TraktorState.LastDrivenModel = nil
        TraktorState.LastDrivenChar = nil
        if traktorDriveThread then
            task.cancel(traktorDriveThread)
            traktorDriveThread = nil
        end
    end


    -- ========================================================
    -- AUTO KASIH PAKAN (TernakService.IsiPakan)
    -- Dipakai tombol Auto Kasih Pakan (berkala) dan Rute Pakan (saat tiba di palung)
    -- ========================================================
    local PakanConfig = {
        Slots = { 1, 2 },        -- argumen IsiPakan untuk tombol Auto Kasih Pakan (berkala)
        Interval = 0.3,          -- detik antar siklus (berkala) - dipercepat ke 0.3 detik
        CallDelay = 0.3,         -- detik antar pemanggilan IsiPakan
        CallsPerStop = 1,        -- jumlah IsiPakan tiap kali tiba di palung (Rute Pakan)

        -- Tunggu habis baru isi: IsiPakan hanya dipanggil bila palung terdeteksi kosong
        WaitUntilEmpty = false,  -- ON: isi hanya saat palung habis (default OFF, semua fitur Ternak mulai OFF)
        CheckInterval = 0.3,     -- detik antar pengecekan (Auto Kasih Pakan berkala saat Tunggu Habis ON)
        MinRefillGap = 0.3,      -- detik minimum antar pengisian palung yang sama
        UnknownProbe = true,     -- status tak terbaca: tetap coba isi (server menolak bila belum habis)
        ProbeCooldown = 15       -- detik antar percobaan isi saat status tak terbaca
    }

    local PakanState = {
        Running = false,
        Fill = 0,                -- pemanggilan yang berhasil (ok = true)
        Skip = 0,                -- ditolak server (mis. pakan penuh / stok habis)
        LastStok = nil,
        LastNama = "-",
        Busy = false,
        Status = {},             -- status terakhir per slot: "empty" | "filled" | "unknown"
        StatusLog = {},          -- untuk mencatat perubahan status di console
        LastFill = {},           -- waktu isi berhasil terakhir per slot
        LastProbe = {}           -- waktu percobaan terakhir saat status tak terbaca
    }

    local pakanThread = nil
    local pakanRF = nil

    local function getPakanRemote()
        if pakanRF and pakanRF.Parent then return pakanRF end
        pcall(function()
            pakanRF = ReplicatedStorage
                :WaitForChild("NKSystem", 5)
                :WaitForChild("Packages", 5)
                :WaitForChild("Knit", 5)
                :WaitForChild("Services", 5)
                :WaitForChild("TernakService", 5)
                :WaitForChild("RF", 5)
                :WaitForChild("IsiPakan", 5)
        end)
        return pakanRF
    end

    -- ----- Deteksi palung habis -----
    local PAKAN_EMPTY_WORDS = { "kosong", "empty", "habis" }
    local PAKAN_FILLED_WORDS = { "terisi", "filled", "full", "penuh" }
    local PAKAN_AMOUNT_WORDS = { "pakan", "isi", "food", "feed", "stok", "stock", "jumlah", "amount", "level", "persen", "percent", "kapasitas" }

    local function pakanHasWord(lname, words)
        for _, w in ipairs(words) do
            if string.find(lname, w, 1, true) then return true end
        end
        return false
    end

    -- Tafsirkan pasangan nama/nilai (Attribute / Value) menjadi "empty" / "filled" / nil
    local function interpretPalungValue(name, value)
        local lname = string.lower(tostring(name))
        local t = type(value)
        if pakanHasWord(lname, PAKAN_EMPTY_WORDS) then
            if t == "boolean" then return value and "empty" or "filled" end
            return nil
        end
        if pakanHasWord(lname, PAKAN_FILLED_WORDS) then
            if t == "boolean" then return value and "filled" or "empty" end
            if t == "number" then return value > 0 and "filled" or "empty" end
            return nil
        end
        if pakanHasWord(lname, PAKAN_AMOUNT_WORDS) then
            if t == "number" then return value > 0 and "filled" or "empty" end
            if t == "boolean" then return value and "filled" or "empty" end
            if t == "string" then
                local lv = string.lower(value)
                if lv == "" or lv == "0" or lv == "kosong" or lv == "empty" or lv == "habis" then return "empty" end
                if lv == "terisi" or lv == "penuh" or lv == "full" or lv == "filled" then return "filled" end
            end
        end
        return nil
    end

    -- Tafsirkan teks pada label (mis. "0/100", "25%", "Kosong", "Habis")
    local function interpretPalungText(text)
        local l = string.lower(tostring(text or ""))
        if l == "" then return nil end
        if pakanHasWord(l, PAKAN_EMPTY_WORDS) then return "empty" end
        local cur = string.match(l, "(%d+%.?%d*)%s*/%s*%d+")
        if cur then return tonumber(cur) <= 0 and "empty" or "filled" end
        local pct = string.match(l, "(%d+%.?%d*)%s*%%")
        if pct then return tonumber(pct) <= 0 and "empty" or "filled" end
        if pakanHasWord(l, PAKAN_FILLED_WORDS) then return "filled" end
        return nil
    end

    -- Baca status satu palung dari Attribute, Value, dan teks label di dalamnya
    -- Return: "empty" | "filled" | "unknown", ringkasan (untuk log)
    local function readPalungState(obj)
        local nEmpty, nFilled = 0, 0
        local info = {}

        local function tally(r, label)
            if r == "empty" then
                nEmpty += 1
            elseif r == "filled" then
                nFilled += 1
            end
            table.insert(info, label)
        end

        local nodes = { obj }
        for _, d in ipairs(obj:GetDescendants()) do
            table.insert(nodes, d)
            if #nodes >= 120 then break end
        end

        for _, node in ipairs(nodes) do
            local okA, attrs = pcall(function() return node:GetAttributes() end)
            if okA and attrs then
                for k, v in pairs(attrs) do
                    tally(interpretPalungValue(k, v), tostring(k) .. "=" .. tostring(v))
                end
            end
            if node:IsA("ValueBase") then
                local okV, v = pcall(function() return node.Value end)
                if okV then tally(interpretPalungValue(node.Name, v), node.Name .. "=" .. tostring(v)) end
            end
            if node:IsA("TextLabel") or node:IsA("TextButton") or node:IsA("TextBox") then
                local okT, text = pcall(function() return node.Text end)
                if okT and text and text ~= "" then
                    tally(interpretPalungText(text), "teks:" .. string.sub(tostring(text), 1, 24))
                end
            end
        end

        local status = "unknown"
        if nEmpty > nFilled then
            status = "empty"
        elseif nFilled > nEmpty then
            status = "filled"
        end
        local summary = table.concat(info, ", ")
        if #summary > 200 then summary = string.sub(summary, 1, 200) .. "..." end
        return status, summary
    end

    -- Cari objek palung bernama persis (mis. "palung_1"): milik sendiri > terdekat. Di-cache.
    local palungCache = {}
    local function findPalungObject(name)
        local cached = palungCache[name]
        if cached and cached.Parent then return cached end

        local lname = string.lower(name)
        local tokens = ownerTokens()
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local origin = hrp and hrp.Position

        local best, bestOwned, bestDist = nil, false, math.huge
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if string.lower(obj.Name) == lname and (obj:IsA("BasePart") or obj:IsA("Model") or obj:IsA("Folder")) then
                local owned = isOwnedByMe(obj, tokens)
                local dist = 0
                if origin then
                    local p = obj:IsA("BasePart") and obj.Position or nil
                    if not p and obj:IsA("Model") then
                        local ok, cf = pcall(function() return obj:GetPivot() end)
                        p = ok and cf and cf.Position or nil
                    end
                    if p then dist = (p - origin).Magnitude end
                end
                if not best or (owned and not bestOwned) or (owned == bestOwned and dist < bestDist) then
                    best, bestOwned, bestDist = obj, owned, dist
                end
            end
        end
        palungCache[name] = best
        return best
    end

    -- Perlu diisi sekarang? (hanya bila palung habis, saat WaitUntilEmpty ON)
    local function shouldFeed(slot, palungName)
        if not PakanConfig.WaitUntilEmpty then return true end

        local now = os.clock()
        local lastFill = PakanState.LastFill[slot]
        if lastFill and now - lastFill < PakanConfig.MinRefillGap then return false end

        local name = palungName or ("palung_" .. tostring(slot))
        local obj = findPalungObject(name)
        local status, summary = "unknown", ""
        if obj then
            status, summary = readPalungState(obj)
        end

        if PakanState.StatusLog[slot] ~= status then
            PakanState.StatusLog[slot] = status
            print(string.format("[Pakan] %s => %s | %s", name, status,
                obj and (summary ~= "" and summary or "(tidak ada Attribute/Value/teks)") or "(objek tidak ditemukan)"))
        end
        PakanState.Status[slot] = status
        cb.pakan()

        if status == "empty" then return true end
        if status == "filled" then return false end

        -- Tidak terbaca: coba isi berkala, server yang menolak bila belum habis
        if PakanConfig.UnknownProbe then
            local lastProbe = PakanState.LastProbe[slot]
            if not lastProbe or now - lastProbe >= PakanConfig.ProbeCooldown then
                PakanState.LastProbe[slot] = now
                return true
            end
        end
        return false
    end

    -- IsiPakan:InvokeServer(slot). Return true bila server menjawab ok = true
    local function feedSlot(slot)
        if PakanState.Busy then return false end
        local rf = getPakanRemote()
        if not rf then
            warn("[Pakan] Remote TernakService.IsiPakan tidak ditemukan")
            return false
        end

        PakanState.Busy = true
        local okCall, result = pcall(function()
            return rf:InvokeServer(slot)
        end)
        PakanState.Busy = false

        if okCall and type(result) == "table" and result.ok then
            PakanState.Fill += 1
            PakanState.LastStok = result.stok
            PakanState.LastNama = tostring(result.nama or "-")
            print(string.format("[Pakan] IsiPakan(%s) OK | %s stok: %s | jumlah: %s",
                tostring(slot), PakanState.LastNama, tostring(result.stok), tostring(result.jumlah)))
            cb.pakan()
            return true
        end

        PakanState.Skip += 1
        warn(string.format("[Pakan] IsiPakan(%s) gagal/ditolak server", tostring(slot)))
        if not okCall then
            warn("[Pakan Error]:", result)
        elseif type(result) == "table" and result.stok ~= nil then
            PakanState.LastStok = result.stok
        end
        cb.pakan()
        return false
    end

    -- Isi pakan hanya bila perlu (palung habis bila WaitUntilEmpty ON)
    -- Return: sudahDicoba, berhasil
    local function feedSlotIfNeeded(slot, palungName)
        if not shouldFeed(slot, palungName) then return false, false end
        local ok = feedSlot(slot)
        if ok then PakanState.LastFill[slot] = os.clock() end
        return true, ok
    end

    local function startPakanWorker()
        if pakanThread then return end
        pakanThread = task.spawn(function()
            while PakanState.Running and isScriptRunning do
                for _, slot in ipairs(PakanConfig.Slots) do
                    if not (PakanState.Running and isScriptRunning) then break end
                    local attempted = feedSlotIfNeeded(slot)
                    if attempted then task.wait(PakanConfig.CallDelay) end
                end
                task.wait(PakanConfig.WaitUntilEmpty and PakanConfig.CheckInterval or PakanConfig.Interval)
            end
            pakanThread = nil
        end)
    end

    local function stopPakanWorker()
        PakanState.Running = false
        if pakanThread then
            task.cancel(pakanThread)
            pakanThread = nil
        end
    end

    -- ========================================================
    -- HELPER POSISI & STATUS KENDARAAN (TERNAK)
    -- ========================================================
    local function objPosition(obj)
        if obj:IsA("BasePart") then return obj.Position end
        if obj:IsA("Attachment") then return obj.WorldPosition end
        if obj:IsA("ProximityPrompt") then return promptPosition(obj) end
        if obj:IsA("Model") then
            local ok, cf = pcall(function() return obj:GetPivot() end)
            if ok and cf then return cf.Position end
        end
        local sum, n = Vector3.zero, 0
        for _, d in ipairs(obj:GetDescendants()) do
            if d:IsA("BasePart") then
                sum += d.Position
                n += 1
            end
        end
        return n > 0 and sum / n or nil
    end

    local function isSeatedIn(model)
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local seat = hum and hum.SeatPart
        return seat ~= nil and seat:IsDescendantOf(model)
    end

    -- ========================================================
    -- AUTO MASUKIN KOTORAN DOMBA KE MESIN CONVERT
    -- Auto TP ke mesin convert saat tangki traktor sudah mencapai TankThreshold (300)
    -- lalu otomatis kembali lagi ke posisi/tempat sebelumnya.
    -- ========================================================
    local MasukkanConfig = {
        TankThreshold = 300, -- Masukkan saat isi tangki >= angka ini (default 300)
        Interval = 2,        -- detik antar cek/ulang bila Masukkan gagal saat tangki sudah penuh
        Debounce = 1.5,      -- jeda minimum antar pemicu Masukkan dari event
        AutoTeleport = true, -- Auto TP ke mesin convert saat tangki penuh lalu kembali ke tempat semula
        ConvertPos = nil,    -- Posisi manual Vector3 mesin convert (bila nil, auto-detect dari Workspace)
        SettleDelay = 0.4,   -- detik tunggu di mesin convert sebelum InvokeServer
        ReturnDelay = 0.3    -- detik tunggu setelah convert sebelum TP balik
    }

    local MasukkanState = {
        Running = false,
        Count = 0,   -- jumlah Masukkan yang berhasil
        Fail = 0,    -- jumlah yang ditolak/gagal
        Last = nil,  -- status berhasil/gagal terakhir (untuk log saat berubah)
        Tank = nil,      -- isi tangki terakhir dari event Berubah
        EventConn = nil, -- koneksi listener Berubah
        Busy = false,
        LastTrigger = 0,
        SavedConvertPos = nil
    }

    local CONVERT_KEYWORDS = {
        "convert", "mesin_convert", "mesinconvert", "mesin convert",
        "converter", "convertmachine", "mesinpupuk", "mesin_pupuk", "mesin pupuk"
    }

    -- Cari posisi mesin convert di Workspace
    local function findConvertTarget()
        if MasukkanConfig.ConvertPos then
            return MasukkanConfig.ConvertPos, nil
        end
        if MasukkanState.SavedConvertPos then
            return MasukkanState.SavedConvertPos, nil
        end

        local tokens = ownerTokens()
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local origin = hrp and hrp.Position or Vector3.zero

        -- 1. Cari ProximityPrompt di Workspace (aksi convert / masukkan kotoran / pupuk)
        local bestPrompt, bestPromptPos, bestPromptScore, bestPromptDist = nil, nil, -1, math.huge
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("ProximityPrompt") and obj.Enabled then
                local act = string.lower(obj.ActionText or "")
                local objTxt = string.lower(obj.ObjectText or "")
                local name = string.lower(obj.Name)
                local full = act .. " " .. objTxt .. " " .. name

                if not string.find(full, "pakan", 1, true) and not string.find(full, "makan", 1, true) and not string.find(full, "palung", 1, true) then
                    local matched = false
                    for _, kw in ipairs(CONVERT_KEYWORDS) do
                        if string.find(full, kw, 1, true) then
                            matched = true
                            break
                        end
                    end
                    if not matched and (string.find(full, "masukkan", 1, true) or string.find(full, "masuk", 1, true)) then
                        matched = true
                    end

                    if matched then
                        local pos = promptPosition(obj)
                        if pos then
                            local owned = isOwnedByMe(obj, tokens)
                            local score = owned and 2 or 1
                            local dist = (pos - origin).Magnitude
                            if score > bestPromptScore or (score == bestPromptScore and dist < bestPromptDist) then
                                bestPrompt = obj
                                bestPromptPos = pos
                                bestPromptScore = score
                                bestPromptDist = dist
                            end
                        end
                    end
                end
            end
        end

        if bestPrompt and bestPromptPos then
            return bestPromptPos, bestPrompt
        end

        -- 2. Cari Model / BasePart di Workspace dengan nama mengandung kata kunci convert
        local bestObj, bestObjPos, bestObjScore, bestObjDist = nil, nil, -1, math.huge
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if (obj:IsA("BasePart") or obj:IsA("Model")) and not obj:IsDescendantOf(char) then
                local lname = string.lower(obj.Name)
                local matched = false
                for _, kw in ipairs(CONVERT_KEYWORDS) do
                    if string.find(lname, kw, 1, true) then
                        matched = true
                        break
                    end
                end

                if matched then
                    local pos = objPosition(obj)
                    if pos then
                        local owned = isOwnedByMe(obj, tokens)
                        local score = owned and 2 or 1
                        local dist = (pos - origin).Magnitude
                        if score > bestObjScore or (score == bestObjScore and dist < bestObjDist) then
                            bestObj = obj
                            bestObjPos = pos
                            bestObjScore = score
                            bestObjDist = dist
                        end
                    end
                end
            end
        end

        if bestObj and bestObjPos then
            return bestObjPos, nil
        end

        return nil, nil
    end

    local masukkanThread = nil

    local function masukkanKotoran()
        if MasukkanState.Busy then return false end
        MasukkanState.Busy = true
        MasukkanState.LastTrigger = os.clock()

        local traktor = findDriveTraktor()
        local seated = traktor and isSeatedIn(traktor)

        local prevCFrame = nil
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")

        -- Simpan posisi/CFrame sebelumnya agar bisa balik lagi
        if seated and traktor then
            prevCFrame = traktor:GetPivot()
        elseif hrp then
            prevCFrame = hrp.CFrame
        end

        -- Auto Teleport ke Mesin Convert bila diaktifkan
        local didTeleport = false
        if MasukkanConfig.AutoTeleport then
            local targetPos, prompt = findConvertTarget()
            if targetPos then
                didTeleport = true
                print(string.format("[Masukkan Kotoran] TP ke Convert di (%.1f, %.1f, %.1f)", targetPos.X, targetPos.Y, targetPos.Z))
                if seated and traktor and traktor.Parent then
                    traktor:PivotTo(CFrame.new(targetPos + Vector3.new(0, 2.5, 0)))
                    local root = traktor.PrimaryPart or traktor:FindFirstChildWhichIsA("BasePart", true)
                    if root then
                        root.AssemblyLinearVelocity = Vector3.zero
                        root.AssemblyAngularVelocity = Vector3.zero
                    end
                else
                    safeTeleport(targetPos)
                end

                task.wait(MasukkanConfig.SettleDelay)

                if prompt and prompt.Enabled then
                    pcall(function()
                        prompt.RequiresLineOfSight = false
                        prompt.MaxActivationDistance = 999999
                        prompt.HoldDuration = 0
                    end)
                    pcall(firePrompt, prompt)
                end
            else
                warn("[Masukkan Kotoran] Mesin convert tidak terdeteksi di workspace! Silakan klik 'Set Pos Convert' di tab Ternak.")
            end
        end

        local okCall, result = pcall(function()
            local Event = game:GetService("ReplicatedStorage").NKSystem.Packages.Knit.Services.ConvertService.RF.Masukkan
            return Event:InvokeServer()
        end)

        local success = okCall and result ~= nil and result ~= false
        if success and type(result) == "table" and result.ok == false then
            success = false
        end

        if success then
            MasukkanState.Count += 1
            MasukkanState.Tank = nil -- tunggu data tangki baru dari event Berubah
        else
            MasukkanState.Fail += 1
        end

        if MasukkanState.Last ~= success then
            MasukkanState.Last = success
            if success then
                print("[Masukkan Kotoran] OK - Berhasil convert kotoran!")
            else
                warn("[Masukkan Kotoran] Gagal/ditolak server | " .. tostring(result))
            end
        end

        -- Balik lagi ke tempat semula setelah convert
        if didTeleport and prevCFrame then
            task.wait(MasukkanConfig.ReturnDelay)
            print("[Masukkan Kotoran] Balik lagi ke tempat sebelumnya...")
            if seated and traktor and traktor.Parent and isSeatedIn(traktor) then
                traktor:PivotTo(prevCFrame)
                local root = traktor.PrimaryPart or traktor:FindFirstChildWhichIsA("BasePart", true)
                if root then
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                end
            else
                safeTeleport(prevCFrame.Position)
            end
            task.wait(0.2)
        end

        MasukkanState.Busy = false
        cb.masukkan()
        return success
    end

    -- ========================================================
    -- DETEKSI TANGKI TRAKTOR (MULTI-SOURCE: REMOTE, UI, MODEL, ATTR)
    -- ========================================================
    local TANK_KEYWORDS = { "tangki", "muatan", "kotoran", "tank", "dung", "kapasitas" }

    -- Ekstraksi angka isi tangki dari berbagai format data
    local function parseTankValue(raw)
        if type(raw) == "number" then
            return raw
        end
        if type(raw) == "string" then
            local cur = string.match(raw, "(%d+)%s*/%s*%d+")
            if cur then return tonumber(cur) end
            local n = string.match(raw, "(%d+)")
            if n then return tonumber(n) end
            return nil
        end
        if type(raw) == "table" then
            local fields = { "tangki", "muatan", "isi", "kotoran", "tank", "amount", "current", "value", "val", "count", "kapasitas" }
            for _, f in ipairs(fields) do
                local v = raw[f] or raw[string.upper(string.sub(f, 1, 1)) .. string.sub(f, 2)]
                if v ~= nil then
                    local parsed = parseTankValue(v)
                    if parsed ~= nil then return parsed end
                end
            end
            for k, v in pairs(raw) do
                local lk = string.lower(tostring(k))
                for _, kw in ipairs(TANK_KEYWORDS) do
                    if string.find(lk, kw, 1, true) then
                        local parsed = parseTankValue(v)
                        if parsed ~= nil then return parsed end
                    end
                end
            end
        end
        return nil
    end

    -- Deteksi aktif isi tangki traktor dari UI, Model Traktor, Attributes, & Values
    local function readTraktorTank()
        -- 1. Baca dari UI layar (PlayerGui): HUD Traktor / status tangki
        for _, obj in ipairs(PlayerGui:GetDescendants()) do
            if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Text ~= "" and guiShown(obj) then
                local text = string.lower(obj.Text)
                local name = string.lower(obj.Name)
                local isTankRelated = false
                for _, kw in ipairs(TANK_KEYWORDS) do
                    if string.find(text, kw, 1, true) or string.find(name, kw, 1, true) then
                        isTankRelated = true
                        break
                    end
                end

                if isTankRelated then
                    local cur = string.match(text, "(%d+)%s*/%s*%d+")
                    if cur then return tonumber(cur), "UI" end
                    for _, kw in ipairs(TANK_KEYWORDS) do
                        local n = string.match(text, kw .. "%D*(%d+)")
                        if n then return tonumber(n), "UI" end
                    end
                end
            end
        end

        -- 2. Baca dari Model Traktor (Attributes, Children, dan BillboardGui/SurfaceGui)
        local traktor = findDriveTraktor()
        if traktor then
            local okAttr, attrs = pcall(function() return traktor:GetAttributes() end)
            if okAttr and attrs then
                for k, v in pairs(attrs) do
                    local lk = string.lower(tostring(k))
                    for _, kw in ipairs(TANK_KEYWORDS) do
                        if string.find(lk, kw, 1, true) then
                            local parsed = parseTankValue(v)
                            if parsed ~= nil then return parsed, "TraktorAttr" end
                        end
                    end
                end
            end

            for _, child in ipairs(traktor:GetDescendants()) do
                if child:IsA("ValueBase") then
                    local lc = string.lower(child.Name)
                    for _, kw in ipairs(TANK_KEYWORDS) do
                        if string.find(lc, kw, 1, true) then
                            local parsed = parseTankValue(child.Value)
                            if parsed ~= nil then return parsed, "TraktorVal" end
                        end
                    end
                elseif child:IsA("TextLabel") and child.Text ~= "" then
                    local text = string.lower(child.Text)
                    local cur = string.match(text, "(%d+)%s*/%s*%d+")
                    if cur then return tonumber(cur), "TraktorGui" end
                end
            end
        end

        -- 3. Baca dari Attributes / leaderstats LocalPlayer
        local okPAttr, pAttrs = pcall(function() return LocalPlayer:GetAttributes() end)
        if okPAttr and pAttrs then
            for k, v in pairs(pAttrs) do
                local lk = string.lower(tostring(k))
                for _, kw in ipairs(TANK_KEYWORDS) do
                    if string.find(lk, kw, 1, true) then
                        local parsed = parseTankValue(v)
                        if parsed ~= nil then return parsed, "PlayerAttr" end
                    end
                end
            end
        end

        for _, child in ipairs(LocalPlayer:GetDescendants()) do
            if child:IsA("ValueBase") then
                local lc = string.lower(child.Name)
                for _, kw in ipairs(TANK_KEYWORDS) do
                    if string.find(lc, kw, 1, true) then
                        local parsed = parseTankValue(child.Value)
                        if parsed ~= nil then return parsed, "PlayerVal" end
                    end
                end
            end
        end

        return nil, nil
    end

    local function tankReady()
        local tank = MasukkanState.Tank
        if tank == nil then
            local detected = readTraktorTank()
            if detected ~= nil then
                MasukkanState.Tank = detected
                tank = detected
                cb.masukkan()
            end
        end
        return tank ~= nil and tank >= MasukkanConfig.TankThreshold
    end

    -- Listener TraktorService.RE.Berubah: server mengirim isi tangki tiap berubah
    local function connectMasukkanTank()
        if MasukkanState.EventConn then return true end
        local re = getTraktorRemote("RE", "Berubah")
        if not re then
            warn("[Masukkan Kotoran] Remote TraktorService.RE.Berubah tidak ditemukan")
            return false
        end

        MasukkanState.EventConn = re.OnClientEvent:Connect(function(...)
            local args = { ... }
            local tank = nil
            for _, arg in ipairs(args) do
                tank = parseTankValue(arg)
                if tank ~= nil then break end
            end

            if not tank then
                tank = readTraktorTank()
            end

            if not tank then return end

            MasukkanState.Tank = tank
            cb.masukkan()

            if not MasukkanState.Running or not isScriptRunning then return end
            if tank < MasukkanConfig.TankThreshold then return end
            if os.clock() - MasukkanState.LastTrigger < MasukkanConfig.Debounce then return end

            print(string.format("[Masukkan Kotoran] Tangki %d/%d tercapai -> TP ke Convert & masukkan", tank, MasukkanConfig.TankThreshold))
            task.spawn(masukkanKotoran)
        end)
        return true
    end

    local function disconnectMasukkanTank()
        if MasukkanState.EventConn then
            MasukkanState.EventConn:Disconnect()
            MasukkanState.EventConn = nil
        end
        MasukkanState.Tank = nil
    end

    local function startMasukkanWorker()
        if masukkanThread then return end
        masukkanThread = task.spawn(function()
            connectMasukkanTank()
            -- Cadangan: perbarui tangki secara berkala bila belum ada event
            while MasukkanState.Running and isScriptRunning do
                local liveTank = readTraktorTank()
                if liveTank ~= nil and liveTank ~= MasukkanState.Tank then
                    MasukkanState.Tank = liveTank
                    cb.masukkan()
                end

                if tankReady() and not MasukkanState.Busy then
                    masukkanKotoran()
                end
                task.wait(MasukkanConfig.Interval)
            end
            masukkanThread = nil
        end)
    end

    local function stopMasukkanWorker()
        MasukkanState.Running = false
        if masukkanThread then
            task.cancel(masukkanThread)
            masukkanThread = nil
        end
        disconnectMasukkanTank()
    end

    -- ========================================================
    -- DETEKSI KOTORAN KAMBING (SAAT MEMAKAI TRAKTOR)
    -- Target: objek bernama "Kotoran_Kambing__Kotoran"
    -- Kotoran yang terdeteksi didatangi lebih dulu oleh Setir Rute (bila aktif)
    -- ========================================================
    local DungConfig = {
        TargetName = "Kotoran_Kambing__Kotoran",
        FuzzyPrefix = "kotoran_kambing", -- cadangan bila nama persis tidak ada (mis. ada angka/ID tambahan). "" = nonaktif
        DetectInterval = 0.1, -- detik antar pemindaian (dipercepat dari 1s ke 0.1s agar instan)
        ArriveDistance = 6,   -- jarak (studs) traktor dianggap sudah sampai di kotoran (diperluas agar cepat terambil)
        RetryCooldown = 1.5,  -- detik sebelum kotoran yang sama dianggap lagi (dipercepat dari 4s)
        RequireOwned = false, -- true = hanya kotoran milik kosan sendiri
        OnlyWhenDriving = true -- true = mendeteksi hanya saat sedang memakai traktor
    }

    local DungState = {
        Running = false,
        Detected = 0,         -- jumlah kotoran terdeteksi saat ini
        Collected = 0,        -- jumlah kotoran yang sudah didatangi traktor
        Target = nil,         -- kotoran yang sedang dituju
        LastLogged = nil,
        Recent = {}
    }

    local dungThread = nil


    -- Pindai kotoran: milik sendiri > nama persis > terdekat dari posisi traktor
    local function scanDung(fromPos)
        local exactName = string.lower(DungConfig.TargetName)
        local prefix = DungConfig.FuzzyPrefix ~= "" and string.lower(DungConfig.FuzzyPrefix) or nil
        local tokens = ownerTokens()
        local now = os.clock()

        local best, bestOwned, bestQuality, bestDist = nil, false, 0, math.huge
        local count = 0

        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") or obj:IsA("Model") or obj:IsA("ProximityPrompt") then
                local lname = string.lower(obj.Name)
                local quality = 0
                if lname == exactName then
                    quality = 2
                elseif prefix and string.find(lname, prefix, 1, true) == 1 then
                    quality = 1
                end

                if quality > 0 then
                    local recent = DungState.Recent[obj]
                    if not (recent and now - recent < DungConfig.RetryCooldown) then
                        local pos = objPosition(obj)
                        if pos then
                            local owned = isOwnedByMe(obj, tokens)
                            if owned or not DungConfig.RequireOwned then
                                count += 1
                                local dist = (pos - fromPos).Magnitude
                                local better
                                if owned ~= bestOwned then
                                    better = owned
                                elseif quality ~= bestQuality then
                                    better = quality > bestQuality
                                else
                                    better = dist < bestDist
                                end
                                if not best or better then
                                    best, bestOwned, bestQuality, bestDist = obj, owned, quality, dist
                                end
                            end
                        end
                    end
                end
            end
        end

        return best, count, bestOwned
    end

    local function startDungWorker()
        if dungThread then return end
        dungThread = task.spawn(function()
            while DungState.Running and isScriptRunning do
                local model = findDriveTraktor()
                local driving = model ~= nil and (isSeatedIn(model) or not RouteConfig.RequireSeated)

                if driving or not DungConfig.OnlyWhenDriving then
                    local fromPos = nil
                    if model then
                        fromPos = model:GetPivot().Position
                    else
                        local char = LocalPlayer.Character
                        local hrp = char and char:FindFirstChild("HumanoidRootPart")
                        fromPos = hrp and hrp.Position
                    end

                    if fromPos then
                        local best, count, owned = scanDung(fromPos)
                        DungState.Detected = count

                        -- Pertahankan target yang sedang dituju agar tidak berpindah-pindah
                        local cur = DungState.Target
                        if not (cur and cur.Parent) then
                            DungState.Target = best
                            if best and DungState.LastLogged ~= best then
                                DungState.LastLogged = best
                                print(string.format("[Kotoran Kambing] Terdeteksi (%s): %s",
                                    owned and "cocok owner" or "terdekat", best:GetFullName()))
                            end
                        end
                    end
                else
                    DungState.Target = nil
                    DungState.Detected = 0
                end

                cb.dung()
                task.wait(DungConfig.DetectInterval)
            end
            dungThread = nil
        end)
    end

    local function stopDungWorker()
        DungState.Running = false
        if dungThread then
            task.cancel(dungThread)
            dungThread = nil
        end
        DungState.Target = nil
        DungState.Detected = 0
        table.clear(DungState.Recent)
    end

    -- ========================================================
    -- AUTO SETIR TRAKTOR KE KANDANG (Plot 8: Kandang_5 .. Kandang_8)
    -- Prioritas: kotoran terdeteksi > kandang terpilih (berurutan)
    -- ========================================================
    local RouteState = {
        Running = false,
        Profile = 1,            -- indeks profil rute yang aktif (RouteConfig.Profiles)
        KIndex = 1,
        Laps = 0,
        Finished = false,
        NeedInit = true,
        KandangName = nil,
        KandangPos = nil,
        WarnedEmpty = false,
        Logged = {}
    }

    local routeThread = nil

    local function selectedKandangNames()
        local list = {}
        local prof = RouteConfig.Profiles[RouteState.Profile]
        if not prof then return list end
        for i, name in ipairs(prof.KandangNames) do
            if prof.KandangSelected[i] then
                table.insert(list, name)
            end
        end
        return list
    end

    -- Apakah salah satu parent objek bernama mengandung kata kunci plot (mis. "plot 8")?
    local function matchesPlot(obj, keywords)
        if not keywords or #keywords == 0 then return false end
        local node = obj.Parent
        while node and node ~= Workspace and node ~= game do
            local lname = string.lower(node.Name)
            for _, kw in ipairs(keywords) do
                if string.find(lname, kw, 1, true) then return true end
            end
            node = node.Parent
        end
        return false
    end

    -- Semua objek bernama persis `name` (Part/Model/Folder) beserta posisi dan status kepemilikan
    local function collectNamed(name)
        local lname = string.lower(name)
        local tokens = ownerTokens()
        local list = {}
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if string.lower(obj.Name) == lname and (obj:IsA("BasePart") or obj:IsA("Model") or obj:IsA("Folder")) then
                local pos = objPosition(obj)
                if pos then
                    table.insert(list, { obj = obj, pos = pos, owned = isOwnedByMe(obj, tokens) })
                end
            end
        end
        return list
    end

    -- Jumlah parent yang dimiliki bersama dua objek (makin banyak = makin satu kelompok/kandang)
    local function sharedAncestorCount(a, b)
        local setA = {}
        local node = a.Parent
        while node and node ~= Workspace and node ~= game do
            setA[node] = true
            node = node.Parent
        end
        local count = 0
        node = b.Parent
        while node and node ~= Workspace and node ~= game do
            if setA[node] then
                count += 1
            end
            node = node.Parent
        end
        return count
    end

    -- Kunci tujuan profil ke satu kelompok: objek pertama = yang terdekat dari traktor, objek berikutnya =
    -- yang paling satu kelompok (parent bersama terbanyak) dengan objek pertama, lalu yang terdekat.
    -- Milik sendiri diutamakan. Return: { [nama] = {obj=, pos=} }
    local function lockGroup(prof, fromPos)
        local locked = {}
        local anchor = nil
        local usedForeign = false

        for _, name in ipairs(prof.KandangNames) do
            local cands = collectNamed(name)
            local owned = {}
            for _, c in ipairs(cands) do
                if c.owned then table.insert(owned, c) end
            end
            if #owned > 0 then
                cands = owned
            elseif #cands > 0 then
                usedForeign = true
            end

            local best, bestShared, bestDist = nil, -1, math.huge
            for _, c in ipairs(cands) do
                local shared = anchor and sharedAncestorCount(anchor.obj, c.obj) or 0
                local dist = (c.pos - (anchor and anchor.pos or fromPos)).Magnitude
                if shared > bestShared or (shared == bestShared and dist < bestDist) then
                    best, bestShared, bestDist = c, shared, dist
                end
            end
            if best then
                locked[name] = best
                if not anchor then anchor = best end
                palungCache[name] = best.obj -- gerbang Tunggu Habis membaca palung yang sama
            end
        end

        local parts = {}
        for _, name in ipairs(prof.KandangNames) do
            local c = locked[name]
            table.insert(parts, name .. " = " .. (c and c.obj:GetFullName() or "(tidak ditemukan)"))
        end
        print("[Rute Traktor] Tujuan dikunci: " .. table.concat(parts, " | "))
        if usedForeign then
            warn("[Rute Traktor] Ada tujuan yang tidak cocok ID kosan sendiri, memakai yang terdekat")
        end
        return locked
    end

    -- Cari kandang bernama persis (mis. "Kandang_1"): milik sendiri > cocok kata kunci plot > terdekat
    local function findKandangPos(name, fromPos)
        -- Tujuan yang sudah dikunci (profil LockTargets) dipakai apa adanya, tanpa mencari yang lain
        local lockedEntry = RouteState.Locked and RouteState.Locked[name]
        if lockedEntry and lockedEntry.obj.Parent then
            local lp = objPosition(lockedEntry.obj)
            if lp then return lp end
        end

        local lname = string.lower(name)
        local tokens = ownerTokens()
        local prof = RouteConfig.Profiles[RouteState.Profile]
        local keywords = prof and prof.PlotKeywords or nil
        local bestPos, bestObj, bestScore, bestDist, bestOwned = nil, nil, -1, math.huge, false

        for _, obj in ipairs(Workspace:GetDescendants()) do
            if string.lower(obj.Name) == lname and (obj:IsA("BasePart") or obj:IsA("Model") or obj:IsA("Folder")) then
                local pos = objPosition(obj)
                if pos then
                    local owned = isOwnedByMe(obj, tokens)
                    local score = (owned and 2 or 0) + (matchesPlot(obj, keywords) and 1 or 0)
                    local dist = (pos - fromPos).Magnitude
                    if score > bestScore or (score == bestScore and dist < bestDist) then
                        bestPos, bestObj, bestScore, bestDist, bestOwned = pos, obj, score, dist, owned
                    end
                end
            end
        end

        local logKey = tostring(RouteState.Profile) .. ":" .. name
        if bestObj and RouteState.Logged[logKey] ~= bestObj then
            RouteState.Logged[logKey] = bestObj
            print(string.format("[Rute Traktor] %s (%s): %s", name,
                bestOwned and "cocok owner" or "terdekat", bestObj:GetFullName()))
        end
        return bestPos
    end

    -- Satu langkah gerak menuju target. Return true bila sudah sampai.
    local function stepToward(model, dt, target, arriveDist)
        local pivot = model:GetPivot()
        local pos = pivot.Position
        local goalY = RouteConfig.UseTargetY and (target.Y + RouteConfig.HeightOffset) or pos.Y
        local goal = Vector3.new(target.X, goalY, target.Z)

        local delta = goal - pos
        local flat = Vector3.new(delta.X, 0, delta.Z)
        local dist = RouteConfig.UseTargetY and delta.Magnitude or flat.Magnitude
        if dist <= arriveDist then
            return true
        end

        local stepLen = math.min(RouteConfig.Speed * dt, delta.Magnitude)
        local newPos = pos + delta.Unit * stepLen

        local rot = pivot.Rotation
        if flat.Magnitude > 0.1 then
            local targetRot = CFrame.lookAt(Vector3.zero, flat.Unit, Vector3.yAxis)
            rot = rot:Lerp(targetRot, math.clamp(dt * RouteConfig.TurnSpeed, 0, 1))
        end

        model:PivotTo(CFrame.new(newPos) * rot)

        local root = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
        if root then
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
        return false
    end

    local function routeTick(model)
        if MasukkanState.Busy then
            task.wait(0.1)
            return
        end
        local pos = model:GetPivot().Position

        -- Prioritas 1: kotoran yang terdeteksi
        if DungState.Running and DungState.Target then
            local obj = DungState.Target
            if obj.Parent then
                local goal = objPosition(obj)
                if goal then
                    local dt = RunService.Heartbeat:Wait()
                    if stepToward(model, dt, goal, DungConfig.ArriveDistance) then
                        DungState.Recent[obj] = os.clock()
                        DungState.Target = nil
                        DungState.Collected += 1
                        cb.dung()
                    end
                    return
                end
            end
            DungState.Target = nil
        end

        -- Prioritas 2: kandang terpilih secara berurutan
        local list = selectedKandangNames()
        if #list == 0 then
            if not RouteState.WarnedEmpty then
                RouteState.WarnedEmpty = true
                warn("[Rute Traktor] Tidak ada kandang yang dipilih. Pilih minimal satu kandang di tab Ternak")
            end
            task.wait(1)
            return
        end
        RouteState.WarnedEmpty = false

        if RouteState.NeedInit then
            RouteState.NeedInit = false
            RouteState.KIndex = 1
            RouteState.KandangPos = nil
            local profInit = RouteConfig.Profiles[RouteState.Profile]
            -- Profil LockTargets (Rute Pakan): kunci tujuan ke satu kandang, abaikan palung kandang sebelah
            RouteState.Locked = nil
            if profInit and profInit.LockTargets then
                RouteState.Locked = lockGroup(profInit, pos)
            end
            local startNearest = RouteConfig.StartAtNearest
            if profInit and profInit.StartAtNearest ~= nil then
                startNearest = profInit.StartAtNearest -- profil boleh menimpa (Rute Pakan: selalu dari palung_1)
            end
            if startNearest then
                local bestI, bestD = 1, math.huge
                for i, name in ipairs(list) do
                    local p = findKandangPos(name, pos)
                    if p then
                        local d = (p - pos).Magnitude
                        if d < bestD then
                            bestI, bestD = i, d
                        end
                    end
                end
                RouteState.KIndex = bestI
            end
        end

        if RouteState.KIndex > #list then RouteState.KIndex = 1 end
        local name = list[RouteState.KIndex]

        if not RouteState.KandangPos or RouteState.KandangName ~= name then
            RouteState.KandangName = name
            RouteState.KandangPos = findKandangPos(name, pos)
            if not RouteState.KandangPos then
                warn("[Rute Traktor] " .. name .. " tidak ditemukan di workspace, dilewati")
                RouteState.KIndex += 1
                task.wait(1)
                return
            end
        end

        local dt = RunService.Heartbeat:Wait()
        if stepToward(model, dt, RouteState.KandangPos, RouteConfig.ArriveDistance) then
            -- Rute Pakan: kasih pakan di tujuan ini (palung_1 -> IsiPakan(1), palung_2 -> IsiPakan(2))
            local prof = RouteConfig.Profiles[RouteState.Profile]
            if prof and prof.FeedArgs then
                for i, nm in ipairs(prof.KandangNames) do
                    if nm == name and prof.FeedArgs[i] ~= nil then
                        for _ = 1, PakanConfig.CallsPerStop do
                            local attempted = feedSlotIfNeeded(prof.FeedArgs[i], nm)
                            if not attempted then break end
                            task.wait(PakanConfig.CallDelay)
                        end
                        break
                    end
                end
            end
            task.wait((prof and prof.DwellTime) or RouteConfig.DwellTime)
            RouteState.KandangPos = nil
            RouteState.KIndex += 1
            if RouteState.KIndex > #list then
                RouteState.Laps += 1
                if RouteConfig.Loop then
                    RouteState.KIndex = 1
                else
                    RouteState.KIndex = #list
                    RouteState.Finished = true
                end
            end
            cb.route()
        end
    end

    local function startRouteWorker()
        if routeThread then return end
        RouteState.NeedInit = true
        RouteState.Finished = false

        routeThread = task.spawn(function()
            local warnedSeat = false

            while RouteState.Running and isScriptRunning do
                local model = findDriveTraktor()
                local char = LocalPlayer.Character

                if not model or not char then
                    task.wait(1)
                else
                    -- Belum mengemudi: mulai otomatis sekali per traktor/karakter
                    if RouteConfig.AutoStartDrive and (model ~= TraktorState.LastDrivenModel or char ~= TraktorState.LastDrivenChar) then
                        if startDriving(model) then
                            TraktorState.LastDrivenModel = model
                            TraktorState.LastDrivenChar = char
                            cb.traktor()
                            task.wait(1)
                        end
                    end

                    if RouteConfig.RequireSeated and not isSeatedIn(model) then
                        if not warnedSeat then
                            warnedSeat = true
                            warn("[Rute Traktor] Karakter belum duduk di traktor. Nyalakan Auto Mengemudi / duduk manual, atau set RouteConfig.RequireSeated = false")
                        end
                        task.wait(1)
                    elseif RouteState.Finished then
                        task.wait(0.5)
                    else
                        warnedSeat = false
                        routeTick(model)
                    end
                end
            end
            routeThread = nil
        end)
    end

    local function stopRouteWorker()
        RouteState.Running = false
        if routeThread then
            task.cancel(routeThread)
            routeThread = nil
        end
    end

    -- Nyalakan rute profil idx (mematikan profil lain), atau matikan bila profil itu sudah aktif
    -- Return: indeks profil yang aktif, atau nil bila rute mati
    local function toggleRouteProfile(idx)
        if RouteState.Running and RouteState.Profile == idx then
            stopRouteWorker()
            return nil
        end
        RouteState.Profile = idx
        RouteState.Locked = nil
        RouteState.KIndex = 1
        RouteState.KandangPos = nil
        RouteState.KandangName = nil
        RouteState.Finished = false
        RouteState.NeedInit = true
        RouteState.WarnedEmpty = false
        RouteState.Laps = 0
        RouteState.Running = true
        startRouteWorker()
        return idx
    end

    return {
        cb = cb,
        PakanConfig = PakanConfig, PakanState = PakanState,
        findPalungObject = findPalungObject,
        readPalungState = readPalungState,
        startPakanWorker = startPakanWorker, stopPakanWorker = stopPakanWorker,
        MasukkanState = MasukkanState, MasukkanConfig = MasukkanConfig,
        startMasukkanWorker = startMasukkanWorker, stopMasukkanWorker = stopMasukkanWorker,
        readTraktorTank = readTraktorTank,
        findDriveTraktor = findDriveTraktor,
        boardTraktor = boardTraktor,
        driveTraktor = driveTraktor,
        spawnTraktor = spawnTraktor,
        startDriving = startDriving,
        isSeatedIn = isSeatedIn,
        TraktorState = TraktorState,
        startTraktorSpawnWorker = startTraktorSpawnWorker, stopTraktorSpawnWorker = stopTraktorSpawnWorker,
        startTraktorDriveWorker = startTraktorDriveWorker, stopTraktorDriveWorker = stopTraktorDriveWorker,
        DungConfig = DungConfig, DungState = DungState,
        startDungWorker = startDungWorker, stopDungWorker = stopDungWorker,
        RouteConfig = RouteConfig, RouteState = RouteState,
        startRouteWorker = startRouteWorker, stopRouteWorker = stopRouteWorker,
        toggleRouteProfile = toggleRouteProfile,
        stopAll = function()
            pcall(stopTraktorSpawnWorker)
            pcall(stopTraktorDriveWorker)
            pcall(stopMasukkanWorker)
            pcall(stopPakanWorker)
            pcall(stopDungWorker)
            pcall(stopRouteWorker)
        end
    }
end)()

-- ========================================================
-- AUTO GACHA BLINDBOX PAKAI UANG (SpinX10WithMoney + ClaimOneMultiReward)
-- Satu putaran: reset -> spin x10 pakai uang -> buka 10 box satu per satu -> istirahat -> ulang.
-- Dibungkus satu fungsi agar tidak menambah variabel local di tingkat atas.
-- ========================================================
local BlindboxHub = (function()
    local GachaConfig = {
        SpinMode = "MONEY",      -- "MONEY" (SpinX10WithMoney) | "GOLD" (SpinX10Natal)
        ClaimDelay = 0.20,       -- jeda membuka tiap box (detik)
        CycleCooldown = 2.0      -- jeda istirahat sebelum putaran 10x berikutnya
    }

    local GachaState = {
        Running = false,
        Phase = "IDLE",          -- IDLE, RESET, SPINNING, OPENING, COMPLETED, ERROR
        BoxesOpened = 0,
        TotalOpened = 0,
        CycleCount = 0,
        CurrentResults = {},
        LastResultText = "Belum ada riwayat gacha. Tekan START untuk memulai."
    }

    local cb = { blindbox = function() end } -- diisi oleh GUI

    -- REMOTE RETRIEVAL
    local spinMoneyRF = nil
    local spinGoldRF = nil
    local claimRF = nil

    local function getGachaRemote(name)
        local rf = nil
        pcall(function()
            rf = ReplicatedStorage
                :WaitForChild("NKSystem", 5)
                :WaitForChild("Packages", 5)
                :WaitForChild("Knit", 5)
                :WaitForChild("Services", 5)
                :WaitForChild("GachaService", 5)
                :WaitForChild("RF", 5)
                :WaitForChild(name, 5)
        end)
        return rf
    end

    -- PARSER HASIL ITEM DARI SERVER
    local function parseItemNames(raw)
        local items = {}
        if type(raw) ~= "table" then return items end

        local function checkTable(t, depth)
            if depth > 4 then return end
            if type(t) ~= "table" then return end

            local name = t.nama or t.name or t.Nama or t.Name or t.Item or t.Reward
            if name then
                local qty = t.jumlah or t.count or t.amount or t.stok or 1
                table.insert(items, string.format("%s (x%s)", tostring(name), tostring(qty)))
                return
            end

            for _, val in pairs(t) do
                if type(val) == "table" then
                    checkTable(val, depth + 1)
                elseif type(val) == "string" and #val > 2 and not (val == "ok" or val == "true") then
                    table.insert(items, val)
                end
            end
        end

        checkTable(raw, 1)
        return items
    end

    -- INVOKE REMOTES
    local function doSpinWithMoney()
        if not spinMoneyRF or not spinMoneyRF.Parent then
            spinMoneyRF = getGachaRemote("SpinX10WithMoney")
        end
        if not spinMoneyRF then
            warn("[AutoGacha]: Remote GachaService.SpinX10WithMoney tidak ditemukan")
            return false, nil
        end

        local ok, res = pcall(function()
            return spinMoneyRF:InvokeServer()
        end)
        return ok, res
    end

    local function doSpinWithGold()
        if not spinGoldRF or not spinGoldRF.Parent then
            spinGoldRF = getGachaRemote("SpinX10Natal")
        end
        if not spinGoldRF then
            warn("[AutoGacha]: Remote GachaService.SpinX10Natal tidak ditemukan")
            return false, nil
        end

        local ok, packed = pcall(function()
            return table.pack(spinGoldRF:InvokeServer())
        end)
        if not ok or type(packed) ~= "table" then
            return false, packed
        end
        return true, packed[1]
    end

    local function doClaimReward(boxIndex)
        if not claimRF or not claimRF.Parent then
            claimRF = getGachaRemote("ClaimOneMultiReward")
        end
        if not claimRF then
            warn("[AutoGacha]: Remote GachaService.ClaimOneMultiReward tidak ditemukan")
            return false, nil
        end

        local ok, res = pcall(function()
            -- Mengirim boxIndex (1..10) agar hadiah masuk ke tas inventori
            return claimRF:InvokeServer(boxIndex or 1)
        end)
        return ok, res
    end

    -- LOGIKA AUTO GACHA LOOP
    local workerThread = nil

    local function updateUI()
        print(string.format("[AutoGacha] %s | Box %d/10 | Putaran %d | %s",
            GachaState.Phase, GachaState.BoxesOpened, GachaState.CycleCount, GachaState.LastResultText))
        cb.blindbox()
    end

    local function runGachaCycle()
        -- 1. RESET STATE & HASIL SEBELUMNYA
        GachaState.Phase = "RESET"
        GachaState.BoxesOpened = 0
        table.clear(GachaState.CurrentResults)
        GachaState.LastResultText = "Mereset data putaran lama... Bersiap memutar."
        updateUI()
        task.wait(0.3)

        -- 2. PUTAR GACHA 10X (UANG / GOLD NATAL)
        local isGold = (GachaConfig.SpinMode == "GOLD")
        GachaState.Phase = "SPINNING"
        GachaState.LastResultText = isGold
            and "Memutar Gacha 10x (Gold / Natal)..."
            or "Memutar Gacha 10x (Pakai Uang)..."
        updateUI()

        local okSpin, spinRes
        if isGold then
            okSpin, spinRes = doSpinWithGold()
        else
            okSpin, spinRes = doSpinWithMoney()
        end
        if not okSpin or not spinRes then
            GachaState.Phase = "ERROR"
            GachaState.LastResultText = "Gagal menghubungi server gacha!"
            updateUI()
            return false
        end

        if type(spinRes) == "table" and spinRes.ok == false then
            GachaState.Phase = "ERROR"
            local msg = spinRes.msg or spinRes.message or "Uang tidak cukup / ditolak server"
            GachaState.LastResultText = "Spin ditolak: " .. tostring(msg)
            updateUI()
            return false
        end

        local rawResults = (type(spinRes) == "table" and (spinRes.results or spinRes.Results)) or spinRes
        local parsedItems = parseItemNames(rawResults)
        GachaState.CurrentResults = parsedItems

        -- 3. BUKA SATU PER SATU HINGGA TOTAL 10 BOX
        GachaState.Phase = "OPENING"
        for boxIndex = 1, 10 do
            if not GachaState.Running or not isScriptRunning then break end

            local okClaim, claimRes = doClaimReward(boxIndex)
            GachaState.BoxesOpened = boxIndex
            GachaState.TotalOpened += 1

            local itemName = parsedItems[boxIndex] or ("Box #" .. boxIndex)
            GachaState.LastResultText = string.format("Membuka Box %d/10: %s", boxIndex, tostring(itemName))
            updateUI()

            task.wait(GachaConfig.ClaimDelay)
        end

        -- 4. SELESAI 10 BOX & TAMPILKAN HASIL AKHIR
        GachaState.Phase = "COMPLETED"
        GachaState.CycleCount += 1

        if #parsedItems > 0 then
            local preview = {}
            for i = 1, math.min(6, #parsedItems) do
                table.insert(preview, parsedItems[i])
            end
            local listText = table.concat(preview, ", ")
            if #parsedItems > 6 then
                listText = listText .. string.format(" (+%d lagi)", #parsedItems - 6)
            end
            GachaState.LastResultText = string.format("10 Box Selesai! Dapat: %s", listText)
        else
            GachaState.LastResultText = "10 Box Selesai! Hadiah berhasil masuk ke tas."
        end
        updateUI()

        return true
    end

    local function startGachaWorker()
        if workerThread then return end
        workerThread = task.spawn(function()
            while GachaState.Running and isScriptRunning do
                local success = runGachaCycle()
                if not GachaState.Running or not isScriptRunning then break end

                if success then
                    task.wait(GachaConfig.CycleCooldown)
                else
                    task.wait(2.5) -- Jeda jika uang habis atau error
                end
            end
            GachaState.Phase = "IDLE"
            workerThread = nil
            updateUI()
        end)
    end

    local function stopGachaWorker()
        GachaState.Running = false
        if workerThread then
            task.cancel(workerThread)
            workerThread = nil
        end
        GachaState.Phase = "IDLE"
        updateUI()
    end

    return {
        cb = cb,
        GachaConfig = GachaConfig, GachaState = GachaState,
        startGachaWorker = startGachaWorker, stopGachaWorker = stopGachaWorker,
        stopAll = stopGachaWorker
    }
end)()

-- ========================================================
-- AUTO TEMBAK JAM AJAIB (KOSAN LEVEL 10 & LEVEL 9)
-- Knit Remote: JamAjaibService.RF.Tembak
-- ========================================================
local JamAjaibHub = (function()
    local Config = {
        TargetLv10      = true,   -- deteksi & tembak kosan level 10
        TargetLv9       = true,   -- deteksi & tembak kosan level 9
        OwnKosanOnly    = true,   -- deteksi hanya ke kost milik kita sendiri
        AutoTP          = true,   -- otomatis teleport ke depan kosan sebelum tembak
        AutoEquip       = true,   -- otomatis equip tool Jam Ajaib dari Backpack
        WaitTenant      = true,   -- deteksi jika tidak ada penyewa dan tunggu sampai ada penyewa
        Interval        = 1.0,    -- detik jeda antar siklus pengecekan
        ShootDelay      = 0.35,   -- detik jeda antar tembakan ke kosan berbeda
        TpSettleDelay   = 0.15,   -- detik jeda setelah teleport sebelum tembak
        ThrowDelay      = 0.50,   -- detik jeda TEPAT sebelum lempar/tembak jam ajaib (setelah equip & TP)
        CooldownPerRoom = 5.0,    -- detik jeda sebelum kosan yang sama ditembak lagi
        SkipEmpty       = true,   -- lewati kosan yang dibalas server {ok=false, alasan="kosong"}
        EmptyRetry      = 10.0,   -- detik sebelum kosan kosong dicoba ditembak lagi
    }

    -- ====================================================
    -- BLOKIR NOTIF "Bukan Rumah" & "Belum Ada Penyewa" (notif gagal Jam Ajaib)
    -- Handler notif asli dibungkus: notif lain tetap tampil normal.
    -- ====================================================
    do
        local BLOCKED_TITLES = {
            ["bukan rumah"] = true,
            ["belum ada penyewa"] = true, -- "Jam Ajaib cuma bekerja di rumah yang sedang disewa."
        }
        local function isBlockedTitle(title)
            if type(title) ~= "string" then return false end
            return BLOCKED_TITLES[string.lower((title:gsub("^%s+", ""):gsub("%s+$", "")))] == true
        end
        local okEv, NotifyEvent = pcall(function()
            return ReplicatedStorage.NKSystem.Packages.Knit.Services.MoneyService.RE.Notify
        end)
        if okEv and NotifyEvent and typeof(getconnections) == "function" then
            local okC, conns = pcall(getconnections, NotifyEvent.OnClientEvent)
            if okC and type(conns) == "table" then
                for _, c in ipairs(conns) do
                    local fn = c.Function
                    if type(fn) == "function" then
                        pcall(function() c:Disable() end)
                        NotifyEvent.OnClientEvent:Connect(function(title, ...)
                            if isBlockedTitle(title) then return end
                            return fn(title, ...)
                        end)
                    end
                end
            end
        else
            warn("[Jam Ajaib] Executor tidak mendukung getconnections, blokir notif tidak aktif")
        end
    end

    local State = {
        Running       = false,
        ShotCount     = 0,
        SuccessCount  = 0,
        DetectedLv10  = 0,
        DetectedLv9   = 0,
        WaitingTenant = false,
        LastTarget    = "-",
        LastResult    = "Idle",
        RecentShots   = {},      -- [kosanId / model] = os.clock()
        EmptyUntil    = {},      -- [kosanId / model] = os.clock() batas dilewati (kosan kosong)
        SkipCount     = 0,       -- jumlah kosan kosong yang dilewati
    }

    local cb = { update = function() end }
    local jamRF = nil
    local workerThread = nil

    local function getJamRemote()
        if jamRF and jamRF.Parent then return jamRF end
        pcall(function()
            jamRF = ReplicatedStorage
                :WaitForChild("NKSystem", 5)
                :WaitForChild("Packages", 5)
                :WaitForChild("Knit", 5)
                :WaitForChild("Services", 5)
                :WaitForChild("JamAjaibService", 5)
                :WaitForChild("RF", 5)
                :WaitForChild("Tembak", 5)
        end)
        return jamRF
    end

    -- Auto equip tool Jam Ajaib dari Backpack jika ada
    local function equipJamAjaib()
        if not Config.AutoEquip then return end
        local char = LocalPlayer.Character
        if not char then return end

        for _, item in ipairs(char:GetChildren()) do
            if item:IsA("Tool") and string.find(string.lower(item.Name), "jam", 1, true) then
                return item
            end
        end

        local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
        if bp then
            for _, item in ipairs(bp:GetChildren()) do
                if item:IsA("Tool") and string.find(string.lower(item.Name), "jam", 1, true) then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum then
                        pcall(function() hum:EquipTool(item) end)
                        task.wait(0.1)
                    end
                    return item
                end
            end
        end
        return nil
    end

    -- Deteksi apakah kosan memiliki penyewa (kamar terisi vs kosong)
    local function hasTenant(obj)
        if not obj then return false end

        -- 1. Cek Attributes pada model kosan
        local okAttr, attrs = pcall(function() return obj:GetAttributes() end)
        if okAttr and attrs then
            for k, v in pairs(attrs) do
                local lk = string.lower(tostring(k))
                if string.find(lk, "penyewa", 1, true) or string.find(lk, "tenant", 1, true) or string.find(lk, "occup", 1, true) or string.find(lk, "terisi", 1, true) then
                    if type(v) == "boolean" then
                        return v
                    elseif type(v) == "number" then
                        return v > 0
                    elseif type(v) == "string" then
                        local lv = string.lower(v)
                        if lv == "kosong" or lv == "empty" or lv == "" or lv == "none" or lv == "false" or lv == "0" then
                            return false
                        else
                            return true
                        end
                    end
                end
            end
        end

        -- 2. Cek ValueBase di dalam model kosan
        for _, child in ipairs(obj:GetChildren()) do
            if child:IsA("ValueBase") then
                local lc = string.lower(child.Name)
                if string.find(lc, "penyewa", 1, true) or string.find(lc, "tenant", 1, true) or string.find(lc, "terisi", 1, true) then
                    local val = child.Value
                    if type(val) == "boolean" then return val end
                    if type(val) == "number" then return val > 0 end
                    if type(val) == "string" then
                        local lv = string.lower(val)
                        if lv == "kosong" or lv == "empty" or lv == "" or lv == "none" then return false end
                        return true
                    end
                end
            end
        end

        -- 3. Cek TextLabel di dalam model kosan (pintu / papan kamar)
        local sawEmpty = false
        local sawOccupied = false
        for _, desc in ipairs(obj:GetDescendants()) do
            if desc:IsA("TextLabel") or desc:IsA("TextButton") then
                local txt = string.lower(desc.Text or "")
                if txt ~= "" then
                    if string.find(txt, "kosong", 1, true) or string.find(txt, "belum ada penyewa", 1, true) or string.find(txt, "tidak ada penyewa", 1, true) or string.find(txt, "vacant", 1, true) then
                        sawEmpty = true
                    end
                    if string.find(txt, "terisi", 1, true) or string.find(txt, "occupied", 1, true) or string.match(txt, "%d+:%d+") or string.find(txt, "sewa", 1, true) then
                        sawOccupied = true
                    end
                end
            end
        end

        if sawEmpty and not sawOccupied then
            return false
        end
        if sawOccupied then
            return true
        end

        -- 4. Pengecekan jumlah penyewa global pemain via readTenantCount()
        if typeof(readTenantCount) == "function" then
            local gCount = readTenantCount()
            if gCount ~= nil then
                return gCount > 0
            end
        end

        return true
    end

    -- Deteksi level kosan dari Attributes, Children Values, TextLabels, atau Nama
    local function detectLevel(obj)
        if not obj then return nil end

        -- 1. Cek Attributes
        local okAttr, attrs = pcall(function() return obj:GetAttributes() end)
        if okAttr and attrs then
            for k, v in pairs(attrs) do
                local lk = string.lower(tostring(k))
                if string.find(lk, "level", 1, true) or lk == "lv" or lk == "lvl" or string.find(lk, "tingkat", 1, true) then
                    local num = tonumber(v) or tonumber(string.match(tostring(v), "%d+"))
                    if num then return num end
                end
            end
        end

        -- 2. Cek ValueBase
        for _, child in ipairs(obj:GetChildren()) do
            if child:IsA("ValueBase") then
                local lc = string.lower(child.Name)
                if string.find(lc, "level", 1, true) or lc == "lv" or lc == "lvl" then
                    local num = tonumber(child.Value) or tonumber(string.match(tostring(child.Value), "%d+"))
                    if num then return num end
                end
            end
        end

        -- 3. Cek TextLabel di BillboardGui / SurfaceGui
        for _, desc in ipairs(obj:GetDescendants()) do
            if desc:IsA("TextLabel") or desc:IsA("TextButton") then
                local txt = string.lower(desc.Text or "")
                if string.find(txt, "level", 1, true) or string.find(txt, "lv", 1, true) then
                    local num = string.match(txt, "level%s*(%d+)")
                        or string.match(txt, "lv%s*%.?%s*(%d+)")
                        or string.match(txt, "lvl%s*(%d+)")
                    if num then return tonumber(num) end
                end
            end
        end

        -- 4. Cek Nama Model
        local lname = string.lower(obj.Name)
        local num = string.match(lname, "level%s*(_?%d+)") or string.match(lname, "lv%s*(_?%d+)")
        if num then
            num = string.gsub(num, "_", "")
            return tonumber(num)
        end

        return nil
    end

    -- Ekstraksi KosanID (mis. "8833771934_19" atau ID numerik)
    local function extractKosanId(obj)
        if not obj then return "Unknown" end
        local okAttr, attrs = pcall(function() return obj:GetAttributes() end)
        if okAttr and attrs then
            local id = attrs.KosanID or attrs.kosanId or attrs.Id or attrs.ID or attrs.RoomId or attrs.RoomNumber
            if id then return tostring(id) end
        end

        if string.find(obj.Name, "^%d+_%d+$") then
            return obj.Name
        end

        return obj.Name
    end

    -- Dapatkan posisi Vector3 dari kosan
    local function getKosanPos(obj)
        if obj:IsA("Model") then
            local ok, cf = pcall(function() return obj:GetPivot() end)
            if ok and cf then return cf.Position end
        elseif obj:IsA("BasePart") then
            return obj.Position
        end
        return nil
    end

    -- Pindai kosan target (Level 10 dan Level 9), dengan filter kepemilikan sendiri
    local function scanKosan()
        local targets = {}
        local seen = {}
        local count10, count9 = 0, 0
        local tokens = (typeof(ownerTokens) == "function") and ownerTokens() or nil

        local function evaluate(obj)
            if not obj or seen[obj] then return end
            if not (obj:IsA("Model") or obj:IsA("Folder") or obj:IsA("BasePart")) then return end

            -- Filter: Hanya kosan milik kita sendiri bila OwnKosanOnly aktif
            if Config.OwnKosanOnly and tokens and typeof(isOwnedByMe) == "function" then
                if not isOwnedByMe(obj, tokens) then
                    return
                end
            end

            local lvl = detectLevel(obj)
            if lvl then
                local want = false
                if lvl == 10 and Config.TargetLv10 then want = true count10 += 1 end
                if lvl == 9 and Config.TargetLv9 then want = true count9 += 1 end

                if want then
                    seen[obj] = true
                    local id = extractKosanId(obj)
                    local pos = getKosanPos(obj)
                    table.insert(targets, {
                        Model = obj,
                        Level = lvl,
                        Id = id,
                        Position = pos,
                    })
                end
            end
        end

        -- 1. Cari di direct children / named folders
        for _, child in ipairs(Workspace:GetChildren()) do
            local lname = string.lower(child.Name)
            if string.find(lname, "kosan", 1, true) or string.find(lname, "kamar", 1, true) or string.find(lname, "room", 1, true) or string.find(lname, "plot", 1, true) then
                for _, sub in ipairs(child:GetChildren()) do
                    evaluate(sub)
                end
                evaluate(child)
            else
                evaluate(child)
            end
        end

        -- 2. Fallback scan Model di Workspace
        if #targets == 0 then
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("Model") then
                    local lname = string.lower(obj.Name)
                    if string.find(lname, "kosan", 1, true) or string.find(lname, "kamar", 1, true) or string.find(lname, "room", 1, true) then
                        evaluate(obj)
                    end
                end
            end
        end

        State.DetectedLv10 = count10
        State.DetectedLv9 = count9
        return targets
    end

    -- Balasan server untuk kosan tanpa penyewa: { ok = false, alasan = "kosong" }
    local function isEmptyResult(r)
        return type(r) == "table" and r.ok == false
            and string.lower(tostring(r.alasan or "")) == "kosong"
    end

    -- Coba format payload lain hanya bila gagal BUKAN karena kosan kosong
    local function needRetry(ok, r)
        if not ok then return true end
        if type(r) == "table" and r.ok == false and not isEmptyResult(r) then return true end
        return false
    end

    -- Eksekusi tembak ke 1 kosan target
    local function shootTarget(target)
        local rf = getJamRemote()
        if not rf then
            warn("[Jam Ajaib] Remote JamAjaibService.RF.Tembak tidak ditemukan!")
            State.LastResult = "Remote tidak ditemukan"
            cb.update()
            return false
        end

        -- Auto Equip tool
        equipJamAjaib()

        -- Auto Teleport jika diaktifkan
        if Config.AutoTP and target.Position then
            safeTeleport(target.Position)
            local tpDelay = (typeof(AntiDetect) ~= "nil" and AntiDetect.cfg.Enabled)
                and AntiDetect.jitterDelay(Config.TpSettleDelay)
                or Config.TpSettleDelay
            task.wait(tpDelay)
        end

        -- Delay lempar: tunggu sebentar tepat sebelum jam ajaib dilempar
        if Config.ThrowDelay and Config.ThrowDelay > 0 then
            State.LastResult = string.format("Menunggu delay lempar (%.2fs)...", Config.ThrowDelay)
            cb.update()
            local throwWait = (typeof(AntiDetect) ~= "nil" and AntiDetect.cfg.Enabled)
                and AntiDetect.jitterDelay(Config.ThrowDelay)
                or Config.ThrowDelay
            task.wait(throwWait)
            if not isScriptRunning then return false end
        end

        -- Menyiapkan payload multi-format
        local payloadTable = {
            KosanID = target.Id,
            Target = target.Model,
            Model = target.Model,
            Id = target.Id,
            Level = target.Level,
        }
        payloadTable[1] = target.Id
        payloadTable[2] = target.Model

        local ok, result = false, nil

        if typeof(AntiDetect) ~= "nil" and AntiDetect.cfg.Enabled then
            ok, result = AntiDetect.safeInvoke(rf, target.Id or target.Model)
            if needRetry(ok, result) then
                ok, result = AntiDetect.safeInvoke(rf, payloadTable)
            end
            if needRetry(ok, result) then
                ok, result = AntiDetect.safeInvoke(rf, { target.Id })
            end
            if needRetry(ok, result) then
                ok, result = AntiDetect.safeInvoke(rf, target.Model)
            end
        else
            ok, result = pcall(function() return rf:InvokeServer(target.Id or target.Model) end)
            if needRetry(ok, result) then
                ok, result = pcall(function() return rf:InvokeServer(payloadTable) end)
            end
            if needRetry(ok, result) then
                ok, result = pcall(function() return rf:InvokeServer({ target.Id }) end)
            end
            if needRetry(ok, result) then
                ok, result = pcall(function() return rf:InvokeServer(target.Model) end)
            end
        end

        -- Kosan kosong: tandai & lewati sementara (tidak dihitung sebagai tembakan)
        if Config.SkipEmpty and isEmptyResult(result) then
            State.EmptyUntil[target.Id or target.Model] = os.clock() + Config.EmptyRetry
            State.SkipCount += 1
            State.LastTarget = string.format("%s (Lv %d)", tostring(target.Id), target.Level)
            State.LastResult = "Kosong - dilewati: " .. tostring(target.Id)
            print(string.format("[Jam Ajaib] Kosan %s kosong, dilewati", tostring(target.Id)))
            cb.update()
            return false
        end

        State.ShotCount += 1
        State.LastTarget = string.format("%s (Lv %d)", tostring(target.Id), target.Level)
        State.RecentShots[target.Id or target.Model] = os.clock()

        local isSuccess = ok and result ~= false and not (type(result) == "table" and result.ok == false)
        if isSuccess then
            State.SuccessCount += 1
            State.LastResult = "OK - Berhasil tembak!"
            print(string.format("[Jam Ajaib] SUKSES Tembak Kosan: %s (Lv %d)", tostring(target.Id), target.Level))
        else
            State.LastResult = "Ditolak / Gagal: " .. tostring(result)
            warn(string.format("[Jam Ajaib] Gagal tembak kosan %s: %s", tostring(target.Id), tostring(result)))
        end

        cb.update()
        return isSuccess
    end

    local function startWorker()
        if workerThread then return end
        workerThread = task.spawn(function()
            while State.Running and isScriptRunning do
                local targets = scanKosan()
                cb.update()

                -- Cek jumlah penyewa global jika fitur WaitTenant aktif
                if Config.WaitTenant and typeof(readTenantCount) == "function" then
                    local gCount = readTenantCount()
                    if gCount ~= nil and gCount <= 0 then
                        State.WaitingTenant = true
                        State.LastResult = "Menunggu penyewa... (0 Penyewa)"
                        cb.update()
                        local waitTime = (typeof(AntiDetect) ~= "nil" and AntiDetect.cfg.Enabled)
                            and AntiDetect.jitterDelay(Config.Interval or 1.5)
                            or (Config.Interval or 1.5)
                        task.wait(waitTime)
                    end
                end

                local now = os.clock()
                local activeTargetCount = 0

                for _, t in ipairs(targets) do
                    if not State.Running or not isScriptRunning then break end

                    -- Cek apakah kosan memiliki penyewa jika WaitTenant aktif
                    local allowShoot = true
                    if Config.WaitTenant then
                        allowShoot = hasTenant(t.Model)
                    end

                    local key = t.Id or t.Model
                    if allowShoot and Config.SkipEmpty then
                        local emptyUntil = State.EmptyUntil[key]
                        if emptyUntil and os.clock() < emptyUntil then
                            allowShoot = false -- server bilang kosong, lewati dulu
                        end
                    end

                    if allowShoot then
                        activeTargetCount += 1
                        State.WaitingTenant = false
                        local lastShot = State.RecentShots[key]
                        if not lastShot or (now - lastShot >= Config.CooldownPerRoom) then
                            -- Tembak jam ajaib ke kosan ini. shootTarget() bersifat SEKUENSIAL:
                            -- equip -> (opsional) TP -> delay lempar -> InvokeServer (menunggu
                            -- balasan server) baru fungsi ini lanjut, jadi kosan berikutnya
                            -- pasti menunggu kosan sebelumnya selesai ditembak lebih dulu.
                            shootTarget(t)

                            -- Jeda tambahan SETELAH jam ajaib 1 selesai ditembak, sebelum
                            -- lanjut menembak jam ajaib berikutnya.
                            local delayTime = (typeof(AntiDetect) ~= "nil" and AntiDetect.cfg.Enabled)
                                and AntiDetect.jitterDelay(Config.ShootDelay)
                                or Config.ShootDelay
                            if delayTime and delayTime > 0 then
                                State.LastResult = string.format("Jeda %.2fs sebelum kosan berikutnya...", delayTime)
                                cb.update()
                                task.wait(delayTime)
                                if not State.Running or not isScriptRunning then break end
                            end
                        end
                    end
                end

                if Config.WaitTenant and activeTargetCount == 0 and #targets > 0 then
                    State.WaitingTenant = true
                    State.LastResult = "Semua kamar kosong. Menunggu penyewa..."
                    cb.update()
                end

                local waitTime = (typeof(AntiDetect) ~= "nil" and AntiDetect.cfg.Enabled)
                    and AntiDetect.jitterDelay(Config.Interval)
                    or Config.Interval
                task.wait(waitTime)
            end
            workerThread = nil
        end)
    end

    local function stopWorker()
        State.Running = false
        State.WaitingTenant = false
        if workerThread then
            task.cancel(workerThread)
            workerThread = nil
        end
        State.LastResult = "Stopped"
        cb.update()
    end

    return {
        Config = Config,
        State = State,
        cb = cb,
        hasTenant = hasTenant,
        scanKosan = scanKosan,
        shootTarget = shootTarget,
        startWorker = startWorker,
        stopWorker = stopWorker,
        stopAll = stopWorker,
    }
end)()


-- ========================================================
-- AUTO TP KADO JATUH SANTA (KadoSantaService)
-- Deteksi event KadoJatuh (Kado_1 .. Kado_100) & KadoDiambil
-- ========================================================
local KadoSantaHub = (function()
    local Config = {
        FallbackScan   = true,  -- scan Workspace untuk objek bernama Kado_1 .. Kado_100
        AutoPrompt     = true,  -- otomatis trigger ProximityPrompt / TouchInterest di kado
        TpSettleDelay  = 0.12,  -- jeda singkat setelah TP ke kado (detik)
        LoopInterval   = 0.25,  -- jeda antar pengecekan kado (detik)
        MaxKado        = 100,   -- nomor kado tertinggi yang dideteksi (Kado_1 .. Kado_100)
        DefaultNames   = {},    -- diisi otomatis dari MaxKado (di bawah)
        WaitLanding    = true,  -- tunggu kado selesai jatuh dulu sebelum TP & ambil
        LandEpsilon    = 0.05,  -- selisih posisi (stud) antar cek yang dianggap "diam"
        LandStableTime = 0.35,  -- kado harus diam selama ini (detik) baru dianggap mendarat
        LandTimeout    = 10,    -- batas tunggu mendarat (detik); lewat ini tetap diambil
        LandPollInterval = 0.1, -- jeda cek saat masih menunggu kado jatuh (detik)
        QueueGrace     = 12,    -- batas tunggu kado muncul di Workspace setelah event (detik)
        RetryCooldown  = 0.6,   -- jeda ambil ulang kado yang sama bila belum hilang (detik)
        WatchWorkspace = true,  -- deteksi langsung kado baru yang muncul di Workspace
        Debug          = true,  -- print argumen event & remote ke console (F9)
        AutoReturn     = true,  -- balik otomatis ke posisi semula setelah selesai ambil kado
        ReturnDelay    = 5.0,   -- jeda tanpa aktivitas kado sebelum balik (dipakai bila ReturnPerKado = false)
        ReturnPerKado  = true,  -- true = tiap 1 kado diambil langsung balik ke posisi awal, lalu lanjut kado berikutnya
        PickupWait     = 4.0,   -- batas tunggu kado terambil sebelum lanjut (detik)
        WaitTakenBeforeBoard = true, -- tunggu kado terambil dulu, baru naik traktor / lanjut ke kado berikutnya
        RequireTakenEvent = true,    -- deteksi "terambil" utamanya dari event KadoSantaService.RE.KadoDiambil
        EventGrace     = 1.0,   -- bila objek kado sudah hilang tapi event belum datang, tunggu segini lama (detik)
        BoardAfterTakenDelay = 5.0,  -- jeda setelah kado terambil sebelum naik traktor lagi (detik)
        AutoTraktor    = true,  -- naik traktor dulu saat mengambil kado (traktor dipindah ke kado)
        StayOnTraktor  = true,  -- tetap duduk di traktor selama & setelah ambil kado (tidak turun saat balik)
        AutoSpawnTraktor = true, -- spawn traktor otomatis bila belum ada
        BoardTries     = 5,     -- jumlah percobaan naik traktor
        AntiPause      = true,  -- cegah "Gameplay Paused" (nonaktifkan pause streaming + preload area sebelum TP)
        PreloadTimeout = 0.8,   -- batas tunggu area ter-stream sebelum TP (detik)
        TakenIgnoreTime = 20,   -- kado yang sudah terambil diabaikan selama ini walau objeknya masih ada (detik)
        BoardPerKado   = false, -- false = ambil kado tanpa traktor, naik traktor SETELAH semua kado terambil
        AllTakenDelay  = 2.0,   -- jeda tanpa kado tersisa sebelum dianggap "semua terambil" lalu naik traktor (detik)
        ExpectedCount  = 100,   -- total kado maksimal; bila sudah segini kado terambil & tidak ada sisa, langsung naik traktor
        MaxTries       = 2,     -- maks siklus loop untuk 1 kado; lewat ini kado dilewati agar tidak memblokir naik traktor
        ExactTP        = true,  -- TP persis di posisi kado (tanpa jitter anti-detect & tanpa offset tinggi)
        TpOffset       = Vector3.new(0, 0, 0), -- offset tambahan dari posisi kado bila perlu (X, Y, Z)
        LoopUntilTaken = true,  -- ulang TP + ambil terus sampai kado benar-benar terambil
        LoopRetryInterval = 0.6, -- jeda antar pengulangan TP + ambil (detik)
        LoopMaxTime    = 20,    -- batas aman loop untuk 1 kado (detik)
        BoardForceAfter = 12,   -- naik traktor paksa bila sudah segini lama (detik) sejak kado terakhir terambil
        RescanInterval = 3,     -- scan ulang Workspace untuk mendeteksi semua kado yang spawn (detik)
        DefaultNameGrace = 4,   -- batas tunggu nama kado default (bila event tanpa nama) muncul di Workspace (detik)
        BoardBackoff   = 0.3,   -- jeda tambahan antar percobaan naik (detik x nomor percobaan)
    }

    local State = {
        Running       = false,
        ActiveQueue   = {},    -- [namaKado] = true (kado yang sedang jatuh)
        QueuedAt      = {},    -- [namaKado] = os.clock() saat masuk antrean
        DetectedCount = 0,
        TakenCount    = 0,
        LastKado      = "-",
        LastTakenAt   = 0,     -- waktu kado terakhir terambil (event / konfirmasi)
        BoardedAt     = 0,     -- nilai TakenCount saat terakhir naik traktor (awal gelombang)
        ForceScan     = false, -- true = scan Workspace sekarang juga (dipicu event tanpa nama)
        WaveTaken     = 0,     -- jumlah kado yang sudah terambil di gelombang ini
        Pending       = nil,   -- { obj, before } kado terakhir yang belum terkonfirmasi terambil
        ReturnTraktorCF = nil, -- posisi traktor sebelum dipakai ambil kado
        WasSeated     = false, -- apakah karakter sudah duduk di traktor sebelum mulai
        ReturnCFrame  = nil,   -- posisi sebelum TP pertama ke kado (tujuan auto balik)
        LastHintPos   = nil,   -- posisi dari argumen event (bila ada) untuk memancing streaming
        LastStatus    = "Idle. Menunggu kado jatuh dari Santa...",
    }

    for i = 1, Config.MaxKado do Config.DefaultNames[i] = "Kado_" .. i end

    local cb = { update = function() end }
    local workerThread = nil
    local kadoJatuhConn = nil
    local kadoDiambilConn = nil
    local debugConns = {}
    local watchConn = nil
    local landTrack = setmetatable({}, { __mode = "k" }) -- [obj] = { pos, stableSince, firstSeen, nextTry }
    local takenObjs = setmetatable({}, { __mode = "k" }) -- [obj] = os.clock() saat terkonfirmasi terambil
    local spawned   = setmetatable({}, { __mode = "k" }) -- [obj] = true, semua kado yang terdeteksi di Workspace

    -- Kado yang sudah terambil tidak boleh di-TP lagi (objeknya kadang masih tersisa di Workspace)
    local function isTaken(obj)
        local t = takenObjs[obj]
        return t ~= nil and (os.clock() - t) < Config.TakenIgnoreTime
    end

    local function dbg(msg)
        if Config.Debug then print("[KadoSanta] " .. msg) end
    end

    -- ====================================================
    -- ANTI GAMEPLAY PAUSE
    -- "Gameplay Paused" muncul saat StreamingEnabled & karakter pindah jauh ke area yang
    -- belum ter-load (mode PauseOutsideLoadedArea). Dua lapis pencegahan:
    --  1. Set StreamingIntegrityMode = Disabled (pcall + sethiddenproperty bila perlu)
    --  2. Preload area tujuan (RequestStreamAroundAsync) sebelum TP / pindah traktor
    -- ====================================================
    local function setWorkspaceProp(name, value)
        local ok = pcall(function() Workspace[name] = value end)
        if not ok and typeof(sethiddenproperty) == "function" then
            ok = pcall(sethiddenproperty, Workspace, name, value)
        end
        return ok
    end

    local function applyAntiPause()
        if not Config.AntiPause then return end
        pcall(function()
            setWorkspaceProp("StreamingIntegrityMode", Enum.StreamingIntegrityMode.Disabled)
        end)
        setWorkspaceProp("GameplayPaused", false)
    end

    local function preloadArea(pos)
        if not Config.AntiPause or not pos then return end
        local okS, streaming = pcall(function() return Workspace.StreamingEnabled end)
        if not (okS and streaming) then return end
        pcall(function()
            LocalPlayer:RequestStreamAroundAsync(pos, Config.PreloadTimeout)
        end)
    end

    local function isKadoName(name)
        local n = string.lower(name):match("^kado[_%s%-]?(%d+)")
        if not n then return false end
        n = tonumber(n)
        return n ~= nil and n >= 0 and n <= Config.MaxKado
    end

    local function inCharacter(obj)
        local a = obj
        while a and a ~= Workspace do
            if a:IsA("Model") and Players:GetPlayerFromCharacter(a) then return true end
            a = a.Parent
        end
        return false
    end

    local function getKadoFolder()
        local f = nil
        pcall(function()
            f = ReplicatedStorage
                :WaitForChild("NKSystem", 5)
                :WaitForChild("Packages", 5)
                :WaitForChild("Knit", 5)
                :WaitForChild("Services", 5)
                :WaitForChild("KadoSantaService", 5)
                :WaitForChild("RE", 5)
        end)
        return f
    end

    local function getKadoRemote(name)
        local folder = getKadoFolder()
        return folder and folder:WaitForChild(name, 5) or nil
    end

    local function describe(v)
        local t = typeof(v)
        if t == "string" or t == "number" or t == "boolean" then return t .. ":" .. tostring(v) end
        if t == "Instance" then return "Instance:" .. v:GetFullName() end
        if t == "table" then return "table" end
        return t .. ":" .. tostring(v)
    end

    -- Kumpulkan nama kado & posisi dari argumen event (rekursif)
    local function collectGiftInfo(arg, names, posOut)
        local t = typeof(arg)
        if t == "string" then
            if isKadoName(arg) then table.insert(names, arg) end
        elseif t == "Instance" then
            if isKadoName(arg.Name) then table.insert(names, arg.Name) end
        elseif t == "Vector3" then
            posOut.pos = arg
        elseif t == "CFrame" then
            posOut.pos = arg.Position
        elseif t == "table" then
            for k, v in pairs(arg) do
                if type(k) == "string" and isKadoName(k) then table.insert(names, k) end
                collectGiftInfo(v, names, posOut)
            end
        end
    end

    local function getObjPos(obj)
        if obj:IsA("BasePart") then
            return obj.Position
        elseif obj:IsA("Model") then
            local ok, cf = pcall(function() return obj:GetPivot() end)
            if ok and cf then return cf.Position end
            local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
            if part then return part.Position end
        end
        return nil
    end

    local lastFullFind = 0
    local function findKadoInWorkspace(targetName)
        local lname = string.lower(targetName)
        -- 1. cepat: cari di set kado yang sudah terdeteksi (maks 100 objek)
        for obj in pairs(spawned) do
            if obj.Parent and string.lower(obj.Name) == lname and not isTaken(obj) then
                local pos = getObjPos(obj)
                if pos then return obj, pos end
            end
        end
        -- 2. scan penuh Workspace, dibatasi maksimal sekali per 1.5 detik (hindari lag)
        local now = os.clock()
        if now - lastFullFind < 1.5 then return nil, nil end
        lastFullFind = now
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if (obj:IsA("Model") or obj:IsA("BasePart")) and string.lower(obj.Name) == lname
                and not inCharacter(obj) and not isTaken(obj) then
                local pos = getObjPos(obj)
                if pos then
                    spawned[obj] = true
                    return obj, pos
                end
            end
        end
        return nil, nil
    end

    -- Scan sekali: semua objek yang namanya mirip Kado_N (toleran Kado1 / kado_1 / Kado 1)
    local function scanAllKado()
        local list = {}
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if (obj:IsA("Model") or obj:IsA("BasePart")) and isKadoName(obj.Name)
                and not inCharacter(obj) and not isTaken(obj) then
                -- lewati bagian dalam kado yang namanya juga Kado_N (ambil induk saja)
                local parent = obj.Parent
                if not (parent and parent:IsA("Model") and isKadoName(parent.Name)) then
                    local pos = getObjPos(obj)
                    if pos then table.insert(list, { obj = obj, pos = pos }) end
                end
            end
        end
        return list
    end

    local function resetLandTrack()
        table.clear(landTrack)
    end

    -- Deteksi tunggu jatuh: dianggap mendarat bila posisi diam (< LandEpsilon) selama LandStableTime
    local function hasLanded(obj, pos)
        if not Config.WaitLanding then return true end
        local now = os.clock()
        local t = landTrack[obj]
        if not t then
            landTrack[obj] = { pos = pos, stableSince = now, firstSeen = now, nextTry = 0 }
            return false
        end
        if (pos - t.pos).Magnitude > Config.LandEpsilon then
            t.pos = pos
            t.stableSince = now
        end
        if now - t.stableSince >= Config.LandStableTime then return true end
        if now - t.firstSeen >= Config.LandTimeout then return true end
        return false
    end

    local function interactKado(obj)
        if not Config.AutoPrompt or not obj then return end
        -- 1. Trigger ProximityPrompt jika ada
        local prompt = obj:IsA("ProximityPrompt") and obj or obj:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt and prompt.Enabled then
            pcall(function()
                prompt.RequiresLineOfSight = false
                prompt.MaxActivationDistance = 999999
                prompt.HoldDuration = 0
            end)
            pcall(firePrompt, prompt)
        end
        -- 2. Trigger TouchInterest jika ada & executor mendukung firetouchinterest
        if typeof(firetouchinterest) == "function" then
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
                if part then
                    pcall(function()
                        firetouchinterest(hrp, part, 0)
                        task.wait(0.05)
                        firetouchinterest(hrp, part, 1)
                    end)
                end
            end
        end
    end

    local function enqueue(name, shortGrace)
        State.ActiveQueue[name] = true
        State.QueuedAt[name] = os.clock() - (shortGrace and (Config.QueueGrace - Config.DefaultNameGrace) or 0)
    end

    -- Daftarkan objek kado (top-level) ke set kado terdeteksi
    local function registerSpawn(obj)
        if not (obj:IsA("Model") or obj:IsA("BasePart")) then return end
        if not isKadoName(obj.Name) or inCharacter(obj) then return end
        local parent = obj.Parent
        if parent and parent:IsA("Model") and isKadoName(parent.Name) then return end
        if isTaken(obj) then return end
        if not spawned[obj] then
            spawned[obj] = true
            State.DetectedCount += 1
        end
    end

    local function connectEvents()
        if not kadoJatuhConn then
            local reJatuh = getKadoRemote("KadoJatuh")
            if reJatuh then
                kadoJatuhConn = reJatuh.OnClientEvent:Connect(function(...)
                    local args = { ... }
                    if Config.Debug then
                        local d = {}
                        for i, a in ipairs(args) do d[i] = describe(a) end
                        dbg("KadoJatuh args: " .. (#d > 0 and table.concat(d, " | ") or "(kosong)"))
                    end
                    local names, posOut = {}, {}
                    for _, arg in ipairs(args) do collectGiftInfo(arg, names, posOut) end
                    if posOut.pos then State.LastHintPos = posOut.pos end
                    resetLandTrack() -- mulai hitung ulang tunggu jatuh
                    if #names == 0 then
                        -- Event tanpa nama kado: jangan antre 100 nama, cukup paksa scan Workspace
                        State.ForceScan = true
                        State.LastStatus = "Kado jatuh terdeteksi, scan Workspace..."
                    else
                        for _, n in ipairs(names) do enqueue(n) end
                        State.LastStatus = "Kado jatuh terdeteksi: " .. table.concat(names, ", ")
                    end
                    dbg(State.LastStatus)
                    cb.update()
                end)
                dbg("Listener KadoJatuh terpasang")
            end
        end

        if not kadoDiambilConn then
            local reDiambil = getKadoRemote("KadoDiambil")
            if reDiambil then
                kadoDiambilConn = reDiambil.OnClientEvent:Connect(function(...)
                    local names, posOut = {}, {}
                    for _, arg in ipairs({ ... }) do collectGiftInfo(arg, names, posOut) end
                    for _, n in ipairs(names) do
                        State.ActiveQueue[n] = nil
                        State.QueuedAt[n] = nil
                    end
                    State.TakenCount += 1
                    State.LastTakenAt = os.clock()
                    dbg("KadoDiambil diterima (#" .. tostring(State.TakenCount) .. ")")
                    State.LastStatus = (#names > 0)
                        and ("Kado diambil: " .. table.concat(names, ", "))
                        or ("Kado diambil! (Total: " .. tostring(State.TakenCount) .. ")")
                    cb.update()
                end)
                dbg("Listener KadoDiambil terpasang")
            end
        end

        -- Diagnostik: dengarkan remote lain di folder RE & tampilkan daftar namanya
        if Config.Debug and #debugConns == 0 then
            local folder = getKadoFolder()
            if folder then
                local list = {}
                for _, c in ipairs(folder:GetChildren()) do
                    table.insert(list, c.Name .. "(" .. c.ClassName .. ")")
                    if c:IsA("RemoteEvent") and c.Name ~= "KadoJatuh" and c.Name ~= "KadoDiambil" then
                        table.insert(debugConns, c.OnClientEvent:Connect(function(...)
                            local d = {}
                            for i, a in ipairs({ ... }) do d[i] = describe(a) end
                            dbg("Event " .. c.Name .. ": " .. table.concat(d, " | "))
                        end))
                    end
                end
                dbg("Isi KadoSantaService.RE: " .. table.concat(list, ", "))
            else
                warn("[KadoSanta] Folder KadoSantaService.RE tidak ditemukan di ReplicatedStorage")
            end
        end
    end

    -- Deteksi langsung via Workspace: tetap jalan walau remote tidak terdeteksi
    local function startWatcher()
        if watchConn or not Config.WatchWorkspace then return end
        watchConn = Workspace.DescendantAdded:Connect(function(d)
            if not State.Running then return end
            if not (d:IsA("Model") or d:IsA("BasePart")) then return end
            if not isKadoName(d.Name) or inCharacter(d) then return end
            registerSpawn(d)
            if not Config.FallbackScan then enqueue(d.Name) end
            State.LastStatus = "Kado muncul di Workspace: " .. d.Name
            dbg(State.LastStatus)
            cb.update()
        end)
    end

    local function stopWatcher()
        if watchConn then watchConn:Disconnect() watchConn = nil end
    end

    local function getHRP()
        local char = LocalPlayer.Character
        return char and char:FindFirstChild("HumanoidRootPart")
    end

    local function getTraktor()
        local ok, m = pcall(TernakHub.findDriveTraktor)
        if ok and m and m.Parent then return m end
        return nil
    end

    local function seatedOn(tractor)
        if not tractor then return false end
        local ok, r = pcall(TernakHub.isSeatedIn, tractor)
        return ok and r == true
    end

    -- Paksa duduk: TP ke kursi, Sit, dan ubah state Humanoid ke Seated
    local function forceSeat(tractor)
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return end
        local seat = tractor:FindFirstChildWhichIsA("VehicleSeat", true) or tractor:FindFirstChildWhichIsA("Seat", true)
        if not seat then return end
        pcall(function() hrp.AssemblyLinearVelocity = Vector3.zero end)
        pcall(function() hrp.CFrame = seat.CFrame * CFrame.new(0, 2, 0) end)
        task.wait(0.1)
        pcall(function() seat:Sit(hum) end)
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Seated) end)
        task.wait(0.2)
    end

    local function zeroVelocity(model)
        local root = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
        if root then
            pcall(function()
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
            end)
        end
    end

    -- Simpan posisi asal sekali (sebelum TP pertama ke kado)
    local function saveOrigin()
        if not Config.AutoReturn or State.ReturnCFrame then return end
        local hrp = getHRP()
        if not hrp then return end
        State.ReturnCFrame = hrp.CFrame
        State.ReturnTraktorCF = nil
        State.WasSeated = false
        local tractor = Config.BoardPerKado and getTraktor() or nil
        if tractor then
            State.ReturnTraktorCF = tractor:GetPivot()
            local okSeat, seated = pcall(TernakHub.isSeatedIn, tractor)
            State.WasSeated = okSeat and seated == true
        end
    end

    -- Naik traktor bila belum duduk. Return model traktor bila sudah duduk, selain itu nil
    -- Urutan: (spawn bila belum ada) -> TP & duduk -> MulaiMengemudi (sama seperti Auto Mengemudi)
    local function ensureOnTraktor()
        if not Config.AutoTraktor then return nil end

        local tractor = getTraktor()
        if not tractor and Config.AutoSpawnTraktor then
            State.LastStatus = "Spawn traktor..."
            cb.update()
            dbg("Traktor belum ada, spawn...")
            pcall(TernakHub.spawnTraktor)
            local w = 0
            while not tractor and w < 5 do
                task.wait(0.25)
                w += 0.25
                tractor = getTraktor()
            end
        end
        if not tractor then
            State.LastStatus = "Traktor tidak ditemukan, TP biasa ke kado..."
            warn("[KadoSanta] Traktor tidak ditemukan di workspace.KendaraanTraktor (nyalakan Auto Spawn Traktor di tab Ternak)")
            return nil
        end

        if seatedOn(tractor) then return tractor end
        dbg("Tidak duduk di traktor, mencoba naik (" .. tractor.Name .. ")")

        for i = 1, Config.BoardTries do
            if not State.Running or not tractor.Parent then break end
            State.LastStatus = "Naik traktor (" .. i .. "/" .. Config.BoardTries .. ")..."
            cb.update()
            dbg("Naik traktor percobaan " .. i)

            if i > 1 then task.wait(Config.BoardBackoff * (i - 1)) end

            pcall(TernakHub.boardTraktor, tractor)   -- TP ke traktor & duduk
            if seatedOn(tractor) then dbg("Duduk (boardTraktor)") return tractor end

            forceSeat(tractor)                       -- paksa duduk lewat Sit / state Seated
            if seatedOn(tractor) then dbg("Duduk (forceSeat)") return tractor end

            pcall(TernakHub.driveTraktor, tractor)   -- picu MulaiMengemudi
            task.wait(0.4)
            if seatedOn(tractor) then dbg("Duduk (MulaiMengemudi)") return tractor end

            -- traktor bisa diganti instance baru oleh game
            local fresh = getTraktor()
            if fresh and fresh ~= tractor then tractor = fresh end
        end

        warn("[KadoSanta] Gagal naik traktor " .. tractor.Name .. ", lanjut TP biasa ke kado")
        State.LastStatus = "Gagal naik traktor, TP biasa ke kado..."
        return nil
    end

    -- Posisi paling akurat untuk kado: part pemilik ProximityPrompt, lalu part utama, lalu pivot
    local function getTargetPos(obj, fallback)
        local prompt = obj:IsA("ProximityPrompt") and obj or obj:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt then
            local par = prompt.Parent
            if par and par:IsA("BasePart") then return par.Position end
            if par and par:IsA("Attachment") then return par.WorldPosition end
        end
        local part = obj:IsA("BasePart") and obj
            or (obj:IsA("Model") and obj.PrimaryPart)
            or obj:FindFirstChildWhichIsA("BasePart", true)
        if part then return part.Position end
        return getObjPos(obj) or fallback
    end

    -- TP persis ke posisi kado (tanpa jitter anti-detect dan tanpa offset +3 studs)
    local function exactTeleport(pos)
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp then return end
        if hum and hum.Sit then hum.Sit = false end
        pcall(function()
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            hrp.CFrame = CFrame.new(pos + Config.TpOffset)
        end)
    end

    -- Pindah ke posisi kado: kalau duduk di traktor, traktornya yang dipindah
    local function moveToKado(pos, tractor)
        if tractor and tractor.Parent then
            local okSeat, seated = pcall(TernakHub.isSeatedIn, tractor)
            if okSeat and seated then
                tractor:PivotTo(CFrame.new(pos + Vector3.new(0, 2.5, 0)))
                zeroVelocity(tractor)
                return
            end
        end
        if Config.ExactTP then exactTeleport(pos) else safeTeleport(pos) end
    end

    -- Balik ke posisi asal lalu hapus penanda
    local function returnToOrigin()
        local cf = State.ReturnCFrame
        if not cf then return end
        local tcf = State.ReturnTraktorCF
        local wasSeated = State.WasSeated
        State.ReturnCFrame = nil
        State.ReturnTraktorCF = nil
        State.WasSeated = false

        preloadArea((tcf and tcf.Position) or cf.Position)

        -- Kembalikan traktor ke tempat semula (bila tadi dipakai)
        local tractor = Config.AutoTraktor and getTraktor() or nil
        local stillSeated = false
        if tractor and tcf then
            stillSeated = seatedOn(tractor)
            -- traktor selalu dikembalikan ke tempat semula (walau karakter sudah terlepas dari kursi)
            pcall(function() tractor:PivotTo(tcf) end)
            zeroVelocity(tractor)
            if not stillSeated then dbg("Karakter sudah tidak di traktor saat balik; traktor tetap dikembalikan") end
        end

        -- Karakter: tetap di traktor (tidak turun) bila StayOnTraktor / sudah duduk dari awal,
        -- selain itu balik ke posisi asal
        if not (stillSeated and (wasSeated or Config.StayOnTraktor)) then
            local hrp = getHRP()
            if not hrp then return end
            pcall(function()
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                hrp.CFrame = cf
            end)
        end
        State.LastStatus = "Selesai ambil kado, balik ke posisi semula."
        dbg(State.LastStatus)
        cb.update()
    end

    -- Tunggu kado terambil. Return (true/false, alasan)
    -- Prioritas: event KadoDiambil. Objek hilang dipakai bila listener event tidak terpasang,
    -- atau bila event tidak datang dalam EventGrace detik setelah objek hilang.
    local function waitTaken(obj, before, maxWait)
        local t0 = os.clock()
        local goneAt = nil
        local limit = maxWait or Config.PickupWait
        while os.clock() - t0 < limit and State.Running do
            if State.TakenCount > before then return true, "event KadoDiambil" end
            if not obj.Parent then
                goneAt = goneAt or os.clock()
                if not Config.RequireTakenEvent or not kadoDiambilConn then
                    return true, "objek hilang"
                end
                if os.clock() - goneAt >= Config.EventGrace then
                    return true, "objek hilang (event tidak datang)"
                end
            end
            task.wait(0.05)
        end
        return false, "timeout"
    end

    local function startWorker()
        State.Running = true
        applyAntiPause()
        task.spawn(function() pcall(connectEvents) end) -- jangan blok UI bila path remote lambat
        startWatcher()
        if workerThread then return end
        workerThread = task.spawn(function()
            local lastRetry = os.clock()
            local lastHintTp = 0
            local lastActivity = os.clock()
            local lastAP = 0
            local lastScan = 0
            local lastBoardLog = 0
            while State.Running and isScriptRunning do
                local foundAny, waitingAny = false, false
                local now = os.clock()

                -- Terapkan ulang anti gameplay pause berkala (server bisa mengembalikan nilainya)
                if Config.AntiPause and now - lastAP > 1 then
                    lastAP = now
                    applyAntiPause()
                end

                -- Coba sambungkan ulang listener bila belum terpasang
                if (not kadoJatuhConn or not kadoDiambilConn) and now - lastRetry > 8 then
                    lastRetry = now
                    task.spawn(function() pcall(connectEvents) end)
                end

                -- Proses satu kado: tunggu mendarat -> TP -> ambil. Return true bila ada aksi/penantian
                local handledSet = {}
                local function handle(obj, pos, label)
                    if isTaken(obj) or handledSet[obj] then return end
                    handledSet[obj] = true
                    foundAny = true
                    State.LastKado = label
                    if not hasLanded(obj, pos) then
                        waitingAny = true
                        State.LastStatus = "Menunggu " .. label .. " selesai jatuh..."
                        cb.update()
                        return
                    end
                    local t = landTrack[obj]
                    local n = os.clock()
                    if t and n < t.nextTry then return end
                    if t then
                        t.nextTry = n + Config.RetryCooldown
                        t.tries = (t.tries or 0) + 1
                    end
                    State.LastStatus = "Mendarat! TP ke " .. label .. "..."
                    cb.update()
                    -- Kado sebelumnya belum terambil? Tunggu dulu sebelum naik traktor lagi
                    local pend = State.Pending
                    if Config.WaitTakenBeforeBoard and Config.BoardPerKado and pend and pend.obj ~= obj
                        and pend.obj.Parent and State.TakenCount <= pend.before then
                        State.LastStatus = "Menunggu kado sebelumnya terambil dulu..."
                        cb.update()
                        waitTaken(pend.obj, pend.before)
                    end
                    State.Pending = nil

                    saveOrigin()
                    lastActivity = os.clock()
                    local tpos = getTargetPos(obj, pos)
                    -- Mode default: ambil kado tanpa traktor, naik traktor setelah SEMUA kado terambil
                    local tractor = nil
                    if Config.AutoTraktor and Config.BoardPerKado then
                        tractor = ensureOnTraktor()
                    end
                    preloadArea(tpos)
                    moveToKado(tpos, tractor)
                    task.wait(Config.TpSettleDelay)

                    -- Terlempar/lepas dari kursi setelah pindah? naik ulang lalu pindah lagi
                    if Config.AutoTraktor and tractor and not seatedOn(tractor) then
                        dbg("Lepas dari traktor setelah pindah ke " .. label .. ", naik ulang")
                        tractor = ensureOnTraktor()
                        preloadArea(tpos)
                        moveToKado(tpos, tractor)
                        task.wait(Config.TpSettleDelay)
                    end
                    dbg(string.format("%s: duduk di traktor = %s", label, tostring(seatedOn(tractor))))
                    local takenBefore = State.TakenCount
                    local taken, why = false, "-"
                    local loopStart = os.clock()
                    local round = 0

                    -- LOOP: TP persis di kado -> ambil -> cek terambil; ulangi sampai terambil
                    repeat
                        round += 1
                        if round > 1 then
                            -- ikuti posisi kado terbaru, TP ulang persis di kado
                            tpos = getTargetPos(obj, tpos)
                            moveToKado(tpos, tractor)
                            task.wait(Config.TpSettleDelay)
                        end
                        State.LastStatus = string.format("Ambil %s (percobaan %d)...", label, round)
                        cb.update()
                        interactKado(obj)

                        taken, why = waitTaken(obj, takenBefore, Config.LoopRetryInterval)
                        if taken then break end
                        if not obj.Parent then
                            -- objek hilang: beri kesempatan event KadoDiambil datang untuk konfirmasi
                            taken, why = waitTaken(obj, takenBefore, Config.EventGrace + 0.3)
                            break
                        end
                    until not Config.LoopUntilTaken or not State.Running or not isScriptRunning
                        or (os.clock() - loopStart) >= Config.LoopMaxTime

                    dbg(string.format("%s terambil = %s (%s) setelah %d percobaan, %.1fs",
                        label, tostring(taken), why, round, os.clock() - loopStart))

                    -- 1 kado diambil -> balik ke posisi awal, lalu lanjut kado berikutnya
                    if Config.AutoReturn and Config.ReturnPerKado then
                        returnToOrigin()
                        lastActivity = os.clock()
                    end

                    if taken then
                        -- tandai terambil: jangan TP ke kado ini lagi & keluarkan dari antrean
                        takenObjs[obj] = os.clock()
                        State.ActiveQueue[label] = nil
                        State.QueuedAt[label] = nil
                        State.Pending = nil
                        State.WaveTaken += 1
                        State.LastTakenAt = os.clock()
                        lastActivity = os.clock()
                        spawned[obj] = nil
                        if Config.BoardPerKado then
                            -- kado terambil -> jeda, baru naik traktor lagi untuk kado berikutnya
                            task.wait(Config.BoardAfterTakenDelay)
                        end
                    else
                        State.Pending = { obj = obj, before = takenBefore }
                        -- terlalu sering gagal -> lewati kado ini supaya tidak memblokir proses selanjutnya
                        if t and (t.tries or 0) >= Config.MaxTries then
                            dbg(label .. " gagal terambil " .. t.tries .. "x, dilewati")
                            takenObjs[obj] = os.clock()
                            spawned[obj] = nil
                            State.Pending = nil
                        end
                    end
                end

                -- 1. Prioritas kado dari event KadoJatuh / watcher
                for kadoName in pairs(State.ActiveQueue) do
                    if not State.Running or not isScriptRunning then break end
                    local obj, pos = findKadoInWorkspace(kadoName)
                    if obj and pos then
                        handle(obj, pos, kadoName)
                        if not obj.Parent then
                            State.ActiveQueue[kadoName] = nil
                            State.QueuedAt[kadoName] = nil
                        end
                    elseif now - (State.QueuedAt[kadoName] or now) > Config.QueueGrace then
                        -- Sudah lama tidak muncul di Workspace -> buang dari antrean
                        State.ActiveQueue[kadoName] = nil
                        State.QueuedAt[kadoName] = nil
                    else
                        -- Event sudah datang tapi objek belum ada di client (replikasi/streaming)
                        waitingAny = true
                        State.LastStatus = "Menunggu " .. kadoName .. " muncul di Workspace..."
                        if State.LastHintPos and now - lastHintTp > 1.5 then
                            lastHintTp = now
                            safeTeleport(State.LastHintPos) -- pancing streaming area kado
                            State.LastHintPos = nil        -- hanya sekali, jangan TP berulang ke posisi lama
                        end
                        cb.update()
                    end
                end

                -- 2. Deteksi SEMUA kado yang spawn: watcher + scan ulang berkala, lalu proses satu per satu
                if Config.FallbackScan then
                    if State.ForceScan or now - lastScan >= Config.RescanInterval then
                        State.ForceScan = false
                        lastScan = now
                        for _, item in ipairs(scanAllKado()) do
                            registerSpawn(item.obj)
                        end
                    end

                    local targets = {}
                    for o in pairs(spawned) do
                        if not o.Parent then
                            spawned[o] = nil
                        elseif not isTaken(o) and not handledSet[o] then
                            local pos = getObjPos(o)
                            if pos then table.insert(targets, { obj = o, pos = pos, name = o.Name }) end
                        end
                    end
                    table.sort(targets, function(x, y)
                        local nx = tonumber(x.name:match("%d+")) or 0
                        local ny = tonumber(y.name:match("%d+")) or 0
                        if nx ~= ny then return nx < ny end
                        return string.lower(x.name) < string.lower(y.name)
                    end)
                    for _, item in ipairs(targets) do
                        if not State.Running or not isScriptRunning then break end
                        handle(item.obj, item.pos, item.name)
                    end
                end

                -- Auto balik: tidak ada kado tersisa & sudah diam selama ReturnDelay
                if State.ReturnCFrame then
                    local busy = foundAny or waitingAny or next(State.ActiveQueue) ~= nil
                    if busy then
                        lastActivity = os.clock()
                    elseif os.clock() - lastActivity >= Config.ReturnDelay then
                        returnToOrigin()
                    end
                end

                -- Semua kado sudah terambil -> naik traktor (setelah balik ke posisi awal)
                local waveCount = math.max(State.WaveTaken, State.TakenCount - State.BoardedAt)
                if Config.AutoTraktor and not Config.BoardPerKado and waveCount > 0 and not State.ReturnCFrame then
                    local remaining = 0
                    for o in pairs(spawned) do
                        if o.Parent and not isTaken(o) then remaining += 1 end
                    end
                    local busy = foundAny or waitingAny or next(State.ActiveQueue) ~= nil or remaining > 0
                    local idle = os.clock() - lastActivity
                    local sinceTake = os.clock() - State.LastTakenAt
                    local ready = (not busy and (idle >= Config.AllTakenDelay or waveCount >= Config.ExpectedCount))
                        or sinceTake >= Config.BoardForceAfter

                    if ready then
                        State.WaveTaken = 0
                        State.BoardedAt = State.TakenCount
                        State.LastStatus = "Semua kado terambil (" .. waveCount .. "), naik traktor..."
                        dbg(State.LastStatus .. (busy and " [paksa: sisa/antrean masih ada]" or ""))
                        cb.update()
                        local t = ensureOnTraktor()
                        State.LastStatus = t and "Semua kado terambil. Sudah naik traktor."
                            or "Semua kado terambil, tapi gagal naik traktor."
                        dbg(State.LastStatus)
                        cb.update()
                    elseif os.clock() - lastBoardLog >= 3 then
                        lastBoardLog = os.clock()
                        dbg(string.format("Belum naik traktor: terambil=%d sisaObjek=%d antrean=%d foundAny=%s waiting=%s idle=%.1fs sejakAmbil=%.1fs",
                            waveCount, remaining, (function() local c = 0 for _ in pairs(State.ActiveQueue) do c += 1 end return c end)(),
                            tostring(foundAny), tostring(waitingAny), idle, sinceTake))
                    end
                end

                task.wait(waitingAny and Config.LandPollInterval or Config.LoopInterval)
            end
            workerThread = nil
        end)
    end

    local function stopWorker()
        State.Running = false
        if workerThread then
            task.cancel(workerThread)
            workerThread = nil
        end
        stopWatcher()
        resetLandTrack()
        table.clear(spawned)
        State.WaveTaken = 0
        State.BoardedAt = State.TakenCount
        if Config.AutoReturn then pcall(returnToOrigin) end
        State.ReturnCFrame = nil
        State.LastStatus = "Stopped"
        cb.update()
    end

    local function stopAll()
        stopWorker()
        if kadoJatuhConn then kadoJatuhConn:Disconnect() kadoJatuhConn = nil end
        if kadoDiambilConn then kadoDiambilConn:Disconnect() kadoDiambilConn = nil end
        for _, c in ipairs(debugConns) do pcall(function() c:Disconnect() end) end
        table.clear(debugConns)
    end

    -- Pasang listener sejak awal (di thread terpisah agar loading tidak tertahan)
    task.spawn(function() pcall(connectEvents) end)

    return {
        Config = Config,
        State = State,
        cb = cb,
        startWorker = startWorker,
        stopWorker = stopWorker,
        stopAll = stopAll,
    }
end)()

-- ========================================================
-- HIGH-END CYBER GUI DESIGN (SMITH GANTENG)
-- ========================================================
-- Ukuran GUI sedang (menyesuaikan layar, tidak lebih kecil dari 340x445)
local viewport = (Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
local WIN_WIDTH = math.clamp(530, 440, math.max(440, viewport.X - 20))
local WIN_HEIGHT = math.clamp(470, 410, math.max(410, viewport.Y - 40))
local MINI_HEIGHT = 46

local TWEEN_SMOOTH = TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local TWEEN_FAST   = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- Matikan instance lama bila script dijalankan ulang
do
    local genv = (typeof(getgenv) == "function" and getgenv()) or _G
    if genv.__IndoKostShutdown then
        pcall(genv.__IndoKostShutdown)
        genv.__IndoKostShutdown = nil
    end
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "IndoKostUltraHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Pasang GUI: gethui > CoreGui > PlayerGui (otomatis pilih yang tersedia)
do
    if syn and typeof(syn.protect_gui) == "function" then
        pcall(syn.protect_gui, ScreenGui)
    end

    local mounted = false

    if typeof(gethui) == "function" then
        local okHui, hui = pcall(gethui)
        if okHui and hui then
            pcall(function() ScreenGui.Parent = hui end)
            mounted = ScreenGui.Parent ~= nil
        end
    end

    if not mounted and CoreGui then
        pcall(function() ScreenGui.Parent = CoreGui end)
        mounted = ScreenGui.Parent ~= nil
    end

    if not mounted then
        ScreenGui.Parent = PlayerGui
    end
end

-- Main Window [JJK Theme]
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, WIN_WIDTH, 0, WIN_HEIGHT)
MainFrame.Position = UDim2.new(0.5, -WIN_WIDTH / 2, 0.18, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(8, 5, 12)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Active = true
MainFrame.Visible = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner", MainFrame)
MainCorner.CornerRadius = UDim.new(0, 16)

local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = Color3.fromRGB(160, 20, 40)
MainStroke.Thickness = 1.8

local MainGradient = Instance.new("UIGradient", MainFrame)
MainGradient.Rotation = 135
MainGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.0, Color3.fromRGB(14, 6, 18)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(10, 4, 14)),
    ColorSequenceKeypoint.new(1.0, Color3.fromRGB(6, 2, 10))
})

-- Gojo Wallpaper Background
local GojoBg = Instance.new("ImageLabel")
GojoBg.Name = "GojoBg"
GojoBg.Size = UDim2.new(1, 0, 1, 0)
GojoBg.Position = UDim2.new(0, 0, 0, 0)
GojoBg.BackgroundTransparency = 1
GojoBg.Image = "rbxassetid://15134244566" -- Gojo Satoru poster
GojoBg.ScaleType = Enum.ScaleType.Crop
GojoBg.ImageTransparency = 0.72
GojoBg.ZIndex = 0
GojoBg.Parent = MainFrame
Instance.new("UICorner", GojoBg).CornerRadius = UDim.new(0, 16)

-- Dark overlay di atas wallpaper agar teks tetap terbaca
local BgOverlay = Instance.new("Frame")
BgOverlay.Name = "BgOverlay"
BgOverlay.Size = UDim2.new(1, 0, 1, 0)
BgOverlay.Position = UDim2.new(0, 0, 0, 0)
BgOverlay.BackgroundColor3 = Color3.fromRGB(5, 2, 10)
BgOverlay.BackgroundTransparency = 0.35
BgOverlay.BorderSizePixel = 0
BgOverlay.ZIndex = 1
BgOverlay.Parent = MainFrame
Instance.new("UICorner", BgOverlay).CornerRadius = UDim.new(0, 16)

-- ========================================================
-- HEADER BAR [JJK THEME]
-- ========================================================
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, MINI_HEIGHT)
Header.BackgroundColor3 = Color3.fromRGB(10, 4, 16)
Header.BorderSizePixel = 0
Header.ZIndex = 2
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner", Header)
HeaderCorner.CornerRadius = UDim.new(0, 16)

local HeaderStroke = Instance.new("UIStroke", Header)
HeaderStroke.Color = Color3.fromRGB(140, 15, 35)
HeaderStroke.Thickness = 1.2

local HeaderGrad = Instance.new("UIGradient", Header)
HeaderGrad.Rotation = 90
HeaderGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 6, 24)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 3, 14))
})

-- Gojo Avatar Image (JJK)
local GojoFrame = Instance.new("Frame")
GojoFrame.Size = UDim2.new(0, 36, 0, 36)
GojoFrame.Position = UDim2.new(0, 6, 0.5, -18)
GojoFrame.BackgroundColor3 = Color3.fromRGB(80, 10, 20)
GojoFrame.BorderSizePixel = 0
GojoFrame.Parent = Header
Instance.new("UICorner", GojoFrame).CornerRadius = UDim.new(0, 8)

local GojoFrameStroke = Instance.new("UIStroke", GojoFrame)
GojoFrameStroke.Color = Color3.fromRGB(200, 30, 60)
GojoFrameStroke.Thickness = 1.5

local GojoImage = Instance.new("ImageLabel")
GojoImage.Size = UDim2.new(1, 0, 1, 0)
GojoImage.Position = UDim2.new(0, 0, 0, 0)
GojoImage.BackgroundTransparency = 1
GojoImage.Image = "rbxassetid://11486398809" -- Gojo Satoru JJK
GojoImage.ScaleType = Enum.ScaleType.Crop
GojoImage.Parent = GojoFrame
Instance.new("UICorner", GojoImage).CornerRadius = UDim.new(0, 8)

-- Title & Creator Subtitle (Smith Ganteng)
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -160, 0, 18)
TitleLabel.Position = UDim2.new(0, 50, 0, 6)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBlack
TitleLabel.Text = "⚔ INDO-KOST HUB"
TitleLabel.TextColor3 = Color3.fromRGB(255, 245, 245)
TitleLabel.TextSize = 12
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = Header

-- JJK Red glow text gradient
local TitleGrad = Instance.new("UIGradient", TitleLabel)
TitleGrad.Rotation = 0
TitleGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 100, 100)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 180, 255))
})

local SubTitleLabel = Instance.new("TextLabel")
SubTitleLabel.Size = UDim2.new(1, -160, 0, 14)
SubTitleLabel.Position = UDim2.new(0, 50, 0, 25)
SubTitleLabel.BackgroundTransparency = 1
SubTitleLabel.Font = Enum.Font.GothamBold
SubTitleLabel.Text = "👑 SMITH GANTENG  •  呪術廻戦"
SubTitleLabel.TextColor3 = Color3.fromRGB(220, 160, 50)
SubTitleLabel.TextSize = 9
SubTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
SubTitleLabel.Parent = Header

-- Control Buttons (Minimize & Close) [JJK]
local HeaderControls = Instance.new("Frame")
HeaderControls.Name = "HeaderControls"
HeaderControls.Size = UDim2.new(0, 58, 1, 0)
HeaderControls.Position = UDim2.new(1, -64, 0, 0)
HeaderControls.BackgroundTransparency = 1
HeaderControls.ZIndex = 20
HeaderControls.Parent = Header

local function createHeaderIconBtn(symbol, bgHover, txtColor)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 26, 0, 26)
    btn.BackgroundColor3 = Color3.fromRGB(28, 10, 20)
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamBold
    btn.Text = symbol
    btn.TextColor3 = txtColor or Color3.fromRGB(200, 150, 160)
    btn.TextSize = 11
    btn.AutoButtonColor = false
    btn.ZIndex = 21
    btn.Parent = HeaderControls
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local st = Instance.new("UIStroke", btn)
    st.Color = Color3.fromRGB(100, 20, 35)
    st.Thickness = 1

    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TWEEN_FAST, { BackgroundColor3 = bgHover }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TWEEN_FAST, { BackgroundColor3 = Color3.fromRGB(28, 10, 20) }):Play()
    end)

    return btn
end

-- Posisi dibuat eksplisit: MINIMIZE di kiri, EXIT/CLOSE di kanan.
local MiniBtn = createHeaderIconBtn("—", Color3.fromRGB(60, 20, 40), Color3.fromRGB(220, 160, 180))
MiniBtn.Name = "MinimizeButton"
MiniBtn.Position = UDim2.new(0, 0, 0.5, -13)
MiniBtn.Active = true
MiniBtn.Selectable = true

local CloseBtn = createHeaderIconBtn("✕", Color3.fromRGB(180, 15, 35), Color3.fromRGB(255, 100, 120))
CloseBtn.Name = "CloseButton"
CloseBtn.Position = UDim2.new(0, 32, 0.5, -13)
CloseBtn.Active = true
CloseBtn.Selectable = true
CloseBtn.ZIndex = 22

-- JJK Sukuna small portrait (kanan header, sebelum tombol control)
local SukunaPortrait = Instance.new("ImageLabel")
SukunaPortrait.Name = "SukunaPortrait"
SukunaPortrait.Size = UDim2.new(0, 28, 0, 36)
SukunaPortrait.Position = UDim2.new(1, -108, 0.5, -18)
SukunaPortrait.BackgroundTransparency = 1
SukunaPortrait.Image = "rbxassetid://6521912815" -- Sukuna portrait
SukunaPortrait.ScaleType = Enum.ScaleType.Fit
SukunaPortrait.ImageTransparency = 0.15
SukunaPortrait.Parent = Header

-- ========================================================
-- TAB BAR (PILL SEGMENTED CONTROLS) [JJK]
-- ========================================================
-- JJK Decorative Banner Strip (di bawah header, di atas tab bar)
local JJKBanner = Instance.new("Frame")
JJKBanner.Name = "JJKBanner"
JJKBanner.Size = UDim2.new(1, 0, 0, 5)
JJKBanner.Position = UDim2.new(0, 0, 0, MINI_HEIGHT + 1)
JJKBanner.BackgroundColor3 = Color3.fromRGB(180, 15, 35)
JJKBanner.BorderSizePixel = 0
JJKBanner.Parent = MainFrame

local JJKBannerGrad = Instance.new("UIGradient", JJKBanner)
JJKBannerGrad.Rotation = 0
JJKBannerGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 0, 15)),
    ColorSequenceKeypoint.new(0.3, Color3.fromRGB(220, 20, 50)),
    ColorSequenceKeypoint.new(0.7, Color3.fromRGB(220, 20, 50)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 0, 15))
})

-- ========================================================
-- ANIMASI GUI (border neon, shimmer judul, banner mengalir, ember melayang)
-- ========================================================
do
    local RunService = game:GetService("RunService")
    local rng = Random.new()

    -- Border jendela: gradasi neon berputar
    MainStroke.Color = Color3.new(1, 1, 1)
    MainStroke.Thickness = 2
    local strokeGrad = Instance.new("UIGradient", MainStroke)
    strokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(220, 20, 50)),
        ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 190, 70)),
        ColorSequenceKeypoint.new(0.65, Color3.fromRGB(150, 60, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 20, 50))
    })

    -- MODE HEMAT: kalau true, efek dekoratif (ember, pulsa, border berputar) dimatikan
    -- total supaya HP/perangkat lemah tidak ngeframe. Toggle-nya ada di GUI (tab Anti-Detect).
    PerfState = PerfState or { SaveMode = false }
    local decorTweens = {}
    local embers = {}

    -- Border jendela: diputar pakai Tween (dikerjakan engine), bukan Heartbeat manual
    local strokeRotTween = TweenService:Create(
        strokeGrad,
        TweenInfo.new(8, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1, false),
        { Rotation = 360 }
    )
    table.insert(decorTweens, strokeRotTween)

    -- Judul & banner: goyangan halus lewat Tween yoyo, bukan dihitung tiap frame
    TitleGrad.Offset = Vector2.new(-0.55, 0)
    local titleTween = TweenService:Create(
        TitleGrad,
        TweenInfo.new(2.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { Offset = Vector2.new(0.55, 0) }
    )
    table.insert(decorTweens, titleTween)

    JJKBannerGrad.Offset = Vector2.new(-0.3, 0)
    local bannerTween = TweenService:Create(
        JJKBannerGrad,
        TweenInfo.new(3.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { Offset = Vector2.new(0.3, 0) }
    )
    table.insert(decorTweens, bannerTween)

    -- Pulsa warna header/frame: Tween yoyo warna, menggantikan Lerp manual tiap frame
    local headerPulse = TweenService:Create(
        HeaderStroke,
        TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { Color = Color3.fromRGB(235, 55, 85) }
    )
    table.insert(decorTweens, headerPulse)

    local gojoPulse = TweenService:Create(
        GojoFrameStroke,
        TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { Color = Color3.fromRGB(255, 190, 70) }
    )
    table.insert(decorTweens, gojoPulse)

    -- Ember: tiap partikel digerakkan Tween sendiri (naik lalu reset), bukan loop Heartbeat
    -- Jumlahnya dikurangi dari 14 jadi 6 agar jumlah objek UI yang dirender lebih sedikit.
    local EMBER_COUNT = 6
    for i = 1, EMBER_COUNT do
        local sz = rng:NextInteger(2, 5)
        local f = Instance.new("Frame")
        f.Name = "Ember"
        f.Size = UDim2.fromOffset(sz, sz)
        f.BackgroundColor3 = (i % 3 == 0) and Color3.fromRGB(255, 200, 90) or Color3.fromRGB(255, 60, 90)
        f.BackgroundTransparency = 0.5 + rng:NextNumber() * 0.4
        f.BorderSizePixel = 0
        f.ZIndex = 1
        f.Parent = MainFrame
        Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)

        local x = rng:NextNumber()
        f.Position = UDim2.fromScale(x, 1.05)
        local dur = 9 + rng:NextNumber() * 6
        local tw = TweenService:Create(
            f,
            TweenInfo.new(dur, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1, false, rng:NextNumber() * dur),
            { Position = UDim2.fromScale(x, -0.05) }
        )
        embers[i] = { f = f, tw = tw }
        table.insert(decorTweens, tw)
    end

    -- Mainkan semua tween dekoratif sekaligus (skip total kalau Mode Hemat aktif)
    local function playDecor()
        if PerfState.SaveMode then return end
        for _, tw in ipairs(decorTweens) do tw:Play() end
    end
    local function pauseDecor()
        for _, tw in ipairs(decorTweens) do tw:Pause() end
    end

    IndoKostDecor = { play = playDecor, pause = pauseDecor, embers = embers, tweens = decorTweens }

    -- Jeda otomatis saat jendela disembunyikan, supaya tidak ada tween jalan percuma di latar
    MainFrame:GetPropertyChangedSignal("Visible"):Connect(function()
        if MainFrame.Visible then playDecor() else pauseDecor() end
    end)

    playDecor()
end

-- Bagian UI di bawah dibungkus satu fungsi agar variabelnya tidak menumpuk di fungsi utama
-- (batas Lua/Luau: 200 variabel local per fungsi, dan sebagian executor menambah local sendiri).
local _ = (function()
local SIDEBAR_WIDTH = 114
local TAB_ACTIVE_BG   = Color3.fromRGB(160, 18, 38)
local TAB_INACTIVE_BG = Color3.fromRGB(15, 6, 22)
local TAB_ACTIVE_TXT  = Color3.fromRGB(255, 245, 245)
local TAB_INACTIVE_TXT = Color3.fromRGB(170, 125, 140)

-- Left Vertical Sidebar Navigation
local TabBar = Instance.new("ScrollingFrame")
TabBar.Name = "TabBar"
TabBar.Size = UDim2.new(0, SIDEBAR_WIDTH, 1, -(MINI_HEIGHT + 34))
TabBar.Position = UDim2.new(0, 8, 0, MINI_HEIGHT + 8)
TabBar.BackgroundColor3 = Color3.fromRGB(10, 4, 15)
TabBar.BorderSizePixel = 0
TabBar.ScrollBarThickness = 2
TabBar.ScrollBarImageColor3 = Color3.fromRGB(90, 15, 28)
TabBar.CanvasSize = UDim2.new(0, 0, 0, 9 * 36 + 10)
TabBar.Parent = MainFrame
Instance.new("UICorner", TabBar).CornerRadius = UDim.new(0, 10)

local tabStroke = Instance.new("UIStroke", TabBar)
tabStroke.Color = Color3.fromRGB(120, 15, 30)
tabStroke.Thickness = 1.2

local TabPad = Instance.new("UIPadding", TabBar)
TabPad.PaddingTop = UDim.new(0, 6)
TabPad.PaddingBottom = UDim.new(0, 6)
TabPad.PaddingLeft = UDim.new(0, 5)
TabPad.PaddingRight = UDim.new(0, 5)

local TabListLayout = Instance.new("UIListLayout", TabBar)
TabListLayout.FillDirection = Enum.FillDirection.Vertical
TabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
TabListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
TabListLayout.Padding = UDim.new(0, 4)

local function createTabPill(title)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.BackgroundColor3 = TAB_INACTIVE_BG
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamBold
    btn.Text = title
    btn.TextColor3 = TAB_INACTIVE_TXT
    btn.TextSize = 10
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.AutoButtonColor = false
    btn.Parent = TabBar

    local pad = Instance.new("UIPadding", btn)
    pad.PaddingLeft = UDim.new(0, 8)

    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local st = Instance.new("UIStroke", btn)
    st.Color = Color3.fromRGB(55, 12, 24)
    st.Thickness = 1

    -- Gradasi halus agar tombol terlihat bervolume
    local pillGrad = Instance.new("UIGradient", btn)
    pillGrad.Rotation = 0
    pillGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(205, 175, 205))
    })

    -- Aksen emas di sisi kiri (muncul saat tab aktif)
    local accent = Instance.new("Frame")
    accent.Name = "Accent"
    accent.AnchorPoint = Vector2.new(0, 0.5)
    accent.Size = UDim2.new(0, 3, 0.55, 0)
    accent.Position = UDim2.new(0, -6, 0.5, 0)
    accent.BackgroundColor3 = Color3.fromRGB(255, 200, 90)
    accent.BackgroundTransparency = 1
    accent.BorderSizePixel = 0
    accent.Parent = btn
    Instance.new("UICorner", accent).CornerRadius = UDim.new(1, 0)

    btn.MouseEnter:Connect(function()
        if btn.BackgroundColor3 ~= TAB_ACTIVE_BG then
            TweenService:Create(btn, TWEEN_FAST, {
                BackgroundColor3 = Color3.fromRGB(28, 10, 30),
                TextColor3 = Color3.fromRGB(230, 180, 200)
            }):Play()
        end
    end)
    btn.MouseLeave:Connect(function()
        if btn.BackgroundColor3 ~= TAB_ACTIVE_BG then
            TweenService:Create(btn, TWEEN_FAST, {
                BackgroundColor3 = TAB_INACTIVE_BG,
                TextColor3 = TAB_INACTIVE_TXT
            }):Play()
        end
    end)

    return btn
end

local TabPlantBtn = createTabPill("🌱  PLANT")
local TabCleanBtn = createTabPill("🧹  CLEAN")
local TabTenantBtn = createTabPill("🏠  SEWA")
local TabAfkBtn   = createTabPill("🛡️  AFK")
local TabTernakBtn = createTabPill("🐑  TERNAK")

-- ========================================================
-- CONTENT CONTAINER (RIGHT SIDE)
-- ========================================================
local ContentFrame = Instance.new("Frame")
ContentFrame.Name = "ContentFrame"
ContentFrame.Size = UDim2.new(1, -(SIDEBAR_WIDTH + 20), 1, -(MINI_HEIGHT + 34))
ContentFrame.Position = UDim2.new(0, SIDEBAR_WIDTH + 14, 0, MINI_HEIGHT + 8)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

local function createModernCard(parent, height, posY)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, height)
    card.Position = UDim2.new(0, 0, 0, posY)
    card.BackgroundColor3 = Color3.fromRGB(24, 10, 30)
    card.BorderSizePixel = 0
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
    local stroke = Instance.new("UIStroke", card)
    stroke.Color = Color3.fromRGB(120, 20, 40)
    stroke.Thickness = 1
    stroke.Transparency = 0.15

    local cardGrad = Instance.new("UIGradient", card)
    cardGrad.Rotation = 90
    cardGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 125, 160))
    })
    return card
end

-- ========================================================
-- TAB 1: AUTO PLANT PAGE
-- ========================================================
local PlantPage = Instance.new("Frame")
PlantPage.Name = "PlantPage"
PlantPage.Size = UDim2.new(1, 0, 1, 0)
PlantPage.BackgroundTransparency = 1
PlantPage.Visible = true
PlantPage.Parent = ContentFrame

-- Card 1: Target Bibit & Live Status
local PlantStatusCard = createModernCard(PlantPage, 48, 0)

local PlantCardIcon = Instance.new("TextLabel")
PlantCardIcon.Size = UDim2.new(0, 24, 0, 24)
PlantCardIcon.Position = UDim2.new(0, 12, 0.5, -12)
PlantCardIcon.BackgroundTransparency = 1
PlantCardIcon.Font = Enum.Font.GothamBold
PlantCardIcon.Text = "🌶️"
PlantCardIcon.TextSize = 16
PlantCardIcon.Parent = PlantStatusCard

local PlantTargetLabel = Instance.new("TextLabel")
PlantTargetLabel.Size = UDim2.new(1, -120, 0, 16)
PlantTargetLabel.Position = UDim2.new(0, 42, 0, 8)
PlantTargetLabel.BackgroundTransparency = 1
PlantTargetLabel.Font = Enum.Font.GothamBold
PlantTargetLabel.Text = "Tanaman: " .. PlantConfig.CROP_NAME
PlantTargetLabel.TextColor3 = Color3.fromRGB(240, 240, 250)
PlantTargetLabel.TextSize = 11
PlantTargetLabel.TextXAlignment = Enum.TextXAlignment.Left
PlantTargetLabel.Parent = PlantStatusCard

local PlantSubStatus = Instance.new("TextLabel")
PlantSubStatus.Size = UDim2.new(1, -120, 0, 14)
PlantSubStatus.Position = UDim2.new(0, 42, 0, 25)
PlantSubStatus.BackgroundTransparency = 1
PlantSubStatus.Font = Enum.Font.Gotham
PlantSubStatus.Text = "Status: Siap Beroperasi"
PlantSubStatus.TextColor3 = Color3.fromRGB(140, 145, 165)
PlantSubStatus.TextSize = 10
PlantSubStatus.TextXAlignment = Enum.TextXAlignment.Left
PlantSubStatus.Parent = PlantStatusCard

local PlantStatusBadge = Instance.new("Frame")
PlantStatusBadge.Size = UDim2.new(0, 68, 0, 22)
PlantStatusBadge.Position = UDim2.new(1, -78, 0.5, -11)
PlantStatusBadge.BackgroundColor3 = Color3.fromRGB(30, 33, 46)
PlantStatusBadge.BorderSizePixel = 0
PlantStatusBadge.Parent = PlantStatusCard
Instance.new("UICorner", PlantStatusBadge).CornerRadius = UDim.new(0, 6)

local PlantBadgeText = Instance.new("TextLabel")
PlantBadgeText.Size = UDim2.new(1, 0, 1, 0)
PlantBadgeText.BackgroundTransparency = 1
PlantBadgeText.Font = Enum.Font.GothamBold
PlantBadgeText.Text = "● IDLE"
PlantBadgeText.TextColor3 = Color3.fromRGB(160, 165, 185)
PlantBadgeText.TextSize = 9
PlantBadgeText.Parent = PlantStatusBadge

-- Card 2: Lahan Selector (Interactive Stepper)
local LahanCard = createModernCard(PlantPage, 84, 54)

local LahanCardTitle = Instance.new("TextLabel")
LahanCardTitle.Size = UDim2.new(1, -24, 0, 16)
LahanCardTitle.Position = UDim2.new(0, 12, 0, 8)
LahanCardTitle.BackgroundTransparency = 1
LahanCardTitle.Font = Enum.Font.GothamBold
LahanCardTitle.Text = "LOKASI LAHAN AKTIF"
LahanCardTitle.TextColor3 = Color3.fromRGB(99, 102, 241)
LahanCardTitle.TextSize = 9
LahanCardTitle.TextXAlignment = Enum.TextXAlignment.Left
LahanCardTitle.Parent = LahanCard

local LahanStepperBox = Instance.new("Frame")
LahanStepperBox.Size = UDim2.new(1, -24, 0, 34)
LahanStepperBox.Position = UDim2.new(0, 12, 0, 26)
LahanStepperBox.BackgroundColor3 = Color3.fromRGB(15, 16, 24)
LahanStepperBox.BorderSizePixel = 0
LahanStepperBox.Parent = LahanCard
Instance.new("UICorner", LahanStepperBox).CornerRadius = UDim.new(0, 6)
local stpStroke = Instance.new("UIStroke", LahanStepperBox)
stpStroke.Color = Color3.fromRGB(42, 46, 66)
stpStroke.Thickness = 1

local PrevLahanBtn = Instance.new("TextButton")
PrevLahanBtn.Size = UDim2.new(0, 32, 1, 0)
PrevLahanBtn.Position = UDim2.new(0, 0, 0, 0)
PrevLahanBtn.BackgroundTransparency = 1
PrevLahanBtn.Font = Enum.Font.GothamBold
PrevLahanBtn.Text = "◀"
PrevLahanBtn.TextColor3 = Color3.fromRGB(180, 185, 210)
PrevLahanBtn.TextSize = 11
PrevLahanBtn.AutoButtonColor = false
PrevLahanBtn.Parent = LahanStepperBox

local NextLahanBtn = Instance.new("TextButton")
NextLahanBtn.Size = UDim2.new(0, 32, 1, 0)
NextLahanBtn.Position = UDim2.new(1, -32, 0, 0)
NextLahanBtn.BackgroundTransparency = 1
NextLahanBtn.Font = Enum.Font.GothamBold
NextLahanBtn.Text = "▶"
NextLahanBtn.TextColor3 = Color3.fromRGB(180, 185, 210)
NextLahanBtn.TextSize = 11
NextLahanBtn.AutoButtonColor = false
NextLahanBtn.Parent = LahanStepperBox

local LahanDisplayBtn = Instance.new("TextButton")
LahanDisplayBtn.Size = UDim2.new(1, -64, 1, 0)
LahanDisplayBtn.Position = UDim2.new(0, 32, 0, 0)
LahanDisplayBtn.BackgroundTransparency = 1
LahanDisplayBtn.Font = Enum.Font.GothamBold
LahanDisplayBtn.Text = "📍 " .. LAHAN_CATEGORIES[currentLahanIndex] .. " (" .. #getActivePlots() .. " Plots)"
LahanDisplayBtn.TextColor3 = Color3.fromRGB(245, 245, 255)
LahanDisplayBtn.TextSize = 10
LahanDisplayBtn.AutoButtonColor = false
LahanDisplayBtn.Parent = LahanStepperBox

local LahanSubInfo = Instance.new("TextLabel")
LahanSubInfo.Size = UDim2.new(1, -24, 0, 14)
LahanSubInfo.Position = UDim2.new(0, 12, 0, 64)
LahanSubInfo.BackgroundTransparency = 1
LahanSubInfo.Font = Enum.Font.Gotham
LahanSubInfo.Text = "Tekan panah atau klik teks untuk mengganti lahan"
LahanSubInfo.TextColor3 = Color3.fromRGB(120, 125, 145)
LahanSubInfo.TextSize = 9
LahanSubInfo.TextXAlignment = Enum.TextXAlignment.Left
LahanSubInfo.Parent = LahanCard

-- Card 3: Setting Delay Auto Nanam & Delay TP (Auto Farm)
local PlantDelayCard = createModernCard(PlantPage, 64, 144)

-- Kolom Kiri: Delay Auto Nanam
local DelayPlantTitle = Instance.new("TextLabel")
DelayPlantTitle.Size = UDim2.new(0.5, -16, 0, 14)
DelayPlantTitle.Position = UDim2.new(0, 10, 0, 6)
DelayPlantTitle.BackgroundTransparency = 1
DelayPlantTitle.Font = Enum.Font.GothamBold
DelayPlantTitle.Text = "⏱️ DELAY NANAM (DTK):"
DelayPlantTitle.TextColor3 = Color3.fromRGB(99, 102, 241)
DelayPlantTitle.TextSize = 8.5
DelayPlantTitle.TextXAlignment = Enum.TextXAlignment.Left
DelayPlantTitle.Parent = PlantDelayCard

local PlantDelayBox = Instance.new("Frame")
PlantDelayBox.Size = UDim2.new(0.5, -16, 0, 28)
PlantDelayBox.Position = UDim2.new(0, 10, 0, 24)
PlantDelayBox.BackgroundColor3 = Color3.fromRGB(15, 16, 24)
PlantDelayBox.BorderSizePixel = 0
PlantDelayBox.Parent = PlantDelayCard
Instance.new("UICorner", PlantDelayBox).CornerRadius = UDim.new(0, 6)
local pdbStroke = Instance.new("UIStroke", PlantDelayBox)
pdbStroke.Color = Color3.fromRGB(42, 46, 66)
pdbStroke.Thickness = 1

local MinusPlantBtn = Instance.new("TextButton")
MinusPlantBtn.Size = UDim2.new(0, 26, 1, 0)
MinusPlantBtn.Position = UDim2.new(0, 0, 0, 0)
MinusPlantBtn.BackgroundColor3 = Color3.fromRGB(30, 33, 48)
MinusPlantBtn.BorderSizePixel = 0
MinusPlantBtn.Font = Enum.Font.GothamBold
MinusPlantBtn.Text = "−"
MinusPlantBtn.TextColor3 = Color3.fromRGB(200, 205, 230)
MinusPlantBtn.TextSize = 13
MinusPlantBtn.AutoButtonColor = false
MinusPlantBtn.Parent = PlantDelayBox
Instance.new("UICorner", MinusPlantBtn).CornerRadius = UDim.new(0, 5)

local PlusPlantBtn = Instance.new("TextButton")
PlusPlantBtn.Size = UDim2.new(0, 26, 1, 0)
PlusPlantBtn.Position = UDim2.new(1, -26, 0, 0)
PlusPlantBtn.BackgroundColor3 = Color3.fromRGB(30, 33, 48)
PlusPlantBtn.BorderSizePixel = 0
PlusPlantBtn.Font = Enum.Font.GothamBold
PlusPlantBtn.Text = "+"
PlusPlantBtn.TextColor3 = Color3.fromRGB(200, 205, 230)
PlusPlantBtn.TextSize = 13
PlusPlantBtn.AutoButtonColor = false
PlusPlantBtn.Parent = PlantDelayBox
Instance.new("UICorner", PlusPlantBtn).CornerRadius = UDim.new(0, 5)

local PlantDelayInput = Instance.new("TextBox")
PlantDelayInput.Name = "PlantDelayInput"
PlantDelayInput.Size = UDim2.new(1, -56, 1, 0)
PlantDelayInput.Position = UDim2.new(0, 28, 0, 0)
PlantDelayInput.BackgroundTransparency = 1
PlantDelayInput.Font = Enum.Font.GothamBold
PlantDelayInput.Text = string.format("%.2f", PlantConfig.INTER_ACTION_DELAY)
PlantDelayInput.TextColor3 = Color3.fromRGB(245, 245, 255)
PlantDelayInput.PlaceholderText = "0.15"
PlantDelayInput.PlaceholderColor3 = Color3.fromRGB(100, 105, 125)
PlantDelayInput.TextSize = 10
PlantDelayInput.ClearTextOnFocus = false
PlantDelayInput.Parent = PlantDelayBox

-- Kolom Kanan: Delay TP ke Plot
local DelayTpTitle = Instance.new("TextLabel")
DelayTpTitle.Size = UDim2.new(0.5, -16, 0, 14)
DelayTpTitle.Position = UDim2.new(0.5, 6, 0, 6)
DelayTpTitle.BackgroundTransparency = 1
DelayTpTitle.Font = Enum.Font.GothamBold
DelayTpTitle.Text = "🚀 DELAY TP PLOT (DTK):"
DelayTpTitle.TextColor3 = Color3.fromRGB(99, 102, 241)
DelayTpTitle.TextSize = 8.5
DelayTpTitle.TextXAlignment = Enum.TextXAlignment.Left
DelayTpTitle.Parent = PlantDelayCard

local PlantTpDelayBox = Instance.new("Frame")
PlantTpDelayBox.Size = UDim2.new(0.5, -16, 0, 28)
PlantTpDelayBox.Position = UDim2.new(0.5, 6, 0, 24)
PlantTpDelayBox.BackgroundColor3 = Color3.fromRGB(15, 16, 24)
PlantTpDelayBox.BorderSizePixel = 0
PlantTpDelayBox.Parent = PlantDelayCard
Instance.new("UICorner", PlantTpDelayBox).CornerRadius = UDim.new(0, 6)
local ptpbStroke = Instance.new("UIStroke", PlantTpDelayBox)
ptpbStroke.Color = Color3.fromRGB(42, 46, 66)
ptpbStroke.Thickness = 1

local MinusTpBtn = Instance.new("TextButton")
MinusTpBtn.Size = UDim2.new(0, 26, 1, 0)
MinusTpBtn.Position = UDim2.new(0, 0, 0, 0)
MinusTpBtn.BackgroundColor3 = Color3.fromRGB(30, 33, 48)
MinusTpBtn.BorderSizePixel = 0
MinusTpBtn.Font = Enum.Font.GothamBold
MinusTpBtn.Text = "−"
MinusTpBtn.TextColor3 = Color3.fromRGB(200, 205, 230)
MinusTpBtn.TextSize = 13
MinusTpBtn.AutoButtonColor = false
MinusTpBtn.Parent = PlantTpDelayBox
Instance.new("UICorner", MinusTpBtn).CornerRadius = UDim.new(0, 5)

local PlusTpBtn = Instance.new("TextButton")
PlusTpBtn.Size = UDim2.new(0, 26, 1, 0)
PlusTpBtn.Position = UDim2.new(1, -26, 0, 0)
PlusTpBtn.BackgroundColor3 = Color3.fromRGB(30, 33, 48)
PlusTpBtn.BorderSizePixel = 0
PlusTpBtn.Font = Enum.Font.GothamBold
PlusTpBtn.Text = "+"
PlusTpBtn.TextColor3 = Color3.fromRGB(200, 205, 230)
PlusTpBtn.TextSize = 13
PlusTpBtn.AutoButtonColor = false
PlusTpBtn.Parent = PlantTpDelayBox
Instance.new("UICorner", PlusTpBtn).CornerRadius = UDim.new(0, 5)

local PlantTpDelayInput = Instance.new("TextBox")
PlantTpDelayInput.Name = "PlantTpDelayInput"
PlantTpDelayInput.Size = UDim2.new(1, -56, 1, 0)
PlantTpDelayInput.Position = UDim2.new(0, 28, 0, 0)
PlantTpDelayInput.BackgroundTransparency = 1
PlantTpDelayInput.Font = Enum.Font.GothamBold
PlantTpDelayInput.Text = string.format("%.2f", PlantConfig.TP_SETTLE_DELAY)
PlantTpDelayInput.TextColor3 = Color3.fromRGB(245, 245, 255)
PlantTpDelayInput.PlaceholderText = "0.05"
PlantTpDelayInput.PlaceholderColor3 = Color3.fromRGB(100, 105, 125)
PlantTpDelayInput.TextSize = 10
PlantTpDelayInput.ClearTextOnFocus = false
PlantTpDelayInput.Parent = PlantTpDelayBox

-- Card 4: Toggle Auto TP (Plant)
local PlantTpCard = createModernCard(PlantPage, 40, 214)

local PlantTpLabel = Instance.new("TextLabel")
PlantTpLabel.Size = UDim2.new(1, -90, 1, 0)
PlantTpLabel.Position = UDim2.new(0, 12, 0, 0)
PlantTpLabel.BackgroundTransparency = 1
PlantTpLabel.Font = Enum.Font.GothamBold
PlantTpLabel.Text = "🚀 Auto TP ke Plot"
PlantTpLabel.TextColor3 = Color3.fromRGB(230, 230, 245)
PlantTpLabel.TextSize = 10
PlantTpLabel.TextXAlignment = Enum.TextXAlignment.Left
PlantTpLabel.Parent = PlantTpCard

local TpPlantBtn = Instance.new("TextButton")
TpPlantBtn.Name = "TpPlantBtn"
TpPlantBtn.Size = UDim2.new(0, 60, 0, 24)
TpPlantBtn.Position = UDim2.new(1, -72, 0.5, -12)
TpPlantBtn.BackgroundColor3 = PlantConfig.USE_TELEPORT and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(45, 48, 65)
TpPlantBtn.BorderSizePixel = 0
TpPlantBtn.Font = Enum.Font.GothamBold
TpPlantBtn.Text = PlantConfig.USE_TELEPORT and "ON" or "OFF"
TpPlantBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TpPlantBtn.TextSize = 10
TpPlantBtn.AutoButtonColor = false
TpPlantBtn.Parent = PlantTpCard
Instance.new("UICorner", TpPlantBtn).CornerRadius = UDim.new(0, 6)

-- Toggle Auto Plant Hero Button [JJK]
local TogglePlantBtn = Instance.new("TextButton")
TogglePlantBtn.Name = "TogglePlantBtn"
TogglePlantBtn.Size = UDim2.new(1, 0, 0, 42)
TogglePlantBtn.Position = UDim2.new(0, 0, 1, -44)
TogglePlantBtn.BackgroundColor3 = Color3.fromRGB(180, 15, 35)
TogglePlantBtn.BorderSizePixel = 0
TogglePlantBtn.Font = Enum.Font.GothamBold
TogglePlantBtn.Text = "⚔  START AUTO PLANT"
TogglePlantBtn.TextColor3 = Color3.fromRGB(255, 230, 235)
TogglePlantBtn.TextSize = 11
TogglePlantBtn.AutoButtonColor = false
TogglePlantBtn.Parent = PlantPage
Instance.new("UICorner", TogglePlantBtn).CornerRadius = UDim.new(0, 10)

local PlantBtnGrad = Instance.new("UIGradient", TogglePlantBtn)
PlantBtnGrad.Rotation = 45
PlantBtnGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(220, 20, 50)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 10, 30))
})

-- ========================================================
-- TAB 2: AUTO CLEAN PAGE
-- ========================================================
local CleanPage = Instance.new("Frame")
CleanPage.Name = "CleanPage"
CleanPage.Size = UDim2.new(1, 0, 1, 0)
CleanPage.BackgroundTransparency = 1
CleanPage.Visible = false
CleanPage.Parent = ContentFrame

-- Card 1: Clean Status & Room
local CleanStatusCard = createModernCard(CleanPage, 48, 0)

local CleanCardIcon = Instance.new("TextLabel")
CleanCardIcon.Size = UDim2.new(0, 24, 0, 24)
CleanCardIcon.Position = UDim2.new(0, 12, 0.5, -12)
CleanCardIcon.BackgroundTransparency = 1
CleanCardIcon.Font = Enum.Font.GothamBold
CleanCardIcon.Text = "🧹"
CleanCardIcon.TextSize = 16
CleanCardIcon.Parent = CleanStatusCard

local CleanOwnerLabel = Instance.new("TextLabel")
CleanOwnerLabel.Size = UDim2.new(1, -120, 0, 16)
CleanOwnerLabel.Position = UDim2.new(0, 42, 0, 8)
CleanOwnerLabel.BackgroundTransparency = 1
CleanOwnerLabel.Font = Enum.Font.GothamBold
CleanOwnerLabel.Text = string.format("Owner: %s | Room: %s", CleanState.KosanOwner, CleanState.RoomNumber)
CleanOwnerLabel.TextColor3 = Color3.fromRGB(240, 240, 250)
CleanOwnerLabel.TextSize = 11
CleanOwnerLabel.TextXAlignment = Enum.TextXAlignment.Left
CleanOwnerLabel.Parent = CleanStatusCard

local CleanSubStatus = Instance.new("TextLabel")
CleanSubStatus.Size = UDim2.new(1, -120, 0, 14)
CleanSubStatus.Position = UDim2.new(0, 42, 0, 25)
CleanSubStatus.BackgroundTransparency = 1
CleanSubStatus.Font = Enum.Font.Gotham
CleanSubStatus.Text = "Target: Objek Kotoran (Plastic)"
CleanSubStatus.TextColor3 = Color3.fromRGB(140, 145, 165)
CleanSubStatus.TextSize = 10
CleanSubStatus.TextXAlignment = Enum.TextXAlignment.Left
CleanSubStatus.Parent = CleanStatusCard

local CleanStatusBadge = Instance.new("Frame")
CleanStatusBadge.Size = UDim2.new(0, 68, 0, 22)
CleanStatusBadge.Position = UDim2.new(1, -78, 0.5, -11)
CleanStatusBadge.BackgroundColor3 = Color3.fromRGB(30, 33, 46)
CleanStatusBadge.BorderSizePixel = 0
CleanStatusBadge.Parent = CleanStatusCard
Instance.new("UICorner", CleanStatusBadge).CornerRadius = UDim.new(0, 6)

local CleanBadgeText = Instance.new("TextLabel")
CleanBadgeText.Size = UDim2.new(1, 0, 1, 0)
CleanBadgeText.BackgroundTransparency = 1
CleanBadgeText.Font = Enum.Font.GothamBold
CleanBadgeText.Text = "● IDLE"
CleanBadgeText.TextColor3 = Color3.fromRGB(160, 165, 185)
CleanBadgeText.TextSize = 9
CleanBadgeText.Parent = CleanStatusBadge

-- Card 2: Toggle Jarak Jauh (Auto TP Kotoran)
local CleanTpCard = createModernCard(CleanPage, 40, 54)

local CleanTpLabel = Instance.new("TextLabel")
CleanTpLabel.Size = UDim2.new(1, -90, 1, 0)
CleanTpLabel.Position = UDim2.new(0, 12, 0, 0)
CleanTpLabel.BackgroundTransparency = 1
CleanTpLabel.Font = Enum.Font.GothamBold
CleanTpLabel.Text = "🚀 Mode Jarak Jauh (Auto TP)"
CleanTpLabel.TextColor3 = Color3.fromRGB(230, 230, 245)
CleanTpLabel.TextSize = 10
CleanTpLabel.TextXAlignment = Enum.TextXAlignment.Left
CleanTpLabel.Parent = CleanTpCard

local TpCleanBtn = Instance.new("TextButton")
TpCleanBtn.Name = "TpCleanBtn"
TpCleanBtn.Size = UDim2.new(0, 60, 0, 24)
TpCleanBtn.Position = UDim2.new(1, -72, 0.5, -12)
TpCleanBtn.BackgroundColor3 = CleanState.USE_TELEPORT and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(45, 48, 65)
TpCleanBtn.BorderSizePixel = 0
TpCleanBtn.Font = Enum.Font.GothamBold
TpCleanBtn.Text = CleanState.USE_TELEPORT and "ON" or "OFF"
TpCleanBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TpCleanBtn.TextSize = 10
TpCleanBtn.AutoButtonColor = false
TpCleanBtn.Parent = CleanTpCard
Instance.new("UICorner", TpCleanBtn).CornerRadius = UDim.new(0, 6)

-- Card 3: Modern Inputs Container
local InputsCard = createModernCard(CleanPage, 126, 100)

local function createCyberInput(name, placeholder, defaultValue, labelText, posY)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -24, 0, 12)
    lbl.Position = UDim2.new(0, 12, 0, posY)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold
    lbl.Text = labelText
    lbl.TextColor3 = Color3.fromRGB(99, 102, 241)
    lbl.TextSize = 8
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = InputsCard

    local box = Instance.new("TextBox")
    box.Name = name
    box.Size = UDim2.new(1, -24, 0, 24)
    box.Position = UDim2.new(0, 12, 0, posY + 14)
    box.BackgroundColor3 = Color3.fromRGB(15, 16, 24)
    box.BorderSizePixel = 0
    box.TextColor3 = Color3.fromRGB(240, 240, 250)
    box.Text = tostring(defaultValue)
    box.PlaceholderText = placeholder
    box.PlaceholderColor3 = Color3.fromRGB(100, 105, 125)
    box.Font = Enum.Font.Gotham
    box.TextSize = 10
    box.ClearTextOnFocus = false
    box.Parent = InputsCard
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)
    local bStroke = Instance.new("UIStroke", box)
    bStroke.Color = Color3.fromRGB(42, 46, 66)
    bStroke.Thickness = 1

    box.Focused:Connect(function()
        TweenService:Create(bStroke, TWEEN_FAST, { Color = Color3.fromRGB(99, 102, 241) }):Play()
    end)
    box.FocusLost:Connect(function()
        TweenService:Create(bStroke, TWEEN_FAST, { Color = Color3.fromRGB(42, 46, 66) }):Play()
    end)

    return box
end

local IdInput     = createCyberInput("IdInput", "Contoh: UserID_RoomID", CleanState.CurrentKosanID, "ID KOSAN (USERID_ROOMID):", 6)
local RadiusInput = createCyberInput("RadiusInput", "Jarak deteksi studs", CleanState.Radius, "RADIUS DETEKSI (STUDS):", 46)
local LoopInput   = createCyberInput("LoopInput", "Delay loop detik", CleanState.LoopInterval, "LOOP INTERVAL (DETIK):", 86)

-- Sisakan ruang di kotak ID Kosan untuk tombol Deteksi Otomatis di sisi kanan
IdInput.Size = UDim2.new(1, -108, 0, 24)

local DetectKosanBtn = Instance.new("TextButton")
DetectKosanBtn.Name = "DetectKosanBtn"
DetectKosanBtn.Size = UDim2.new(0, 80, 0, 24)
DetectKosanBtn.Position = UDim2.new(1, -92, 0, 20)
DetectKosanBtn.BackgroundColor3 = Color3.fromRGB(99, 102, 241)
DetectKosanBtn.BorderSizePixel = 0
DetectKosanBtn.Font = Enum.Font.GothamBold
DetectKosanBtn.Text = "🔍 Deteksi"
DetectKosanBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
DetectKosanBtn.TextSize = 9
DetectKosanBtn.AutoButtonColor = false
DetectKosanBtn.Parent = InputsCard
Instance.new("UICorner", DetectKosanBtn).CornerRadius = UDim.new(0, 5)

-- Card: Sampah Otomatis (Ambil + Buang) setelah rumah bersih
do
    local trashCard = createModernCard(CleanPage, 36, 232)

    local trashLabel = Instance.new("TextLabel")
    trashLabel.Size = UDim2.new(1, -90, 1, 0)
    trashLabel.Position = UDim2.new(0, 12, 0, 0)
    trashLabel.BackgroundTransparency = 1
    trashLabel.Font = Enum.Font.GothamBold
    trashLabel.Text = "🗑️ Sampah: Tunggu > Ambil > Buang"
    trashLabel.TextColor3 = Color3.fromRGB(230, 230, 245)
    trashLabel.TextSize = 10
    trashLabel.TextXAlignment = Enum.TextXAlignment.Left
    trashLabel.Parent = trashCard

    local trashBtn = Instance.new("TextButton")
    trashBtn.Name = "TrashToggleBtn"
    trashBtn.Size = UDim2.new(0, 60, 0, 22)
    trashBtn.Position = UDim2.new(1, -72, 0.5, -11)
    trashBtn.BackgroundColor3 = TrashState.Enabled and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(45, 48, 65)
    trashBtn.BorderSizePixel = 0
    trashBtn.Font = Enum.Font.GothamBold
    trashBtn.Text = TrashState.Enabled and "ON" or "OFF"
    trashBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    trashBtn.TextSize = 10
    trashBtn.AutoButtonColor = false
    trashBtn.Parent = trashCard
    Instance.new("UICorner", trashBtn).CornerRadius = UDim.new(0, 6)

    local PHASE_LABELS = {
        BERSIH = "BERSIHKAN",
        TUNGGU = "TUNGGU SAMPAH",
        AMBIL  = "AMBIL SAMPAH",
        BUANG  = "BUANG SAMPAH"
    }

    onTrashUpdate = function()
        if not isCleanRunning then
            CleanSubStatus.Text = "Target: Objek Kotoran (Plastic)"
            return
        end
        if not TrashState.Enabled then
            CleanSubStatus.Text = "Fase: BERSIHKAN (sampah OFF)"
            return
        end
        local label = PHASE_LABELS[TrashState.Phase] or TrashState.Phase
        if TrashState.Phase == "BERSIH" and TrashState.CleanPercent then
            label = string.format("%s %d%%", label, math.floor(TrashState.CleanPercent))
        end
        CleanSubStatus.Text = string.format("Fase: %s | Bawa: %d/%d", label, getCarriedTrash(), TrashConfig.MaxCarry)
    end

    table.insert(Connections, trashBtn.Activated:Connect(function()
        TrashState.Enabled = not TrashState.Enabled
        local col = TrashState.Enabled and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(45, 48, 65)
        TweenService:Create(trashBtn, TWEEN_FAST, { BackgroundColor3 = col }):Play()
        trashBtn.Text = TrashState.Enabled and "ON" or "OFF"
        onTrashUpdate()
    end))
end

-- Toggle Auto Clean Hero Button
local ToggleCleanBtn = Instance.new("TextButton")
ToggleCleanBtn.Name = "ToggleCleanBtn"
ToggleCleanBtn.Size = UDim2.new(1, 0, 0, 42)
ToggleCleanBtn.Position = UDim2.new(0, 0, 1, -44)
ToggleCleanBtn.BackgroundColor3 = Color3.fromRGB(180, 15, 35)
ToggleCleanBtn.BorderSizePixel = 0
ToggleCleanBtn.Font = Enum.Font.GothamBold
ToggleCleanBtn.Text = "⚔  START AUTO CLEAN"
ToggleCleanBtn.TextColor3 = Color3.fromRGB(255, 230, 235)
ToggleCleanBtn.TextSize = 11
ToggleCleanBtn.AutoButtonColor = false
ToggleCleanBtn.Parent = CleanPage
Instance.new("UICorner", ToggleCleanBtn).CornerRadius = UDim.new(0, 10)

local CleanBtnGrad = Instance.new("UIGradient", ToggleCleanBtn)
CleanBtnGrad.Rotation = 45
CleanBtnGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(220, 20, 50)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 10, 30))
})

-- ========================================================
-- TAB 3: ANTI-AFK PAGE (TERPISAH)
-- ========================================================
local AfkPage = Instance.new("Frame")
AfkPage.Name = "AfkPage"
AfkPage.Size = UDim2.new(1, 0, 1, 0)
AfkPage.BackgroundTransparency = 1
AfkPage.Visible = false
AfkPage.Parent = ContentFrame

-- Card 1: Status Anti-AFK
local AfkStatusCard = createModernCard(AfkPage, 48, 0)

local AfkCardIcon = Instance.new("TextLabel")
AfkCardIcon.Size = UDim2.new(0, 24, 0, 24)
AfkCardIcon.Position = UDim2.new(0, 12, 0.5, -12)
AfkCardIcon.BackgroundTransparency = 1
AfkCardIcon.Font = Enum.Font.GothamBold
AfkCardIcon.Text = "🛡️"
AfkCardIcon.TextSize = 16
AfkCardIcon.Parent = AfkStatusCard

local AfkTitleLabel = Instance.new("TextLabel")
AfkTitleLabel.Size = UDim2.new(1, -120, 0, 16)
AfkTitleLabel.Position = UDim2.new(0, 42, 0, 8)
AfkTitleLabel.BackgroundTransparency = 1
AfkTitleLabel.Font = Enum.Font.GothamBold
AfkTitleLabel.Text = "Anti-AFK"
AfkTitleLabel.TextColor3 = Color3.fromRGB(240, 240, 250)
AfkTitleLabel.TextSize = 11
AfkTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
AfkTitleLabel.Parent = AfkStatusCard

local AfkSubStatus = Instance.new("TextLabel")
AfkSubStatus.Size = UDim2.new(1, -120, 0, 14)
AfkSubStatus.Position = UDim2.new(0, 42, 0, 25)
AfkSubStatus.BackgroundTransparency = 1
AfkSubStatus.Font = Enum.Font.Gotham
AfkSubStatus.Text = "Cegah kick idle 20 menit"
AfkSubStatus.TextColor3 = Color3.fromRGB(140, 145, 165)
AfkSubStatus.TextSize = 10
AfkSubStatus.TextXAlignment = Enum.TextXAlignment.Left
AfkSubStatus.Parent = AfkStatusCard

local AfkStatusBadge = Instance.new("Frame")
AfkStatusBadge.Size = UDim2.new(0, 68, 0, 22)
AfkStatusBadge.Position = UDim2.new(1, -78, 0.5, -11)
AfkStatusBadge.BackgroundColor3 = Color3.fromRGB(30, 33, 46)
AfkStatusBadge.BorderSizePixel = 0
AfkStatusBadge.Parent = AfkStatusCard
Instance.new("UICorner", AfkStatusBadge).CornerRadius = UDim.new(0, 6)

local AfkBadgeText = Instance.new("TextLabel")
AfkBadgeText.Size = UDim2.new(1, 0, 1, 0)
AfkBadgeText.BackgroundTransparency = 1
AfkBadgeText.Font = Enum.Font.GothamBold
AfkBadgeText.Text = "● OFF"
AfkBadgeText.TextColor3 = Color3.fromRGB(160, 165, 185)
AfkBadgeText.TextSize = 9
AfkBadgeText.Parent = AfkStatusBadge

-- Card 2: Info
local AfkInfoCard = createModernCard(AfkPage, 48, 54)

local AfkInfoLabel = Instance.new("TextLabel")
AfkInfoLabel.Size = UDim2.new(1, -24, 1, 0)
AfkInfoLabel.Position = UDim2.new(0, 12, 0, 0)
AfkInfoLabel.BackgroundTransparency = 1
AfkInfoLabel.Font = Enum.Font.GothamMedium
AfkInfoLabel.Text = "Berjalan terpisah dari Auto Plant & Auto Clean. Bisa dinyalakan sendiri."
AfkInfoLabel.TextColor3 = Color3.fromRGB(150, 155, 175)
AfkInfoLabel.TextSize = 9
AfkInfoLabel.TextWrapped = true
AfkInfoLabel.TextXAlignment = Enum.TextXAlignment.Center
AfkInfoLabel.Parent = AfkInfoCard

-- Toggle Anti-AFK Hero Button
local ToggleAfkBtn = Instance.new("TextButton")
ToggleAfkBtn.Name = "ToggleAfkBtn"
ToggleAfkBtn.Size = UDim2.new(1, 0, 0, 42)
ToggleAfkBtn.Position = UDim2.new(0, 0, 1, -44)
ToggleAfkBtn.BackgroundColor3 = Color3.fromRGB(180, 15, 35)
ToggleAfkBtn.BorderSizePixel = 0
ToggleAfkBtn.Font = Enum.Font.GothamBold
ToggleAfkBtn.Text = "⚔  START ANTI AFK"
ToggleAfkBtn.TextColor3 = Color3.fromRGB(255, 230, 235)
ToggleAfkBtn.TextSize = 11
ToggleAfkBtn.AutoButtonColor = false
ToggleAfkBtn.Parent = AfkPage
Instance.new("UICorner", ToggleAfkBtn).CornerRadius = UDim.new(0, 10)

local AfkBtnGrad = Instance.new("UIGradient", ToggleAfkBtn)
AfkBtnGrad.Rotation = 45
AfkBtnGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(244, 63, 94)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(225, 29, 72))
})

-- Helper tombol START/STOP besar (dipakai tab Penyewa)
local function createHeroToggle(parent, name, text, posY)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Size = UDim2.new(1, 0, 0, 42)
    btn.Position = UDim2.new(0, 0, 1, posY)
    btn.BackgroundColor3 = Color3.fromRGB(225, 29, 72)
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamBold
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 11
    btn.AutoButtonColor = false
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

    local grad = Instance.new("UIGradient", btn)
    grad.Rotation = 45
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(244, 63, 94)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(225, 29, 72))
    })

    -- Efek neon: garis tepi menyala saat hover, mengecil sedikit saat ditekan
    local glow = Instance.new("UIStroke", btn)
    glow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    glow.Color = Color3.fromRGB(255, 190, 200)
    glow.Thickness = 1.5
    glow.Transparency = 0.6
    local pressScale = Instance.new("UIScale", btn)

    btn.MouseEnter:Connect(function()
        TweenService:Create(glow, TWEEN_FAST, { Transparency = 0, Thickness = 2.4 }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(glow, TWEEN_FAST, { Transparency = 0.6, Thickness = 1.5 }):Play()
        TweenService:Create(pressScale, TWEEN_FAST, { Scale = 1 }):Play()
    end)
    btn.MouseButton1Down:Connect(function()
        TweenService:Create(pressScale, TWEEN_FAST, { Scale = 0.965 }):Play()
    end)
    btn.MouseButton1Up:Connect(function()
        TweenService:Create(pressScale, TWEEN_FAST, { Scale = 1 }):Play()
    end)
    return btn, grad
end


-- ========================================================
-- TAB: AUTO ACC PENYEWA (TOMBOL TERPISAH)
-- ========================================================
local TenantPage = Instance.new("Frame")
TenantPage.Name = "TenantPage"
TenantPage.Size = UDim2.new(1, 0, 1, 0)
TenantPage.BackgroundTransparency = 1
TenantPage.Visible = false
TenantPage.Parent = ContentFrame

do
    local statusCard = createModernCard(TenantPage, 48, 0)

    local icon = Instance.new("TextLabel")
    icon.Size = UDim2.new(0, 24, 0, 24)
    icon.Position = UDim2.new(0, 12, 0.5, -12)
    icon.BackgroundTransparency = 1
    icon.Font = Enum.Font.GothamBold
    icon.Text = "🏠"
    icon.TextSize = 16
    icon.Parent = statusCard

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -120, 0, 16)
    title.Position = UDim2.new(0, 42, 0, 8)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.Text = "Auto Acc Penyewa"
    title.TextColor3 = Color3.fromRGB(240, 240, 250)
    title.TextSize = 11
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = statusCard

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, -120, 0, 14)
    sub.Position = UDim2.new(0, 42, 0, 25)
    sub.BackgroundTransparency = 1
    sub.Font = Enum.Font.Gotham
    sub.Text = "Diterima: 0 | Req: 0 | Spin: 0"
    sub.TextColor3 = Color3.fromRGB(140, 145, 165)
    sub.TextSize = 10
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Parent = statusCard

    local badge = Instance.new("Frame")
    badge.Size = UDim2.new(0, 68, 0, 22)
    badge.Position = UDim2.new(1, -78, 0.5, -11)
    badge.BackgroundColor3 = Color3.fromRGB(30, 33, 46)
    badge.BorderSizePixel = 0
    badge.Parent = statusCard
    Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 6)

    local badgeText = Instance.new("TextLabel")
    badgeText.Size = UDim2.new(1, 0, 1, 0)
    badgeText.BackgroundTransparency = 1
    badgeText.Font = Enum.Font.GothamBold
    badgeText.Text = "● OFF"
    badgeText.TextColor3 = Color3.fromRGB(160, 165, 185)
    badgeText.TextSize = 9
    badgeText.Parent = badge

    local infoCard = createModernCard(TenantPage, 48, 54)
    local info = Instance.new("TextLabel")
    info.Size = UDim2.new(1, -24, 1, 0)
    info.Position = UDim2.new(0, 12, 0, 0)
    info.BackgroundTransparency = 1
    info.Font = Enum.Font.GothamMedium
    info.Text = "Penyewa: belum terdeteksi\nSpin otomatis saat penyewa sudah 10"
    info.TextColor3 = Color3.fromRGB(150, 155, 175)
    info.TextSize = 9
    info.TextWrapped = true
    info.Parent = infoCard

    local toggleBtn, toggleGrad = createHeroToggle(TenantPage, "ToggleTenantBtn", "▶  START AUTO ACC PENYEWA", -92)
    local spinBtn, spinGrad = createHeroToggle(TenantPage, "ToggleSpinBtn", "▶  START AUTO SPIN (SAAT 10 PENYEWA)", -44)

    onTenantUpdate = function()
        sub.Text = string.format("Diterima: %d | Req: %d | Spin: %d", TenantState.AcceptCount, TenantState.CallCount, TenantState.SpinCount)
        if TenantState.DetectedTenants ~= nil then
            info.Text = string.format("Penyewa: %d/%d (%s)\nSpin otomatis saat penyewa sudah %d",
                TenantState.DetectedTenants, TenantConfig.SpinAt, TenantState.DetectSource, TenantConfig.SpinAt)
        else
            info.Text = string.format("Penyewa: belum terdeteksi (hitung dari diterima)\nSpin otomatis tiap %d penyewa", TenantConfig.SpinAt)
        end
    end

    local function toggleTenantAcc()
        TenantState.Running = not TenantState.Running

        if TenantState.Running then
            toggleGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 211, 153)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 185, 129))
            })
            toggleBtn.Text = "■  STOP AUTO ACC PENYEWA (RUNNING)"
            badgeText.Text = "● ACTIVE"
            badgeText.TextColor3 = Color3.fromRGB(52, 211, 153)
            badge.BackgroundColor3 = Color3.fromRGB(20, 45, 35)
            startTenantWorker()
        else
            toggleGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(244, 63, 94)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(225, 29, 72))
            })
            toggleBtn.Text = "▶  START AUTO ACC PENYEWA"
            badgeText.Text = "● OFF"
            badgeText.TextColor3 = Color3.fromRGB(160, 165, 185)
            badge.BackgroundColor3 = Color3.fromRGB(30, 33, 46)
            stopTenantWorker()
        end
    end
    table.insert(Connections, toggleBtn.Activated:Connect(toggleTenantAcc))

    local function toggleAutoSpin()
        TenantState.SpinEnabled = not TenantState.SpinEnabled

        if TenantState.SpinEnabled then
            spinGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 211, 153)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 185, 129))
            })
            spinBtn.Text = "■  STOP AUTO SPIN (RUNNING)"
            TenantState.SpinArmed = true
            startSpinWatcher()
        else
            spinGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(244, 63, 94)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(225, 29, 72))
            })
            spinBtn.Text = "▶  START AUTO SPIN (SAAT 10 PENYEWA)"
            stopSpinWatcher()
        end
    end
    table.insert(Connections, spinBtn.Activated:Connect(toggleAutoSpin))

    -- Nyala otomatis saat skrip dimuat: Auto Acc Penyewa + Auto Spin gratis (x10)
    toggleTenantAcc()
    toggleAutoSpin()
end

-- ========================================================
-- AUTO TAKE KOTORAN KAMBING (ProximityPrompt / tombol E)
-- Target: BasePart "Kotoran_Kambing__Kotoran" dengan parent "KotoranKristal"
-- ========================================================
local GoatDungAuto = (function()
    local State = { Running = false, Taken = 0, LastStatus = "OFF" }
    local TARGET_NAME = "Kotoran_Kambing__Kotoran"
    local PARENT_NAME = "KotoranKristal"
    local SCAN_INTERVAL = 0.08
    local RESCAN_EVERY = 1.0      -- scan penuh Workspace tiap 1 detik, di antaranya pakai cache
    local cache, lastScan = {}, 0
    local worker = nil
    local busy = false

    local function refreshCache()
        local now = os.clock()
        local stale = false
        for _, obj in ipairs(cache) do
            if not obj.Parent then stale = true break end
        end
        if (now - lastScan) < RESCAN_EVERY and not stale and #cache > 0 then return end
        if (now - lastScan) < 0.25 then return end
        lastScan = now
        cache = {}
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Name == TARGET_NAME
                and obj.Parent and obj.Parent.Name == PARENT_NAME then
                table.insert(cache, obj)
            end
        end
    end

    local function findPrompt()
        local best, bestDistance = nil, math.huge
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root then return nil end

        refreshCache()
        for _, obj in ipairs(cache) do
            if obj.Parent then
                local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                if prompt and prompt.Enabled then
                    local distance = (obj.Position - root.Position).Magnitude
                    if distance < bestDistance then
                        best, bestDistance = prompt, distance
                    end
                end
            end
        end
        return best
    end

    local function stop()
        State.Running = false
        if worker then
            task.cancel(worker)
            worker = nil
        end
        busy = false
        State.LastStatus = "OFF"
    end

    local function start()
        if worker then return end
        State.Running = true
        State.LastStatus = "Mencari kotoran kambing..."
        worker = task.spawn(function()
            while State.Running and isScriptRunning do
                if not busy then
                    local prompt = findPrompt()
                    if prompt and prompt.Parent and prompt.Enabled then
                        busy = true
                        State.LastStatus = "Mengambil..."
                        local ok = pcall(function()
                            if not prompt.Parent then error("Prompt sudah hilang") end
                            firePrompt(prompt)
                        end)
                        if ok then
                            State.Taken += 1
                            State.LastStatus = "Diambil: " .. tostring(State.Taken)
                        else
                            State.LastStatus = "Gagal mengambil"
                        end
                        task.wait(0.10)
                        busy = false
                    end
                end
                task.wait(SCAN_INTERVAL)
            end
            worker = nil
        end)
    end

    return { State = State, start = start, stop = stop }
end)()

-- TERNAK PAGE (TRAKTOR, KOTORAN, RUTE PLOT 8 & PAKAN)
-- ========================================================
local TernakPage = Instance.new("ScrollingFrame")
TernakPage.Name = "TernakPage"
TernakPage.Size = UDim2.new(1, 0, 1, 0)
TernakPage.BackgroundTransparency = 1
TernakPage.Visible = false
TernakPage.ScrollBarThickness = 3
TernakPage.ScrollBarImageColor3 = Color3.fromRGB(80, 85, 110)
TernakPage.CanvasSize = UDim2.new(0, 0, 0, 500)
TernakPage.BorderSizePixel = 0
TernakPage.Parent = ContentFrame

local function buildTernakPage()
    local H = TernakHub
    local TraktorState = H.TraktorState
    local MasukkanConfig, MasukkanState = H.MasukkanConfig, H.MasukkanState
    local startMasukkanWorker, stopMasukkanWorker = H.startMasukkanWorker, H.stopMasukkanWorker
    local startTraktorSpawnWorker, stopTraktorSpawnWorker = H.startTraktorSpawnWorker, H.stopTraktorSpawnWorker
    local startTraktorDriveWorker, stopTraktorDriveWorker = H.startTraktorDriveWorker, H.stopTraktorDriveWorker
    local DungState, startDungWorker, stopDungWorker = H.DungState, H.startDungWorker, H.stopDungWorker
    local RouteConfig, RouteState = H.RouteConfig, H.RouteState
    local startRouteWorker, stopRouteWorker = H.startRouteWorker, H.stopRouteWorker
    local toggleRouteProfile = H.toggleRouteProfile
    local PakanConfig, PakanState = H.PakanConfig, H.PakanState
    local startPakanWorker, stopPakanWorker = H.startPakanWorker, H.stopPakanWorker

    -- Card: tombol terpisah Auto Spawn Traktor & Auto Mengemudi
    local traktorCard = createModernCard(TernakPage, 76, 0)

    -- Grid 2 kolom x 2 baris: tiap fitur punya tombol ON/OFF sendiri
    local function makeSwitchRow(col, row, labelText)
        local posY = 4 + row * 24

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.5, -60, 0, 20)
        lbl.Position = UDim2.new(col * 0.5, 8, 0, posY)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.Text = labelText
        lbl.TextColor3 = Color3.fromRGB(230, 230, 245)
        lbl.TextSize = 9
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = traktorCard

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 44, 0, 20)
        btn.Position = UDim2.new(col * 0.5 + 0.5, -52, 0, posY)
        btn.BackgroundColor3 = Color3.fromRGB(45, 48, 65)
        btn.BorderSizePixel = 0
        btn.Font = Enum.Font.GothamBold
        btn.Text = "OFF"
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.TextSize = 9
        btn.AutoButtonColor = false
        btn.Parent = traktorCard
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        return lbl, btn
    end

    local function paintSwitch(btn, on)
        local col = on and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(45, 48, 65)
        TweenService:Create(btn, TWEEN_FAST, { BackgroundColor3 = col }):Play()
        btn.Text = on and "ON" or "OFF"
    end

    local spawnLbl, spawnBtn = makeSwitchRow(0, 0, "🚜 Spawn Traktor")
    local driveLbl, driveBtn = makeSwitchRow(1, 0, "🚗 TP & Naik")
    local dungLbl, dungBtn = makeSwitchRow(1, 1, "🔍 Deteksi Kotoran")

    H.cb.traktor = function()
        spawnLbl.Text = string.format("🚜 Spawn Traktor (%dx)", TraktorState.SpawnCount)
        driveLbl.Text = string.format("🚗 TP & Naik (%dx)", TraktorState.DriveCount)
    end

    H.cb.dung = function()
        dungLbl.Text = string.format("🔍 Kotoran (%d | %dx)", DungState.Detected, DungState.Collected)
    end

    table.insert(Connections, dungBtn.Activated:Connect(function()
        DungState.Running = not DungState.Running
        paintSwitch(dungBtn, DungState.Running)
        if DungState.Running then
            startDungWorker()
        else
            stopDungWorker()
        end
    end))

    table.insert(Connections, spawnBtn.Activated:Connect(function()
        TraktorState.SpawnRunning = not TraktorState.SpawnRunning
        paintSwitch(spawnBtn, TraktorState.SpawnRunning)
        if TraktorState.SpawnRunning then
            startTraktorSpawnWorker()
        else
            stopTraktorSpawnWorker()
        end
    end))

    table.insert(Connections, driveBtn.Activated:Connect(function()
        TraktorState.DriveRunning = not TraktorState.DriveRunning
        paintSwitch(driveBtn, TraktorState.DriveRunning)
        if TraktorState.DriveRunning then
            startTraktorDriveWorker()
        else
            stopTraktorDriveWorker()
        end
    end))

    -- Card: Auto Masukin Kotoran Domba ke Mesin Convert + Auto TP ke Mesin
    local masukkanCard = createModernCard(TernakPage, 126, 82)

    local masukkanLbl = Instance.new("TextLabel")
    masukkanLbl.Size = UDim2.new(1, -70, 0, 20)
    masukkanLbl.Position = UDim2.new(0, 8, 0, 6)
    masukkanLbl.BackgroundTransparency = 1
    masukkanLbl.Font = Enum.Font.GothamBold
    masukkanLbl.Text = "🐑 Masukin Kotoran (tangki ? | 0 ok | 0 gagal)"
    masukkanLbl.TextColor3 = Color3.fromRGB(230, 230, 245)
    masukkanLbl.TextSize = 9
    masukkanLbl.TextTruncate = Enum.TextTruncate.AtEnd
    masukkanLbl.TextXAlignment = Enum.TextXAlignment.Left
    masukkanLbl.Parent = masukkanCard

    local masukkanBtn = Instance.new("TextButton")
    masukkanBtn.Size = UDim2.new(0, 44, 0, 20)
    masukkanBtn.Position = UDim2.new(1, -52, 0, 6)
    masukkanBtn.BackgroundColor3 = Color3.fromRGB(45, 48, 65)
    masukkanBtn.BorderSizePixel = 0
    masukkanBtn.Font = Enum.Font.GothamBold
    masukkanBtn.Text = "OFF"
    masukkanBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    masukkanBtn.TextSize = 9
    masukkanBtn.AutoButtonColor = false
    masukkanBtn.Parent = masukkanCard
    Instance.new("UICorner", masukkanBtn).CornerRadius = UDim.new(0, 6)

    -- Baris 2: Auto TP Convert & Set Posisi Convert
    local tpConvertLbl = Instance.new("TextLabel")
    tpConvertLbl.Size = UDim2.new(0.5, -45, 0, 20)
    tpConvertLbl.Position = UDim2.new(0, 8, 0, 32)
    tpConvertLbl.BackgroundTransparency = 1
    tpConvertLbl.Font = Enum.Font.GothamBold
    tpConvertLbl.Text = "⚡ Auto TP Convert"
    tpConvertLbl.TextColor3 = Color3.fromRGB(200, 205, 225)
    tpConvertLbl.TextSize = 9
    tpConvertLbl.TextTruncate = Enum.TextTruncate.AtEnd
    tpConvertLbl.TextXAlignment = Enum.TextXAlignment.Left
    tpConvertLbl.Parent = masukkanCard

    local tpConvertBtn = Instance.new("TextButton")
    tpConvertBtn.Size = UDim2.new(0, 38, 0, 20)
    tpConvertBtn.Position = UDim2.new(0.5, -38, 0, 32)
    tpConvertBtn.BackgroundColor3 = MasukkanConfig.AutoTeleport and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(45, 48, 65)
    tpConvertBtn.BorderSizePixel = 0
    tpConvertBtn.Font = Enum.Font.GothamBold
    tpConvertBtn.Text = MasukkanConfig.AutoTeleport and "ON" or "OFF"
    tpConvertBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    tpConvertBtn.TextSize = 9
    tpConvertBtn.AutoButtonColor = false
    tpConvertBtn.Parent = masukkanCard
    Instance.new("UICorner", tpConvertBtn).CornerRadius = UDim.new(0, 6)

    table.insert(Connections, tpConvertBtn.Activated:Connect(function()
        MasukkanConfig.AutoTeleport = not MasukkanConfig.AutoTeleport
        paintSwitch(tpConvertBtn, MasukkanConfig.AutoTeleport)
    end))

    local setPosBtn = Instance.new("TextButton")
    setPosBtn.Size = UDim2.new(0.5, -16, 0, 20)
    setPosBtn.Position = UDim2.new(0.5, 6, 0, 32)
    setPosBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 55)
    setPosBtn.BorderSizePixel = 0
    setPosBtn.Font = Enum.Font.GothamBold
    setPosBtn.Text = "📍 Set Pos Convert"
    setPosBtn.TextColor3 = Color3.fromRGB(130, 210, 255)
    setPosBtn.TextSize = 8.5
    setPosBtn.AutoButtonColor = false
    setPosBtn.Parent = masukkanCard
    Instance.new("UICorner", setPosBtn).CornerRadius = UDim.new(0, 6)

    table.insert(Connections, setPosBtn.Activated:Connect(function()
        local traktor = H.findDriveTraktor and H.findDriveTraktor()
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local pos = (traktor and traktor:GetPivot().Position) or (hrp and hrp.Position)
        if pos then
            MasukkanConfig.ConvertPos = pos
            MasukkanState.SavedConvertPos = pos
            setPosBtn.Text = "✅ Pos Disimpan!"
            setPosBtn.TextColor3 = Color3.fromRGB(52, 211, 153)
            print(string.format("[Masukkan Kotoran] Posisi mesin convert diset manual ke (%.1f, %.1f, %.1f)", pos.X, pos.Y, pos.Z))
            task.delay(2.5, function()
                if setPosBtn and setPosBtn.Parent then
                    setPosBtn.Text = "📍 Set Pos Convert"
                    setPosBtn.TextColor3 = Color3.fromRGB(130, 210, 255)
                end
            end)
        else
            warn("[Masukkan Kotoran] Gagal membaca posisi karakter / traktor")
        end
    end))

    -- Baris 3 & 4: Setting Target Isi Tangki Convert (300, 500, 1000, 2000, 3000, 4000, 5000, Custom)
    local targetLbl = Instance.new("TextLabel")
    targetLbl.Size = UDim2.new(1, -16, 0, 14)
    targetLbl.Position = UDim2.new(0, 8, 0, 56)
    targetLbl.BackgroundTransparency = 1
    targetLbl.Font = Enum.Font.GothamBold
    targetLbl.Text = "🎯 TARGET ISI TANGKI CONVERT:"
    targetLbl.TextColor3 = Color3.fromRGB(99, 102, 241)
    targetLbl.TextSize = 8.5
    targetLbl.TextXAlignment = Enum.TextXAlignment.Left
    targetLbl.Parent = masukkanCard

    local THRESHOLD_LIST = { 300, 500, 1000, 2000, 3000, 4000, 5000 }
    local threshBtns = {}

    local function refreshThreshButtons()
        for val, btn in pairs(threshBtns) do
            local isSel = (MasukkanConfig.TankThreshold == val)
            btn.BackgroundColor3 = isSel and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(35, 38, 55)
            btn.TextColor3 = isSel and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 185, 205)
        end
        H.cb.masukkan()
    end

    for i, val in ipairs(THRESHOLD_LIST) do
        local col = (i - 1) % 4
        local row = math.floor((i - 1) / 4)

        local tBtn = Instance.new("TextButton")
        tBtn.Size = UDim2.new(0.25, -6, 0, 20)
        tBtn.Position = UDim2.new(col * 0.25, 4, 0, 74 + row * 24)
        tBtn.BackgroundColor3 = (MasukkanConfig.TankThreshold == val) and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(35, 38, 55)
        tBtn.BorderSizePixel = 0
        tBtn.Font = Enum.Font.GothamBold
        tBtn.Text = tostring(val)
        tBtn.TextColor3 = (MasukkanConfig.TankThreshold == val) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 185, 205)
        tBtn.TextSize = 9
        tBtn.AutoButtonColor = false
        tBtn.Parent = masukkanCard
        Instance.new("UICorner", tBtn).CornerRadius = UDim.new(0, 5)

        threshBtns[val] = tBtn

        table.insert(Connections, tBtn.Activated:Connect(function()
            MasukkanConfig.TankThreshold = val
            refreshThreshButtons()
            print(string.format("[Masukkan Kotoran] Target isi tangki diubah ke %d", val))
        end))
    end

    -- Slot ke-8: Custom TextBox
    local customInput = Instance.new("TextBox")
    customInput.Size = UDim2.new(0.25, -6, 0, 20)
    customInput.Position = UDim2.new(3 * 0.25, 4, 0, 74 + 1 * 24)
    customInput.BackgroundColor3 = Color3.fromRGB(28, 30, 44)
    customInput.BorderSizePixel = 0
    customInput.Font = Enum.Font.GothamMedium
    customInput.PlaceholderText = "Custom..."
    customInput.PlaceholderColor3 = Color3.fromRGB(110, 115, 135)
    customInput.Text = ""
    customInput.TextColor3 = Color3.fromRGB(130, 210, 255)
    customInput.TextSize = 8.5
    customInput.ClearTextOnFocus = false
    customInput.Parent = masukkanCard
    Instance.new("UICorner", customInput).CornerRadius = UDim.new(0, 5)

    table.insert(Connections, customInput.FocusLost:Connect(function()
        local num = tonumber(customInput.Text)
        if num and num > 0 then
            MasukkanConfig.TankThreshold = math.floor(num)
            refreshThreshButtons()
            print(string.format("[Masukkan Kotoran] Target isi tangki diubah ke %d (Custom)", MasukkanConfig.TankThreshold))
        end
    end))

    H.cb.masukkan = function()
        local tankVal = MasukkanState.Tank
        if tankVal == nil and H.readTraktorTank then
            tankVal = H.readTraktorTank()
            if tankVal ~= nil then MasukkanState.Tank = tankVal end
        end
        local tankTxt = tankVal and string.format("%d/%d", tankVal, MasukkanConfig.TankThreshold) or string.format("?/%d", MasukkanConfig.TankThreshold)
        masukkanLbl.Text = string.format("🐑 Masukin Kotoran (tangki %s | %d ok | %d gagal)", tankTxt, MasukkanState.Count, MasukkanState.Fail)
    end

    -- Pembaruan berkala tampilan tangki traktor di GUI
    task.spawn(function()
        while isScriptRunning do
            if H.readTraktorTank then
                local liveTank = H.readTraktorTank()
                if liveTank ~= nil and liveTank ~= MasukkanState.Tank then
                    MasukkanState.Tank = liveTank
                    H.cb.masukkan()
                end
            end
            task.wait(1.5)
        end
    end)

    table.insert(Connections, masukkanBtn.Activated:Connect(function()
        MasukkanState.Running = not MasukkanState.Running
        paintSwitch(masukkanBtn, MasukkanState.Running)
        if MasukkanState.Running then
            startMasukkanWorker()
        else
            stopMasukkanWorker()
        end
    end))

    -- Card: Rute Plot 8 (Kandang_1 .. Kandang_8)
    local plot8Card = createModernCard(TernakPage, 76, 216)
    local prof2 = RouteConfig.Profiles[1]

    local plot8Lbl = Instance.new("TextLabel")
    plot8Lbl.Size = UDim2.new(1, -76, 0, 20)
    plot8Lbl.Position = UDim2.new(0, 10, 0, 4)
    plot8Lbl.BackgroundTransparency = 1
    plot8Lbl.Font = Enum.Font.GothamBold
    plot8Lbl.Text = "🛞 Rute Plot 8"
    plot8Lbl.TextColor3 = Color3.fromRGB(230, 230, 245)
    plot8Lbl.TextSize = 9
    plot8Lbl.TextTruncate = Enum.TextTruncate.AtEnd
    plot8Lbl.TextXAlignment = Enum.TextXAlignment.Left
    plot8Lbl.Parent = plot8Card

    local plot8Btn = Instance.new("TextButton")
    plot8Btn.Size = UDim2.new(0, 44, 0, 20)
    plot8Btn.Position = UDim2.new(1, -54, 0, 4)
    plot8Btn.BackgroundColor3 = Color3.fromRGB(45, 48, 65)
    plot8Btn.BorderSizePixel = 0
    plot8Btn.Font = Enum.Font.GothamBold
    plot8Btn.Text = "OFF"
    plot8Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    plot8Btn.TextSize = 9
    plot8Btn.AutoButtonColor = false
    plot8Btn.Parent = plot8Card
    Instance.new("UICorner", plot8Btn).CornerRadius = UDim.new(0, 6)

    -- Pilihan Kandang 1..8 (2 baris x 4 kolom)
    for i, kName in ipairs(prof2.KandangNames) do
        local col = (i - 1) % 4
        local row = math.floor((i - 1) / 4)

        local kBtn = Instance.new("TextButton")
        kBtn.Size = UDim2.new(0.25, -8, 0, 20)
        kBtn.Position = UDim2.new(col * 0.25, 5, 0, 28 + row * 24)
        kBtn.BorderSizePixel = 0
        kBtn.Font = Enum.Font.GothamBold
        kBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        kBtn.TextSize = 9
        kBtn.AutoButtonColor = false
        kBtn.Parent = plot8Card
        Instance.new("UICorner", kBtn).CornerRadius = UDim.new(0, 6)

        local function paintKandang8()
            local on = prof2.KandangSelected[i]
            kBtn.BackgroundColor3 = on and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(45, 48, 65)
            kBtn.Text = (on and "✔ " or "") .. string.gsub(kName, "_", " ")
        end
        paintKandang8()

        table.insert(Connections, kBtn.Activated:Connect(function()
            prof2.KandangSelected[i] = not prof2.KandangSelected[i]
            paintKandang8()
            if RouteState.Profile == 1 then
                RouteState.KandangPos = nil
                RouteState.Finished = false
                RouteState.NeedInit = true
            end
        end))
    end

    -- Card: Rute Pakan (palung_1 -> palung_2): traktor ke tempat pakan lalu kasih pakan
    local pakanCard = createModernCard(TernakPage, 54, 298)
    local profPakan = RouteConfig.Profiles[2]

    local pakanRouteLbl = Instance.new("TextLabel")
    pakanRouteLbl.Size = UDim2.new(1, -76, 0, 20)
    pakanRouteLbl.Position = UDim2.new(0, 10, 0, 4)
    pakanRouteLbl.BackgroundTransparency = 1
    pakanRouteLbl.Font = Enum.Font.GothamBold
    pakanRouteLbl.Text = "🌾 Rute Pakan (palung_1 → palung_2)"
    pakanRouteLbl.TextColor3 = Color3.fromRGB(230, 230, 245)
    pakanRouteLbl.TextSize = 9
    pakanRouteLbl.TextTruncate = Enum.TextTruncate.AtEnd
    pakanRouteLbl.TextXAlignment = Enum.TextXAlignment.Left
    pakanRouteLbl.Parent = pakanCard

    local pakanRouteBtn = Instance.new("TextButton")
    pakanRouteBtn.Size = UDim2.new(0, 44, 0, 20)
    pakanRouteBtn.Position = UDim2.new(1, -54, 0, 4)
    pakanRouteBtn.BackgroundColor3 = Color3.fromRGB(45, 48, 65)
    pakanRouteBtn.BorderSizePixel = 0
    pakanRouteBtn.Font = Enum.Font.GothamBold
    pakanRouteBtn.Text = "OFF"
    pakanRouteBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    pakanRouteBtn.TextSize = 9
    pakanRouteBtn.AutoButtonColor = false
    pakanRouteBtn.Parent = pakanCard
    Instance.new("UICorner", pakanRouteBtn).CornerRadius = UDim.new(0, 6)

    -- Pilihan palung 1 / palung 2
    for i, kName in ipairs(profPakan.KandangNames) do
        local kBtn = Instance.new("TextButton")
        kBtn.Size = UDim2.new(0.5, -8, 0, 20)
        kBtn.Position = UDim2.new((i - 1) * 0.5, 5, 0, 28)
        kBtn.BorderSizePixel = 0
        kBtn.Font = Enum.Font.GothamBold
        kBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        kBtn.TextSize = 9
        kBtn.AutoButtonColor = false
        kBtn.Parent = pakanCard
        Instance.new("UICorner", kBtn).CornerRadius = UDim.new(0, 6)

        local function paintPalung()
            local on = profPakan.KandangSelected[i]
            kBtn.BackgroundColor3 = on and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(45, 48, 65)
            kBtn.Text = (on and "✔ " or "") .. string.gsub(kName, "_", " ")
        end
        paintPalung()

        table.insert(Connections, kBtn.Activated:Connect(function()
            profPakan.KandangSelected[i] = not profPakan.KandangSelected[i]
            paintPalung()
            if RouteState.Profile == 2 then
                RouteState.KandangPos = nil
                RouteState.Finished = false
                RouteState.NeedInit = true
            end
        end))
    end

    -- Card: Auto Kasih Pakan berkala (IsiPakan(1) lalu IsiPakan(2), tanpa pindah posisi)
    local feedCard = createModernCard(TernakPage, 56, 358)

    local feedLbl = Instance.new("TextLabel")
    feedLbl.Size = UDim2.new(1, -76, 0, 20)
    feedLbl.Position = UDim2.new(0, 10, 0, 4)
    feedLbl.BackgroundTransparency = 1
    feedLbl.Font = Enum.Font.GothamBold
    feedLbl.Text = "🌾 Auto Kasih Pakan (berkala)"
    feedLbl.TextColor3 = Color3.fromRGB(230, 230, 245)
    feedLbl.TextSize = 9
    feedLbl.TextTruncate = Enum.TextTruncate.AtEnd
    feedLbl.TextXAlignment = Enum.TextXAlignment.Left
    feedLbl.Parent = feedCard

    local feedBtn = Instance.new("TextButton")
    feedBtn.Size = UDim2.new(0, 44, 0, 20)
    feedBtn.Position = UDim2.new(1, -54, 0, 4)
    feedBtn.BackgroundColor3 = Color3.fromRGB(45, 48, 65)
    feedBtn.BorderSizePixel = 0
    feedBtn.Font = Enum.Font.GothamBold
    feedBtn.Text = "OFF"
    feedBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    feedBtn.TextSize = 9
    feedBtn.AutoButtonColor = false
    feedBtn.Parent = feedCard
    Instance.new("UICorner", feedBtn).CornerRadius = UDim.new(0, 6)

    -- Sakelar terpisah: Tunggu Habis Baru Isi (berlaku untuk Rute Pakan dan Auto Kasih Pakan)
    local waitLbl = Instance.new("TextLabel")
    waitLbl.Size = UDim2.new(1, -76, 0, 20)
    waitLbl.Position = UDim2.new(0, 10, 0, 30)
    waitLbl.BackgroundTransparency = 1
    waitLbl.Font = Enum.Font.GothamBold
    waitLbl.Text = "⏳ Tunggu Habis Baru Isi"
    waitLbl.TextColor3 = Color3.fromRGB(230, 230, 245)
    waitLbl.TextSize = 9
    waitLbl.TextTruncate = Enum.TextTruncate.AtEnd
    waitLbl.TextXAlignment = Enum.TextXAlignment.Left
    waitLbl.Parent = feedCard

    local waitBtn = Instance.new("TextButton")
    waitBtn.Size = UDim2.new(0, 44, 0, 20)
    waitBtn.Position = UDim2.new(1, -54, 0, 30)
    waitBtn.BackgroundColor3 = Color3.fromRGB(45, 48, 65)
    waitBtn.BorderSizePixel = 0
    waitBtn.Font = Enum.Font.GothamBold
    waitBtn.Text = "OFF"
    waitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    waitBtn.TextSize = 9
    waitBtn.AutoButtonColor = false
    waitBtn.Parent = feedCard
    Instance.new("UICorner", waitBtn).CornerRadius = UDim.new(0, 6)
    paintSwitch(waitBtn, PakanConfig.WaitUntilEmpty)

    local function statusWord(s)
        if s == "empty" then return "kosong" elseif s == "filled" then return "terisi" end
        return "?"
    end

    H.cb.pakan = function()
        feedLbl.Text = string.format("🌾 Auto Kasih Pakan (%d ok | %d skip)", PakanState.Fill, PakanState.Skip)
        waitLbl.Text = string.format("⏳ Tunggu Habis (P1 %s | P2 %s)",
            statusWord(PakanState.Status[1]), statusWord(PakanState.Status[2]))
    end

    table.insert(Connections, waitBtn.Activated:Connect(function()
        PakanConfig.WaitUntilEmpty = not PakanConfig.WaitUntilEmpty
        paintSwitch(waitBtn, PakanConfig.WaitUntilEmpty)
    end))

    table.insert(Connections, feedBtn.Activated:Connect(function()
        PakanState.Running = not PakanState.Running
        paintSwitch(feedBtn, PakanState.Running)
        if PakanState.Running then
            startPakanWorker()
        else
            stopPakanWorker()
        end
    end))

    -- Card: Auto Take Kotoran Kambing (tekan E otomatis)
    local goatCard = createModernCard(TernakPage, 62, 424)

    local goatLbl = Instance.new("TextLabel")
    goatLbl.Size = UDim2.new(1, -76, 0, 20)
    goatLbl.Position = UDim2.new(0, 10, 0, 6)
    goatLbl.BackgroundTransparency = 1
    goatLbl.Font = Enum.Font.GothamBold
    goatLbl.Text = "🐐 Auto Take Kotoran Kambing"
    goatLbl.TextColor3 = Color3.fromRGB(230, 230, 245)
    goatLbl.TextSize = 9
    goatLbl.TextXAlignment = Enum.TextXAlignment.Left
    goatLbl.Parent = goatCard

    local goatBtn = Instance.new("TextButton")
    goatBtn.Size = UDim2.new(0, 48, 0, 22)
    goatBtn.Position = UDim2.new(1, -58, 0, 5)
    goatBtn.BackgroundColor3 = Color3.fromRGB(45, 48, 65)
    goatBtn.BorderSizePixel = 0
    goatBtn.Font = Enum.Font.GothamBold
    goatBtn.Text = "OFF"
    goatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    goatBtn.TextSize = 9
    goatBtn.AutoButtonColor = false
    goatBtn.Parent = goatCard
    Instance.new("UICorner", goatBtn).CornerRadius = UDim.new(0, 6)

    local goatStatus = Instance.new("TextLabel")
    goatStatus.Size = UDim2.new(1, -20, 0, 18)
    goatStatus.Position = UDim2.new(0, 10, 0, 32)
    goatStatus.BackgroundTransparency = 1
    goatStatus.Font = Enum.Font.Gotham
    goatStatus.Text = "Target: Kotoran_Kambing__Kotoran / KotoranKristal"
    goatStatus.TextColor3 = Color3.fromRGB(160, 165, 185)
    goatStatus.TextSize = 8
    goatStatus.TextXAlignment = Enum.TextXAlignment.Left
    goatStatus.TextTruncate = Enum.TextTruncate.AtEnd
    goatStatus.Parent = goatCard

    table.insert(Connections, goatBtn.Activated:Connect(function()
        local state = GoatDungAuto.State
        if state.Running then
            GoatDungAuto.stop()
            paintSwitch(goatBtn, false)
        else
            GoatDungAuto.start()
            paintSwitch(goatBtn, true)
        end
    end))

    task.spawn(function()
        while TernakPage.Parent and ScreenGui.Parent do
            local state = GoatDungAuto.State
            goatStatus.Text = string.format("%s | Total: %d", state.LastStatus, state.Taken)
            if not state.Running and goatBtn.Parent then
                paintSwitch(goatBtn, false)
            end
            task.wait(0.5)
        end
    end)

    -- Label + tombol ketiga rute mengikuti profil yang aktif (hanya satu yang bisa ON)
    H.cb.route = function()
        local active = RouteState.Running and RouteState.Profile or nil
        plot8Lbl.Text = active == 1 and string.format("🛞 Rute Plot 8 (%d putaran)", RouteState.Laps) or "🛞 Rute Plot 8"
        pakanRouteLbl.Text = active == 2 and string.format("🌾 Rute Pakan (%d putaran)", RouteState.Laps) or "🌾 Rute Pakan (palung_1 → palung_2)"
    end

    local function repaintRoutes()
        local active = RouteState.Running and RouteState.Profile or nil
        paintSwitch(plot8Btn, active == 1)
        paintSwitch(pakanRouteBtn, active == 2)
        H.cb.route()
    end

    table.insert(Connections, plot8Btn.Activated:Connect(function()
        toggleRouteProfile(1)
        repaintRoutes()
    end))

    table.insert(Connections, pakanRouteBtn.Activated:Connect(function()
        toggleRouteProfile(2)
        repaintRoutes()
    end))

end
buildTernakPage()

-- ========================================================
-- TAB TERPISAH: AUTO DOMBA (SLOT 1 CABAI, SLOT 2 DOMBA NATAL & DETEKSI PAKAN)
-- ========================================================
local DombaPage = (function()
    local page = Instance.new("ScrollingFrame")
    page.Name = "DombaPage"
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Color3.fromRGB(80, 85, 110)
    page.CanvasSize = UDim2.new(0, 0, 0, 346)
    page.BorderSizePixel = 0
    page.Parent = ContentFrame

    local SheepConfig = {
        Slot1Tool         = "Cabai",
        Slot2Tool         = "Domba Natal",
        Slot2Tools        = { "Domba Natal", "Domba" },  -- Natal diutamakan, lalu domba biasa
        PlaceDelay        = 0.50,
        CarryDelay        = 0.20,
        FeedDelay         = 0.15,
        PlaceToCarryDelay = 0.20,   -- tunggu setelah taruh sebelum mulai gendong
        CarryGap          = 0.05,   -- jeda antar domba saat gendong 1 per 1
        PairDelay         = 0.10,   -- jeda antar putaran Taruh>Gendong
        CarryAppearWait   = 2.00,   -- batas tunggu domba muncul bila belum ada setelah jeda
        EquipSettleDelay  = 0.05,
        FeedProbeCooldown = 1.5,
        FeedSlots         = { 1, 2 },
    }

    local SheepState = {
        PlaceRunning  = false,
        CarryRunning  = false,
        FeedRunning   = false,
        PairRunning   = false,
        PairStep      = nil,
        PairCount     = 0,
        Busy          = false,
        LastId        = nil,
        SelectedSlot  = nil,
        PlaceCount    = 0,
        CarryCount    = 0,
        FeedFill      = 0,
        FeedSkip      = 0,
        PalungStatus  = {},
        LastFeedProbe = {},
    }

    local function paintSwitch(btn, on)
        local col = on and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(45, 48, 65)
        TweenService:Create(btn, TWEEN_FAST, { BackgroundColor3 = col }):Play()
        btn.Text = on and "ON" or "OFF"
    end

    local function getTernakRF(name)
        local ok, remote = pcall(function()
            return ReplicatedStorage
                :WaitForChild("NKSystem", 5)
                :WaitForChild("Packages", 5)
                :WaitForChild("Knit", 5)
                :WaitForChild("Services", 5)
                :WaitForChild("TernakService", 5)
                :WaitForChild("RF", 5)
                :WaitForChild(name, 5)
        end)
        if ok and remote and remote:IsA("RemoteFunction") then
            return remote
        end
        return nil
    end

    local function getLocalSheepId()
        local folder = Workspace:FindFirstChild("TernakLokal")
        if not folder then return nil, nil end

        for _, model in ipairs(folder:GetChildren()) do
            if model:IsA("Model") then
                local id = string.match(model.Name, "^Domba[^_]*_(.+)$")
                if id and id ~= "" then
                    return id, model
                end
            end
        end
        return nil, nil
    end

    -- Ambil SEMUA domba di Workspace.TernakLokal (nama model: Domba_<id>)
    local function getAllLocalSheep()
        local list = {}
        local folder = Workspace:FindFirstChild("TernakLokal")
        if not folder then return list end
        for _, model in ipairs(folder:GetChildren()) do
            if model:IsA("Model") then
                local id = string.match(model.Name, "^Domba[^_]*_(.+)$")
                if id and id ~= "" then
                    table.insert(list, { id = id, model = model })
                end
            end
        end
        return list
    end

    local function invokeSheepRemote(remoteName, ...)
        local remote = getTernakRF(remoteName)
        if not remote then
            warn("[Auto Domba] RemoteFunction " .. remoteName .. " tidak ditemukan")
            return false, nil
        end

        local args = table.pack(...)
        local okCall, result = pcall(function()
            return remote:InvokeServer(table.unpack(args, 1, args.n))
        end)

        if not okCall then
            warn("[Auto Domba] " .. remoteName .. " error: " .. tostring(result))
            return false, nil
        end

        if type(result) == "table" and result.ok == true then
            return true, result
        end

        return false, result
    end

    local function normalizeText(str)
        return (string.lower(tostring(str or "")):gsub("[%s_%-]", ""))
    end

    local function matchesToolKeyword(item, keyword)
        if not item:IsA("Tool") then return false end
        local target = normalizeText(keyword)
        local lname = normalizeText(item.Name)
        if lname == target or string.find(lname, target, 1, true) then
            return true
        end
        local okAttr, attrs = pcall(function() return item:GetAttributes() end)
        if okAttr and attrs then
            for _, v in pairs(attrs) do
                local sv = normalizeText(v)
                if sv == target or string.find(sv, target, 1, true) then
                    return true
                end
            end
        end
        return false
    end

    -- Deteksi apakah Tool dengan kata kunci tertentu sedang di-equip (dipegang di Character)
    local function isToolEquipped(keyword)
        local character = LocalPlayer.Character
        if not character then return false end
        for _, item in ipairs(character:GetChildren()) do
            if matchesToolKeyword(item, keyword) then
                return true
            end
        end
        return false
    end

    -- Auto equip Tool dari Backpack via Humanoid:EquipTool (deteksi dulu, skip bila sudah dipegang).
    -- Tidak membuka tas / klik hotbar / tekan tombol angka.
    -- Return: berhasil (boolean), baruGantiTool (boolean)
    local function equipSlotTool(slotIndex, keyword)
        if isToolEquipped(keyword) then
            SheepState.SelectedSlot = slotIndex
            return true, false
        end

        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if backpack and humanoid then
            for _, item in ipairs(backpack:GetChildren()) do
                if matchesToolKeyword(item, keyword) then
                    local okEquip = pcall(function()
                        humanoid:EquipTool(item)
                    end)
                    if okEquip then
                        SheepState.SelectedSlot = slotIndex
                        return true, true
                    end
                    break
                end
            end
        end

        return false, false
    end

    -- Equip domba untuk ditaruh: Domba Natal diutamakan, lalu domba biasa ("Domba").
    -- Return: berhasil (boolean), baruGantiTool (boolean)
    local function equipSheepTool()
        -- Urut sesuai Slot2Tools: Domba Natal dulu; baru domba biasa bila Natal sudah habis/tidak ada.
        -- equipSlotTool sudah mengecek "sudah terpegang" dulu, jadi tidak ada ganti tool yang sia-sia.
        for _, keyword in ipairs(SheepConfig.Slot2Tools) do
            local ok, switched = equipSlotTool(2, keyword)
            if ok then return true, switched end
        end
        return false, false
    end

    -- Deteksi apakah palung pakan habis ("empty")
    local function isFeedEmpty(slot)
        local name = "palung_" .. tostring(slot)
        local obj = TernakHub.findPalungObject and TernakHub.findPalungObject(name)
        local status = "unknown"
        if obj and TernakHub.readPalungState then
            status = TernakHub.readPalungState(obj)
        end
        SheepState.PalungStatus[slot] = status

        if status == "empty" then
            return true
        end
        if status == "filled" then
            return false
        end

        -- Jika status tidak terbaca di UI/Attribute, coba cek berkala sesuai FeedProbeCooldown
        local now = os.clock()
        local last = SheepState.LastFeedProbe[slot]
        if not last or (now - last) >= SheepConfig.FeedProbeCooldown then
            SheepState.LastFeedProbe[slot] = now
            return true
        end
        return false
    end

    local statusCard = createModernCard(page, 52, 0)

    local icon = Instance.new("TextLabel")
    icon.Size = UDim2.new(0, 24, 0, 24)
    icon.Position = UDim2.new(0, 10, 0.5, -12)
    icon.BackgroundTransparency = 1
    icon.Font = Enum.Font.GothamBold
    icon.Text = "🐑"
    icon.TextSize = 16
    icon.Parent = statusCard

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -46, 0, 16)
    titleLbl.Position = UDim2.new(0, 40, 0, 7)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "AUTO DOMBA (S1: CABAI | S2: DOMBA NATAL)"
    titleLbl.TextColor3 = Color3.fromRGB(240, 240, 250)
    titleLbl.TextSize = 10
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = statusCard

    local statusLbl = Instance.new("TextLabel")
    statusLbl.Size = UDim2.new(1, -46, 0, 16)
    statusLbl.Position = UDim2.new(0, 40, 0, 26)
    statusLbl.BackgroundTransparency = 1
    statusLbl.Font = Enum.Font.Gotham
    statusLbl.Text = "ID: menunggu TernakLokal"
    statusLbl.TextColor3 = Color3.fromRGB(160, 190, 220)
    statusLbl.TextSize = 8.5
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
    statusLbl.Parent = statusCard

    local toggleCard = createModernCard(page, 122, 58)

    local card2Title = Instance.new("TextLabel")
    card2Title.Size = UDim2.new(1, -16, 0, 14)
    card2Title.Position = UDim2.new(0, 10, 0, 6)
    card2Title.BackgroundTransparency = 1
    card2Title.Font = Enum.Font.GothamBold
    card2Title.Text = "⚙️ KONTROL AUTO DOMBA"
    card2Title.TextColor3 = Color3.fromRGB(99, 102, 241)
    card2Title.TextSize = 8.5
    card2Title.TextXAlignment = Enum.TextXAlignment.Left
    card2Title.Parent = toggleCard

    local function makeToggleRow(textLabel, yPos)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -76, 0, 20)
        lbl.Position = UDim2.new(0, 10, 0, yPos)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.Text = textLabel
        lbl.TextColor3 = Color3.fromRGB(230, 230, 245)
        lbl.TextSize = 9
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.Parent = toggleCard

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 48, 0, 20)
        btn.Position = UDim2.new(1, -58, 0, yPos)
        btn.BackgroundColor3 = Color3.fromRGB(45, 48, 65)
        btn.BorderSizePixel = 0
        btn.Font = Enum.Font.GothamBold
        btn.Text = "OFF"
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.TextSize = 9
        btn.AutoButtonColor = false
        btn.Parent = toggleCard
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        return lbl, btn
    end

    local placeLbl, placeBtn = makeToggleRow("📥 Auto Taruh Domba (Natal & Biasa)", 24)
    local carryLbl, carryBtn = makeToggleRow("🐑 Auto Gendong Domba", 48)
    local feedLbl, feedBtn   = makeToggleRow("🌾 Auto Pakan (Auto Equip Cabai)", 72)
    local pairLbl, pairBtn   = makeToggleRow("📥🐑 Taruh > Tunggu > Gendong 1x1", 96)

    local delayCard = createModernCard(page, 148, 186)

    local delayTitle = Instance.new("TextLabel")
    delayTitle.Size = UDim2.new(1, -16, 0, 14)
    delayTitle.Position = UDim2.new(0, 10, 0, 6)
    delayTitle.BackgroundTransparency = 1
    delayTitle.Font = Enum.Font.GothamBold
    delayTitle.Text = "⏱️ SETTING DELAY DOMBA (DETIK)"
    delayTitle.TextColor3 = Color3.fromRGB(99, 102, 241)
    delayTitle.TextSize = 8.5
    delayTitle.TextXAlignment = Enum.TextXAlignment.Left
    delayTitle.Parent = delayCard

    local function makeDelayControl(labelText, yPos, configKey, minVal, maxVal, stepVal)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -124, 0, 24)
        lbl.Position = UDim2.new(0, 10, 0, yPos)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.Text = labelText
        lbl.TextColor3 = Color3.fromRGB(225, 230, 245)
        lbl.TextSize = 8.5
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = delayCard

        local box = Instance.new("Frame")
        box.Size = UDim2.new(0, 104, 0, 24)
        box.Position = UDim2.new(1, -114, 0, yPos)
        box.BackgroundColor3 = Color3.fromRGB(15, 16, 24)
        box.BorderSizePixel = 0
        box.Parent = delayCard
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
        local st = Instance.new("UIStroke", box)
        st.Color = Color3.fromRGB(42, 46, 66)
        st.Thickness = 1

        local minusBtn = Instance.new("TextButton")
        minusBtn.Size = UDim2.new(0, 24, 1, 0)
        minusBtn.Position = UDim2.new(0, 0, 0, 0)
        minusBtn.BackgroundColor3 = Color3.fromRGB(30, 33, 48)
        minusBtn.BorderSizePixel = 0
        minusBtn.Font = Enum.Font.GothamBold
        minusBtn.Text = "−"
        minusBtn.TextColor3 = Color3.fromRGB(200, 205, 230)
        minusBtn.TextSize = 12
        minusBtn.AutoButtonColor = false
        minusBtn.Parent = box
        Instance.new("UICorner", minusBtn).CornerRadius = UDim.new(0, 5)

        local plusBtn = Instance.new("TextButton")
        plusBtn.Size = UDim2.new(0, 24, 1, 0)
        plusBtn.Position = UDim2.new(1, -24, 0, 0)
        plusBtn.BackgroundColor3 = Color3.fromRGB(30, 33, 48)
        plusBtn.BorderSizePixel = 0
        plusBtn.Font = Enum.Font.GothamBold
        plusBtn.Text = "+"
        plusBtn.TextColor3 = Color3.fromRGB(200, 205, 230)
        plusBtn.TextSize = 12
        plusBtn.AutoButtonColor = false
        plusBtn.Parent = box
        Instance.new("UICorner", plusBtn).CornerRadius = UDim.new(0, 5)

        local input = Instance.new("TextBox")
        input.Size = UDim2.new(1, -52, 1, 0)
        input.Position = UDim2.new(0, 26, 0, 0)
        input.BackgroundTransparency = 1
        input.Font = Enum.Font.GothamBold
        input.Text = string.format("%.2f", SheepConfig[configKey])
        input.TextColor3 = Color3.fromRGB(245, 245, 255)
        input.TextSize = 9.5
        input.ClearTextOnFocus = false
        input.Parent = box

        local function setVal(v)
            v = math.clamp(math.round(v * 100) / 100, minVal, maxVal)
            SheepConfig[configKey] = v
            input.Text = string.format("%.2f", v)
        end

        table.insert(Connections, minusBtn.Activated:Connect(function()
            setVal(SheepConfig[configKey] - stepVal)
        end))
        table.insert(Connections, plusBtn.Activated:Connect(function()
            setVal(SheepConfig[configKey] + stepVal)
        end))
        table.insert(Connections, input.FocusLost:Connect(function()
            local n = tonumber(input.Text)
            if n then setVal(n) else input.Text = string.format("%.2f", SheepConfig[configKey]) end
        end))
    end

    makeDelayControl("📥 Delay Taruh Domba:", 24, "PlaceDelay", 0.10, 60.0, 0.10)
    makeDelayControl("🐑 Delay Gendong Domba:", 54, "CarryDelay", 0.10, 60.0, 0.10)
    makeDelayControl("🌾 Delay Kasih Pakan:", 84, "FeedDelay", 0.10, 60.0, 0.10)
    makeDelayControl("⏱ Tunggu Taruh>Gendong:", 114, "PlaceToCarryDelay", 0.10, 60.0, 0.10)

    local function stopDombaWorkers()
        SheepState.PlaceRunning = false
        SheepState.CarryRunning = false
        SheepState.FeedRunning  = false
        SheepState.PairRunning  = false
    end

    local function palungWord(s)
        if s == "empty" then return "habis" elseif s == "filled" then return "ada" end
        return "?"
    end

    -- ====== TARUH > TUNGGU 1 DETIK > GENDONG 1 PER 1 (berulang) ======
    local function pairActive()
        return SheepState.PairRunning and isScriptRunning
    end

    local function pairWaitIdle()
        while SheepState.Busy and pairActive() do
            task.wait(0.05)
        end
        return pairActive()
    end

    local function pairWait(seconds)
        local deadline = os.clock() + seconds
        while pairActive() and os.clock() < deadline do
            task.wait(math.min(0.05, math.max(0, deadline - os.clock())))
        end
        return pairActive()
    end

    table.insert(Connections, pairBtn.Activated:Connect(function()
        SheepState.PairRunning = not SheepState.PairRunning
        paintSwitch(pairBtn, SheepState.PairRunning)
        if SheepState.PairRunning then
            -- menggantikan toggle terpisah agar tidak saling rebutan tool/Busy
            SheepState.PlaceRunning = false
            SheepState.CarryRunning = false
            paintSwitch(placeBtn, false)
            paintSwitch(carryBtn, false)
            task.spawn(function()
                while pairActive() do
                    -- 1) Taruh domba (Natal dulu, lalu biasa)
                    SheepState.PairStep = "Taruh"
                    if not pairWaitIdle() then break end
                    SheepState.Busy = true
                    local equipped, switched = equipSheepTool()
                    if switched then task.wait(SheepConfig.EquipSettleDelay) end
                    local placed = false
                    if equipped then
                        placed = invokeSheepRemote("TaruhDomba") and true or false
                        if placed then SheepState.PlaceCount += 1 end
                    end
                    SheepState.Busy = false

                    -- 2) Tunggu (default 1 detik)
                    SheepState.PairStep = "Tunggu"
                    if not pairWait(SheepConfig.PlaceToCarryDelay) then break end

                    -- 3) Gendong 1 per 1, langsung tanpa delay putaran
                    SheepState.PairStep = "Gendong"
                    if placed then
                        local deadline = os.clock() + SheepConfig.CarryAppearWait
                        while pairActive() and #getAllLocalSheep() == 0 and os.clock() < deadline do
                            task.wait(0.05)
                        end
                    end
                    for _, sheep in ipairs(getAllLocalSheep()) do
                        if not pairWaitIdle() then break end
                        if sheep.model.Parent then
                            SheepState.Busy = true
                            SheepState.LastId = sheep.id
                            local ok = invokeSheepRemote("GendongDomba", sheep.id)
                            if not ok then
                                ok = invokeSheepRemote("GendongDomba", sheep.model)
                            end
                            if ok then SheepState.CarryCount += 1 end
                            SheepState.Busy = false
                            task.wait(SheepConfig.CarryGap)
                        end
                    end

                    if not pairActive() then break end
                    SheepState.PairCount += 1
                    task.wait(SheepConfig.PairDelay)
                end
                SheepState.PairStep = nil
                SheepState.Busy = false
            end)
        end
    end))

    table.insert(Connections, placeBtn.Activated:Connect(function()
        SheepState.PlaceRunning = not SheepState.PlaceRunning
        paintSwitch(placeBtn, SheepState.PlaceRunning)
        if SheepState.PlaceRunning and SheepState.PairRunning then
            SheepState.PairRunning = false
            paintSwitch(pairBtn, false)
        end
        if SheepState.PlaceRunning then
            task.spawn(function()
                while SheepState.PlaceRunning and isScriptRunning do
                    if not SheepState.Busy then
                        SheepState.Busy = true
                        local equipped, switched = equipSheepTool()
                        if switched then task.wait(SheepConfig.EquipSettleDelay) end
                        if equipped then
                            local ok = invokeSheepRemote("TaruhDomba")
                            if ok then SheepState.PlaceCount += 1 end
                        end
                        SheepState.Busy = false
                    end
                    task.wait(SheepConfig.PlaceDelay)
                end
            end)
        end
    end))

    table.insert(Connections, carryBtn.Activated:Connect(function()
        SheepState.CarryRunning = not SheepState.CarryRunning
        paintSwitch(carryBtn, SheepState.CarryRunning)
        if SheepState.CarryRunning and SheepState.PairRunning then
            SheepState.PairRunning = false
            paintSwitch(pairBtn, false)
        end
        if SheepState.CarryRunning then
            task.spawn(function()
                while SheepState.CarryRunning and isScriptRunning do
                    if not SheepState.Busy then
                        for _, sheep in ipairs(getAllLocalSheep()) do
                            if not (SheepState.CarryRunning and isScriptRunning) then break end
                            if sheep.model.Parent then
                                SheepState.LastId = sheep.id
                                SheepState.Busy = true
                                -- ID diambil dari nama Workspace.TernakLokal.Domba_<id>
                                local ok = invokeSheepRemote("GendongDomba", sheep.id)
                                if not ok then
                                    -- Cadangan: kirim objek modelnya
                                    ok = invokeSheepRemote("GendongDomba", sheep.model)
                                end
                                if ok then SheepState.CarryCount += 1 end
                                SheepState.Busy = false
                                task.wait(0.15)
                            end
                        end
                    end
                    task.wait(SheepConfig.CarryDelay)
                end
            end)
        end
    end))

    table.insert(Connections, feedBtn.Activated:Connect(function()
        SheepState.FeedRunning = not SheepState.FeedRunning
        paintSwitch(feedBtn, SheepState.FeedRunning)
        if SheepState.FeedRunning then
            task.spawn(function()
                while SheepState.FeedRunning and isScriptRunning do
                    local fedAny = false
                    for _, slot in ipairs(SheepConfig.FeedSlots) do
                        if not (SheepState.FeedRunning and isScriptRunning) then break end
                        if isFeedEmpty(slot) then
                            while SheepState.Busy and SheepState.FeedRunning and isScriptRunning do
                                task.wait(0.05)
                            end
                            if not (SheepState.FeedRunning and isScriptRunning) then break end

                            SheepState.Busy = true
                            local equipped, switched = equipSlotTool(1, SheepConfig.Slot1Tool)
                            if switched then task.wait(SheepConfig.EquipSettleDelay) end

                            local ok = equipped and invokeSheepRemote("IsiPakan", slot)
                            if ok then
                                SheepState.FeedFill += 1
                                fedAny = true
                            else
                                SheepState.FeedSkip += 1
                            end
                            SheepState.Busy = false
                            task.wait(SheepConfig.FeedDelay)
                        end
                    end

                    -- Jika Auto Taruh Domba aktif, kembali equip Domba Natal setelah kasih pakan
                    if fedAny and SheepState.PlaceRunning and not SheepState.Busy then
                        SheepState.Busy = true
                        equipSheepTool()
                        SheepState.Busy = false
                    end

                    feedLbl.Text = string.format("🌾 Pakan (P1:%s P2:%s | %d ok)",
                        palungWord(SheepState.PalungStatus[1]),
                        palungWord(SheepState.PalungStatus[2]),
                        SheepState.FeedFill)
                    task.wait(0.3)
                end
            end)
        end
    end))

    task.spawn(function()
        while page.Parent and ScreenGui.Parent do
            local id = getLocalSheepId()
            statusLbl.Text = id
                and string.format("ID: %s | Taruh: %d | Gendong: %d | Pakan: %d", id, SheepState.PlaceCount, SheepState.CarryCount, SheepState.FeedFill)
                or string.format("ID: menunggu Domba_<ID> | Taruh: %d | Gendong: %d", SheepState.PlaceCount, SheepState.CarryCount)
            if not SheepState.PlaceRunning then paintSwitch(placeBtn, false) end
            if not SheepState.CarryRunning then paintSwitch(carryBtn, false) end
            if not SheepState.FeedRunning then paintSwitch(feedBtn, false) end
            if not SheepState.PairRunning then paintSwitch(pairBtn, false) end
            pairLbl.Text = (SheepState.PairRunning and SheepState.PairStep)
                and string.format("📥🐑 Putaran #%d (%s)", SheepState.PairCount + 1, SheepState.PairStep)
                or "📥🐑 Taruh > Tunggu > Gendong 1x1"
            task.wait(0.6)
        end
        stopDombaWorkers()
    end)

    return page
end)()

-- ========================================================
-- BLINDBOX PAGE (AUTO GACHA PAKAI UANG + BUKA 10 BOX)
-- ========================================================
local BlindboxPage = (function()
    local B = BlindboxHub
    local GachaConfig, GachaState = B.GachaConfig, B.GachaState

    local page = Instance.new("Frame")
    page.Name = "BlindboxPage"
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = ContentFrame

    local statusCard = createModernCard(page, 48, 0)

    local icon = Instance.new("TextLabel")
    icon.Size = UDim2.new(0, 24, 0, 24)
    icon.Position = UDim2.new(0, 12, 0.5, -12)
    icon.BackgroundTransparency = 1
    icon.Font = Enum.Font.GothamBold
    icon.Text = "🎁"
    icon.TextSize = 16
    icon.Parent = statusCard

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -120, 0, 16)
    title.Position = UDim2.new(0, 42, 0, 8)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.Text = "Auto Gacha Blindbox (Pakai Uang)"
    title.TextColor3 = Color3.fromRGB(240, 240, 250)
    title.TextSize = 11
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = statusCard

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, -120, 0, 14)
    sub.Position = UDim2.new(0, 42, 0, 25)
    sub.BackgroundTransparency = 1
    sub.Font = Enum.Font.Gotham
    sub.Text = "Putaran 0 | Box 0/10 | Total 0"
    sub.TextColor3 = Color3.fromRGB(140, 145, 165)
    sub.TextSize = 10
    sub.TextTruncate = Enum.TextTruncate.AtEnd
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Parent = statusCard

    local badge = Instance.new("Frame")
    badge.Size = UDim2.new(0, 68, 0, 22)
    badge.Position = UDim2.new(1, -78, 0.5, -11)
    badge.BackgroundColor3 = Color3.fromRGB(30, 33, 46)
    badge.BorderSizePixel = 0
    badge.Parent = statusCard
    Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 6)

    local badgeText = Instance.new("TextLabel")
    badgeText.Size = UDim2.new(1, 0, 1, 0)
    badgeText.BackgroundTransparency = 1
    badgeText.Font = Enum.Font.GothamBold
    badgeText.Text = "● OFF"
    badgeText.TextColor3 = Color3.fromRGB(160, 165, 185)
    badgeText.TextSize = 9
    badgeText.Parent = badge

    -- Card hasil / riwayat terakhir
    local resultCard = createModernCard(page, 62, 54)

    local resultLbl = Instance.new("TextLabel")
    resultLbl.Size = UDim2.new(1, -20, 1, -10)
    resultLbl.Position = UDim2.new(0, 10, 0, 5)
    resultLbl.BackgroundTransparency = 1
    resultLbl.Font = Enum.Font.Gotham
    resultLbl.Text = "[IDLE] " .. GachaState.LastResultText
    resultLbl.TextColor3 = Color3.fromRGB(190, 195, 215)
    resultLbl.TextSize = 10
    resultLbl.TextWrapped = true
    resultLbl.TextXAlignment = Enum.TextXAlignment.Left
    resultLbl.TextYAlignment = Enum.TextYAlignment.Top
    resultLbl.Parent = resultCard

    -- Card input: jeda
    local inputsCard = createModernCard(page, 90, 122)

    local function makeInput(name, placeholder, defaultValue, labelText, posY)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -24, 0, 12)
        lbl.Position = UDim2.new(0, 12, 0, posY)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.Text = labelText
        lbl.TextColor3 = Color3.fromRGB(99, 102, 241)
        lbl.TextSize = 8
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = inputsCard

        local box = Instance.new("TextBox")
        box.Name = name
        box.Size = UDim2.new(1, -24, 0, 24)
        box.Position = UDim2.new(0, 12, 0, posY + 14)
        box.BackgroundColor3 = Color3.fromRGB(15, 16, 24)
        box.BorderSizePixel = 0
        box.TextColor3 = Color3.fromRGB(240, 240, 250)
        box.Text = tostring(defaultValue)
        box.PlaceholderText = placeholder
        box.PlaceholderColor3 = Color3.fromRGB(100, 105, 125)
        box.Font = Enum.Font.Gotham
        box.TextSize = 10
        box.ClearTextOnFocus = false
        box.Parent = inputsCard
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)
        local bStroke = Instance.new("UIStroke", box)
        bStroke.Color = Color3.fromRGB(42, 46, 66)
        bStroke.Thickness = 1

        table.insert(Connections, box.Focused:Connect(function()
            TweenService:Create(bStroke, TWEEN_FAST, { Color = Color3.fromRGB(99, 102, 241) }):Play()
        end))
        table.insert(Connections, box.FocusLost:Connect(function()
            TweenService:Create(bStroke, TWEEN_FAST, { Color = Color3.fromRGB(42, 46, 66) }):Play()
        end))
        return box
    end

    local CooldownInput = makeInput("GachaCooldownInput", "Detik antar putaran 10x", GachaConfig.CycleCooldown, "JEDA ANTAR PUTARAN (DETIK):", 4)
    local ClaimInput = makeInput("GachaClaimDelayInput", "Detik antar box", GachaConfig.ClaimDelay, "JEDA BUKA TIAP BOX (DETIK):", 46)

    table.insert(Connections, CooldownInput.FocusLost:Connect(function()
        local n = tonumber(CooldownInput.Text)
        if n then
            GachaConfig.CycleCooldown = math.clamp(n, 0, 600)
        end
        CooldownInput.Text = tostring(GachaConfig.CycleCooldown)
    end))

    table.insert(Connections, ClaimInput.FocusLost:Connect(function()
        local n = tonumber(ClaimInput.Text)
        if n then
            GachaConfig.ClaimDelay = math.clamp(n, 0.05, 10)
        end
        ClaimInput.Text = tostring(GachaConfig.ClaimDelay)
    end))

    -- Card pilihan mode spin: Uang (SpinX10WithMoney) vs Gold/Natal (SpinX10Natal)
    local modeCard = createModernCard(page, 40, 218)
    local modeLbl = Instance.new("TextLabel")
    modeLbl.Size = UDim2.new(1, -130, 1, 0)
    modeLbl.Position = UDim2.new(0, 12, 0, 0)
    modeLbl.BackgroundTransparency = 1
    modeLbl.Font = Enum.Font.GothamBold
    modeLbl.Text = "🎰 Mode Spin x10:"
    modeLbl.TextColor3 = Color3.fromRGB(230, 230, 245)
    modeLbl.TextSize = 10
    modeLbl.TextXAlignment = Enum.TextXAlignment.Left
    modeLbl.Parent = modeCard

    local modeBtn = Instance.new("TextButton")
    modeBtn.Name = "SpinModeBtn"
    modeBtn.Size = UDim2.new(0, 114, 0, 24)
    modeBtn.Position = UDim2.new(1, -124, 0.5, -12)
    modeBtn.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
    modeBtn.BorderSizePixel = 0
    modeBtn.Font = Enum.Font.GothamBold
    modeBtn.Text = "💰 UANG"
    modeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    modeBtn.TextSize = 9.5
    modeBtn.AutoButtonColor = false
    modeBtn.Parent = modeCard
    Instance.new("UICorner", modeBtn).CornerRadius = UDim.new(0, 6)

    local toggleBtn, toggleGrad = createHeroToggle(page, "ToggleBlindboxBtn", "▶  START AUTO GACHA (PAKAI UANG)", -44)

    local function repaint()
        local isGold = (GachaConfig.SpinMode == "GOLD")
        title.Text = isGold and "Auto Gacha Blindbox (x10 Gold)" or "Auto Gacha Blindbox (Pakai Uang)"
        modeBtn.Text = isGold and "🌟 GOLD (NATAL)" or "💰 UANG"
        modeBtn.BackgroundColor3 = isGold and Color3.fromRGB(217, 119, 6) or Color3.fromRGB(16, 185, 129)

        if GachaState.Running then
            toggleGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 211, 153)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 185, 129))
            })
            toggleBtn.Text = isGold and "■  STOP AUTO SPIN x10 GOLD" or "■  STOP AUTO GACHA (RUNNING)"
            badgeText.Text = "● ACTIVE"
            badgeText.TextColor3 = Color3.fromRGB(52, 211, 153)
            badge.BackgroundColor3 = Color3.fromRGB(20, 45, 35)
        else
            toggleGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(244, 63, 94)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(225, 29, 72))
            })
            toggleBtn.Text = isGold and "▶  START AUTO SPIN x10 GOLD" or "▶  START AUTO GACHA (PAKAI UANG)"
            badgeText.Text = "● OFF"
            badgeText.TextColor3 = Color3.fromRGB(160, 165, 185)
            badge.BackgroundColor3 = Color3.fromRGB(30, 33, 46)
        end
    end

    table.insert(Connections, modeBtn.Activated:Connect(function()
        GachaConfig.SpinMode = (GachaConfig.SpinMode == "MONEY") and "GOLD" or "MONEY"
        repaint()
    end))

    B.cb.blindbox = function()
        sub.Text = string.format("Putaran %d | Box %d/10 | Total %d",
            GachaState.CycleCount, GachaState.BoxesOpened, GachaState.TotalOpened)
        resultLbl.Text = string.format("[%s] %s", GachaState.Phase, GachaState.LastResultText)
        repaint()
    end

    table.insert(Connections, toggleBtn.Activated:Connect(function()
        GachaState.Running = not GachaState.Running
        if GachaState.Running then
            B.startGachaWorker()
        else
            B.stopGachaWorker()
        end
        repaint()
    end))

    return page
end)()

-- ========================================================
-- TAB: ANTI-DETECT PAGE
-- ========================================================
local DetectPage = (function()
    local page = Instance.new("Frame")
    page.Name = "DetectPage"
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = ContentFrame

    local statusCard = createModernCard(page, 48, 0)
    local ico = Instance.new("TextLabel")
    ico.Size = UDim2.new(0, 24, 0, 24)
    ico.Position = UDim2.new(0, 12, 0.5, -12)
    ico.BackgroundTransparency = 1
    ico.Font = Enum.Font.GothamBold
    ico.Text = "🛡️"
    ico.TextSize = 16
    ico.Parent = statusCard

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -120, 0, 16)
    title.Position = UDim2.new(0, 42, 0, 8)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.Text = "Anti-Detect System"
    title.TextColor3 = Color3.fromRGB(240, 240, 250)
    title.TextSize = 11
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = statusCard

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, -120, 0, 14)
    sub.Position = UDim2.new(0, 42, 0, 25)
    sub.BackgroundTransparency = 1
    sub.Font = Enum.Font.Gotham
    sub.Text = "Jitter: 0 | Rate-Limited: 0"
    sub.TextColor3 = Color3.fromRGB(140, 145, 165)
    sub.TextSize = 10
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Parent = statusCard

    local badge = Instance.new("Frame")
    badge.Size = UDim2.new(0, 68, 0, 22)
    badge.Position = UDim2.new(1, -78, 0.5, -11)
    badge.BackgroundColor3 = Color3.fromRGB(20, 45, 35)
    badge.BorderSizePixel = 0
    badge.Parent = statusCard
    Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 6)

    local badgeText = Instance.new("TextLabel")
    badgeText.Size = UDim2.new(1, 0, 1, 0)
    badgeText.BackgroundTransparency = 1
    badgeText.Font = Enum.Font.GothamBold
    badgeText.Text = "● ACTIVE"
    badgeText.TextColor3 = Color3.fromRGB(52, 211, 153)
    badgeText.TextSize = 9
    badgeText.Parent = badge

    local function makeToggleCard(posY, labelTxt, defaultVal, onToggle)
        local card = createModernCard(page, 40, posY)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -90, 1, 0)
        lbl.Position = UDim2.new(0, 12, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.Text = labelTxt
        lbl.TextColor3 = Color3.fromRGB(230, 230, 245)
        lbl.TextSize = 10
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = card

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 60, 0, 24)
        btn.Position = UDim2.new(1, -72, 0.5, -12)
        btn.BackgroundColor3 = defaultVal and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(45, 48, 65)
        btn.BorderSizePixel = 0
        btn.Font = Enum.Font.GothamBold
        btn.Text = defaultVal and "ON" or "OFF"
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.TextSize = 10
        btn.AutoButtonColor = false
        btn.Parent = card
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

        table.insert(Connections, btn.Activated:Connect(function()
            local newVal = onToggle()
            btn.Text = newVal and "ON" or "OFF"
            btn.BackgroundColor3 = newVal and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(45, 48, 65)
        end))
        return card, btn
    end

    makeToggleCard(54, "🎲 Jitter Posisi Teleport (±0.6s)", AntiDetect.cfg.TpJitter, function()
        AntiDetect.cfg.TpJitter = not AntiDetect.cfg.TpJitter
        return AntiDetect.cfg.TpJitter
    end)

    makeToggleCard(100, "⏱️ Randomisasi Delay (20-80ms)", AntiDetect.cfg.DelayJitter, function()
        AntiDetect.cfg.DelayJitter = not AntiDetect.cfg.DelayJitter
        return AntiDetect.cfg.DelayJitter
    end)

    makeToggleCard(146, "🔁 Rate Limit Request Server (80ms)", AntiDetect.cfg.RateLimit, function()
        AntiDetect.cfg.RateLimit = not AntiDetect.cfg.RateLimit
        return AntiDetect.cfg.RateLimit
    end)

    local infoCard = createModernCard(page, 58, 192)
    local infoTitle = Instance.new("TextLabel")
    infoTitle.Size = UDim2.new(1, -24, 0, 14)
    infoTitle.Position = UDim2.new(0, 12, 0, 6)
    infoTitle.BackgroundTransparency = 1
    infoTitle.Font = Enum.Font.GothamBold
    infoTitle.Text = "STATUS KEAMANAN"
    infoTitle.TextColor3 = Color3.fromRGB(99, 102, 241)
    infoTitle.TextSize = 9
    infoTitle.TextXAlignment = Enum.TextXAlignment.Left
    infoTitle.Parent = infoCard

    local infoDesc = Instance.new("TextLabel")
    infoDesc.Size = UDim2.new(1, -24, 0, 32)
    infoDesc.Position = UDim2.new(0, 12, 0, 22)
    infoDesc.BackgroundTransparency = 1
    infoDesc.Font = Enum.Font.Gotham
    infoDesc.Text = "Anti-Detect aktif melindungi bot dari deteksi server: TP Jitter mengacak koordinat, delay diacak, dan spam request dibatasi."
    infoDesc.TextColor3 = Color3.fromRGB(160, 165, 185)
    infoDesc.TextSize = 8.5
    infoDesc.TextWrapped = true
    infoDesc.TextXAlignment = Enum.TextXAlignment.Left
    infoDesc.Parent = infoCard

    -- Mode Hemat: matikan total efek visual dekoratif (border berputar, ember, pulsa warna)
    -- supaya HP/perangkat yang kurang kuat tidak ngeframe. Tidak memengaruhi fitur auto apa pun.
    makeToggleCard(254, "⚡ Mode Hemat (Matikan Efek Visual)", PerfState.SaveMode, function()
        PerfState.SaveMode = not PerfState.SaveMode
        if IndoKostDecor then
            if PerfState.SaveMode then
                IndoKostDecor.pause()
                for _, e in ipairs(IndoKostDecor.embers) do
                    e.f.Visible = false
                end
            else
                for _, e in ipairs(IndoKostDecor.embers) do
                    e.f.Visible = true
                end
                IndoKostDecor.play()
            end
        end
        return PerfState.SaveMode
    end)

    local toggleBtn, toggleGrad = createHeroToggle(page, "ToggleDetectBtn", "■  ANTI-DETECT (AKTIF)", -44)
    toggleGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 211, 153)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 185, 129))
    })

    table.insert(Connections, toggleBtn.Activated:Connect(function()
        AntiDetect.cfg.Enabled = not AntiDetect.cfg.Enabled
        local ok = AntiDetect.cfg.Enabled
        if ok then
            toggleGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 211, 153)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 185, 129))
            })
            toggleBtn.Text = "■  ANTI-DETECT (AKTIF)"
            badgeText.Text = "● ACTIVE"
            badgeText.TextColor3 = Color3.fromRGB(52, 211, 153)
            badge.BackgroundColor3 = Color3.fromRGB(20, 45, 35)
        else
            toggleGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(244, 63, 94)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(225, 29, 72))
            })
            toggleBtn.Text = "▶  START ANTI-DETECT"
            badgeText.Text = "● OFF"
            badgeText.TextColor3 = Color3.fromRGB(160, 165, 185)
            badge.BackgroundColor3 = Color3.fromRGB(30, 33, 46)
        end
    end))

    task.spawn(function()
        while isScriptRunning do
            sub.Text = string.format("Jitter: %d | Rate-Limited: %d", AntiDetect.state.JitterCount, AntiDetect.state.BlockCount)
            task.wait(2)
        end
    end)

    return page
end)()

-- ========================================================
-- TAB: AUTO TEMBAK JAM AJAIB PAGE
-- ========================================================
local JamAjaibPage = (function()
    local J = JamAjaibHub
    local Config, State = J.Config, J.State

    local page = Instance.new("Frame")
    page.Name = "JamAjaibPage"
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = ContentFrame

    -- Card 1: Status & Info
    local statusCard = createModernCard(page, 46, 0)
    local ico = Instance.new("TextLabel")
    ico.Size = UDim2.new(0, 24, 0, 24)
    ico.Position = UDim2.new(0, 12, 0.5, -12)
    ico.BackgroundTransparency = 1
    ico.Font = Enum.Font.GothamBold
    ico.Text = "⏰"
    ico.TextSize = 16
    ico.Parent = statusCard

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -120, 0, 16)
    title.Position = UDim2.new(0, 42, 0, 6)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.Text = "Auto Tembak Jam Ajaib"
    title.TextColor3 = Color3.fromRGB(240, 240, 250)
    title.TextSize = 11
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = statusCard

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, -120, 0, 14)
    sub.Position = UDim2.new(0, 42, 0, 24)
    sub.BackgroundTransparency = 1
    sub.Font = Enum.Font.Gotham
    sub.Text = "Lv10: 0 | Lv9: 0 | Tembak: 0"
    sub.TextColor3 = Color3.fromRGB(140, 145, 165)
    sub.TextSize = 9.5
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Parent = statusCard

    local badge = Instance.new("Frame")
    badge.Size = UDim2.new(0, 68, 0, 22)
    badge.Position = UDim2.new(1, -78, 0.5, -11)
    badge.BackgroundColor3 = Color3.fromRGB(30, 33, 46)
    badge.BorderSizePixel = 0
    badge.Parent = statusCard
    Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 6)

    local badgeText = Instance.new("TextLabel")
    badgeText.Size = UDim2.new(1, 0, 1, 0)
    badgeText.BackgroundTransparency = 1
    badgeText.Font = Enum.Font.GothamBold
    badgeText.Text = "● OFF"
    badgeText.TextColor3 = Color3.fromRGB(160, 165, 185)
    badgeText.TextSize = 9
    badgeText.Parent = badge

    -- Helper make toggle card
    local function makeToggleCard(posY, labelTxt, defaultVal, onToggle)
        local card = createModernCard(page, 30, posY)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -90, 1, 0)
        lbl.Position = UDim2.new(0, 10, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.Text = labelTxt
        lbl.TextColor3 = Color3.fromRGB(230, 230, 245)
        lbl.TextSize = 8.5
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = card

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 54, 0, 20)
        btn.Position = UDim2.new(1, -64, 0.5, -10)
        btn.BackgroundColor3 = defaultVal and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(45, 48, 65)
        btn.BorderSizePixel = 0
        btn.Font = Enum.Font.GothamBold
        btn.Text = defaultVal and "ON" or "OFF"
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.TextSize = 9
        btn.AutoButtonColor = false
        btn.Parent = card
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)

        table.insert(Connections, btn.Activated:Connect(function()
            local newVal = onToggle()
            btn.Text = newVal and "ON" or "OFF"
            btn.BackgroundColor3 = newVal and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(45, 48, 65)
        end))
        return card, btn
    end

    makeToggleCard(48, "🎯 Target Kosan Level 10", Config.TargetLv10, function()
        Config.TargetLv10 = not Config.TargetLv10
        return Config.TargetLv10
    end)

    makeToggleCard(80, "🎯 Target Kosan Level 9", Config.TargetLv9, function()
        Config.TargetLv9 = not Config.TargetLv9
        return Config.TargetLv9
    end)

    makeToggleCard(112, "🏠 Hanya Kost Milik Sendiri", Config.OwnKosanOnly, function()
        Config.OwnKosanOnly = not Config.OwnKosanOnly
        return Config.OwnKosanOnly
    end)

    makeToggleCard(144, "🚀 Auto TP ke Depan Kosan", Config.AutoTP, function()
        Config.AutoTP = not Config.AutoTP
        return Config.AutoTP
    end)

    makeToggleCard(176, "👥 Tunggu Ada Penyewa (Lewati Kosong)", Config.WaitTenant, function()
        Config.WaitTenant = not Config.WaitTenant
        return Config.WaitTenant
    end)

    -- Card 7: Setting Delay (Delay Tembak & Delay TP Settle)
    local delayCard = createModernCard(page, 54, 208)

    -- Kolom Kiri: Delay Tembak
    local dShootTitle = Instance.new("TextLabel")
    dShootTitle.Size = UDim2.new(1/3, -10, 0, 12)
    dShootTitle.Position = UDim2.new(0, 8, 0, 4)
    dShootTitle.BackgroundTransparency = 1
    dShootTitle.Font = Enum.Font.GothamBold
    dShootTitle.Text = "⏱️ JEDA KE KOSAN BERIKUTNYA"
    dShootTitle.TextColor3 = Color3.fromRGB(99, 102, 241)
    dShootTitle.TextSize = 8
    dShootTitle.TextXAlignment = Enum.TextXAlignment.Left
    dShootTitle.Parent = delayCard

    local shootBox = Instance.new("Frame")
    shootBox.Size = UDim2.new(1/3, -10, 0, 24)
    shootBox.Position = UDim2.new(0, 8, 0, 20)
    shootBox.BackgroundColor3 = Color3.fromRGB(15, 16, 24)
    shootBox.BorderSizePixel = 0
    shootBox.Parent = delayCard
    Instance.new("UICorner", shootBox).CornerRadius = UDim.new(0, 5)
    local sbStroke = Instance.new("UIStroke", shootBox)
    sbStroke.Color = Color3.fromRGB(42, 46, 66)
    sbStroke.Thickness = 1

    local minusShootBtn = Instance.new("TextButton")
    minusShootBtn.Size = UDim2.new(0, 20, 1, 0)
    minusShootBtn.Position = UDim2.new(0, 0, 0, 0)
    minusShootBtn.BackgroundColor3 = Color3.fromRGB(30, 33, 48)
    minusShootBtn.BorderSizePixel = 0
    minusShootBtn.Font = Enum.Font.GothamBold
    minusShootBtn.Text = "−"
    minusShootBtn.TextColor3 = Color3.fromRGB(200, 205, 230)
    minusShootBtn.TextSize = 12
    minusShootBtn.AutoButtonColor = false
    minusShootBtn.Parent = shootBox
    Instance.new("UICorner", minusShootBtn).CornerRadius = UDim.new(0, 4)

    local plusShootBtn = Instance.new("TextButton")
    plusShootBtn.Size = UDim2.new(0, 20, 1, 0)
    plusShootBtn.Position = UDim2.new(1, -20, 0, 0)
    plusShootBtn.BackgroundColor3 = Color3.fromRGB(30, 33, 48)
    plusShootBtn.BorderSizePixel = 0
    plusShootBtn.Font = Enum.Font.GothamBold
    plusShootBtn.Text = "+"
    plusShootBtn.TextColor3 = Color3.fromRGB(200, 205, 230)
    plusShootBtn.TextSize = 12
    plusShootBtn.AutoButtonColor = false
    plusShootBtn.Parent = shootBox
    Instance.new("UICorner", plusShootBtn).CornerRadius = UDim.new(0, 4)

    local shootInput = Instance.new("TextBox")
    shootInput.Size = UDim2.new(1, -44, 1, 0)
    shootInput.Position = UDim2.new(0, 22, 0, 0)
    shootInput.BackgroundTransparency = 1
    shootInput.Font = Enum.Font.GothamBold
    shootInput.Text = string.format("%.2f", Config.ShootDelay)
    shootInput.TextColor3 = Color3.fromRGB(245, 245, 255)
    shootInput.TextSize = 9
    shootInput.ClearTextOnFocus = false
    shootInput.Parent = shootBox

    table.insert(Connections, minusShootBtn.Activated:Connect(function()
        Config.ShootDelay = math.clamp(math.round((Config.ShootDelay - 0.05) * 100) / 100, 0.05, 10.0)
        shootInput.Text = string.format("%.2f", Config.ShootDelay)
    end))

    table.insert(Connections, plusShootBtn.Activated:Connect(function()
        Config.ShootDelay = math.clamp(math.round((Config.ShootDelay + 0.05) * 100) / 100, 0.05, 10.0)
        shootInput.Text = string.format("%.2f", Config.ShootDelay)
    end))

    table.insert(Connections, shootInput.FocusLost:Connect(function()
        local val = tonumber(shootInput.Text)
        if val and val >= 0.05 then
            Config.ShootDelay = math.clamp(val, 0.05, 60.0)
        end
        shootInput.Text = string.format("%.2f", Config.ShootDelay)
    end))

    -- Kolom Kanan: Delay TP Settle
    local dTpTitle = Instance.new("TextLabel")
    dTpTitle.Size = UDim2.new(1/3, -10, 0, 12)
    dTpTitle.Position = UDim2.new(1/3, 3, 0, 4)
    dTpTitle.BackgroundTransparency = 1
    dTpTitle.Font = Enum.Font.GothamBold
    dTpTitle.Text = "🚀 TP SETTLE (DTK)"
    dTpTitle.TextColor3 = Color3.fromRGB(99, 102, 241)
    dTpTitle.TextSize = 8
    dTpTitle.TextXAlignment = Enum.TextXAlignment.Left
    dTpTitle.Parent = delayCard

    local tpBox = Instance.new("Frame")
    tpBox.Size = UDim2.new(1/3, -10, 0, 24)
    tpBox.Position = UDim2.new(1/3, 3, 0, 20)
    tpBox.BackgroundColor3 = Color3.fromRGB(15, 16, 24)
    tpBox.BorderSizePixel = 0
    tpBox.Parent = delayCard
    Instance.new("UICorner", tpBox).CornerRadius = UDim.new(0, 5)
    local tbStroke = Instance.new("UIStroke", tpBox)
    tbStroke.Color = Color3.fromRGB(42, 46, 66)
    tbStroke.Thickness = 1

    local minusTpBtn = Instance.new("TextButton")
    minusTpBtn.Size = UDim2.new(0, 20, 1, 0)
    minusTpBtn.Position = UDim2.new(0, 0, 0, 0)
    minusTpBtn.BackgroundColor3 = Color3.fromRGB(30, 33, 48)
    minusTpBtn.BorderSizePixel = 0
    minusTpBtn.Font = Enum.Font.GothamBold
    minusTpBtn.Text = "−"
    minusTpBtn.TextColor3 = Color3.fromRGB(200, 205, 230)
    minusTpBtn.TextSize = 12
    minusTpBtn.AutoButtonColor = false
    minusTpBtn.Parent = tpBox
    Instance.new("UICorner", minusTpBtn).CornerRadius = UDim.new(0, 4)

    local plusTpBtn = Instance.new("TextButton")
    plusTpBtn.Size = UDim2.new(0, 20, 1, 0)
    plusTpBtn.Position = UDim2.new(1, -20, 0, 0)
    plusTpBtn.BackgroundColor3 = Color3.fromRGB(30, 33, 48)
    plusTpBtn.BorderSizePixel = 0
    plusTpBtn.Font = Enum.Font.GothamBold
    plusTpBtn.Text = "+"
    plusTpBtn.TextColor3 = Color3.fromRGB(200, 205, 230)
    plusTpBtn.TextSize = 12
    plusTpBtn.AutoButtonColor = false
    plusTpBtn.Parent = tpBox
    Instance.new("UICorner", plusTpBtn).CornerRadius = UDim.new(0, 4)

    local tpInput = Instance.new("TextBox")
    tpInput.Size = UDim2.new(1, -44, 1, 0)
    tpInput.Position = UDim2.new(0, 22, 0, 0)
    tpInput.BackgroundTransparency = 1
    tpInput.Font = Enum.Font.GothamBold
    tpInput.Text = string.format("%.2f", Config.TpSettleDelay)
    tpInput.TextColor3 = Color3.fromRGB(245, 245, 255)
    tpInput.TextSize = 9
    tpInput.ClearTextOnFocus = false
    tpInput.Parent = tpBox

    table.insert(Connections, minusTpBtn.Activated:Connect(function()
        Config.TpSettleDelay = math.clamp(math.round((Config.TpSettleDelay - 0.05) * 100) / 100, 0.02, 5.0)
        tpInput.Text = string.format("%.2f", Config.TpSettleDelay)
    end))

    table.insert(Connections, plusTpBtn.Activated:Connect(function()
        Config.TpSettleDelay = math.clamp(math.round((Config.TpSettleDelay + 0.05) * 100) / 100, 0.02, 5.0)
        tpInput.Text = string.format("%.2f", Config.TpSettleDelay)
    end))

    table.insert(Connections, tpInput.FocusLost:Connect(function()
        local val = tonumber(tpInput.Text)
        if val and val >= 0.02 then
            Config.TpSettleDelay = math.clamp(val, 0.02, 10.0)
        end
        tpInput.Text = string.format("%.2f", Config.TpSettleDelay)
    end))

    -- Kolom Ketiga: Delay Lempar (sebelum jam ajaib dilempar)
    local dThrowTitle = Instance.new("TextLabel")
    dThrowTitle.Size = UDim2.new(1/3, -10, 0, 12)
    dThrowTitle.Position = UDim2.new(2/3, -2, 0, 4)
    dThrowTitle.BackgroundTransparency = 1
    dThrowTitle.Font = Enum.Font.GothamBold
    dThrowTitle.Text = "🎯 DELAY LEMPAR (DTK)"
    dThrowTitle.TextColor3 = Color3.fromRGB(99, 102, 241)
    dThrowTitle.TextSize = 8
    dThrowTitle.TextXAlignment = Enum.TextXAlignment.Left
    dThrowTitle.Parent = delayCard

    local throwBox = Instance.new("Frame")
    throwBox.Size = UDim2.new(1/3, -10, 0, 24)
    throwBox.Position = UDim2.new(2/3, -2, 0, 20)
    throwBox.BackgroundColor3 = Color3.fromRGB(15, 16, 24)
    throwBox.BorderSizePixel = 0
    throwBox.Parent = delayCard
    Instance.new("UICorner", throwBox).CornerRadius = UDim.new(0, 5)
    local thStroke = Instance.new("UIStroke", throwBox)
    thStroke.Color = Color3.fromRGB(42, 46, 66)
    thStroke.Thickness = 1

    local minusThrowBtn = Instance.new("TextButton")
    minusThrowBtn.Size = UDim2.new(0, 20, 1, 0)
    minusThrowBtn.Position = UDim2.new(0, 0, 0, 0)
    minusThrowBtn.BackgroundColor3 = Color3.fromRGB(30, 33, 48)
    minusThrowBtn.BorderSizePixel = 0
    minusThrowBtn.Font = Enum.Font.GothamBold
    minusThrowBtn.Text = "−"
    minusThrowBtn.TextColor3 = Color3.fromRGB(200, 205, 230)
    minusThrowBtn.TextSize = 12
    minusThrowBtn.AutoButtonColor = false
    minusThrowBtn.Parent = throwBox
    Instance.new("UICorner", minusThrowBtn).CornerRadius = UDim.new(0, 4)

    local plusThrowBtn = Instance.new("TextButton")
    plusThrowBtn.Size = UDim2.new(0, 20, 1, 0)
    plusThrowBtn.Position = UDim2.new(1, -20, 0, 0)
    plusThrowBtn.BackgroundColor3 = Color3.fromRGB(30, 33, 48)
    plusThrowBtn.BorderSizePixel = 0
    plusThrowBtn.Font = Enum.Font.GothamBold
    plusThrowBtn.Text = "+"
    plusThrowBtn.TextColor3 = Color3.fromRGB(200, 205, 230)
    plusThrowBtn.TextSize = 12
    plusThrowBtn.AutoButtonColor = false
    plusThrowBtn.Parent = throwBox
    Instance.new("UICorner", plusThrowBtn).CornerRadius = UDim.new(0, 4)

    local throwInput = Instance.new("TextBox")
    throwInput.Size = UDim2.new(1, -44, 1, 0)
    throwInput.Position = UDim2.new(0, 22, 0, 0)
    throwInput.BackgroundTransparency = 1
    throwInput.Font = Enum.Font.GothamBold
    throwInput.Text = string.format("%.2f", Config.ThrowDelay)
    throwInput.TextColor3 = Color3.fromRGB(245, 245, 255)
    throwInput.TextSize = 9
    throwInput.ClearTextOnFocus = false
    throwInput.Parent = throwBox

    table.insert(Connections, minusThrowBtn.Activated:Connect(function()
        Config.ThrowDelay = math.clamp(math.round((Config.ThrowDelay - 0.05) * 100) / 100, 0, 30.0)
        throwInput.Text = string.format("%.2f", Config.ThrowDelay)
    end))

    table.insert(Connections, plusThrowBtn.Activated:Connect(function()
        Config.ThrowDelay = math.clamp(math.round((Config.ThrowDelay + 0.05) * 100) / 100, 0, 30.0)
        throwInput.Text = string.format("%.2f", Config.ThrowDelay)
    end))

    table.insert(Connections, throwInput.FocusLost:Connect(function()
        local val = tonumber(throwInput.Text)
        if val and val >= 0 then
            Config.ThrowDelay = math.clamp(val, 0, 30.0)
        end
        throwInput.Text = string.format("%.2f", Config.ThrowDelay)
    end))

    -- Card 8: Log Riwayat Terakhir
    local resultCard = createModernCard(page, 40, 264)
    local resTitle = Instance.new("TextLabel")
    resTitle.Size = UDim2.new(1, -24, 0, 11)
    resTitle.Position = UDim2.new(0, 10, 0, 2)
    resTitle.BackgroundTransparency = 1
    resTitle.Font = Enum.Font.GothamBold
    resTitle.Text = "RIWAYAT TEMBAK TERAKHIR"
    resTitle.TextColor3 = Color3.fromRGB(99, 102, 241)
    resTitle.TextSize = 7.5
    resTitle.TextXAlignment = Enum.TextXAlignment.Left
    resTitle.Parent = resultCard

    local resDesc = Instance.new("TextLabel")
    resDesc.Size = UDim2.new(1, -24, 0, 22)
    resDesc.Position = UDim2.new(0, 10, 0, 14)
    resDesc.BackgroundTransparency = 1
    resDesc.Font = Enum.Font.Gotham
    resDesc.Text = "Belum ada tembakan. Tekan START untuk mulai."
    resDesc.TextColor3 = Color3.fromRGB(160, 165, 185)
    resDesc.TextSize = 7.5
    resDesc.TextWrapped = true
    resDesc.TextXAlignment = Enum.TextXAlignment.Left
    resDesc.Parent = resultCard

    local toggleBtn, toggleGrad = createHeroToggle(page, "ToggleJamBtn", "▶  START AUTO TEMBAK JAM AJAIB", -44)

    local function repaint()
        if State.Running then
            toggleGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 211, 153)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 185, 129))
            })
            toggleBtn.Text = "■  STOP AUTO TEMBAK (RUNNING)"
            badgeText.Text = "● ACTIVE"
            badgeText.TextColor3 = Color3.fromRGB(52, 211, 153)
            badge.BackgroundColor3 = Color3.fromRGB(20, 45, 35)
        else
            toggleGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(244, 63, 94)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(225, 29, 72))
            })
            toggleBtn.Text = "▶  START AUTO TEMBAK JAM AJAIB"
            badgeText.Text = "● OFF"
            badgeText.TextColor3 = Color3.fromRGB(160, 165, 185)
            badge.BackgroundColor3 = Color3.fromRGB(30, 33, 46)
        end
    end

    J.cb.update = function()
        if State.WaitingTenant then
            sub.Text = string.format("Lv10: %d | Lv9: %d | ⏳ Menunggu Penyewa...", State.DetectedLv10, State.DetectedLv9)
        else
            sub.Text = string.format("Lv10: %d | Lv9: %d | Tembak: %d", State.DetectedLv10, State.DetectedLv9, State.ShotCount)
        end
        resDesc.Text = string.format("Target: %s | Status: %s | Sukses: %d/%d", State.LastTarget, State.LastResult, State.SuccessCount, State.ShotCount)
        repaint()
    end

    table.insert(Connections, toggleBtn.Activated:Connect(function()
        State.Running = not State.Running
        if State.Running then
            J.startWorker()
        else
            J.stopWorker()
        end
        repaint()
    end))

    return page
end)()

-- ========================================================
-- TAB: AUTO TP KADO JATUH SANTA PAGE
-- ========================================================
local KadoSantaPage = (function()
    local K = KadoSantaHub
    local Config, State = K.Config, K.State

    local page = Instance.new("Frame")
    page.Name = "KadoSantaPage"
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = ContentFrame

    -- Area isi yang bisa di-scroll (tombol START tetap di bawah, di luar scroll)
    local body = Instance.new("ScrollingFrame")
    body.Name = "KadoBody"
    body.Size = UDim2.new(1, 0, 1, -52)
    body.Position = UDim2.new(0, 0, 0, 0)
    body.BackgroundTransparency = 1
    body.BorderSizePixel = 0
    body.ScrollBarThickness = 3
    body.ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241)
    body.ScrollingDirection = Enum.ScrollingDirection.Y
    body.CanvasSize = UDim2.new(0, 0, 0, 0)
    body.AutomaticCanvasSize = Enum.AutomaticSize.Y
    body.Parent = page

    -- Card 1: Status
    local statusCard = createModernCard(body, 48, 0)
    local ico = Instance.new("TextLabel")
    ico.Size = UDim2.new(0, 24, 0, 24)
    ico.Position = UDim2.new(0, 12, 0.5, -12)
    ico.BackgroundTransparency = 1
    ico.Font = Enum.Font.GothamBold
    ico.Text = "🎅"
    ico.TextSize = 16
    ico.Parent = statusCard

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -120, 0, 16)
    title.Position = UDim2.new(0, 42, 0, 8)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.Text = "Auto TP Kado Jatuh Santa"
    title.TextColor3 = Color3.fromRGB(240, 240, 250)
    title.TextSize = 11
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = statusCard

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, -120, 0, 14)
    sub.Position = UDim2.new(0, 42, 0, 25)
    sub.BackgroundTransparency = 1
    sub.Font = Enum.Font.Gotham
    sub.Text = "Terdeteksi: 0 | Diambil: 0"
    sub.TextColor3 = Color3.fromRGB(140, 145, 165)
    sub.TextSize = 10
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Parent = statusCard

    local badge = Instance.new("Frame")
    badge.Size = UDim2.new(0, 68, 0, 22)
    badge.Position = UDim2.new(1, -78, 0.5, -11)
    badge.BackgroundColor3 = Color3.fromRGB(30, 33, 46)
    badge.BorderSizePixel = 0
    badge.Parent = statusCard
    Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 6)

    local badgeText = Instance.new("TextLabel")
    badgeText.Size = UDim2.new(1, 0, 1, 0)
    badgeText.BackgroundTransparency = 1
    badgeText.Font = Enum.Font.GothamBold
    badgeText.Text = "● OFF"
    badgeText.TextColor3 = Color3.fromRGB(160, 165, 185)
    badgeText.TextSize = 9
    badgeText.Parent = badge

    local function makeToggleCard(posY, labelTxt, defaultVal, onToggle)
        local card = createModernCard(body, 40, posY)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -90, 1, 0)
        lbl.Position = UDim2.new(0, 12, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.Text = labelTxt
        lbl.TextColor3 = Color3.fromRGB(230, 230, 245)
        lbl.TextSize = 10
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = card

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 60, 0, 24)
        btn.Position = UDim2.new(1, -72, 0.5, -12)
        btn.BackgroundColor3 = defaultVal and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(45, 48, 65)
        btn.BorderSizePixel = 0
        btn.Font = Enum.Font.GothamBold
        btn.Text = defaultVal and "ON" or "OFF"
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.TextSize = 10
        btn.AutoButtonColor = false
        btn.Parent = card
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

        table.insert(Connections, btn.Activated:Connect(function()
            local newVal = onToggle()
            btn.Text = newVal and "ON" or "OFF"
            btn.BackgroundColor3 = newVal and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(45, 48, 65)
        end))
        return card, btn
    end

    makeToggleCard(54, "🔍 Scan Workspace (Kado_1 .. Kado_100)", Config.FallbackScan, function()
        Config.FallbackScan = not Config.FallbackScan
        return Config.FallbackScan
    end)

    makeToggleCard(100, "⚡ Auto Ambil / Trigger Prompt", Config.AutoPrompt, function()
        Config.AutoPrompt = not Config.AutoPrompt
        return Config.AutoPrompt
    end)

    makeToggleCard(146, "⏳ Tunggu Kado Jatuh Dulu", Config.WaitLanding, function()
        Config.WaitLanding = not Config.WaitLanding
        return Config.WaitLanding
    end)

    makeToggleCard(192, "↩ Auto Balik ke Posisi Semula", Config.AutoReturn, function()
        Config.AutoReturn = not Config.AutoReturn
        if not Config.AutoReturn then State.ReturnCFrame = nil end
        return Config.AutoReturn
    end)

    makeToggleCard(238, "🚜 Auto Naik Traktor Saat Ambil Kado", Config.AutoTraktor, function()
        Config.AutoTraktor = not Config.AutoTraktor
        return Config.AutoTraktor
    end)

    makeToggleCard(284, "🛡 Anti Gameplay Pause", Config.AntiPause, function()
        Config.AntiPause = not Config.AntiPause
        return Config.AntiPause
    end)

    -- Card Log Status
    local logCard = createModernCard(body, 56, 330)
    local logTitle = Instance.new("TextLabel")
    logTitle.Size = UDim2.new(1, -24, 0, 14)
    logTitle.Position = UDim2.new(0, 12, 0, 6)
    logTitle.BackgroundTransparency = 1
    logTitle.Font = Enum.Font.GothamBold
    logTitle.Text = "STATUS DETEKSI KADO SANTA"
    logTitle.TextColor3 = Color3.fromRGB(99, 102, 241)
    logTitle.TextSize = 8.5
    logTitle.TextXAlignment = Enum.TextXAlignment.Left
    logTitle.Parent = logCard

    local logDesc = Instance.new("TextLabel")
    logDesc.Size = UDim2.new(1, -24, 0, 30)
    logDesc.Position = UDim2.new(0, 12, 0, 22)
    logDesc.BackgroundTransparency = 1
    logDesc.Font = Enum.Font.Gotham
    logDesc.Text = State.LastStatus
    logDesc.TextColor3 = Color3.fromRGB(180, 185, 205)
    logDesc.TextSize = 9
    logDesc.TextWrapped = true
    logDesc.TextXAlignment = Enum.TextXAlignment.Left
    logDesc.TextYAlignment = Enum.TextYAlignment.Top
    logDesc.Parent = logCard

    -- ========================================================
    -- SETTINGAN DELAY (tombol - / + atau ketik angka langsung)
    -- ========================================================
    local delayHeader = Instance.new("TextLabel")
    delayHeader.Size = UDim2.new(1, -8, 0, 14)
    delayHeader.Position = UDim2.new(0, 4, 0, 392)
    delayHeader.BackgroundTransparency = 1
    delayHeader.Font = Enum.Font.GothamBold
    delayHeader.Text = "⏱  SETTINGAN DELAY (detik)"
    delayHeader.TextColor3 = Color3.fromRGB(99, 102, 241)
    delayHeader.TextSize = 9
    delayHeader.TextXAlignment = Enum.TextXAlignment.Left
    delayHeader.Parent = body

    local delayDefaults = {}
    local delayRefreshers = {}

    local function makeDelayRow(posY, labelTxt, key, step, minV, maxV)
        delayDefaults[key] = Config[key]
        local card = createModernCard(body, 34, posY)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -130, 1, 0)
        lbl.Position = UDim2.new(0, 12, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.Text = labelTxt
        lbl.TextColor3 = Color3.fromRGB(230, 230, 245)
        lbl.TextSize = 9.5
        lbl.TextWrapped = true
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = card

        local function styleBtn(b)
            b.BackgroundColor3 = Color3.fromRGB(45, 48, 65)
            b.BorderSizePixel = 0
            b.Font = Enum.Font.GothamBold
            b.TextColor3 = Color3.fromRGB(255, 255, 255)
            b.TextSize = 13
            b.AutoButtonColor = true
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        end

        local minus = Instance.new("TextButton")
        minus.Size = UDim2.new(0, 26, 0, 22)
        minus.Position = UDim2.new(1, -116, 0.5, -11)
        minus.Text = "–"
        styleBtn(minus)
        minus.Parent = card

        local box = Instance.new("TextBox")
        box.Size = UDim2.new(0, 50, 0, 22)
        box.Position = UDim2.new(1, -88, 0.5, -11)
        box.BackgroundColor3 = Color3.fromRGB(30, 33, 46)
        box.BorderSizePixel = 0
        box.Font = Enum.Font.GothamBold
        box.TextColor3 = Color3.fromRGB(52, 211, 153)
        box.TextSize = 10
        box.ClearTextOnFocus = false
        box.Text = string.format("%.2f", Config[key])
        box.Parent = card
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

        local plus = Instance.new("TextButton")
        plus.Size = UDim2.new(0, 26, 0, 22)
        plus.Position = UDim2.new(1, -34, 0.5, -11)
        plus.Text = "+"
        styleBtn(plus)
        plus.Parent = card

        local function setVal(v)
            v = math.clamp(math.floor(v * 100 + 0.5) / 100, minV, maxV)
            Config[key] = v
            box.Text = string.format("%.2f", v)
        end

        table.insert(Connections, minus.Activated:Connect(function() setVal(Config[key] - step) end))
        table.insert(Connections, plus.Activated:Connect(function() setVal(Config[key] + step) end))
        table.insert(Connections, box.FocusLost:Connect(function()
            local n = tonumber(box.Text)
            if n then setVal(n) else box.Text = string.format("%.2f", Config[key]) end
        end))
        table.insert(delayRefreshers, function() box.Text = string.format("%.2f", Config[key]) end)
    end

    makeDelayRow(410, "Delay setelah TP ke kado",              "TpSettleDelay",        0.05, 0,    3)
    makeDelayRow(448, "Delay tunggu kado diam / mendarat",     "LandStableTime",       0.05, 0.05, 3)
    makeDelayRow(486, "Delay naik traktor lagi (setelah ambil)","BoardAfterTakenDelay", 0.1,  0,    5)
    makeDelayRow(524, "Batas tunggu kado terambil",            "PickupWait",           0.5,  0.5,  15)
    makeDelayRow(562, "Delay balik ke posisi awal (mode idle)","ReturnDelay",          0.25, 0,    10)
    makeDelayRow(600, "Interval cek kado",                     "LoopInterval",         0.05, 0.05, 2)

    local resetCard = createModernCard(body, 34, 638)
    local resetBtn = Instance.new("TextButton")
    resetBtn.Size = UDim2.new(1, -24, 0, 24)
    resetBtn.Position = UDim2.new(0, 12, 0.5, -12)
    resetBtn.BackgroundColor3 = Color3.fromRGB(45, 48, 65)
    resetBtn.BorderSizePixel = 0
    resetBtn.Font = Enum.Font.GothamBold
    resetBtn.Text = "↺  Reset Semua Delay ke Default"
    resetBtn.TextColor3 = Color3.fromRGB(230, 230, 245)
    resetBtn.TextSize = 10
    resetBtn.AutoButtonColor = true
    resetBtn.Parent = resetCard
    Instance.new("UICorner", resetBtn).CornerRadius = UDim.new(0, 6)
    table.insert(Connections, resetBtn.Activated:Connect(function()
        for k, v in pairs(delayDefaults) do Config[k] = v end
        for _, f in ipairs(delayRefreshers) do f() end
    end))

    -- ruang kosong di akhir area scroll
    local pad = Instance.new("Frame")
    pad.Size = UDim2.new(1, 0, 0, 8)
    pad.Position = UDim2.new(0, 0, 0, 680)
    pad.BackgroundTransparency = 1
    pad.Parent = body

    local toggleBtn, toggleGrad = createHeroToggle(page, "ToggleKadoBtn", "▶  START AUTO TP KADO JATUH", -44)

    local function repaint()
        if State.Running then
            toggleGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 211, 153)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 185, 129))
            })
            toggleBtn.Text = "■  STOP AUTO TP KADO (RUNNING)"
            badgeText.Text = "● ACTIVE"
            badgeText.TextColor3 = Color3.fromRGB(52, 211, 153)
            badge.BackgroundColor3 = Color3.fromRGB(20, 45, 35)
        else
            toggleGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(244, 63, 94)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(225, 29, 72))
            })
            toggleBtn.Text = "▶  START AUTO TP KADO JATUH"
            badgeText.Text = "● OFF"
            badgeText.TextColor3 = Color3.fromRGB(160, 165, 185)
            badge.BackgroundColor3 = Color3.fromRGB(30, 33, 46)
        end
    end

    K.cb.update = function()
        sub.Text = string.format("Terdeteksi: %d | Diambil: %d | Last: %s", State.DetectedCount, State.TakenCount, State.LastKado)
        logDesc.Text = State.LastStatus
        repaint()
    end

    table.insert(Connections, toggleBtn.Activated:Connect(function()
        State.Running = not State.Running
        if State.Running then
            K.startWorker()
        else
            K.stopWorker()
        end
        repaint()
    end))

    return page
end)()

-- ========================================================
-- FOOTER BAR [JJK THEME]
-- ========================================================
local Footer = Instance.new("Frame")
Footer.Name = "Footer"
Footer.Size = UDim2.new(1, 0, 0, 22)
Footer.Position = UDim2.new(0, 0, 1, -22)
Footer.BackgroundColor3 = Color3.fromRGB(10, 4, 14)
Footer.BorderSizePixel = 0
Footer.Parent = MainFrame

local FooterStroke = Instance.new("UIStroke", Footer)
FooterStroke.Color = Color3.fromRGB(100, 15, 25)
FooterStroke.Thickness = 1

local FooterLabel = Instance.new("TextLabel")
FooterLabel.Size = UDim2.new(1, -120, 1, 0)
FooterLabel.BackgroundTransparency = 1
FooterLabel.Font = Enum.Font.GothamBold
FooterLabel.Text = "⚔ 呪術廻戦  •  smith ganteng  •  呪術廻戦 ⚔"
FooterLabel.TextColor3 = Color3.fromRGB(180, 20, 40)
FooterLabel.TextSize = 10
FooterLabel.Parent = Footer

-- Indikator FPS & ping (live)
local StatsLabel = Instance.new("TextLabel")
StatsLabel.Name = "StatsLabel"
StatsLabel.Size = UDim2.new(0, 112, 1, 0)
StatsLabel.Position = UDim2.new(1, -118, 0, 0)
StatsLabel.BackgroundTransparency = 1
StatsLabel.Font = Enum.Font.GothamBold
StatsLabel.Text = "● -- FPS  •  -- ms"
StatsLabel.TextColor3 = Color3.fromRGB(220, 160, 50)
StatsLabel.TextSize = 9
StatsLabel.TextXAlignment = Enum.TextXAlignment.Right
StatsLabel.Parent = Footer

do
    local RunService = game:GetService("RunService")
    local frames, lastTick = 0, os.clock()
    table.insert(Connections, RunService.Heartbeat:Connect(function()
        frames += 1
        local now = os.clock()
        if now - lastTick < 0.5 then return end
        local fps = math.floor(frames / (now - lastTick) + 0.5)
        frames, lastTick = 0, now

        local ping = "--"
        pcall(function()
            ping = tostring(math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5))
        end)

        local good = fps >= 45
        StatsLabel.TextColor3 = good and Color3.fromRGB(110, 230, 160) or Color3.fromRGB(255, 190, 70)
        StatsLabel.Text = string.format("● %d FPS  •  %s ms", fps, ping)
    end))
end

-- -- ========================================================
-- TAB SWITCHING ANIMATION
-- ========================================================
local TAB_MAP = {
    Plant = { page = PlantPage, btn = TabPlantBtn },
    Clean = { page = CleanPage, btn = TabCleanBtn },
    Tenant = { page = TenantPage, btn = TabTenantBtn },
    Afk   = { page = AfkPage,   btn = TabAfkBtn },
    Ternak = { page = TernakPage, btn = TabTernakBtn },
    Domba = { page = DombaPage, btn = createTabPill("🐑  DOMBA") },
    Blindbox = { page = BlindboxPage, btn = createTabPill("🎁  BLINDBOX") },
    Detect   = { page = DetectPage,   btn = createTabPill("🛡️  DETECT") },
    Jam      = { page = JamAjaibPage, btn = createTabPill("⏰  JAM AJAIB") },
    Kado     = { page = KadoSantaPage, btn = createTabPill("🎅  KADO") },
}

-- Tab SEWA, AFK & DETECT disembunyikan dari UI (tombol toggle-nya dihapus).
-- Fiturnya tetap AUTO ON saat skrip dijalankan:
--   * SEWA   : Auto Acc Penyewa + Auto Spin dinyalakan di blok TenantPage
--   * AFK    : toggleAntiAfk() dipanggil otomatis saat load
--   * DETECT : AntiDetect.cfg (Enabled/TpJitter/DelayJitter/RateLimit) default true
for _, key in ipairs({ "Tenant", "Afk", "Detect" }) do
    TAB_MAP[key].btn.Visible = false
end
TabBar.CanvasSize = UDim2.new(0, 0, 0, 7 * 36 + 10) -- 10 tab - 3 tersembunyi = 7

local function switchTab(tab)
    for name, entry in pairs(TAB_MAP) do
        local active = (name == tab)

        -- Halaman yang baru aktif meluncur masuk dari kanan
        if active and not entry.page.Visible then
            entry.page.Position = UDim2.new(0, 18, 0, 0)
            TweenService:Create(entry.page, TWEEN_SMOOTH, { Position = UDim2.new(0, 0, 0, 0) }):Play()
        end
        entry.page.Visible = active

        TweenService:Create(entry.btn, TWEEN_SMOOTH, {
            BackgroundColor3 = active and TAB_ACTIVE_BG or TAB_INACTIVE_BG,
            TextColor3 = active and TAB_ACTIVE_TXT or TAB_INACTIVE_TXT
        }):Play()

        local accent = entry.btn:FindFirstChild("Accent")
        if accent then
            TweenService:Create(accent, TWEEN_SMOOTH, { BackgroundTransparency = active and 0 or 1 }):Play()
        end
    end
end

-- Default active tab
switchTab("Plant")

table.insert(Connections, TabPlantBtn.Activated:Connect(function() switchTab("Plant") end))
table.insert(Connections, TabCleanBtn.Activated:Connect(function() switchTab("Clean") end))
table.insert(Connections, TabTenantBtn.Activated:Connect(function() switchTab("Tenant") end))
table.insert(Connections, TabAfkBtn.Activated:Connect(function() switchTab("Afk") end))
table.insert(Connections, TabTernakBtn.Activated:Connect(function() switchTab("Ternak") end))
table.insert(Connections, TAB_MAP.Domba.btn.Activated:Connect(function() switchTab("Domba") end))
table.insert(Connections, TAB_MAP.Blindbox.btn.Activated:Connect(function() switchTab("Blindbox") end))
table.insert(Connections, TAB_MAP.Detect.btn.Activated:Connect(function() switchTab("Detect") end))
table.insert(Connections, TAB_MAP.Jam.btn.Activated:Connect(function() switchTab("Jam") end))
table.insert(Connections, TAB_MAP.Kado.btn.Activated:Connect(function() switchTab("Kado") end))

-- ========================================================
-- LOGIC HANDLERS & ANIMATIONS
-- ========================================================

-- Update Lahan Stepper UI
local function updateLahanDisplay()
    local name = LAHAN_CATEGORIES[currentLahanIndex]
    local plots = LAHAN_PRESETS[name] or {}
    LahanDisplayBtn.Text = "📍 " .. name .. " (" .. #plots .. " Plots)"
    PlantSubStatus.Text = string.format("Plot Terpilih: %d Titik Koordinat", #plots)
end

table.insert(Connections, PrevLahanBtn.Activated:Connect(function()
    currentLahanIndex = currentLahanIndex - 1
    if currentLahanIndex < 1 then currentLahanIndex = #LAHAN_CATEGORIES end
    updateLahanDisplay()
end))

table.insert(Connections, NextLahanBtn.Activated:Connect(function()
    currentLahanIndex = currentLahanIndex + 1
    if currentLahanIndex > #LAHAN_CATEGORIES then currentLahanIndex = 1 end
    updateLahanDisplay()
end))

table.insert(Connections, LahanDisplayBtn.Activated:Connect(function()
    currentLahanIndex = currentLahanIndex + 1
    if currentLahanIndex > #LAHAN_CATEGORIES then currentLahanIndex = 1 end
    updateLahanDisplay()
end))

-- Toggle Auto TP Button (Plant)
table.insert(Connections, TpPlantBtn.Activated:Connect(function()
    PlantConfig.USE_TELEPORT = not PlantConfig.USE_TELEPORT
    local col = PlantConfig.USE_TELEPORT and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(45, 48, 65)
    TweenService:Create(TpPlantBtn, TWEEN_FAST, { BackgroundColor3 = col }):Play()
    TpPlantBtn.Text = PlantConfig.USE_TELEPORT and "ON" or "OFF"
end))

-- Setting Delay Auto Nanam Listeners
table.insert(Connections, MinusPlantBtn.Activated:Connect(function()
    PlantConfig.INTER_ACTION_DELAY = math.max(0.01, math.round((PlantConfig.INTER_ACTION_DELAY - 0.05) * 100) / 100)
    PlantDelayInput.Text = string.format("%.2f", PlantConfig.INTER_ACTION_DELAY)
    print(string.format("[AutoFarm] Delay nanam diset ke %.2fs", PlantConfig.INTER_ACTION_DELAY))
end))

table.insert(Connections, PlusPlantBtn.Activated:Connect(function()
    PlantConfig.INTER_ACTION_DELAY = math.round((PlantConfig.INTER_ACTION_DELAY + 0.05) * 100) / 100
    PlantDelayInput.Text = string.format("%.2f", PlantConfig.INTER_ACTION_DELAY)
    print(string.format("[AutoFarm] Delay nanam diset ke %.2fs", PlantConfig.INTER_ACTION_DELAY))
end))

table.insert(Connections, PlantDelayInput.FocusLost:Connect(function()
    local val = tonumber(PlantDelayInput.Text)
    if val and val >= 0 then
        PlantConfig.INTER_ACTION_DELAY = val
        PlantDelayInput.Text = tostring(val)
        print(string.format("[AutoFarm] Delay nanam diset ke %.3fs", val))
    else
        PlantDelayInput.Text = tostring(PlantConfig.INTER_ACTION_DELAY)
    end
end))

-- Setting Delay TP Plot Listeners
table.insert(Connections, MinusTpBtn.Activated:Connect(function()
    PlantConfig.TP_SETTLE_DELAY = math.max(0, math.round((PlantConfig.TP_SETTLE_DELAY - 0.01) * 100) / 100)
    PlantTpDelayInput.Text = string.format("%.2f", PlantConfig.TP_SETTLE_DELAY)
    print(string.format("[AutoFarm] Delay TP plot diset ke %.2fs", PlantConfig.TP_SETTLE_DELAY))
end))

table.insert(Connections, PlusTpBtn.Activated:Connect(function()
    PlantConfig.TP_SETTLE_DELAY = math.round((PlantConfig.TP_SETTLE_DELAY + 0.01) * 100) / 100
    PlantTpDelayInput.Text = string.format("%.2f", PlantConfig.TP_SETTLE_DELAY)
    print(string.format("[AutoFarm] Delay TP plot diset ke %.2fs", PlantConfig.TP_SETTLE_DELAY))
end))

table.insert(Connections, PlantTpDelayInput.FocusLost:Connect(function()
    local val = tonumber(PlantTpDelayInput.Text)
    if val and val >= 0 then
        PlantConfig.TP_SETTLE_DELAY = val
        PlantTpDelayInput.Text = tostring(val)
        print(string.format("[AutoFarm] Delay TP plot diset ke %.3fs", val))
    else
        PlantTpDelayInput.Text = tostring(PlantConfig.TP_SETTLE_DELAY)
    end
end))

-- Toggle Jarak Jauh Button (Clean)
table.insert(Connections, TpCleanBtn.Activated:Connect(function()
    CleanState.USE_TELEPORT = not CleanState.USE_TELEPORT
    local col = CleanState.USE_TELEPORT and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(45, 48, 65)
    TweenService:Create(TpCleanBtn, TWEEN_FAST, { BackgroundColor3 = col }):Play()
    TpCleanBtn.Text = CleanState.USE_TELEPORT and "ON" or "OFF"
end))

-- Input Listeners for Clean
table.insert(Connections, IdInput.FocusLost:Connect(function()
    CleanState.CurrentKosanID = IdInput.Text
    local o, r = parseKosanID(IdInput.Text)
    CleanState.KosanOwner, CleanState.RoomNumber = o, r
    CleanOwnerLabel.Text = string.format("Owner: %s | Room: %s", o, r)
end))

-- Tombol Deteksi Otomatis: cari kosan sendiri berdasarkan UserId, isi ID Kosan otomatis
table.insert(Connections, DetectKosanBtn.Activated:Connect(function()
    DetectKosanBtn.Text = "..."
    local ok, id = applyDetectedKosan(true)
    if ok then
        IdInput.Text = id
        CleanOwnerLabel.Text = string.format("Owner: %s | Room: %s", CleanState.KosanOwner, CleanState.RoomNumber)
        DetectKosanBtn.Text = "✅ Ketemu"
        TweenService:Create(DetectKosanBtn, TWEEN_FAST, { BackgroundColor3 = Color3.fromRGB(16, 185, 129) }):Play()
    else
        DetectKosanBtn.Text = "❌ Gagal"
        TweenService:Create(DetectKosanBtn, TWEEN_FAST, { BackgroundColor3 = Color3.fromRGB(239, 68, 68) }):Play()
    end
    task.wait(1.4)
    DetectKosanBtn.Text = "🔍 Deteksi"
    TweenService:Create(DetectKosanBtn, TWEEN_FAST, { BackgroundColor3 = Color3.fromRGB(99, 102, 241) }):Play()
end))

table.insert(Connections, RadiusInput.FocusLost:Connect(function()
    local val = tonumber(RadiusInput.Text)
    CleanState.Radius = (val and val > 0) and val or CleanConfig.DefaultRadius
    RadiusInput.Text = tostring(CleanState.Radius)
end))

table.insert(Connections, LoopInput.FocusLost:Connect(function()
    local val = tonumber(LoopInput.Text)
    CleanState.LoopInterval = (val and val >= CleanConfig.MinLoopInterval) and val or CleanConfig.DefaultLoop
    LoopInput.Text = tostring(CleanState.LoopInterval)
end))

-- Toggle Plant Button Logic
table.insert(Connections, TogglePlantBtn.Activated:Connect(function()
    isPlantRunning = not isPlantRunning

    if isPlantRunning then
        PlantBtnGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 211, 153)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 185, 129))
        })
        TogglePlantBtn.Text = "■  STOP AUTO PLANT (RUNNING)"
        PlantBadgeText.Text = "● ACTIVE"
        PlantBadgeText.TextColor3 = Color3.fromRGB(52, 211, 153)
        PlantStatusBadge.BackgroundColor3 = Color3.fromRGB(20, 45, 35)
        startPlantingLoop()
    else
        PlantBtnGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(244, 63, 94)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(225, 29, 72))
        })
        TogglePlantBtn.Text = "▶  START AUTO PLANT"
        PlantBadgeText.Text = "● IDLE"
        PlantBadgeText.TextColor3 = Color3.fromRGB(160, 165, 185)
        PlantStatusBadge.BackgroundColor3 = Color3.fromRGB(30, 33, 46)
        stopPlantingLoop()
    end
end))

-- Toggle Clean Button Logic
table.insert(Connections, ToggleCleanBtn.Activated:Connect(function()
    isCleanRunning = not isCleanRunning

    if isCleanRunning then
        CleanBtnGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 211, 153)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 185, 129))
        })
        ToggleCleanBtn.Text = "■  STOP AUTO CLEAN (RUNNING)"
        CleanBadgeText.Text = "● ACTIVE"
        CleanBadgeText.TextColor3 = Color3.fromRGB(52, 211, 153)
        CleanStatusBadge.BackgroundColor3 = Color3.fromRGB(20, 45, 35)
        startCleaningLoop()
    else
        CleanBtnGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(244, 63, 94)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(225, 29, 72))
        })
        ToggleCleanBtn.Text = "▶  START AUTO CLEAN"
        CleanBadgeText.Text = "● IDLE"
        CleanBadgeText.TextColor3 = Color3.fromRGB(160, 165, 185)
        CleanStatusBadge.BackgroundColor3 = Color3.fromRGB(30, 33, 46)
        stopCleaningLoop()
    end
end))

-- Toggle Anti-AFK Button Logic
local function toggleAntiAfk()
    isAntiAfkRunning = not isAntiAfkRunning

    if isAntiAfkRunning then
        AfkBtnGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 211, 153)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 185, 129))
        })
        ToggleAfkBtn.Text = "■  STOP ANTI AFK (RUNNING)"
        AfkBadgeText.Text = "● ACTIVE"
        AfkBadgeText.TextColor3 = Color3.fromRGB(52, 211, 153)
        AfkStatusBadge.BackgroundColor3 = Color3.fromRGB(20, 45, 35)
        startAntiAfk()
    else
        AfkBtnGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(244, 63, 94)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(225, 29, 72))
        })
        ToggleAfkBtn.Text = "▶  START ANTI AFK"
        AfkBadgeText.Text = "● OFF"
        AfkBadgeText.TextColor3 = Color3.fromRGB(160, 165, 185)
        AfkStatusBadge.BackgroundColor3 = Color3.fromRGB(30, 33, 46)
        stopAntiAfk()
    end
end
table.insert(Connections, ToggleAfkBtn.Activated:Connect(toggleAntiAfk))

-- Nyala otomatis saat skrip dimuat
toggleAntiAfk()

-- Minimize & Restore Window Animation
local isMinimized = false
table.insert(Connections, MiniBtn.Activated:Connect(function()
    isMinimized = not isMinimized
    local targetHeight = isMinimized and MINI_HEIGHT or WIN_HEIGHT

    TabBar.Visible = not isMinimized
    ContentFrame.Visible = not isMinimized
    Footer.Visible = not isMinimized
    MiniBtn.Text = isMinimized and "+" or "—"

    TweenService:Create(MainFrame, TWEEN_SMOOTH, {
        Size = UDim2.new(0, WIN_WIDTH, 0, targetHeight)
    }):Play()
end))

-- Drag window manual (support mouse & touch di semua executor)
end)()
do
    local dragging = false
    local dragInput, dragStart, startPos

    table.insert(Connections, Header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position

            local endConn
            endConn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if endConn then endConn:Disconnect() end
                end
            end)
        end
    end))

    table.insert(Connections, Header.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end))

    table.insert(Connections, UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput and dragStart then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end))
end

-- Close & Complete Cleanup (robust: GUI langsung ditutup, cleanup aman per fitur)
local shuttingDown = false
local function shutdown()
    if shuttingDown then return end
    shuttingDown = true
    isScriptRunning = false

    -- Tutup GUI segera agar tombol X selalu memberi respons meski ada worker yang macet.
    pcall(function()
        ScreenGui.Enabled = false
        ScreenGui:Destroy()
    end)

    local function safeStop(fn)
        if type(fn) == "function" then
            pcall(fn)
        end
    end

    safeStop(stopPlantingLoop)
    safeStop(stopCleaningLoop)
    safeStop(stopTenantWorker)
    safeStop(stopSpinWatcher)
    safeStop(stopAntiAfk)
    safeStop(function() if GoatDungAuto and GoatDungAuto.stop then GoatDungAuto.stop() end end)
    safeStop(function() if TernakHub and TernakHub.stopAll then TernakHub.stopAll() end end)
    safeStop(function() if BlindboxHub and BlindboxHub.stopAll then BlindboxHub.stopAll() end end)
    safeStop(function() if JamAjaibHub and JamAjaibHub.stopAll then JamAjaibHub.stopAll() end end)
    safeStop(function() if KadoSantaHub and KadoSantaHub.stopAll then KadoSantaHub.stopAll() end end)

    for _, conn in ipairs(Connections) do
        if conn and conn.Disconnect then
            pcall(function() conn:Disconnect() end)
        end
    end
    table.clear(Connections)
end

-- MouseButton1Click + Activated untuk kompatibilitas mouse, touch, dan executor.
CloseBtn.MouseButton1Click:Connect(shutdown)
CloseBtn.Activated:Connect(shutdown)

do
    local genv = (typeof(getgenv) == "function" and getgenv()) or _G
    genv.__IndoKostShutdown = shutdown
end
