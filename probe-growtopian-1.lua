-- PROBE GROWTOPIAN-1 : STRUKTUR + TANDA TANGAN (porting AmbaHub -> Growtopian)
-- READ-ONLY: TIDAK memanggil remote, TIDAK menggerakkan karakter, TIDAK
-- mengubah state game. Cuma membaca struktur & melapor.
-- Jalankan SEKALI, di DALAM world (bukan di lobby/picker).
-- Hasil: panel di layar (tombol SALIN) + print + clipboard otomatis.
-- Tanpa WaitForChild: probe ini tidak boleh menggantung apa pun keadaannya.

local P = { lines = {} }
local function add(s)
    s = tostring(s)
    P.lines[#P.lines + 1] = s
    print("[GTOPROBE] " .. s)
end
local function full(inst)
    local ok, r = pcall(function() return inst:GetFullName() end)
    if ok then return r end
    return inst.Name
end
local function listKids(inst, limit)
    if not inst then add("  (tidak ada)"); return end
    local ok, kids = pcall(function() return inst:GetChildren() end)
    if not ok then add("  (gagal dibaca)"); return end
    if #kids == 0 then add("  (kosong)"); return end
    limit = limit or 80
    for i, c in ipairs(kids) do
        if i > limit then add("  ... +" .. tostring(#kids - limit) .. " lagi (dipotong)"); break end
        add("  - " .. c.Name .. " [" .. c.ClassName .. "]")
    end
end
local function keysOf(t, limit)
    if type(t) ~= "table" then return "(" .. type(t) .. ")" end
    local ks = {}
    for k in pairs(t) do ks[#ks + 1] = tostring(k) end
    table.sort(ks)
    local n = #ks
    limit = limit or 40
    local out = {}
    for i = 1, math.min(n, limit) do out[#out + 1] = ks[i] end
    local s = "keys=" .. tostring(n) .. ": " .. table.concat(out, ", ")
    if n > limit then s = s .. ", ... (dipotong)" end
    return s
end

--------------------------------------------------------------------
add("=== PROBE GROWTOPIAN-1 : STRUKTUR + TANDA TANGAN ===")
add("Waktu lokal executor: " .. os.date("%Y-%m-%d %H:%M:%S"))
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
add("PlaceId: " .. tostring(game.PlaceId) .. " | PlaceVersion: " .. tostring(game.PlaceVersion))
add("User: " .. tostring(LP and LP.Name) .. " (" .. tostring(LP and LP.UserId) .. ")")
add("JobId: " .. tostring(game.JobId))

add("")
add("--- A. ISI ReplicatedStorage (level atas) ---")
listKids(RS, 100)

add("")
add("--- B. YANG DITUNGGU AMBAHUB (WaitForChild tanpa timeout) ---")
local shared = RS:FindFirstChild("Shared")
add("Shared: " .. (shared and ("ADA [" .. shared.ClassName .. "]") or "TIDAK ADA <- k.lua mentah bakal HANG di sini"))
if shared then listKids(shared, 100) end
local wr = RS:FindFirstChild("WorldRemotes")
add("WorldRemotes: " .. (wr and ("ADA [" .. wr.ClassName .. "]") or "TIDAK ADA <- k.lua mentah bakal HANG di sini"))
if wr then listKids(wr, 100) end
local rem = RS:FindFirstChild("Remotes")
add("Remotes: " .. (rem and ("ADA [" .. rem.ClassName .. "]") or "TIDAK ADA"))
if rem then listKids(rem, 100) end

add("")
add("--- C. REMOTE & MODULE DI ReplicatedStorage ---")
do
    local nR, nM = 0, 0
    local ok, desc = pcall(function() return RS:GetDescendants() end)
    if ok then
        for _, d in ipairs(desc) do
            if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
                nR = nR + 1
                if nR <= 60 then add("  R " .. full(d) .. " [" .. d.ClassName .. "]") end
            elseif d:IsA("ModuleScript") then
                nM = nM + 1
                if nM <= 80 then add("  M " .. full(d)) end
            end
        end
    end
    add("  total remote=" .. tostring(nR) .. " module=" .. tostring(nM))
end

add("")
add("--- D. REQUIRE MODUL YANG DIHARAPKAN AMBAHUB ---")
do
    for _, nm in ipairs({ "ItemDB", "Inventory", "Net", "Roles", "Sfx" }) do
        local m = shared and shared:FindFirstChild(nm)
        if m then
            local ok, res = pcall(require, m)
            if ok then
                add(nm .. ": require OK -> " .. keysOf(res, 40))
                if nm == "ItemDB" and type(res) == "table" then
                    local total, shown = 0, 0
                    for id, it in pairs(res) do
                        total = total + 1
                        if type(it) == "table" and type(it.name) == "string" and shown < 12 then
                            local low = it.name:lower()
                            if low:find("world lock", 1, true) or low == "dirt" or low:find("dirt seed", 1, true) then
                                shown = shown + 1
                                add("    ItemDB[" .. tostring(id) .. " " .. type(id) .. "] name=" .. it.name
                                    .. " kind=" .. tostring(it.kind) .. " bg=" .. tostring(it.background))
                            end
                        end
                    end
                    add("    ItemDB total entri=" .. tostring(total))
                end
            else
                add(nm .. ": require GAGAL -> " .. tostring(res):sub(1, 160))
            end
        else
            add(nm .. ": TIDAK ADA di Shared")
        end
    end
end

add("")
add("--- E. PlayerGui / GameGui / PlayerScripts ---")
local pg = LP and LP:FindFirstChild("PlayerGui")
add("PlayerGui:")
listKids(pg, 100)
local gg = pg and pg:FindFirstChild("GameGui")
add("GameGui: " .. (gg and "ADA" or "TIDAK ADA <- k.lua mentah bakal HANG di sini"))
if gg then listKids(gg, 100) end
local ps = LP and LP:FindFirstChild("PlayerScripts")
add("PlayerScripts:")
listKids(ps, 100)
if ps then
    local n = 0
    local ok, desc = pcall(function() return ps:GetDescendants() end)
    if ok then
        for _, d in ipairs(desc) do
            if d:IsA("LocalScript") or d:IsA("ModuleScript") then
                n = n + 1
                if n <= 60 then add("  * " .. full(d) .. " [" .. d.ClassName .. "]") end
            end
        end
    end
    add("  total script PlayerScripts=" .. tostring(n))
end

add("")
add("--- F. TEKS GUI YANG KELIHATAN (maks 60) ---")
do
    local n = 0
    if pg then
        local ok, desc = pcall(function() return pg:GetDescendants() end)
        if ok then
            for _, d in ipairs(desc) do
                if n >= 60 then break end
                if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible
                    and type(d.Text) == "string" and d.Text ~= "" then
                    n = n + 1
                    add("  [" .. d.ClassName .. "] " .. full(d) .. " = " .. d.Text:sub(1, 80):gsub("\n", " "))
                end
            end
        end
    end
    add("  total teks kelihatan dicatat=" .. tostring(n))
end

add("")
add("--- G. TANDA TANGAN getgc (Growlock/GrowCity) ---")
do
    local all = {}
    if type(getgc) == "function" then
        local ok, res = pcall(getgc, true)
        if ok and type(res) == "table" then all = res end
    end
    add("  getgc total=" .. tostring(#all))
    local wantFn = {
        tryUse = true, tryPlace = true, tryBreak = true, tryPlant = true,
        setTile = true, isDown = true, openPicker = true, enter = true,
        leave = true, sendHarvest = true, clickToolSlot = true,
    }
    local wantConst = { BuyItem = true, GetGems = true, SetTile = true, TakeDrop = true, LeaveWorld = true }
    local fnHit, constHit = {}, {}
    local tWorld, tInvCounts, tInvSlots, tCallbacks, tDrops, tTrees = 0, 0, 0, 0, 0, 0
    local worldInfo = nil
    for _, v in ipairs(all) do
        if type(v) == "function" then
            local skip = false
            if type(isexecutorclosure) == "function" then
                local okE, isE = pcall(isexecutorclosure, v)
                if okE and isE then skip = true end
            end
            if not skip then
                local okN, nm = pcall(debug.info, v, "n")
                if okN and type(nm) == "string" and wantFn[nm] then
                    fnHit[nm] = (fnHit[nm] or 0) + 1
                end
                if type(getconstants) == "function" then
                    local okC, cs = pcall(getconstants, v)
                    if okC and type(cs) == "table" then
                        for _, c in pairs(cs) do
                            if type(c) == "string" and wantConst[c] then
                                constHit[c] = (constHit[c] or 0) + 1
                            end
                        end
                    end
                end
            end
        elseif type(v) == "table" then
            local fg, bg = rawget(v, "fg"), rawget(v, "bg")
            if type(fg) == "table" and type(bg) == "table"
                and type(rawget(v, "w")) == "number" and type(rawget(v, "h")) == "number" then
                tWorld = tWorld + 1
                if not worldInfo then
                    worldInfo = "w=" .. tostring(rawget(v, "w")) .. " h=" .. tostring(rawget(v, "h"))
                        .. " name=" .. tostring(rawget(v, "name") or rawget(v, "worldName"))
                        .. " " .. keysOf(v, 30)
                end
            end
            if type(rawget(v, "counts")) == "table" and type(rawget(v, "order")) == "table" then
                tInvCounts = tInvCounts + 1
            end
            if type(rawget(v, "slots")) == "table" then tInvSlots = tInvSlots + 1 end
            local cb = rawget(v, "callbacks")
            if type(cb) == "table" and (type(rawget(cb, "leave")) == "function"
                or type(rawget(cb, "enter")) == "function") then
                tCallbacks = tCallbacks + 1
            end
            if type(rawget(v, "drops")) == "table" and type(rawget(v, "byUid")) == "table" then
                tDrops = tDrops + 1
            end
            if type(rawget(v, "trees")) == "table" then tTrees = tTrees + 1 end
        end
    end
    local function hitStr(t)
        local ks = {}
        for k in pairs(t) do ks[#ks + 1] = k end
        table.sort(ks)
        if #ks == 0 then return "(tidak ada)" end
        local out = {}
        for _, k in ipairs(ks) do out[#out + 1] = k .. "x" .. tostring(t[k]) end
        return table.concat(out, ", ")
    end
    add("  fungsi dikenal: " .. hitStr(fnHit))
    add("  konstanta dikenal: " .. hitStr(constHit))
    add("  tabel world(fg/bg/w/h)=" .. tostring(tWorld)
        .. " invCounts=" .. tostring(tInvCounts)
        .. " invSlots=" .. tostring(tInvSlots)
        .. " callbacks(leave/enter)=" .. tostring(tCallbacks)
        .. " drops=" .. tostring(tDrops)
        .. " trees=" .. tostring(tTrees))
    if worldInfo then add("  contoh world: " .. worldInfo) end
end

add("")
add("--- H. KEMAMPUAN EXECUTOR + KARAKTER ---")
do
    for _, nm in ipairs({ "getgc", "getloadedmodules", "getscripts", "gethui",
        "setclipboard", "toclipboard", "identifyexecutor", "getupvalues", "getconstants" }) do
        local v = rawget(getfenv and getfenv() or _G, nm)
        if v == nil and type(getgenv) == "function" then
            local ok, g = pcall(getgenv)
            if ok and type(g) == "table" then v = g[nm] end
        end
        add("  " .. nm .. ": " .. (type(v) == "function" and "ADA" or "tidak"))
    end
    if type(identifyexecutor) == "function" then
        local okI, a, b = pcall(identifyexecutor)
        if okI then add("  executor: " .. tostring(a) .. " " .. tostring(b or "")) end
    end
    local ch = LP and LP.Character
    add("Character: " .. (ch and full(ch) or "belum ada"))
    if ch then
        local hum = ch:FindFirstChildOfClass("Humanoid")
        add("  Humanoid: " .. (hum and ("WalkSpeed=" .. tostring(hum.WalkSpeed)
            .. " JumpPower=" .. tostring(hum.JumpPower)) or "tidak ada"))
        local hrp = ch:FindFirstChild("HumanoidRootPart")
        if hrp then
            local p = hrp.Position
            add("  HRP pos: " .. string.format("%.2f, %.2f, %.2f", p.X, p.Y, p.Z))
        end
    end
    add("Workspace anak (level atas):")
    listKids(workspace, 40)
end

add("")
add("=== SELESAI PROBE GROWTOPIAN-1 ===")
add("Tempel SELURUH hasil ini ke chat (tombol SALIN di panel).")

--------------------------------------------------------------------
local text = table.concat(P.lines, "\n")
pcall(function()
    if type(setclipboard) == "function" then setclipboard(text)
    elseif type(toclipboard) == "function" then toclipboard(text) end
end)
pcall(function()
    local gui = Instance.new("ScreenGui")
    gui.Name = "GtoProbe1"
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
    title.Text = "  PROBE GROWTOPIAN-1"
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
