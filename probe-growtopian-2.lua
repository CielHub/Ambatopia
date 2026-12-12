-- PROBE GROWTOPIAN-2 : POHON + ANIMASI TANGAN (lanjutan Topian v0.1.0)
-- Gejala: Game references Trees: NO, Animation: NO; sisanya OK.
-- READ-ONLY: tidak memanggil remote, tidak menggerakkan karakter.
-- Jalankan di world yang ADA pohonnya (seed tertanam, lebih bagus lagi
-- ada yang sudah siap panen). Panel SALIN + print + clipboard.
local P = { lines = {} }
local function add(s)
    s = tostring(s)
    P.lines[#P.lines + 1] = s
    print("[GTOPROBE2] " .. s)
end
local function keysOf(t, limit)
    if type(t) ~= "table" then return "(" .. type(t) .. ")" end
    local ks = {}
    for k in pairs(t) do ks[#ks + 1] = tostring(k) end
    table.sort(ks)
    local out = {}
    for i = 1, math.min(#ks, limit or 25) do out[#out + 1] = ks[i] end
    return "keys=" .. #ks .. ": " .. table.concat(out, ", ")
end
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local Shared = RS:FindFirstChild("Shared")
local ItemDB
if Shared and Shared:FindFirstChild("ItemDB") then
    local ok, res = pcall(require, Shared.ItemDB)
    if ok then ItemDB = res end
end
add("=== PROBE GROWTOPIAN-2 : POHON + ANIMASI ===")
add("PlaceVersion: " .. tostring(game.PlaceVersion) .. " | User: " .. tostring(LP and LP.Name))

-- Cari world dari getgc (fg/bg/w/h)
local world
local all = {}
if type(getgc) == "function" then
    local ok, res = pcall(getgc, true)
    if ok and type(res) == "table" then all = res end
end
for _, v in ipairs(all) do
    if type(v) == "table" and type(rawget(v, "fg")) == "table" and type(rawget(v, "bg")) == "table"
        and type(rawget(v, "w")) == "number" and type(rawget(v, "h")) == "number" then
        world = v
        break
    end
end
add("world: " .. (world and ("ADA w=" .. world.w .. " h=" .. world.h
    .. " name=" .. tostring(rawget(world, "name") or rawget(world, "worldName"))) or "TIDAK KETEMU"))
if world then add("  " .. keysOf(world, 40)) end

-- Hitung tile pohon (seed) yang terlihat
local seedTiles = {}
if world and ItemDB then
    for y = 0, world.h - 1 do
        local row = world.fg[y]
        if type(row) == "table" then
            for x = 0, world.w - 1 do
                local id = row[x]
                local it = id and ItemDB[id]
                if it and it.kind == "seed" then
                    seedTiles[#seedTiles + 1] = { x = x, y = y, id = id }
                end
            end
        end
    end
end
add("tile pohon terlihat: " .. #seedTiles)
for i = 1, math.min(#seedTiles, 8) do
    local t = seedTiles[i]
    add("  pohon x=" .. t.x .. " y=" .. t.y .. " id=" .. tostring(t.id)
        .. " idx=" .. (t.y * (world and world.w or 0) + t.x))
end

add("")
add("--- A. HANDLER TreeChanged (upvalue) ---")
do
    local wr = RS:FindFirstChild("WorldRemotes")
    local ev = wr and wr:FindFirstChild("TreeChanged")
    add("TreeChanged remote: " .. (ev and ev.ClassName or "TIDAK ADA"))
    if ev and type(getconnections) == "function" then
        local ok, conns = pcall(getconnections, ev.OnClientEvent)
        add("  koneksi: " .. (ok and tostring(#conns) or "gagal"))
        if ok then
            for ci, c in ipairs(conns) do
                if ci > 4 then break end
                local okf, fn = pcall(function() return c.Function end)
                if okf and type(fn) == "function" then
                    local okN, nm = pcall(debug.info, fn, "n")
                    add("  handler#" .. ci .. " nama=" .. tostring(okN and nm or "?"))
                    if type(getupvalues) == "function" then
                        local okU, ups = pcall(getupvalues, fn)
                        if okU and type(ups) == "table" then
                            for ui, u in pairs(ups) do
                                if type(u) == "table" then
                                    local k0, v0 = next(u)
                                    add("    upvalue " .. tostring(ui) .. " tabel " .. keysOf(u, 12)
                                        .. " | contoh k=" .. tostring(k0) .. " (" .. type(k0) .. ")"
                                        .. " v=" .. type(v0)
                                        .. (type(v0) == "table" and (" " .. keysOf(v0, 12)) or " =" .. tostring(v0)))
                                elseif type(u) == "function" then
                                    local okN2, nm2 = pcall(debug.info, u, "n")
                                    add("    upvalue " .. tostring(ui) .. " fungsi " .. tostring(okN2 and nm2 or "?"))
                                end
                            end
                        end
                    end
                end
            end
        end
    else
        add("  getconnections tidak tersedia")
    end
end

add("")
add("--- B. KANDIDAT TABEL POHON DI getgc ---")
do
    local st = workspace:GetServerTimeNow()
    add("waktu server: " .. tostring(st))
    local shown = 0
    if world then
        for _, t in ipairs(all) do
            if shown >= 10 then break end
            if type(t) == "table" and t ~= world and getmetatable(t) == nil and rawget(t, "fg") == nil then
                local k0, v0 = next(t)
                if type(k0) == "number" and k0 >= 0 and k0 < world.w * world.h
                    and (type(v0) == "table" or type(v0) == "number") then
                    -- hitung entri yang menunjuk tile pohon
                    local n, hit, ex = 0, 0, nil
                    for k, v in pairs(t) do
                        n = n + 1
                        if n > 4000 then break end
                        if type(k) == "number" and k >= 0 and k < world.w * world.h then
                            local x, y = k % world.w, k // world.w
                            local row = world.fg[y]
                            local id = row and row[x]
                            local it = id and ItemDB and ItemDB[id]
                            if it and it.kind == "seed" then
                                hit = hit + 1
                                if not ex then ex = { k = k, v = v } end
                            end
                        end
                    end
                    if hit > 0 then
                        shown = shown + 1
                        add("  kandidat#" .. shown .. " entri~" .. n .. " kenaPohon=" .. hit
                            .. " contoh idx=" .. tostring(ex.k) .. " v=" .. type(ex.v)
                            .. (type(ex.v) == "table" and (" " .. keysOf(ex.v, 15)) or " =" .. tostring(ex.v)))
                        if type(ex.v) == "table" then
                            for fk, fv in pairs(ex.v) do
                                add("      field " .. tostring(fk) .. " = " .. tostring(fv)
                                    .. " (" .. type(fv) .. ")"
                                    .. (type(fv) == "number" and (" selisihServer=" .. tostring(fv - st)) or ""))
                            end
                        end
                    end
                end
            end
        end
    end
    add("  total kandidat ditampilkan: " .. shown)
end

add("")
add("--- C. FUNGSI ANIMASI TANGAN (konstanta mirip) ---")
do
    local shown = 0
    for _, v in ipairs(all) do
        if shown >= 15 then break end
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
                        if type(c) == "string" then
                            local low = c:lower()
                            if low:find("forearm", 1, true) or low:find("reach", 1, true)
                                or low:find("punch", 1, true) or low:find("held", 1, true)
                                or low:find("swing", 1, true) or low:find("arm", 1, true) then
                                hits[#hits + 1] = c
                            end
                        end
                    end
                    if #hits >= 2 then
                        shown = shown + 1
                        local okN, nm = pcall(debug.info, v, "n")
                        add("  fn#" .. shown .. " nama=" .. tostring(okN and nm or "?")
                            .. " konstanta: " .. table.concat(hits, ", "))
                    end
                end
            end
        end
    end
    add("  total fungsi mirip tangan: " .. shown)
end

add("")
add("=== SELESAI PROBE GROWTOPIAN-2 ===")
add("Tempel SELURUH hasil ini ke chat (tombol SALIN di panel).")

local text = table.concat(P.lines, "\n")
pcall(function()
    if type(setclipboard) == "function" then setclipboard(text)
    elseif type(toclipboard) == "function" then toclipboard(text) end
end)
pcall(function()
    local pg = LP and LP:FindFirstChild("PlayerGui")
    local gui = Instance.new("ScreenGui")
    gui.Name = "GtoProbe2"
    gui.ResetOnSpawn = false
    local parent = nil
    if type(gethui) == "function" then pcall(function() parent = gethui() end) end
    if not parent then parent = pg end
    if not parent then return end
    gui.Parent = parent
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0.92, 0, 0.86, 0)
    frame.Position = UDim2.new(0.04, 0, 0.07, 0)
    frame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    frame.BorderSizePixel = 1
    frame.Parent = gui
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -170, 0, 34)
    title.BackgroundTransparency = 1
    title.TextColor3 = Color3.fromRGB(255, 220, 120)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Font = Enum.Font.Code
    title.TextSize = 16
    title.Text = "  PROBE GROWTOPIAN-2"
    title.Parent = frame
    local copyBtn = Instance.new("TextButton")
    copyBtn.Size = UDim2.new(0, 80, 0, 30)
    copyBtn.Position = UDim2.new(1, -166, 0, 2)
    copyBtn.BackgroundColor3 = Color3.fromRGB(40, 90, 40)
    copyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    copyBtn.Font = Enum.Font.Code
    copyBtn.TextSize = 14
    copyBtn.Text = "SALIN"
    copyBtn.Parent = frame
    copyBtn.MouseButton1Click:Connect(function()
        pcall(function()
            if type(setclipboard) == "function" then setclipboard(text)
            elseif type(toclipboard) == "function" then toclipboard(text) end
        end)
        copyBtn.Text = "TERSALIN"
    end)
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 80, 0, 30)
    closeBtn.Position = UDim2.new(1, -82, 0, 2)
    closeBtn.BackgroundColor3 = Color3.fromRGB(120, 40, 40)
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Font = Enum.Font.Code
    closeBtn.TextSize = 14
    closeBtn.Text = "TUTUP"
    closeBtn.Parent = frame
    closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -12, 1, -46)
    box.Position = UDim2.new(0, 6, 0, 40)
    box.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
    box.TextColor3 = Color3.fromRGB(220, 220, 220)
    box.Font = Enum.Font.Code
    box.TextSize = 13
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.TextYAlignment = Enum.TextYAlignment.Top
    box.MultiLine = true
    box.ClearTextOnFocus = false
    box.TextEditable = false
    box.Text = text
    box.Parent = frame
end)
