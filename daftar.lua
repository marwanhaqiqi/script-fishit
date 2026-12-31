local API = "https://galatama-fishit-beta.vercel.app/api/register"
local KEY = getgenv().GALATAMA_KEY
assert(KEY, "GALATAMA_KEY belum diisi")

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local function daftar()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Players.LocalPlayer then -- akunmu sendiri tidak didaftarkan
            table.insert(list, { username = p.Name, display = p.DisplayName })
        end
    end
    local ok, res = pcall(request, {
        Url = API,
        Method = "POST",
        Headers = { ["Content-Type"] = "application/json", ["x-api-key"] = KEY },
        Body = HttpService:JSONEncode({ players = list })
    })
    print("[Daftar]", ok and res.Body or res)
end

daftar()
Players.PlayerAdded:Connect(function()
    task.wait(3)
    daftar()
end)