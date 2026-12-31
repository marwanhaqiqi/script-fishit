local KEY = getgenv().GALATAMA_KEY
assert(KEY, "GALATAMA_KEY belum diisi")

local BASE = "https://raw.githubusercontent.com/marwanhaqiqi/script-fishit/refs/heads/main/"
local daftar = loadstring(game:HttpGet(BASE .. "ikan-secret.lua"))()
local HttpService = game:GetService("HttpService")

local function cocok(teks)
    local hasil
    for jenis, list in pairs(daftar) do
        for _, ikan in ipairs(list) do
            local a, b = teks:lower(), ikan:lower()
            if (a == b or a:sub(-#b - 1) == " " .. b) and (not hasil or #ikan > #hasil.ikan) then
                hasil = { ikan = ikan, forgotten = jenis == "Forgotten" }
            end
        end
    end
    return hasil
end

local antre, sibuk = {}, false
local function proses()
    if sibuk then return end
    sibuk = true
    while #antre > 0 do
        local data = table.remove(antre, 1)
        local ok, res = pcall(request, {
            Url = "https://galatama-fishit-beta.vercel.app/api/catch",
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json", ["x-api-key"] = KEY },
            Body = HttpService:JSONEncode(data)
        })
        print("[Poin]", data.player, data.label, ok and res.Body or res)
    end
    sibuk = false
end

if getgenv().GALATAMA_CONN then getgenv().GALATAMA_CONN:Disconnect() end
getgenv().GALATAMA_CONN = game:GetService("TextChatService").MessageReceived:Connect(function(msg)
    if msg.TextSource then return end -- abaikan chat pemain
    local teks = msg.Text:gsub("<[^>]->", ""):gsub("^%[.-%]:?%s*", "")
    local player, sisa = teks:match("^(.-) obtained an? (.+)$")
    if not player then return end
    sisa = sisa:gsub("%s*with a 1 in.*$", ""):gsub("%s*%b()%s*$", "")
    local h = cocok(sisa)
    if not h then return end
    local awalan = sisa:sub(1, #sisa - #h.ikan):gsub("Big", ""):gsub("%s", "")
    table.insert(antre, { player = player, fish = h.ikan, forgotten = h.forgotten, mutasi = awalan ~= "", label = sisa })
    task.spawn(proses)
end)
print("[Poin] aktif")