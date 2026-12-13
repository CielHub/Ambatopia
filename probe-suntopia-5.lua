-- PROBE SUNTOPIA-5 : DUMP KANDIDAT CELAH, READ-ONLY PENUH
-- Latar: peta celah (CELAH-MAP.md) urutan probe-1. Satu probe
-- gabungan, NOL mutasi, NOL klik, NOL kirim input, NOL panggil
-- fungsi aksi game. Yang dibaca: Hud (range/power), fungsi tangan,
-- World, State, outfit, drops, ItemDB contoh.
-- Panggilan baca yang sudah dipakai farm ST (punchRange/buildRange/
-- handPower/State) boleh, tiap panggilan pcall + dicatat hasilnya.
-- Persiapan user: masuk world (akun tes, sesi bersih), execute,
-- tunggu SELESAI, SALIN, tempel laporan ke chat.

local P = { lines = {} }
local function add(s)
    s = tostring(s)
    if #P.lines >= 290 then return end
    P.lines[#P.lines + 1] = s
    print("[SUNPROBE5] " .. s)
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
-- writefile sunprobe5.txt, panel menunjukkan jalur yang benar jalan.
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
        local ok = pcall(writefile, "sunprobe5.txt", text)
        if ok then return true, "file sunprobe5.txt" end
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
    gui.Name = "SunProbe5"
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
    title.Text = "  PROBE SUNTOPIA-5 (scan jalan...)"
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
-- Scan
---------------------------------------------------------------------
function P.run()
add("=== PROBE SUNTOPIA-5 : DUMP KANDIDAT CELAH (READ-ONLY) ===")
add("Waktu lokal executor: " .. os.date("%Y-%m-%d %H:%M:%S"))
add("PlaceId: " .. tostring(game.PlaceId)
    .. " | PlaceVersion: " .. tostring(game.PlaceVersion))
add("User: " .. tostring(LP and LP.Name)
    .. " (" .. tostring(LP and LP.UserId) .. ")")
add("getgc=" .. tostring(type(getgc))
    .. " getconstants=" .. tostring(type(getconsts))
    .. " getupvalues=" .. tostring(type(debug and debug.getupvalues)))

-- Modul game read-only (require timeout, pola probe-2/4).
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
    else
        add("  ItemDB: tidak ada di Shared")
    end
    local invm = shared:FindFirstChild("Inventory")
    if invm then
        local ok, mod = P.requireTimeout(invm, 3)
        add("  require Inventory: " .. (ok and type(mod) or ("GAGAL " .. tostring(mod))))
        if ok then InventoryModule = mod end
    else
        add("  Inventory: tidak ada di Shared")
    end
end)
local function itemName(id)
    local it = ItemDB and id and ItemDB[id]
    return (it and it.name) or ("Item #" .. tostring(id))
end

-- Satu lintasan getgc mengumpulkan semua kandidat (pola finder
-- suntopia.lua), supaya tidak scan berkali-kali.
local found = { hud = {}, arm = {}, outfit = {} }
section("1. Scan getgc (satu lintasan)", function()
    if type(getgc) ~= "function" then
        add("  getgc tidak ada: bagian 2-7 tidak bisa jalan")
        return
    end
    local scanned, stateCalls = 0, 0
    for _, v in ipairs(getgc(true)) do
        scanned += 1
        if scanned % 3000 == 0 then task.wait() end
        local tv = type(v)
        if tv == "table" then
            if not found.world then
                local ok, yes = pcall(function()
                    return type(rawget(v, "fg")) == "table"
                        and type(rawget(v, "bg")) == "table"
                        and type(rawget(v, "w")) == "number"
                        and type(rawget(v, "h")) == "number"
                        and rawget(v, "spawn") ~= nil
                end)
                if ok and yes then found.world = v end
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
            if #found.hud < 3 then
                local ok, yes = pcall(function()
                    return type(rawget(v, "punchRange")) == "function"
                        and type(rawget(v, "handPower")) == "function"
                end)
                if ok and yes then found.hud[#found.hud + 1] = v end
            end
            if not found.stateFn and stateCalls < 25 then
                local fn = rawget(v, "state")
                if type(fn) == "function" then
                    stateCalls += 1
                    local ok, s = pcall(fn)
                    if ok and type(s) == "table"
                        and type(s.x) == "number" and type(s.y) == "number"
                        and s.facing ~= nil and s.vx ~= nil then
                        found.stateFn = fn
                    end
                end
            end
            if not found.drops then
                local ok, yes = pcall(function()
                    local first = rawget(v, 1)
                    if first == nil then return false end
                    return type(first) == "table"
                        and rawget(first, "uid") ~= nil
                        and rawget(first, "frame") ~= nil
                end)
                if ok and yes then found.drops = v end
            end
            if #found.outfit < 3 then
                local ok, yes = pcall(function()
                    return type(rawget(v, "back")) == "number"
                        and type(rawget(v, "face")) == "number"
                        and type(rawget(v, "shirt")) == "number"
                        and type(rawget(v, "hair")) == "number"
                end)
                if ok and yes then found.outfit[#found.outfit + 1] = v end
            end
        elseif tv == "function" then
            local isExec = false
            if isexecutorclosure then
                local okx, x = pcall(isexecutorclosure, v)
                isExec = okx and x == true
            end
            if not isExec then
                local consts = constsOf(v)
                if consts then
                    local score, marks = 0, {}
                    for _, c in pairs(consts) do
                        if c == "forearm" or c == "heldReach"
                            or c == "punchReach" or c == "armAmt" then
                            if not marks[c] then
                                marks[c] = true
                                score += 1
                            end
                        end
                    end
                    if score >= 2 then
                        found.arm[#found.arm + 1] = { fn = v, score = score }
                    end
                end
            end
        end
    end
    table.sort(found.arm, function(a, b) return a.score > b.score end)
    add("  discan=" .. tostring(scanned)
        .. " World=" .. (found.world and "ADA" or "TIDAK")
        .. " Inv=" .. (found.inv and "ADA" or "TIDAK")
        .. " Hud=" .. tostring(#found.hud)
        .. " State=" .. (found.stateFn and "ADA" or "TIDAK")
        .. " Drops=" .. (found.drops and "ADA" or "TIDAK")
        .. " outfit=" .. tostring(#found.outfit)
        .. " fungsiTangan=" .. tostring(#found.arm))
end)

local stateNow
section("2. State() pemain", function()
    if not found.stateFn then
        add("  State tidak ketemu")
        return
    end
    local ok, s = pcall(found.stateFn)
    add("  State() ok=" .. tostring(ok))
    if ok and type(s) == "table" then
        stateNow = s
        dumpShallow("State", s, 50)
    elseif ok then
        add("  hasil bukan tabel: " .. ser(s))
    else
        add("  ERROR " .. tostring(s))
    end
end)

section("3. Inventori + quickbar", function()
    if not found.inv then
        add("  Inv tidak ketemu")
        return
    end
    local sel = rawget(found.inv, "selected")
    add("  Inv.selected = " .. ser(sel)
        .. (type(sel) == "number" and (" (" .. itemName(sel) .. ")") or ""))
    add("  Inv.capacity = " .. ser(rawget(found.inv, "capacity")))
    local slots = rawget(found.inv, "slots")
    if type(slots) == "table" then
        add("  slots jumlah=" .. tostring(#slots) .. " (4 pertama:)")
        for i = 1, math.min(4, #slots) do
            local sl = slots[i]
            if type(sl) == "table" then
                add("    slot[" .. i .. "] id=" .. ser(rawget(sl, "id"))
                    .. " n=" .. ser(rawget(sl, "n"))
                    .. " nama=" .. itemName(rawget(sl, "id")))
            else
                add("    slot[" .. i .. "] = " .. ser(sl))
            end
        end
    end
    -- Tombol quickbar GUI (nama + teks saja, tidak diklik).
    local invGui = pg and pg:FindFirstChild("InventoryGui")
    local holder = invGui and invGui:FindFirstChild("Holder")
    local bar = holder and holder:FindFirstChild("Quickbar")
    if bar then
        local btns = {}
        for _, d in ipairs(bar:GetChildren()) do
            if d:IsA("GuiButton") and d.Visible then btns[#btns + 1] = d end
        end
        table.sort(btns, function(a, b)
            return a.AbsolutePosition.X < b.AbsolutePosition.X
        end)
        add("  tombol Quickbar GUI=" .. tostring(#btns))
        for i, b in ipairs(btns) do
            if i > 6 then break end
            local texts = {}
            for _, d in ipairs(b:GetDescendants()) do
                if d:IsA("TextLabel") and d.Text ~= "" then
                    texts[#texts + 1] = d.Text
                end
            end
            add("    btn[" .. i .. "] " .. b.Name
                .. " teks=" .. table.concat(texts, "/"))
        end
    else
        add("  Quickbar GUI tidak ketemu")
    end
end)

section("4. Hud range/power", function()
    if #found.hud == 0 then
        add("  Hud (punchRange+handPower) tidak ketemu")
        return
    end
    for i, hud in ipairs(found.hud) do
        add("  Hud#" .. i .. " " .. keysLine(hud, 40))
        dumpShallow("Hud#" .. i .. " nilai primitif", hud, 40)
        callRead("punchRange", rawget(hud, "punchRange"))
        callRead("buildRange", rawget(hud, "buildRange"))
        callRead("handPower", rawget(hud, "handPower"))
        if i == 1 then
            dumpFn("Hud.punchRange", rawget(hud, "punchRange"))
            dumpFn("Hud.buildRange", rawget(hud, "buildRange"))
            dumpFn("Hud.handPower", rawget(hud, "handPower"))
        end
    end
    add("  Catatan: nilai di atas untuk pegangan saat probe jalan;")
    add("  bandingkan antar pegangan butuh probe ulang per pegangan.")
end)

section("5. Fungsi tangan (forearm/heldReach/punchReach/armAmt)", function()
    if #found.arm == 0 then
        add("  fungsi tangan skor>=2 tidak ketemu")
        return
    end
    for i = 1, math.min(3, #found.arm) do
        add("  kandidat#" .. i .. " skor=" .. tostring(found.arm[i].score))
        dumpFn("fungsiTangan#" .. i, found.arm[i].fn)
    end
end)

section("6. World field kandidat", function()
    if not found.world then
        add("  World tidak ketemu")
        return
    end
    local w = found.world
    add("  World " .. keysLine(w, 60))
    add("  World.name=" .. ser(rawget(w, "name"))
        .. " w=" .. ser(rawget(w, "w")) .. " h=" .. ser(rawget(w, "h")))
    for _, k in ipairs({ "speedScale", "ghost", "jammerOn" }) do
        add("  World." .. k .. " = " .. ser(rawget(w, k))
            .. " (" .. type(rawget(w, k)) .. ")")
    end
    local pats = { "grav", "veloc", "knock", "hp", "health", "damage",
        "power", "range", "reach", "speed", "jump", "fall", "invuln" }
    local hits = {}
    for k in pairs(w) do
        local lk = string.lower(tostring(k))
        for _, p in ipairs(pats) do
            if string.find(lk, p, 1, true) then
                hits[#hits + 1] = tostring(k) .. "=" .. ser(rawget(w, k))
                break
            end
        end
    end
    table.sort(hits)
    add("  key mirip pola (" .. tostring(#hits) .. "): "
        .. (#hits > 0 and table.concat(hits, ", ") or "(tidak ada)"))
end)

section("7. Outfit aktif", function()
    if #found.outfit == 0 then
        add("  tabel outfit {back,face,shirt,hair} tidak ketemu")
        return
    end
    local invIds = {}
    if found.inv and type(rawget(found.inv, "slots")) == "table" then
        for _, sl in ipairs(rawget(found.inv, "slots")) do
            if type(sl) == "table" and rawget(sl, "id") then
                invIds[rawget(sl, "id")] = true
            end
        end
    end
    for i, o in ipairs(found.outfit) do
        dumpShallow("outfit#" .. i, o, 20)
        local core = {}
        for _, k in ipairs({ "back", "face", "shirt", "hair" }) do
            local val = rawget(o, k)
            core[#core + 1] = k .. "=" .. ser(val)
                .. (type(val) == "number"
                    and (invIds[val] and " (di tas)" or " (BUKAN di tas)")
                    or "")
                .. (type(val) == "number" and (" " .. itemName(val)) or "")
        end
        add("    inti: " .. table.concat(core, ", "))
    end
end)

section("8. Drops di world", function()
    local list = found.drops
    if not list and found.world then
        local dl = rawget(found.world, "dropList")
        if type(dl) == "function" then
            local ok, l = pcall(dl)
            add("  World.dropList() ok=" .. tostring(ok)
                .. " hasil=" .. ser(l))
            if ok and type(l) == "table" then list = l end
        end
    end
    if not list then
        add("  daftar drop tidak ketemu (mungkin world tanpa drop)")
        return
    end
    local drops = {}
    for _, d in ipairs(list) do
        if type(d) == "table" and type(rawget(d, "x")) == "number" then
            drops[#drops + 1] = d
        end
    end
    add("  jumlah drop=" .. tostring(#drops))
    local px = stateNow and stateNow.x or 0
    local py = stateNow and stateNow.y or 0
    table.sort(drops, function(a, b)
        local da = (rawget(a, "x") - px) ^ 2 + (rawget(a, "y") - py) ^ 2
        local db = (rawget(b, "x") - px) ^ 2 + (rawget(b, "y") - py) ^ 2
        return da < db
    end)
    for i = 1, math.min(5, #drops) do
        local d = drops[i]
        add("    drop#" .. i .. " id=" .. ser(rawget(d, "id"))
            .. " (" .. itemName(rawget(d, "id")) .. ")"
            .. " n=" .. ser(rawget(d, "n"))
            .. " tile=" .. string.format("%.2f,%.2f",
                rawget(d, "x"), rawget(d, "y"))
            .. " uid=" .. ser(rawget(d, "uid")))
    end
end)

section("9. ItemDB contoh", function()
    if not ItemDB then
        add("  ItemDB tidak terbaca")
        return
    end
    local total = 0
    for _ in pairs(ItemDB) do total += 1 end
    add("  ItemDB entri=" .. tostring(total))
    local wants = { "dirt", "wood block", "digger", "rayman", "fist" }
    local shown = 0
    local ids = sortedKeys(ItemDB)
    for _, id in ipairs(ids) do
        local it = ItemDB[id]
        if type(it) == "table" and type(it.name) == "string" then
            local ln = string.lower(it.name)
            local match = false
            for _, w in ipairs(wants) do
                if string.find(ln, w, 1, true) then match = true break end
            end
            if match and shown < 12 then
                shown += 1
                local extra = {}
                for k, v in pairs(it) do
                    local lk = string.lower(tostring(k))
                    if string.find(lk, "power", 1, true)
                        or string.find(lk, "damage", 1, true)
                        or string.find(lk, "range", 1, true)
                        or string.find(lk, "reach", 1, true)
                        or string.find(lk, "hit", 1, true) then
                        extra[#extra + 1] = tostring(k) .. "=" .. ser(v)
                    end
                end
                table.sort(extra)
                add("  [" .. tostring(id) .. "] " .. it.name
                    .. " kind=" .. ser(it.kind)
                    .. " hits=" .. ser(it.hits)
                    .. (#extra > 0 and (" " .. table.concat(extra, " ")) or "")
                    .. " | " .. keysLine(it, 25))
            end
        end
    end
    if shown == 0 then add("  tidak ada item cocok nama contoh") end
end)

add("")
add("=== SELESAI PROBE SUNTOPIA-5 (read-only, nol mutasi) ===")
add("Tempel SELURUH hasil ini ke chat (tombol SALIN di panel).")
end -- P.run

local okRun, errRun = pcall(P.run)
if not okRun then
    add("")
    add("!!! SCAN ERROR: " .. tostring(errRun))
    add("Baris di atas error ini = titik macetnya. Tempel/screenshot panel ini.")
end
if P.titleLabel then
    pcall(function() P.titleLabel.Text = "  PROBE SUNTOPIA-5" end)
end
P.copyOk, P.copyVia = P.tryCopy()
P.setStatus(P.copyOk, P.copyVia)
