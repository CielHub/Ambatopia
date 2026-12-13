-- PROBE SUNTOPIA-2 : INPUT / KEYBIND (rencana gerak tanpa hook)
-- READ-ONLY TOTAL: TIDAK mengganti fungsi game apa pun, TIDAK
-- setupvalue, TIDAK memanggil remote, TIDAK mengirim input, TIDAK
-- menggerakkan karakter. Cuma membaca & melapor.
-- Latar: anti-cheat Suntopia kick "Hook:Keybind.isDown" karena AmbaHub
-- mengganti isDown game. Probe ini memetakan Keybind/isDown + tombol
-- gerak GUI supaya gerak bisa diganti VirtualInputManager (event
-- keyboard sungguhan) tanpa menyentuh fungsi game.
-- Jalankan SEKALI, di DALAM world. Hasil: panel + clipboard.

local P = { lines = {} }
local function add(s)
    s = tostring(s)
    P.lines[#P.lines + 1] = s
    print("[SUNPROBE2] " .. s)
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
-- writefile sunprobe2.txt, panel menunjukkan jalur yang benar jalan.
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
        local ok = pcall(writefile, "sunprobe2.txt", text)
        if ok then return true, "file sunprobe2.txt" end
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
    gui.Name = "SunProbe2"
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
    title.Text = "  PROBE SUNTOPIA-2 (scan jalan...)"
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
add("=== PROBE SUNTOPIA-2 : INPUT / KEYBIND ===")
add("Waktu lokal executor: " .. os.date("%Y-%m-%d %H:%M:%S"))
add("PlaceId: " .. tostring(game.PlaceId) .. " | PlaceVersion: " .. tostring(game.PlaceVersion))
add("User: " .. tostring(LP and LP.Name) .. " (" .. tostring(LP and LP.UserId) .. ")")

--------------------------------------------------------------------
add("")
add("--- A. MODUL BERNAMA KEYBIND / WORLDMENU / INPUT ---")
-- Kumpulkan kandidat ModuleScript dari tempat yang masuk akal.
P.cands, P.seen = {}, {}
local function consider(m)
    if P.seen[m] then return end
    P.seen[m] = true
    local ln = string.lower(m.Name)
    if ln:find("keybind", 1, true) or ln:find("worldmenu", 1, true)
        or ln:find("input", 1, true) or ln:find("control", 1, true)
        or ln == "menu" then
        P.cands[#P.cands + 1] = m
    end
end
if type(getloadedmodules) == "function" then
    local okL, list = pcall(getloadedmodules)
    if okL and type(list) == "table" then
        for _, m in ipairs(list) do consider(m) end
    end
end
for _, root in ipairs({ RS, pg, LP and LP:FindFirstChild("PlayerScripts") }) do
    if root then
        local ok, desc = pcall(function() return root:GetDescendants() end)
        if ok then
            for _, d in ipairs(desc) do
                if d:IsA("ModuleScript") then consider(d) end
            end
        end
    end
end
add("  kandidat modul: " .. tostring(#P.cands))
for _, m in ipairs(P.cands) do add("  M " .. full(m)) end

--------------------------------------------------------------------
add("")
add("--- B. ISI MODUL + FUNGSI isDown (baca saja) ---")
local function dumpFn(tag, fn)
    local okS, src = pcall(debug.info, fn, "s")
    local okL, line = pcall(debug.info, fn, "l")
    local okN, nm = pcall(debug.info, fn, "n")
    add("    " .. tag .. " nama=" .. tostring(okN and nm or "?")
        .. " sumber=" .. tostring(okS and src or "?")
        .. " baris=" .. tostring(okL and line or "?"))
    if type(getconstants) == "function" then
        local okC, cs = pcall(getconstants, fn)
        if okC and type(cs) == "table" then
            local strs = {}
            for _, c in pairs(cs) do
                if type(c) == "string" then strs[#strs + 1] = c end
            end
            table.sort(strs)
            add("    konstanta string (" .. tostring(#strs) .. "): "
                .. table.concat(strs, " | "):sub(1, 600))
        end
    end
    local gu = (debug and debug.getupvalues) or getupvalues
    if type(gu) == "function" then
        local okU, ups = pcall(gu, fn)
        if okU and type(ups) == "table" then
            local parts = {}
            for i, u in pairs(ups) do
                if type(u) == "table" then
                    parts[#parts + 1] = "[" .. tostring(i) .. "]tabel(" .. keysOf(u, 12) .. ")"
                else
                    parts[#parts + 1] = "[" .. tostring(i) .. "]" .. type(u)
                end
            end
            table.sort(parts)
            add("    upvalue: " .. table.concat(parts, " ; "):sub(1, 800))
        end
    end
end
P.isDownFns = {}
for _, m in ipairs(P.cands) do
    add("  require " .. full(m) .. " ...")
    local okR, mod = P.requireTimeout(m, 2)
    if not okR then
        add("  " .. full(m) .. ": require GAGAL " .. tostring(mod):sub(1, 120))
    elseif type(mod) ~= "table" then
        add("  " .. full(m) .. ": require -> " .. type(mod))
    else
        add("  " .. full(m) .. ": " .. keysOf(mod, 40))
        local f = rawget(mod, "isDown")
        if type(f) ~= "function" then
            local okI, v = pcall(function() return mod.isDown end)
            if okI and type(v) == "function" then f = v end
        end
        if type(f) == "function" then
            if P.isDownFns[f] then
                add("    isDown: FUNGSI SAMA dengan " .. P.isDownFns[f])
            else
                P.isDownFns[f] = full(m)
                dumpFn("isDown", f)
            end
            -- Tabel default keybind kalau ada (saved/keybinds/defaults):
            for _, kn in ipairs({ "saved", "keybinds", "defaults", "binds", "keys" }) do
                local t = rawget(mod, kn)
                if type(t) == "table" then
                    add("    " .. kn .. ": " .. keysOf(t, 20))
                    for k, v in pairs(t) do
                        add("      " .. tostring(k) .. " = " .. tostring(v)
                            .. " (" .. type(v) .. ")")
                    end
                end
            end
        else
            add("    isDown: tidak ada di tabel ini")
        end
    end
end

--------------------------------------------------------------------
add("")
add("--- C. TOMBOL GUI YANG KELIHATAN (calon tombol gerak) ---")
do
    local n = 0
    if pg then
        local ok, desc = pcall(function() return pg:GetDescendants() end)
        if ok then
            for _, d in ipairs(desc) do
                if n >= 80 then break end
                if d:IsA("GuiButton") and d.Visible then
                    n = n + 1
                    local pos, size = d.AbsolutePosition, d.AbsoluteSize
                    add("  [" .. d.ClassName .. "] " .. full(d)
                        .. " teks='" .. tostring(d:IsA("TextButton") and d.Text or "")
                        .. "' pos=" .. string.format("%.0f,%.0f", pos.X, pos.Y)
                        .. " ukuran=" .. string.format("%.0fx%.0f", size.X, size.Y))
                end
            end
        end
    end
    add("  total tombol kelihatan dicatat=" .. tostring(n))
end

--------------------------------------------------------------------
add("")
add("--- D. KESIAPAN VIRTUALINPUTMANAGER (tanpa mengirim apa pun) ---")
do
    local okV, vim = pcall(function() return game:GetService("VirtualInputManager") end)
    add("  VirtualInputManager: " .. (okV and vim and "ADA" or "TIDAK"))
    if okV and vim then
        add("  SendKeyEvent: " .. type(vim.SendKeyEvent)
            .. " | SendMouseButtonEvent: " .. type(vim.SendMouseButtonEvent)
            .. " | SendTouchEvent: " .. type(vim.SendTouchEvent))
    end
    local uis = game:GetService("UserInputService")
    add("  TouchEnabled=" .. tostring(uis.TouchEnabled)
        .. " KeyboardEnabled=" .. tostring(uis.KeyboardEnabled)
        .. " MouseEnabled=" .. tostring(uis.MouseEnabled))
end

add("")
add("--- E. JALUR SALIN LAPORAN ---")
add("  setclipboard=" .. type(setclipboard)
    .. " toclipboard=" .. type(toclipboard)
    .. " writefile=" .. type(writefile))

add("")
add("=== SELESAI PROBE SUNTOPIA-2 ===")
add("Tempel SELURUH hasil ini ke chat (tombol SALIN di panel).")

end -- P.run

local okRun, errRun = pcall(P.run)
if not okRun then
    add("")
    add("!!! SCAN ERROR: " .. tostring(errRun))
    add("Baris di atas error ini = titik macetnya. Tempel/screenshot panel ini.")
end
if P.titleLabel then
    pcall(function() P.titleLabel.Text = "  PROBE SUNTOPIA-2" end)
end
P.copyOk, P.copyVia = P.tryCopy()
P.setStatus(P.copyOk, P.copyVia)
