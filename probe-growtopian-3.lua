-- PROBE GROWTOPIAN-3 : MEKANISME AKSI TANGAN LOKAL (READ-ONLY)
-- Temuan diagnosa v0.1.2: kandidat skor tertinggi (7) itu renderer
-- pemain LAIN (WorldSystems.Others), bind upvalue gagal; kandidat
-- Client.Game skor 6/5/4 tidak punya upvalue sama sekali. World punya
-- field actTile/actSrc/keyPunching/punchFresh. Probe ini memotret
-- field-field itu sebelum/sesudah pukulan manual + mencari fungsi yang
-- menyebutnya di konstanta. TIDAK menulis apa pun, TIDAK memanggil remote.
-- Cara: execute di dalam world, tunggu hitung mundur, PUKUL MANUAL
-- sekali (tombol punch) saat hitung mundur, lalu SALIN laporannya.
local P = { lines = {} }
local LP = game:GetService("Players").LocalPlayer
local label
pcall(function()
    local pg = LP and LP:FindFirstChild("PlayerGui")
    local gui = Instance.new("ScreenGui")
    gui.Name = "GtoProbe3"
    gui.ResetOnSpawn = false
    local parent = nil
    if type(gethui) == "function" then pcall(function() parent = gethui() end) end
    if not parent then parent = pg end
    if not parent then return end
    gui.Parent = parent
    label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.62, 0, 0.52, 0)
    label.Position = UDim2.new(0.02, 0, 0.04, 0)
    label.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
    label.BackgroundTransparency = 0.15
    label.TextColor3 = Color3.fromRGB(220, 220, 220)
    label.Font = Enum.Font.Code
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Top
    label.Text = "PROBE GROWTOPIAN-3\nmenyiapkan..."
    label.Parent = gui
    local copyBtn = Instance.new("TextButton")
    copyBtn.Size = UDim2.new(0, 80, 0, 30)
    copyBtn.Position = UDim2.new(0.02, 0, 0.57, 0)
    copyBtn.BackgroundColor3 = Color3.fromRGB(40, 90, 40)
    copyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    copyBtn.Font = Enum.Font.Code
    copyBtn.TextSize = 14
    copyBtn.Text = "SALIN"
    copyBtn.Parent = gui
    copyBtn.MouseButton1Click:Connect(function()
        local text = table.concat(P.lines, "\n")
        pcall(function()
            if type(setclipboard) == "function" then setclipboard(text)
            elseif type(toclipboard) == "function" then toclipboard(text) end
        end)
        copyBtn.Text = "TERSALIN"
    end)
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 80, 0, 30)
    closeBtn.Position = UDim2.new(0.02, 86, 0.57, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(120, 40, 40)
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Font = Enum.Font.Code
    closeBtn.TextSize = 14
    closeBtn.Text = "TUTUP"
    closeBtn.Parent = gui
    closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)
end)
local function show(extra)
    if label then
        label.Text = table.concat(P.lines, "\n") .. (extra and ("\n" .. extra) or "")
    end
end
local function add(s)
    s = tostring(s)
    P.lines[#P.lines + 1] = s
    print("[GTOPROBE3] " .. s)
    show()
end

add("=== PROBE GROWTOPIAN-3 : MEKANISME AKSI TANGAN ===")
add("PlaceVersion: " .. tostring(game.PlaceVersion) .. " | User: " .. tostring(LP and LP.Name))

local all = {}
if type(getgc) == "function" then
    for attempt = 1, 6 do
        local ok, res = pcall(getgc, true)
        if ok and type(res) == "table" and #res > 0 then
            all = res
            local found = false
            for _, v in ipairs(all) do
                if type(v) == "table" and type(rawget(v, "fg")) == "table"
                    and type(rawget(v, "w")) == "number" and rawget(v, "spawn") ~= nil then
                    found = true
                    break
                end
            end
            add("scan getgc percobaan " .. attempt .. ": " .. #all .. " entri, world=" .. tostring(found))
            if found then break end
        end
    end
end

local world
for _, v in ipairs(all) do
    if type(v) == "table" and type(rawget(v, "fg")) == "table" and type(rawget(v, "bg")) == "table"
        and type(rawget(v, "w")) == "number" and type(rawget(v, "h")) == "number"
        and rawget(v, "spawn") ~= nil then
        world = v
        break
    end
end
add("world: " .. (world and ("ADA name=" .. tostring(rawget(world, "name"))
    .. " w=" .. world.w .. " h=" .. world.h) or "TIDAK KETEMU"))
if not world then
    add("BERHENTI: world tidak ketemu, pastikan sudah di dalam world.")
    return
end

local function snap(tag)
    local parts = {}
    for k, v in pairs(world) do
        if type(k) == "string" then
            local low = k:lower()
            if low:find("act", 1, true) or low:find("punch", 1, true)
                or low:find("held", 1, true) or low:find("swing", 1, true) then
                if type(v) == "number" or type(v) == "boolean" or type(v) == "string" then
                    parts[#parts + 1] = k .. "=" .. tostring(v)
                else
                    parts[#parts + 1] = k .. ":" .. type(v)
                end
            end
        end
    end
    table.sort(parts)
    add(tag .. " | " .. table.concat(parts, " "))
    return table.concat(parts, " ")
end

add("")
add("--- A. POTRET FIELD AKSI WORLD ---")
local base = snap("awal")
for i = 8, 1, -1 do
    show(">>> PUKUL MANUAL SEKALI dalam " .. i .. " detik <<<")
    task.wait(1)
end
show(">>> SEKARANG PUKUL MANUAL <<<")
local changed = false
for i = 1, 16 do
    task.wait(0.5)
    local now = snap("t+" .. string.format("%.1f", i * 0.5) .. "s")
    if now ~= base then changed = true end
end
add("field aksi berubah selama pukulan: " .. tostring(changed))

add("")
add("--- B. FUNGSI YANG MENYEBUT FIELD AKSI DI KONSTANTA ---")
do
    local want = { actTile = true, actSrc = true, keyPunching = true, punchFresh = true }
    local shown = 0
    for _, v in ipairs(all) do
        if shown >= 20 then break end
        if type(v) == "function" and type(getconstants) == "function" then
            local skip = false
            if type(isexecutorclosure) == "function" then
                local okE, isE = pcall(isexecutorclosure, v)
                if okE and isE then skip = true end
            end
            if not skip then
                local okC, cs = pcall(getconstants, v)
                if okC and type(cs) == "table" then
                    local hits = {}
                    for _, c in pairs(cs) do
                        if want[c] then hits[#hits + 1] = c end
                    end
                    if #hits > 0 then
                        shown = shown + 1
                        local okN, nm = pcall(debug.info, v, "n")
                        local okS, src = pcall(debug.info, v, "s")
                        local okP, np = pcall(debug.info, v, "a")
                        add("  fn#" .. shown .. " " .. tostring(okN and nm or "?")
                            .. " params=" .. tostring(okP and np or "?")
                            .. " src=" .. tostring(okS and src or "?")
                            .. " menyebut: " .. table.concat(hits, ", "))
                    end
                end
            end
        end
    end
    add("  total fungsi menyebut field aksi: " .. shown)
end

add("")
add("--- C. KANDIDAT TANGAN SKOR>=4 (sumber + upvalue) ---")
do
    local weights = { forearm = 2, punchReach = 2, heldReach = 1, armFront = 1,
        armBack = 1, swingHeld = 1, heldBack = 1, armAmt = 1, swingRot = 1 }
    local cands = {}
    for _, v in ipairs(all) do
        if type(v) == "function" and type(getconstants) == "function" then
            local skip = false
            if type(isexecutorclosure) == "function" then
                local okE, isE = pcall(isexecutorclosure, v)
                if okE and isE then skip = true end
            end
            if not skip then
                local okC, cs = pcall(getconstants, v)
                if okC and type(cs) == "table" then
                    local seen, score = {}, 0
                    for _, c in pairs(cs) do
                        if weights[c] and not seen[c] then
                            seen[c] = true
                            score = score + weights[c]
                        end
                    end
                    if score >= 4 then cands[#cands + 1] = { fn = v, sc = score } end
                end
            end
        end
    end
    table.sort(cands, function(a, b) return a.sc > b.sc end)
    add("  total kandidat: " .. #cands)
    for i = 1, math.min(#cands, 8) do
        local v = cands[i].fn
        local okN, nm = pcall(debug.info, v, "n")
        local okS, src = pcall(debug.info, v, "s")
        local okP, np = pcall(debug.info, v, "a")
        local nUp = 0
        if type(getupvalues) == "function" then
            local okU, ups = pcall(getupvalues, v)
            if okU and type(ups) == "table" then
                for _ in pairs(ups) do nUp = nUp + 1 end
            end
        end
        add("  A" .. i .. " score=" .. cands[i].sc .. " " .. tostring(okN and nm or "?")
            .. " params=" .. tostring(okP and np or "?") .. " upvalues=" .. nUp
            .. " src=" .. tostring(okS and src or "?"))
    end
end

add("")
add("=== SELESAI PROBE GROWTOPIAN-3 ===")
add("Tempel SELURUH hasil ini ke chat (tombol SALIN).")
pcall(function()
    local text = table.concat(P.lines, "\n")
    if type(setclipboard) == "function" then setclipboard(text)
    elseif type(toclipboard) == "function" then toclipboard(text) end
end)
show()
