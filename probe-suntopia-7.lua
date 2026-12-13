-- PROBE SUNTOPIA-7 : SATU FIELD reachBonus=6 + KLIK TILE JAUH
-- Latar: probe-6 klik tile +5 diabaikan tanpa kick (range
-- divalidasi handler client). Tabel edItemStats ber-reachBonus=0.
-- Probe ini menulis SATU field saja: reachBonus=6 ke semua salinan
-- edItemStats, ukur punchRange/buildRange, SATU klik place tile
-- +5,0, lalu reachBonus DIKEMBALIKAN ke nilai awal tiap salinan
-- (juga saat error). Nol hook, nol ForeignCall.
-- Persiapan user: akun tes, sesi bersih, masuk world, pilih
-- Dirt/block, berdiri terbuka, tile 5 ke kanan kosong + terlihat,
-- jangan bergerak/ganti pegangan selama hitung mundur + klik.

local P = { lines = {} }
local function add(s)
    s = tostring(s)
    if #P.lines >= 290 then return end
    P.lines[#P.lines + 1] = s
    print("[SUNPROBE7] " .. s)
    -- Panel dibuat SEBELUM scan: tiap baris langsung tampil, jadi
    -- kalau scan macet/error di tengah, panel tetap kelihatan dan
    -- baris terakhir menunjukkan macetnya di mana.
    if P.box then
        pcall(function() P.box.Text = table.concat(P.lines, "\n") end)
    end
end
function P.reportText()
    return table.concat(P.lines, "\n")
end
-- Salin dengan status jujur: setclipboard -> toclipboard ->
-- writefile sunprobe7.txt, panel menunjukkan jalur yang benar jalan.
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
        local ok = pcall(writefile, "sunprobe7.txt", text)
        if ok then return true, "file sunprobe7.txt" end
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

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local pg = LP and LP:FindFirstChild("PlayerGui")

-- Panel duluan, scan belakangan (lihat catatan di add()).
pcall(function()
    local gui = Instance.new("ScreenGui")
    gui.Name = "SunProbe7"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    -- PlayerGui duluan: jalur ini TERBUKTI tampil di Suntopia.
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
    title.Text = "  PROBE SUNTOPIA-7 (scan jalan...)"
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
    box.TextEditable = true
    box.ZIndex = 1000
    box.Text = "Memulai..."
    box.Parent = frame
    P.box = box
    P.gui = gui
end)

---------------------------------------------------------------------
-- Helper dump (semua read-only)
---------------------------------------------------------------------
local function ser(v)
    local t = type(v)
    if t == "number" then
        if v ~= v then return "nan" end
        if v == math.floor(v) and math.abs(v) < 1e15 then
            return string.format("%d", v)
        end
        return string.format("%.4g", v)
    elseif t == "string" then
        if #v > 60 then v = string.sub(v, 1, 60) .. "..." end
        return string.format("%q", v)
    elseif t == "boolean" or t == "nil" then
        return tostring(v)
    elseif t == "table" then
        local n = 0
        for _ in pairs(v) do n += 1 end
        return "table(keys=" .. tostring(n) .. ")"
    end
    return t
end
local function sortedKeys(t)
    local ks = {}
    for k in pairs(t) do ks[#ks + 1] = k end
    table.sort(ks, function(a, b) return tostring(a) < tostring(b) end)
    return ks
end
local function keysLine(t, limit)
    if type(t) ~= "table" then return "(" .. type(t) .. ")" end
    local ks = sortedKeys(t)
    limit = limit or 40
    local out = {}
    for i = 1, math.min(#ks, limit) do
        out[#out + 1] = tostring(ks[i]) .. ":" .. type(rawget(t, ks[i]))
    end
    local s = "keys=" .. tostring(#ks) .. ": " .. table.concat(out, ", ")
    if #ks > limit then s = s .. ", ... (dipotong)" end
    return s
end
-- Dump dangkal: primitif apa adanya, tabel cuma jumlah key.
local function dumpShallow(label, t, limit)
    if type(t) ~= "table" then
        add("  " .. label .. " = " .. ser(t))
        return
    end
    local ks = sortedKeys(t)
    limit = limit or 40
    local parts = {}
    for i = 1, math.min(#ks, limit) do
        parts[#parts + 1] = tostring(ks[i]) .. "=" .. ser(rawget(t, ks[i]))
    end
    local s = "  " .. label .. " {" .. table.concat(parts, ", ") .. "}"
    if #ks > limit then
        s = s .. " (+" .. tostring(#ks - limit) .. " key dipotong)"
    end
    add(s)
end
local getconsts = (debug and debug.getconstants) or getconstants
local function constsOf(fn)
    if not getconsts or type(fn) ~= "function" then return nil end
    if islclosure and not islclosure(fn) then return nil end
    local ok, c = pcall(getconsts, fn)
    if ok and type(c) == "table" then return c end
    return nil
end
local function upvaluesOf(fn)
    if debug and debug.getupvalues then
        local ok, ups = pcall(debug.getupvalues, fn)
        if ok and type(ups) == "table" then return ups end
    end
    local out = {}
    local gu = (debug and debug.getupvalue) or getupvalue
    if gu then
        for i = 1, 60 do
            local ok, v = pcall(gu, fn, i)
            if not ok then break end
            out[i] = v
        end
    end
    return out
end
-- Konstanta + upvalue satu fungsi: nama kalau executor memberi key
-- string, selain itu nomor indeks. Nilai primitif saja yang dicetak.
local function dumpFn(label, fn)
    add("  " .. label .. ": " .. type(fn))
    if type(fn) ~= "function" then return end
    local okS, src = pcall(debug.info, fn, "s")
    local okL, line = pcall(debug.info, fn, "l")
    if okS then
        add("    sumber=" .. tostring(src)
            .. " baris=" .. tostring(okL and line or "?"))
    end
    local consts = constsOf(fn)
    if consts then
        local parts = {}
        for _, c in pairs(consts) do
            if type(c) == "string" or type(c) == "number" then
                parts[#parts + 1] = ser(c)
            end
            if #parts >= 40 then break end
        end
        add("    konstanta(" .. tostring(#parts) .. "): "
            .. table.concat(parts, " | "))
    else
        add("    konstanta: tidak terbaca")
    end
    local ups = upvaluesOf(fn)
    local parts = {}
    for k, v in pairs(ups) do
        parts[#parts + 1] = tostring(k) .. ":" .. type(v) .. "=" .. ser(v)
        if #parts >= 30 then break end
    end
    table.sort(parts)
    add("    upvalue(" .. tostring(#parts) .. "): "
        .. (#parts > 0 and table.concat(parts, ", ") or "(kosong)"))
end
-- Panggilan baca tercatat: nama, ok/gagal, hasil primitif.
local function callRead(label, fn, ...)
    if type(fn) ~= "function" then
        add("  " .. label .. "(): BUKAN function (" .. type(fn) .. ")")
        return nil
    end
    local args = { ... }
    local ok, r = pcall(function() return fn(table.unpack(args)) end)
    if ok then
        add("  " .. label .. "() -> " .. ser(r))
        return r
    end
    add("  " .. label .. "() -> ERROR " .. tostring(r))
    return nil
end
local function section(name, fn)
    add("")
    add("-- " .. name .. " --")
    local ok, err = pcall(fn)
    if not ok then add("  BAGIAN ERROR: " .. tostring(err)) end
end


---------------------------------------------------------------------
-- Scan + klik tile jauh
---------------------------------------------------------------------
function P.run()
add("=== PROBE SUNTOPIA-7 : reachBonus=6 + KLIK TILE JAUH ===")
add("Waktu lokal executor: " .. os.date("%Y-%m-%d %H:%M:%S"))
add("PlaceId: " .. tostring(game.PlaceId)
    .. " | PlaceVersion: " .. tostring(game.PlaceVersion))
add("User: " .. tostring(LP and LP.Name)
    .. " (" .. tostring(LP and LP.UserId) .. ")")
add("getgc=" .. tostring(type(getgc)))
add("PERSIAPAN: pilih Dirt/block, berdiri terbuka,")
add("tile 5 ke KANAN kosong + terlihat, jangan bergerak/ganti")
add("pegangan. reachBonus ditulis 6, klik, lalu dikembalikan.")

local ItemDB, InventoryModule
section("0. Modul Shared", function()
    local shared = RS:FindFirstChild("Shared")
    add("  Shared: " .. (shared and "ADA" or "TIDAK"))
    if not shared then return end
    local idb = shared:FindFirstChild("ItemDB")
    if idb then
        local ok, mod = P.requireTimeout(idb, 3)
        add("  require ItemDB: " .. (ok and type(mod) or ("GAGAL " .. tostring(mod))))
        if ok and type(mod) == "table" then ItemDB = mod end
    end
    local invm = shared:FindFirstChild("Inventory")
    if invm then
        local ok, mod = P.requireTimeout(invm, 3)
        add("  require Inventory: " .. (ok and type(mod) or ("GAGAL " .. tostring(mod))))
        if ok then InventoryModule = mod end
    end
end)
local function itemName(id)
    local it = ItemDB and id and ItemDB[id]
    return (it and it.name) or ("Item #" .. tostring(id))
end

local found = { stats = {}, world = {} }
section("1. Scan getgc (satu lintasan)", function()
    if type(getgc) ~= "function" then
        add("  getgc tidak ada")
        return
    end
    local scanned = 0
    for _, v in ipairs(getgc(true)) do
        scanned += 1
        if scanned % 3000 == 0 then task.wait() end
        if type(v) == "table" and v ~= ItemDB then
            if #found.stats < 10 then
                local ok, yes = pcall(function()
                    return rawget(v, "reachBonus") ~= nil
                        and rawget(v, "breakDamage") ~= nil
                        and rawget(v, "oneHitMode") ~= nil
                end)
                if ok and yes then
                    local dup = false
                    for _, t in ipairs(found.stats) do
                        if t == v then dup = true break end
                    end
                    if not dup then found.stats[#found.stats + 1] = v end
                end
            end
            if #found.world < 1 then
                local ok, yes = pcall(function()
                    return type(rawget(v, "fg")) == "table"
                        and type(rawget(v, "bg")) == "table"
                        and type(rawget(v, "w")) == "number"
                        and type(rawget(v, "h")) == "number"
                end)
                if ok and yes then
                    local dup = false
                    for _, w in ipairs(found.world) do
                        if w == v then dup = true break end
                    end
                    if not dup then found.world[#found.world + 1] = v end
                end
            end
            if not found.inv then
                local ok, yes = pcall(function()
                    local byMeta = InventoryModule ~= nil
                        and getmetatable(v) == InventoryModule
                    return (byMeta or rawget(v, "capacity") ~= nil)
                        and type(rawget(v, "slots")) == "table"
                        and rawget(v, "selected") ~= nil
                end)
                if ok and yes then found.inv = v end
            end
            if not found.hud then
                local ok, yes = pcall(function()
                    return type(rawget(v, "punchRange")) == "function"
                        and type(rawget(v, "handPower")) == "function"
                end)
                if ok and yes then found.hud = v end
            end
        end
    end
    add("  discan=" .. tostring(scanned)
        .. " edItemStats=" .. tostring(#found.stats)
        .. " kandidatWorld=" .. tostring(#found.world)
        .. " Inv=" .. (found.inv and "ADA" or "TIDAK")
        .. " Hud=" .. (found.hud and "ADA" or "TIDAK"))
end)

section("2. Nilai awal (sebelum ditulis)", function()
    if found.inv then
        local sel = rawget(found.inv, "selected")
        add("  Inv.selected=" .. ser(sel)
            .. (type(sel) == "number"
                and (" (" .. itemName(sel) .. ")") or ""))
    else
        add("  Inv tidak ketemu")
    end
    if #found.stats == 0 then
        add("  edItemStats TIDAK ketemu: probe tulis BATAL")
    end
    for i, t in ipairs(found.stats) do
        add("  edItemStats#" .. i .. " reachBonus="
            .. ser(rawget(t, "reachBonus"))
            .. " breakDamage=" .. ser(rawget(t, "breakDamage"))
            .. " oneHitMode=" .. ser(rawget(t, "oneHitMode"))
            .. " far=" .. ser(rawget(t, "far")))
    end
    if found.world[1] then
        add("  World adminRangeOff="
            .. ser(rawget(found.world[1], "adminRangeOff"))
            .. " antiGravOn=" .. ser(rawget(found.world[1], "antiGravOn"))
            .. " (tidak diubah probe ini)")
    end
    if found.hud then
        callRead("punchRange awal", rawget(found.hud, "punchRange"))
        callRead("buildRange awal", rawget(found.hud, "buildRange"))
        callRead("handPower awal", rawget(found.hud, "handPower"))
    else
        add("  Hud tidak ketemu")
    end
end)

section("3. Tulis reachBonus=6 + klik tile jauh + kembalikan", function()
    if #found.stats == 0 then
        add("  BATAL: edItemStats tidak ketemu, tidak ada yang ditulis")
        return
    end
    add("  Pastikan Dirt/block terpilih, tile 5 ke kanan kosong,")
    add("  jangan bergerak/ganti pegangan.")
    for i = 6, 1, -1 do
        add("  tulis+klik dalam " .. tostring(i) .. "...")
        task.wait(1)
    end
    -- Target + VIM divalidasi SEBELUM menulis: kalau klik tidak
    -- bisa jalan, tidak ada field yang disentuh sama sekali.
    local gg = pg and pg:FindFirstChild("GameGui")
    local cam = gg and gg:FindFirstChild("World")
        and gg.World:FindFirstChild("Camera")
    local tiles = cam and cam:FindFirstChild("Tiles")
    local pv = cam and cam:FindFirstChild("PlayerView")
    add("  GameGui/Tiles/PlayerView: "
        .. (tiles and pv and "ADA" or "TIDAK"))
    if not (tiles and pv) then
        add("  BATAL sebelum menulis: view tidak ketemu (di lobby?)")
        return
    end
    local sample = tiles:FindFirstChildWhichIsA("ImageLabel")
    if not sample or sample.AbsoluteSize.X <= 0 then
        add("  BATAL sebelum menulis: ukuran tile tidak terbaca")
        return
    end
    local ts = sample.AbsoluteSize.X
    local center = pv.AbsolutePosition + pv.AbsoluteSize / 2
    local rel = center - tiles.AbsolutePosition
    local ptx, pty = rel.X / ts, rel.Y / ts
    local tx, ty = math.floor(ptx) + 5, math.floor(pty)
    local pos = tiles.AbsolutePosition
        + Vector2.new((tx + 0.5) * ts, (ty + 0.5) * ts)
    add("  posisi tile karakter: "
        .. string.format("%.2f, %.2f", ptx, pty)
        .. " | ukuran tile px=" .. string.format("%.1f", ts))
    add("  target tile jauh=" .. tostring(tx) .. "," .. tostring(ty)
        .. " layar=" .. string.format("%.0f,%.0f", pos.X, pos.Y))
    local vp = workspace.CurrentCamera
        and workspace.CurrentCamera.ViewportSize
    if vp then
        add("  viewport=" .. string.format("%.0f,%.0f", vp.X, vp.Y))
        if pos.X < 0 or pos.Y < 0 or pos.X > vp.X or pos.Y > vp.Y then
            add("  BATAL sebelum menulis: target di luar layar, zoom out")
            return
        end
    end
    local okV, vim = pcall(function()
        return game:GetService("VirtualInputManager")
    end)
    add("  VirtualInputManager: " .. (okV and vim and "ADA" or "TIDAK"))
    if not (okV and vim) then
        add("  BATAL sebelum menulis: VIM tidak ada")
        return
    end
    -- SATU variabel: reachBonus saja, semua salinan edItemStats,
    -- supaya tidak ada salinan basi yang dipakai handler.
    local originals = {}
    for i, t in ipairs(found.stats) do
        originals[i] = { t = t, v = rawget(t, "reachBonus") }
    end
    local function restore()
        for i, o in ipairs(originals) do
            local ok = pcall(rawset, o.t, "reachBonus", o.v)
            add("  kembalikan edItemStats#" .. i .. " reachBonus="
                .. ser(o.v) .. " ok=" .. tostring(ok)
                .. " terbaca=" .. ser(rawget(o.t, "reachBonus")))
        end
        if P.gui then pcall(function() P.gui.Enabled = true end) end
    end
    local okMain, errMain = pcall(function()
        for i, o in ipairs(originals) do
            local ok = pcall(rawset, o.t, "reachBonus", 6)
            add("  tulis edItemStats#" .. i .. " reachBonus  "
                .. ser(o.v) .. " -> 6 ok=" .. tostring(ok)
                .. " terbaca=" .. ser(rawget(o.t, "reachBonus")))
        end
        if found.hud then
            callRead("punchRange sesudah tulis",
                rawget(found.hud, "punchRange"))
            callRead("buildRange sesudah tulis",
                rawget(found.hud, "buildRange"))
            callRead("handPower sesudah tulis",
                rawget(found.hud, "handPower"))
        end
        -- Panel sembunyi (menelan klik, terbukti probe-4); klik
        -- mouse TANPA GuiInset = resep place terbukti.
        add("  panel disembunyikan, SATU klik tile jauh...")
        if P.gui then pcall(function() P.gui.Enabled = false end) end
        task.wait(0.4)
        local a = pcall(function()
            vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
        end)
        task.wait(0.12)
        local b = pcall(function()
            vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
        end)
        task.wait(1.5)
        add("  klik terkirim=" .. tostring(a and b))
    end)
    -- Kembalikan SELALU, termasuk kalau bagian di atas error.
    restore()
    task.wait(0.3)
    if not okMain then
        add("  ERROR saat tulis/klik: " .. tostring(errMain)
            .. " (reachBonus sudah dikembalikan di atas)")
    end
    if found.hud then
        callRead("punchRange sesudah dikembalikan",
            rawget(found.hud, "punchRange"))
        callRead("buildRange sesudah dikembalikan",
            rawget(found.hud, "buildRange"))
    end
    add("  CEK DI LAYAR: block terpasang di tile 5 ke kanan?")
    add("  Kena kick? Catat label persisnya kalau iya.")
    add("  Terpasang = reachBonus celah Long Place terbukti.")
    add("  Tidak terpasang = field dihitung ulang / server validasi.")
end)

add("")
add("=== SELESAI PROBE SUNTOPIA-7 ===")
add("Tempel SELURUH hasil ini ke chat + kabarin block jauh")
add("terpasang atau tidak, kena kick atau tidak (tombol SALIN).")
end -- P.run

local okRun, errRun = pcall(P.run)
if not okRun then
    add("")
    add("!!! SCAN ERROR: " .. tostring(errRun))
    add("Baris di atas error ini = titik macetnya. Tempel/screenshot panel ini.")
    if P.gui then pcall(function() P.gui.Enabled = true end) end
end
if P.titleLabel then
    pcall(function() P.titleLabel.Text = "  PROBE SUNTOPIA-7" end)
end
P.copyOk, P.copyVia = P.tryCopy()
P.setStatus(P.copyOk, P.copyVia)
