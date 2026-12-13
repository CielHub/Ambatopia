-- PROBE SUNTOPIA-3 : KEYS + TES GERAK VIRTUALINPUTMANAGER
-- Latar: probe-2 membuktikan isDown Suntopia membaca IsKeyDown
-- (konstanta Enum/IsKeyDown/KeyCode) dan VIM tersedia. Probe ini
-- men-dump WorldMenu.KEYS, lalu SATU tes gerak: tekan keyRight via
-- SendKeyEvent 0,5 dtk, ukur delta posisi + isDown selama ditekan.
-- TIDAK mengganti fungsi game apa pun, TIDAK setupvalue, TIDAK
-- memanggil remote. Satu-satunya aksi: satu event keyboard VIM.
-- Kunci selalu dilepas walau error.
-- Jalankan SEKALI, di DALAM world, berdiri di tempat terbuka.
-- Hasil: panel + clipboard.

local P = { lines = {} }
local function add(s)
    s = tostring(s)
    P.lines[#P.lines + 1] = s
    print("[SUNPROBE3] " .. s)
    -- Panel dibuat SEBELUM scan (v3): tiap baris langsung tampil, jadi
    -- kalau scan macet/error di tengah, panel tetap kelihatan dan
    -- baris terakhir menunjukkan macetnya di mana. v1/v2 panel dibuat
    -- paling akhir: satu macet = tidak ada apa-apa di layar.
    if P.box then
        pcall(function() P.box.Text = table.concat(P.lines, "\n") end)
    end
end
function P.reportText()
    return table.concat(P.lines, "\n")
end
-- Salin dengan status jujur: coba setclipboard -> toclipboard ->
-- writefile sunprobe3.txt, panel menunjukkan jalur yang benar jalan.
function P.tryCopy()
    local text = P.reportText()
    if type(setclipboard) == "function" then
        local ok = pcall(setclipboard, text)
        if ok then return true, "setclipboard" end
    end
    if type(toclipboard) == "function" then
        local ok = pcall(toclipboard, text)
        if ok then return true, "toclipboard" end
    end
    if type(writefile) == "function" then
        local ok = pcall(writefile, "sunprobe3.txt", text)
        if ok then return true, "file sunprobe3.txt" end
    end
    return false, "semua jalur salin gagal"
end
function P.setStatus(ok, via)
    if not P.statusLabel then return end
    local text = P.reportText()
    P.statusLabel.TextColor3 = ok and Color3.fromRGB(140, 255, 140)
        or Color3.fromRGB(255, 140, 140)
    P.statusLabel.Text = (ok and ("Tersalin via " .. via)
        or "SALIN GAGAL: " .. via)
        .. " | " .. tostring(#text) .. " karakter"
        .. " | atau tahan teks di bawah buat salin manual"
end
-- require dengan batas waktu: modul yang yield selamanya tidak boleh
-- menggantung seluruh probe (pcall saja tidak menolong kalau yield).
function P.requireTimeout(m, secs)
    local done, okR, mod = false, nil, nil
    task.spawn(function()
        okR, mod = pcall(require, m)
        done = true
    end)
    local t0 = os.clock()
    while not done and os.clock() - t0 < secs do task.wait(0.05) end
    if not done then
        return false, "TIMEOUT require >" .. tostring(secs) .. " dtk"
    end
    return okR, mod
end
local function full(inst)
    local ok, r = pcall(function() return inst:GetFullName() end)
    if ok then return r end
    return inst.Name
end
local function keysOf(t, limit)
    if type(t) ~= "table" then return "(" .. type(t) .. ")" end
    local ks = {}
    for k in pairs(t) do ks[#ks + 1] = tostring(k) .. ":" .. type(rawget(t, k)) end
    table.sort(ks)
    limit = limit or 40
    local out = {}
    for i = 1, math.min(#ks, limit) do out[#out + 1] = ks[i] end
    local s = "keys=" .. tostring(#ks) .. ": " .. table.concat(out, ", ")
    if #ks > limit then s = s .. ", ... (dipotong)" end
    return s
end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local pg = LP and LP:FindFirstChild("PlayerGui")

-- Panel duluan, scan belakangan (lihat catatan di add()).
pcall(function()
    local gui = Instance.new("ScreenGui")
    gui.Name = "SunProbe3"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    -- PlayerGui duluan: jalur ini TERBUKTI tampil di Suntopia (tes
    -- kotak hijau user 13 Des). gethui cuma cadangan.
    local parent = pg
    if not parent and type(gethui) == "function" then
        pcall(function() parent = gethui() end)
    end
    if not parent then return end
    gui.Parent = parent
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0.92, 0, 0.86, 0)
    frame.Position = UDim2.new(0.04, 0, 0.07, 0)
    frame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    frame.BorderSizePixel = 1
    frame.ZIndex = 999
    frame.Parent = gui
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -170, 0, 34)
    title.BackgroundTransparency = 1
    title.TextColor3 = Color3.fromRGB(255, 220, 120)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Font = Enum.Font.Code
    title.TextSize = 16
    title.ZIndex = 1000
    title.Text = "  PROBE SUNTOPIA-3 (scan jalan...)"
    title.Parent = frame
    P.titleLabel = title
    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -12, 0, 22)
    status.Position = UDim2.new(0, 6, 0, 34)
    status.BackgroundTransparency = 1
    status.TextColor3 = Color3.fromRGB(255, 220, 120)
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.Font = Enum.Font.Code
    status.TextSize = 13
    status.ZIndex = 1000
    status.Text = "Memulai scan, tunggu baris SELESAI..."
    status.Parent = frame
    P.statusLabel = status
    local copyBtn = Instance.new("TextButton")
    copyBtn.Size = UDim2.new(0, 80, 0, 30)
    copyBtn.Position = UDim2.new(1, -166, 0, 2)
    copyBtn.BackgroundColor3 = Color3.fromRGB(40, 90, 40)
    copyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    copyBtn.Font = Enum.Font.Code
    copyBtn.TextSize = 14
    copyBtn.ZIndex = 1000
    copyBtn.Text = "SALIN"
    copyBtn.Parent = frame
    copyBtn.MouseButton1Click:Connect(function()
        local ok, via = P.tryCopy()
        copyBtn.Text = ok and "TERSALIN" or "GAGAL"
        P.setStatus(ok, via)
    end)
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 80, 0, 30)
    closeBtn.Position = UDim2.new(1, -82, 0, 2)
    closeBtn.BackgroundColor3 = Color3.fromRGB(120, 40, 40)
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Font = Enum.Font.Code
    closeBtn.TextSize = 14
    closeBtn.ZIndex = 1000
    closeBtn.Text = "TUTUP"
    closeBtn.Parent = frame
    closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -12, 1, -68)
    box.Position = UDim2.new(0, 6, 0, 58)
    box.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
    box.TextColor3 = Color3.fromRGB(220, 220, 220)
    box.Font = Enum.Font.Code
    box.TextSize = 13
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.TextYAlignment = Enum.TextYAlignment.Top
    box.MultiLine = true
    box.ClearTextOnFocus = false
    -- Editable supaya bisa ditahan/diseleksi manual kalau clipboard
    -- executor tidak jalan.
    box.TextEditable = true
    box.ZIndex = 1000
    box.Text = "Memulai..."
    box.Parent = frame
    P.box = box
end)

-- Seluruh scan dibungkus pcall: error apa pun tampil di panel,
-- bukan hilang diam-diam.
function P.run()
add("=== PROBE SUNTOPIA-3 : KEYS + TES GERAK VIM ===")
add("Waktu lokal executor: " .. os.date("%Y-%m-%d %H:%M:%S"))
add("PlaceId: " .. tostring(game.PlaceId) .. " | PlaceVersion: " .. tostring(game.PlaceVersion))
add("User: " .. tostring(LP and LP.Name) .. " (" .. tostring(LP and LP.UserId) .. ")")

local function dumpTable(name, t, depth, indent)
    depth = depth or 0
    indent = indent or "  "
    if type(t) ~= "table" then
        add(indent .. name .. " = " .. tostring(t) .. " (" .. type(t) .. ")")
        return
    end
    local ks = {}
    for k in pairs(t) do ks[#ks + 1] = k end
    table.sort(ks, function(a, b) return tostring(a) < tostring(b) end)
    add(indent .. name .. ": tabel " .. tostring(#ks) .. " kunci")
    for _, k in ipairs(ks) do
        local v = rawget(t, k)
        if type(v) == "table" and depth < 2 then
            dumpTable(tostring(k), v, depth + 1, indent .. "  ")
        else
            add(indent .. "  " .. tostring(k) .. " = " .. tostring(v)
                .. " (" .. type(v) .. ")")
        end
    end
end

local function resolveCode(v, depth)
    depth = depth or 0
    if depth > 3 or v == nil then return nil end
    if typeof(v) == "EnumItem" then
        if v.EnumType == Enum.KeyCode then return v end
        return nil
    end
    if type(v) == "string" then
        local ok, code = pcall(function() return Enum.KeyCode[v] end)
        if ok and typeof(code) == "EnumItem" then return code end
        return nil
    end
    if type(v) == "number" then
        local ok, code = pcall(function() return Enum.KeyCode:FromValue(v) end)
        if ok and typeof(code) == "EnumItem" then return code end
        return nil
    end
    if type(v) == "table" then
        for _, kn in ipairs({ "code", "key", "KeyCode", "keyCode", 1 }) do
            local code = resolveCode(rawget(v, kn), depth + 1)
            if code then return code end
        end
    end
    return nil
end

add("")
add("--- A. WORLDMENU.KEYS ---")
local ps = LP and LP:FindFirstChild("PlayerScripts")
local client = ps and ps:FindFirstChild("Client")
local ui = client and client:FindFirstChild("UI")
local wmMod = ui and ui:FindFirstChild("WorldMenu")
add("  modul WorldMenu: " .. (wmMod and full(wmMod) or "TIDAK KETEMU"))
if not wmMod then
    add("=== SELESAI (berhenti: WorldMenu tidak ketemu) ===")
    return
end
local okW, wm = P.requireTimeout(wmMod, 3)
add("  require WorldMenu: " .. tostring(okW) .. " -> " .. type(wm))
if not okW or type(wm) ~= "table" then
    add("  " .. tostring(wm))
    add("=== SELESAI (berhenti: require gagal) ===")
    return
end
dumpTable("KEYS", wm.KEYS)
add("  isDown: " .. type(wm.isDown))

add("")
add("--- B. MOBILECONTROLS.current ---")
local mcMod = ui and ui:FindFirstChild("MobileControls")
if mcMod then
    local okM, mc = P.requireTimeout(mcMod, 3)
    add("  require MobileControls: " .. tostring(okM) .. " -> " .. type(mc))
    if okM and type(mc) == "table" then dumpTable("current", mc.current) end
else
    add("  modul MobileControls tidak ketemu")
end

add("")
add("--- C. MAPPING TOMBOL GERAK ---")
-- KEYS ternyata ARRAY entri {nama, label, KeyCode} (terbukti laporan
-- 13 Des: keyRight/D, keyLeft/A, keyJump/W, keyDown/S, keyPunch/Q,
-- keyBackpack/E, slot One-Four), bukan map nama->kode.
P.codes = {}
P.savedMap = {}
if type(wm.KEYS) == "table" then
    for _, entry in ipairs(wm.KEYS) do
        if type(entry) == "table" and type(entry[1]) == "string" then
            local code = resolveCode(entry[3])
            if code then
                P.codes[entry[1]] = code
                P.savedMap[entry[1]] = code
            end
        end
    end
end
for _, kn in ipairs({ "keyLeft", "keyRight", "keyJump", "keyDown", "keyPunch" }) do
    add("  " .. kn .. " -> KeyCode=" .. tostring(P.codes[kn]))
end
if not P.codes.keyRight then
    add("  keyRight tidak terpetakan dari KEYS, tes gerak DIBATALKAN.")
    add("  (Mapping tidak ditebak; lihat dump KEYS di atas.)")
    add("=== SELESAI PROBE SUNTOPIA-3 ===")
    return
end

add("")
add("--- D. TES GERAK: keyRight via VirtualInputManager ---")
add("  Berdiri di tempat terbuka; karakter akan jalan ke kanan 0,5 dtk.")
local uis = game:GetService("UserInputService")
local okV, vim = pcall(function() return game:GetService("VirtualInputManager") end)
add("  VirtualInputManager: " .. (okV and vim and "ADA" or "TIDAK"))
if not (okV and vim) then
    add("=== SELESAI (berhenti: VIM tidak ada) ===")
    return
end
local char = LP and LP.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
add("  Character: " .. tostring(char) .. " | HumanoidRootPart: "
    .. (hrp and "ADA" or "TIDAK"))
-- Game 2D: posisi diukur dari PlayerView relatif terhadap Tiles
-- (satuan tile), sama seperti getPlayerTile AmbaHub. HRP tidak ada
-- di Suntopia (terbukti laporan 13 Des), jadi bukan patokan.
local function playerTileFloat()
    local gg = pg and pg:FindFirstChild("GameGui")
    local cam = gg and gg:FindFirstChild("World")
        and gg.World:FindFirstChild("Camera")
    local tiles = cam and cam:FindFirstChild("Tiles")
    local pv = cam and cam:FindFirstChild("PlayerView")
    if not (tiles and pv) then return nil end
    local sample = tiles:FindFirstChildWhichIsA("ImageLabel")
    if not sample or sample.AbsoluteSize.X <= 0 then return nil end
    local center = pv.AbsolutePosition + pv.AbsoluteSize / 2
    local rel = center - tiles.AbsolutePosition
    return rel.X / sample.AbsoluteSize.X, rel.Y / sample.AbsoluteSize.X
end
local tx0, ty0 = playerTileFloat()
add("  posisi tile PlayerView: " .. (tx0
    and string.format("%.2f, %.2f", tx0, ty0) or "TIDAK KETEMU"))
if not tx0 then
    add("=== SELESAI (berhenti: GameGui/PlayerView tidak ketemu) ===")
    return
end
local function isDownTry(saved, label)
    local ok, r = pcall(wm.isDown, saved, "keyRight")
    add("    isDown(" .. label .. ",keyRight): ok=" .. tostring(ok)
        .. " hasil=" .. tostring(r))
    return ok and r == true
end
local code = P.codes.keyRight
add("  sebelum: IsKeyDown(" .. tostring(code) .. ")="
    .. tostring(uis:IsKeyDown(code)))
isDownTry(P.savedMap, "savedMap")
isDownTry({}, "{}")
add("  posisi tile sebelum: " .. string.format("%.2f, %.2f", tx0, ty0))
local sent, duringKey, duringDown = false, false, false
local okSend, errSend = pcall(function()
    vim:SendKeyEvent(true, code, false, game)
    sent = true
    task.wait(0.15)
    duringKey = uis:IsKeyDown(code)
    local ok, r = pcall(wm.isDown, P.savedMap, "keyRight")
    duringDown = ok and r == true
    add("  selama ditekan: IsKeyDown=" .. tostring(duringKey)
        .. " isDown(savedMap,keyRight) ok=" .. tostring(ok)
        .. " hasil=" .. tostring(r))
    task.wait(0.5)
end)
-- Kunci SELALU dilepas, apa pun yang terjadi di atas.
pcall(function() vim:SendKeyEvent(false, code, false, game) end)
add("  SendKeyEvent terkirim=" .. tostring(sent)
    .. " ok=" .. tostring(okSend)
    .. (okSend and "" or (" error=" .. tostring(errSend))))
task.wait(0.25)
local tx1, ty1 = playerTileFloat()
tx1, ty1 = tx1 or tx0, ty1 or ty0
add("  posisi tile sesudah: " .. string.format("%.2f, %.2f", tx1, ty1))
add("  delta tile: " .. string.format("%.2f, %.2f", tx1 - tx0, ty1 - ty0))
add("  sesudah dilepas: IsKeyDown=" .. tostring(uis:IsKeyDown(code)))
local moved = math.abs(tx1 - tx0) > 0.3
if moved and duringDown then
    add("  VONIS: BERGERAK + isDown game membaca VIM. Jalur hook-free TERBUKTI.")
elseif moved then
    add("  VONIS: BERGERAK, tapi isDown(savedMap) tidak terbaca selama ditekan")
    add("  (gerak mungkin lewat jalur lain; periksa argumen saved isDown).")
elseif duringKey or duringDown then
    add("  VONIS: tombol TERBACA game tapi karakter tidak bergerak")
    add("  (mungkin terhalang tembok / gerak butuh jalur MobileControls).")
else
    add("  VONIS: tombol TIDAK terbaca sama sekali via VIM.")
    add("  Cadangan berikutnya: tekan tombol MobileGui via sentuh.")
end
add("")
add("=== SELESAI PROBE SUNTOPIA-3 ===")
add("Tempel SELURUH hasil ini ke chat (tombol SALIN di panel).")
end -- P.run

local okRun, errRun = pcall(P.run)
if not okRun then
    add("")
    add("!!! SCAN ERROR: " .. tostring(errRun))
    add("Baris di atas error ini = titik macetnya. Tempel/screenshot panel ini.")
end
if P.titleLabel then
    pcall(function() P.titleLabel.Text = "  PROBE SUNTOPIA-3" end)
end
P.copyOk, P.copyVia = P.tryCopy()
P.setStatus(P.copyOk, P.copyVia)
