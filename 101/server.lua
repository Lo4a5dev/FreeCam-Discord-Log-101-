local webhook = "https://discord.com/api/webhooks/1412232671995629568/wq1dJ2lc-KRelY5ppyxbPGgJWjEKSw4unz7ckQRPPf_OVBGk7svdNTXHxHBNVIRW9IDf" -- replace with your webhook URL

RegisterNetEvent("101:log")
AddEventHandler("101:log", function(enabled)
    local src = source
    local name = GetPlayerName(src)

    local status = enabled and "🎥 enabled noclip 101" or "❌ disabled noclip 101"

    local payload = {
        username = "101 Logger",
        embeds = {{
            ["title"] = "101 Usage",
            ["description"] = "**" .. name .. "** " .. status,
            ["color"] = enabled and 65280 or 16711680
        }}
    }

    PerformHttpRequest(webhook, function(err, text, headers) end, "POST", json.encode(payload), {["Content-Type"] = "application/json"})
end)
