-- PROBE SUNTOPIA-4 : PLACE LEWAT KLIK INPUT SUNGGUHAN
-- Latar: ST v0.1.0 place berhasil lalu kick ForeignCall:Net.tile
-- (anti-cheat mendeteksi fungsi game dipanggil dari executor).
-- Probe ini SATU klik mouse virtual di tile kanan karakter, biar
-- handler input game sendiri yang memanggil Net.tile.
-- TIDAK mengganti/memanggil fungsi game apa pun.
-- Persiapan user: pilih block (mis. Dirt) di quickbar, berdiri di
-- tempat terbuka, tile di kanan karakter kosong. Hitung mundur 6 dtk.
-- Hasil: panel + clipboard.

local P = { lines = {} }
local function add(s)
    s = tostring(s)
    P.lines[#P.lines + 1] = s
    print("[SUNPROBE4] " .. s)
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
-- writefile sunprobe4.txt, panel menunjukkan jalur yang benar jalan.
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
        local ok = pcall(writefile, "sunprobe4.txt", text)
        if ok then return true, "file sunprobe4.txt" end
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
    gui.Name = "SunProbe4"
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
    title.Text = "  PROBE SUNTOPIA-4 (scan jalan...)"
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
    P.gui = gui
end)

-- Seluruh scan dibungkus pcall: error apa pun tampil di panel,
-- bukan hilang diam-diam.
function P.run()
add("=== PROBE SUNTOPIA-4 : PLACE LEWAT KLIK VIM ===")
add("Waktu lokal executor: " .. os.date("%Y-%m-%d %H:%M:%S"))
add("PlaceId: " .. tostring(game.PlaceId) .. " | PlaceVersion: " .. tostring(game.PlaceVersion))
add("User: " .. tostring(LP and LP.Name) .. " (" .. tostring(LP and LP.UserId) .. ")")
add("")
add("PERSIAPAN 6 DETIK: pilih block di quickbar, berdiri terbuka,")
add("tile di KANAN karakter harus kosong. Klik cuma SATU kali.")
for i = 6, 1, -1 do
    add("  klik dalam " .. tostring(i) .. "...")
    task.wait(1)
end

local gg = pg and pg:FindFirstChild("GameGui")
local cam = gg and gg:FindFirstChild("World")
    and gg.World:FindFirstChild("Camera")
local tiles = cam and cam:FindFirstChild("Tiles")
local pv = cam and cam:FindFirstChild("PlayerView")
add("  GameGui/Tiles/PlayerView: " .. (tiles and pv and "ADA" or "TIDAK"))
if not (tiles and pv) then
    add("=== SELESAI (berhenti: view tidak ketemu) ===")
    return
end
local sample = tiles:FindFirstChildWhichIsA("ImageLabel")
if not sample or sample.AbsoluteSize.X <= 0 then
    add("=== SELESAI (berhenti: ukuran tile tidak terbaca) ===")
    return
end
local ts = sample.AbsoluteSize.X
local center = pv.AbsolutePosition + pv.AbsoluteSize / 2
local rel = center - tiles.AbsolutePosition
local ptx, pty = rel.X / ts, rel.Y / ts
add("  posisi tile karakter: " .. string.format("%.2f, %.2f", ptx, pty)
    .. " | ukuran tile px=" .. string.format("%.1f", ts))
local function tileScreen(tx, ty)
    return tiles.AbsolutePosition
        + Vector2.new((tx + 0.5) * ts, (ty + 0.5) * ts)
end
local insetY = 0
local okI, inset = pcall(function()
    return game:GetService("GuiService"):GetGuiInset()
end)
if okI and inset then insetY = inset.Y end
local okV, vim = pcall(function() return game:GetService("VirtualInputManager") end)
add("  VirtualInputManager: " .. (okV and vim and "ADA" or "TIDAK"))
if not (okV and vim) then
    add("=== SELESAI (berhenti: VIM tidak ada) ===")
    return
end
local baseX, baseY = math.floor(ptx), math.floor(pty)
-- Tiga varian, tiga tile beda, jeda antar klik supaya kelihatan
-- varian mana yang memasang block. v1 (mouse+inset saja) tidak
-- memasang apa pun di tes user 13 Des.
local variants = {
    { name = "1 MOUSE+inset tile kanan", tx = baseX + 1, ty = baseY,
      fn = function(pos)
          local a = pcall(function() vim:SendMouseButtonEvent(pos.X, pos.Y + insetY, 0, true, game, 1) end)
          task.wait(0.12)
          local b = pcall(function() vim:SendMouseButtonEvent(pos.X, pos.Y + insetY, 0, false, game, 1) end)
          return a and b
      end },
    { name = "2 SENTUH tile kiri", tx = baseX - 1, ty = baseY,
      fn = function(pos)
          local a = pcall(function() vim:SendTouchEvent(1, 0, pos.X, pos.Y + insetY) end)
          task.wait(0.12)
          local b = pcall(function() vim:SendTouchEvent(1, 2, pos.X, pos.Y + insetY) end)
          return a and b
      end },
    { name = "3 MOUSE tanpa inset tile atas-kanan", tx = baseX + 1, ty = baseY - 1,
      fn = function(pos)
          local a = pcall(function() vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1) end)
          task.wait(0.12)
          local b = pcall(function() vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1) end)
          return a and b
      end },
}
-- Panel WAJIB disembunyikan sebelum klik: panel 92% layar menelan
-- kliknya sendiri (terbukti video user 13 Des: klik memfokuskan
-- TextBox panel sampai keyboard muncul, block tidak terpasang).
add("  panel disembunyikan, klik dimulai...")
if P.gui then pcall(function() P.gui.Enabled = false end) end
task.wait(0.4)
for _, v in ipairs(variants) do
    local pos = tileScreen(v.tx, v.ty)
    add("  " .. v.name .. " target=" .. tostring(v.tx) .. "," .. tostring(v.ty)
        .. " layar=" .. string.format("%.0f,%.0f", pos.X, pos.Y))
    local ok = v.fn(pos)
    add("    terkirim=" .. tostring(ok) .. " -- lihat layar, block muncul?")
    task.wait(1.5)
end
if P.gui then pcall(function() P.gui.Enabled = true end) end
task.wait(0.3)
add("")
add("CEK DI LAYAR: block terpasang di tile mana (kanan/kiri/atas-kanan)? Kena kick?")
add("  - Terpasang + tidak kick = jalur place input TERBUKTI.")
add("  - Tidak terpasang = koordinat/jalur klik perlu dibetulkan")
add("    (coba berikutnya: sentuh, bukan mouse).")
add("  - Kena kick ForeignCall = catat label persisnya.")
add("=== SELESAI PROBE SUNTOPIA-4 ===")
add("Tempel SELURUH hasil ini ke chat (tombol SALIN di panel).")
end -- P.run

local okRun, errRun = pcall(P.run)
if not okRun then
    add("")
    add("!!! SCAN ERROR: " .. tostring(errRun))
    add("Baris di atas error ini = titik macetnya. Tempel/screenshot panel ini.")
end
if P.titleLabel then
    pcall(function() P.titleLabel.Text = "  PROBE SUNTOPIA-4" end)
end
P.copyOk, P.copyVia = P.tryCopy()
P.setStatus(P.copyOk, P.copyVia)
