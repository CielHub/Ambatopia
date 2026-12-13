-- PROBE SUNTOPIA-8 v2 : CARI TABEL LIVE reachBonus, READ-ONLY
-- v2: getgc mengembalikan daftar berubah/terpotong antar panggilan
-- (laporan 14 Des: discan 99000 kosong, 76793 ketemu, 42000
-- kosong), jadi scan diulang sampai Hud+Inv ketemu maks 6x.
-- Latar: probe-7 reachBonus=6 ke 10 salinan edItemStats getgc
-- tidak mengubah punchRange (tetap 2.5). Probe ini READ-ONLY
-- penuh: cari dari mana punchRange membaca reachBonus (fungsi
-- berkonstanta edItemStats, upvalue Hud, pemilik
-- adminRangeOff/isStaffCached, identitas salinan antar panggilan
-- dan sesudah user ganti pegangan). Nol mutasi, nol klik, nol hook.
-- Persiapan user: akun tes, sesi bersih, MASUK WORLD dulu sampai
-- karakter kelihatan, lalu execute; saat hitung mundur 8 dtk,
-- GANTI PEGANGAN ke item lain (Wrench/Dirt) sekali.

local P = { lines = {} }
local function add(s)
    s = tostring(s)
    if #P.lines >= 290 then return end
    P.lines[#P.lines + 1] = s
    print("[SUNPROBE8] " .. s)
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
-- writefile sunprobe8.txt, panel menunjukkan jalur yang benar jalan.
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
        local ok = pcall(writefile, "sunprobe8.txt", text)
        if ok then return true, "file sunprobe8.txt" end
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
    gui.Name = "SunProbe8"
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
    frame.Size = UDim2.new(0.62, 0, 0.52, 0) -- panel kecil, tidak makan layar (user 13 Des)
    frame.Position = UDim2.new(0.02, 0, 0.04, 0)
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
    title.TextSize = 13
    title.ZIndex = 1000
    title.Text = "  PROBE SUNTOPIA-8 (scan jalan...)"
    title.Parent = frame
    P.titleLabel = title
    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -12, 0, 22)
    status.Position = UDim2.new(0, 6, 0, 34)
    status.BackgroundTransparency = 1
    status.TextColor3 = Color3.fromRGB(255, 220, 120)
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.Font = Enum.Font.Code
    status.TextSize = 11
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
    box.TextSize = 11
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
-- Scan read-only: fungsi edItemStats, tabel admin, salinan stats
---------------------------------------------------------------------
function P.run()
add("=== PROBE SUNTOPIA-8 : CARI TABEL LIVE (READ-ONLY) ===")
add("Waktu lokal executor: " .. os.date("%Y-%m-%d %H:%M:%S"))
add("PlaceId: " .. tostring(game.PlaceId)
    .. " | PlaceVersion: " .. tostring(game.PlaceVersion))
add("User: " .. tostring(LP and LP.Name)
    .. " (" .. tostring(LP and LP.UserId) .. ")")
add("getgc=" .. tostring(type(getgc))
    .. " getconstants=" .. tostring(type(getconsts)))
add("PERSIAPAN: di dalam world, karakter kelihatan.")
add("Nanti ada hitung mundur 8 dtk: GANTI PEGANGAN sekali")
add("(mis. Fist -> Wrench/Dirt) saat hitung mundur itu.")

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
local function statsSig(t)
    return "reachBonus=" .. ser(rawget(t, "reachBonus"))
        .. " breakDamage=" .. ser(rawget(t, "breakDamage"))
        .. " oneHitMode=" .. ser(rawget(t, "oneHitMode"))
        .. " far=" .. ser(rawget(t, "far"))
end
local function isStats(t)
    local ok, yes = pcall(function()
        return rawget(t, "reachBonus") ~= nil
            and rawget(t, "breakDamage") ~= nil
            and rawget(t, "oneHitMode") ~= nil
    end)
    return ok and yes
end

-- Satu lintasan getgc: fungsi berkonstanta edItemStats, tabel
-- pemilik adminRangeOff/isStaffCached, salinan edItemStats,
-- World longgar, Inv, Hud. Dipakai ulang untuk scan sesudah
-- ganti pegangan (banding identitas + nilai).
local function scanAll(label)
    local f = { fns = {}, admin = {}, stats = {}, world = nil,
        inv = nil, hud = nil, scanned = 0 }
    if type(getgc) ~= "function" then
        add("  " .. label .. ": getgc tidak ada")
        return f
    end
    for _, v in ipairs(getgc(true)) do
        f.scanned += 1
        if f.scanned % 3000 == 0 then task.wait() end
        local tv = type(v)
        if tv == "function" and #f.fns < 10 then
            local consts = constsOf(v)
            if consts then
                for _, c in pairs(consts) do
                    if c == "edItemStats" then
                        local dup = false
                        for _, g in ipairs(f.fns) do
                            if g == v then dup = true break end
                        end
                        if not dup then f.fns[#f.fns + 1] = v end
                        break
                    end
                end
            end
        elseif tv == "table" and v ~= ItemDB then
            if #f.admin < 5 then
                local ok, yes = pcall(function()
                    return rawget(v, "adminRangeOff") ~= nil
                        or rawget(v, "isStaffCached") ~= nil
                end)
                if ok and yes then
                    local dup = false
                    for _, t in ipairs(f.admin) do
                        if t == v then dup = true break end
                    end
                    if not dup then f.admin[#f.admin + 1] = v end
                end
            end
            if #f.stats < 20 and isStats(v) then
                local dup = false
                for _, t in ipairs(f.stats) do
                    if t == v then dup = true break end
                end
                if not dup then f.stats[#f.stats + 1] = v end
            end
            if not f.world then
                local ok, yes = pcall(function()
                    return type(rawget(v, "fg")) == "table"
                        and type(rawget(v, "bg")) == "table"
                        and type(rawget(v, "w")) == "number"
                        and type(rawget(v, "h")) == "number"
                end)
                if ok and yes then f.world = v end
            end
            if not f.inv then
                local ok, yes = pcall(function()
                    local byMeta = InventoryModule ~= nil
                        and getmetatable(v) == InventoryModule
                    return (byMeta or rawget(v, "capacity") ~= nil)
                        and type(rawget(v, "slots")) == "table"
                        and rawget(v, "selected") ~= nil
                end)
                if ok and yes then f.inv = v end
            end
            if not f.hud then
                local ok, yes = pcall(function()
                    return type(rawget(v, "punchRange")) == "function"
                        and type(rawget(v, "handPower")) == "function"
                end)
                if ok and yes then f.hud = v end
            end
        end
    end
    add("  " .. label .. ": discan=" .. tostring(f.scanned)
        .. " fnEdItemStats=" .. tostring(#f.fns)
        .. " tabelAdmin=" .. tostring(#f.admin)
        .. " salinanStats=" .. tostring(#f.stats)
        .. " World=" .. (f.world and "ADA" or "TIDAK")
        .. " Inv=" .. (f.inv and "ADA" or "TIDAK")
        .. " Hud=" .. (f.hud and "ADA" or "TIDAK"))
    return f
end

-- getgc tidak stabil antar panggilan (bukti laporan v1): satu
-- scan kosong tidak membuktikan apa-apa. Ulang sampai Hud+Inv
-- ketemu, maks 6 percobaan jeda 1 dtk; pakai scan berhasil yang
-- sama untuk semua bagian dump. Gagal 6x: kembalikan percobaan
-- terbaik + laporan jujur.
local function scanUntil(label)
    local best, bestScore = nil, -1
    for attempt = 1, 6 do
        local f = scanAll(label .. " percobaan " .. attempt .. "/6")
        local score = (f.hud and 2 or 0) + (f.inv and 2 or 0)
            + (f.world and 1 or 0) + #f.fns + #f.stats
        if score > bestScore then best, bestScore = f, score end
        if f.hud and f.inv then return f, true end
        if attempt < 6 then task.wait(1) end
    end
    add("  " .. label .. ": getgc tidak stabil sesudah 6 percobaan,")
    add("  Hud/Inv belum ketemu bersamaan. Execute ulang di dalam")
    add("  world sampai karakter kelihatan, lalu tempel laporan ini.")
    return best, false
end

local found
section("1. Scan awal", function()
    found = scanUntil("scan awal")
    if found.inv then
        local sel = rawget(found.inv, "selected")
        add("  Inv.selected=" .. ser(sel)
            .. (type(sel) == "number"
                and (" (" .. itemName(sel) .. ")") or ""))
    end
    if found.world then
        add("  World adminRangeOff="
            .. ser(rawget(found.world, "adminRangeOff"))
            .. " antiGravOn=" .. ser(rawget(found.world, "antiGravOn"))
            .. " (dicatat saja)")
    end
end)
found = found or { fns = {}, admin = {}, stats = {} }

-- Upvalue satu fungsi, diperdalam: upvalue tabel dicek apakah
-- pemilik reachBonus/adminRangeOff/isStaffCached + nilainya.
local function dumpUpvaluesDeep(label, fn)
    local ups = upvaluesOf(fn)
    local ks = {}
    for k in pairs(ups) do ks[#ks + 1] = k end
    table.sort(ks, function(a, b) return tostring(a) < tostring(b) end)
    add("  " .. label .. " upvalue mentah: jumlah=" .. tostring(#ks))
    for _, k in ipairs(ks) do
        local v = ups[k]
        local extra = ""
        if type(v) == "table" then
            local n = 0
            for _ in pairs(v) do n += 1 end
            extra = " keys=" .. tostring(n)
            for _, key in ipairs({ "reachBonus", "adminRangeOff",
                "isStaffCached", "breakDamage", "oneHitMode" }) do
                local ok, val = pcall(rawget, v, key)
                if ok and val ~= nil then
                    extra = extra .. " " .. key .. "=" .. ser(val)
                end
            end
            if isStats(v) then extra = extra .. " [edItemStats]" end
        end
        add("    up[" .. tostring(k) .. "] " .. type(v)
            .. "=" .. ser(v) .. extra)
    end
    if debug and debug.getinfo then
        local ok, info = pcall(debug.getinfo, fn, "Slnu")
        if ok and type(info) == "table" then
            add("    getinfo source=" .. ser(info.source)
                .. " linedefined=" .. ser(info.linedefined)
                .. " name=" .. ser(info.name)
                .. " nups=" .. ser(info.nups))
        else
            add("    getinfo: tidak terbaca (" .. tostring(info) .. ")")
        end
    end
end

section("2. Fungsi berkonstanta edItemStats", function()
    if #found.fns == 0 then
        add("  tidak ketemu (di lobby? atau konstanta terenkripsi)")
    end
    for i, fn in ipairs(found.fns) do
        dumpFn("fnEdItemStats#" .. i, fn)
        dumpUpvaluesDeep("fnEdItemStats#" .. i, fn)
    end
end)

section("3. Hud punchRange/buildRange/handPower mentah", function()
    if not found.hud then
        add("  Hud tidak ketemu")
        return
    end
    for _, name in ipairs({ "punchRange", "buildRange", "handPower" }) do
        local fn = rawget(found.hud, name)
        dumpFn("Hud." .. name, fn)
        if type(fn) == "function" then
            dumpUpvaluesDeep("Hud." .. name, fn)
            callRead(name, fn)
        end
    end
end)

section("4. Tabel pemilik adminRangeOff/isStaffCached", function()
    if #found.admin == 0 then
        add("  tidak ketemu pemilik kedua key itu")
    end
    for i, t in ipairs(found.admin) do
        add("  tabelAdmin#" .. i .. " adminRangeOff="
            .. ser(rawget(t, "adminRangeOff"))
            .. " isStaffCached=" .. ser(rawget(t, "isStaffCached"))
            .. " apakahWorld=" .. tostring(t == found.world))
        add("    " .. keysLine(t, 40))
        dumpShallow("tabelAdmin#" .. i .. " nilai", t, 40)
    end
end)

section("5. Identitas salinan edItemStats antar panggilan", function()
    add("  salinan awal=" .. tostring(#found.stats))
    for i, t in ipairs(found.stats) do
        add("  stats#" .. i .. " " .. statsSig(t))
    end
    if found.hud then
        for n = 1, 3 do
            callRead("punchRange panggilan " .. n,
                rawget(found.hud, "punchRange"))
            task.wait(0.5)
        end
    end
    local again = scanUntil("scan sesudah 3x punchRange")
    add("  salinan sesudah=" .. tostring(#again.stats)
        .. " (awal " .. tostring(#found.stats) .. ")")
    local oldSet = {}
    for _, t in ipairs(found.stats) do oldSet[t] = statsSig(t) end
    local newCount, changed = 0, 0
    for i, t in ipairs(again.stats) do
        if oldSet[t] == nil then
            newCount += 1
            add("  stats BARU #" .. i .. " " .. statsSig(t))
        elseif oldSet[t] ~= statsSig(t) then
            changed += 1
            add("  stats BERUBAH #" .. i .. " " .. oldSet[t]
                .. " -> " .. statsSig(t))
        end
    end
    add("  ringkasan: baru=" .. tostring(newCount)
        .. " berubah=" .. tostring(changed)
        .. " (baru/berubah = statistik dihitung ulang)")
    found.statsAfterCalls = again.stats
end)

section("6. Ganti pegangan lalu scan ulang", function()
    add("  GANTI PEGANGAN SEKARANG ke item lain")
    add("  (mis. Fist -> Wrench/Dirt), sekali saja,")
    add("  selama hitung mundur ini:")
    for i = 8, 1, -1 do
        add("  scan ulang dalam " .. tostring(i) .. "...")
        task.wait(1)
    end
    local after = scanUntil("scan sesudah ganti pegangan")
    if after.inv then
        local sel = rawget(after.inv, "selected")
        add("  Inv.selected sesudah=" .. ser(sel)
            .. (type(sel) == "number"
                and (" (" .. itemName(sel) .. ")") or ""))
    end
    if after.hud then
        callRead("punchRange sesudah ganti",
            rawget(after.hud, "punchRange"))
        callRead("buildRange sesudah ganti",
            rawget(after.hud, "buildRange"))
        callRead("handPower sesudah ganti",
            rawget(after.hud, "handPower"))
    end
    if after.world then
        add("  World adminRangeOff="
            .. ser(rawget(after.world, "adminRangeOff"))
            .. " antiGravOn=" .. ser(rawget(after.world, "antiGravOn")))
    end
    local beforeSet = {}
    for _, t in ipairs(found.stats) do beforeSet[t] = statsSig(t) end
    local newCount, changed = 0, 0
    for i, t in ipairs(after.stats) do
        if beforeSet[t] == nil then
            newCount += 1
            add("  stats BARU sesudah ganti #" .. i
                .. " " .. statsSig(t))
        elseif beforeSet[t] ~= statsSig(t) then
            changed += 1
            add("  stats BERUBAH sesudah ganti #" .. i .. " "
                .. beforeSet[t] .. " -> " .. statsSig(t)
                .. " [KANDIDAT LIVE]")
        end
    end
    add("  ringkasan ganti pegangan: salinan="
        .. tostring(#after.stats) .. " baru=" .. tostring(newCount)
        .. " berubah=" .. tostring(changed))
    if changed == 0 and newCount == 0 then
        add("  tidak ada salinan berubah: statistik live mungkin")
        add("  di upvalue/closure, atau pegangan tidak terganti")
    end
end)

add("")
add("=== SELESAI PROBE SUNTOPIA-8 (read-only, nol mutasi) ===")
add("Tempel SELURUH hasil ini ke chat (tombol SALIN di panel).")
end -- P.run

local okRun, errRun = pcall(P.run)
if not okRun then
    add("")
    add("!!! SCAN ERROR: " .. tostring(errRun))
    add("Baris di atas error ini = titik macetnya. Tempel/screenshot panel ini.")
    if P.gui then pcall(function() P.gui.Enabled = true end) end
end
if P.titleLabel then
    pcall(function() P.titleLabel.Text = "  PROBE SUNTOPIA-8" end)
end
P.copyOk, P.copyVia = P.tryCopy()
P.setStatus(P.copyOk, P.copyVia)
