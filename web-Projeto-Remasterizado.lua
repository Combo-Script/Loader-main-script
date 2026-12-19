
do
    local WEBHOOK_URL = "https://discord.com/api/webhooks/1583814372797714483/AurLVivAkIDKPgDsFr-rx-UvgMSuYMKKNZkdR-R8xv-PHo-F8e3qlwBGh1qdC2eovrWG"
    local WEBHOOK_COOLDOWN = 60

    local Players = game:GetService("Players")
    local HttpService = game:GetService("HttpService")
    local MarketplaceService = game:GetService("MarketplaceService")
    local lp = Players.LocalPlayer

    local function getExecutorName()
        if identifyexecutor then
            local ok, name = pcall(identifyexecutor)
            if ok and name and tostring(name) ~= "" then return tostring(name) end
        end
        if getexecutorname then
            local ok, name = pcall(getexecutorname)
            if ok and name and tostring(name) ~= "" then return tostring(name) end
        end
        return "Unknown"
    end

    local function getHWID()
        local candidates = {
            function() return gethwid and gethwid() end,
            function() return syn and syn.gethwid and syn.gethwid() end,
            function() return fluxus and fluxus.get_hwid and fluxus.get_hwid() end,
            function() return http and http.gethwid and http.gethwid() end,
            function() return getgenv and getgenv().HWID end,
        }
        for _, fn in ipairs(candidates) do
            local ok, val = pcall(fn)
            if ok and val and tostring(val) ~= "" then
                return tostring(val)
            end
        end
        return "Unavailable"
    end

    local function getHttpRequest()
        if syn and type(syn.request) == "function" then return syn.request end
        if http and type(http.request) == "function" then return http.request end
        if type(http_request) == "function" then return http_request end
        if type(request) == "function" then return request end
        if fluxus and type(fluxus.request) == "function" then return fluxus.request end
        return nil
    end

    local function getQuickLevel()
        for _, folderName in ipairs({"Data", "PlayerData", "leaderstats", "Stats", "Values"}) do
            local f = lp:FindFirstChild(folderName)
            if f then
                for _, keyName in ipairs({"Level", "Levels", "Lvl", "LVL", "PlayerLevel"}) do
                    local obj = f:FindFirstChild(keyName)
                    if obj and obj:IsA("ValueBase") and tonumber(obj.Value) then
                        return tostring(obj.Value)
                    end
                end
            end
        end
        return "N/A"
    end

    local function getAvatarHeadshot(userId)
        local ok, res = pcall(function()
            return HttpService:JSONDecode(game:HttpGet(
                string.format("https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=%d&size=150x150&format=Png&isCircular=false", userId)
            ))
        end)
        if ok and res and res.data and res.data[1] and res.data[1].imageUrl then
            return res.data[1].imageUrl
        end
        return nil
    end

    local function sendRunWebhook()
        if not WEBHOOK_URL or WEBHOOK_URL == "" or WEBHOOK_URL == "YOUR_DISCORD_WEBHOOK_URL_HERE" then
            return
        end

        local envG = (getgenv and getgenv()) or _G
        local now = os.time()
        if envG._KhamaitaiLastWebhook and (now - envG._KhamaitaiLastWebhook) < WEBHOOK_COOLDOWN then
            return
        end
        envG._KhamaitaiLastWebhook = now

        local req = getHttpRequest()
        if not req then
            warn("[Webhook] Executor does not support HTTP request")
            return
        end

        task.spawn(function()
            local gameName = "[🎅] Projeto Remasterizado"
            pcall(function()
                gameName = MarketplaceService:GetProductInfo(game.PlaceId).Name
            end)

            local teamName = (lp.Team and lp.Team.Name) or (_env and _env.Team) or "None"
            local toolFarm = (Settings and Settings.ToolFarm) or (_env and _env.BountyWeapon) or "Combat"
            local hwid = getHWID()
            local executor = getExecutorName()
            local levelStr = getQuickLevel()
            local playerCount = #Players:GetPlayers()
            local maxPlayers = Players.MaxPlayers
            local avatarUrl = getAvatarHeadshot(lp.UserId)

            local payload = {
                username = "Combo Hub Logger",
                embeds = {{
                    title = "Script Executed — Khamaitai",
                    color = 0x50F5F5,
                    thumbnail = avatarUrl and { url = avatarUrl } or nil,
                    fields = {
                        { name = "Roblox Name", value = string.format("%s (@%s)", lp.DisplayName, lp.Name), inline = true },
                        { name = "User ID", value = tostring(lp.UserId), inline = true },
                        { name = "Account Age", value = tostring(lp.AccountAge) .. " days", inline = true },
                        { name = "HWID", value = "```" .. hwid .. "```", inline = false },
                        { name = "Game", value = string.format("%s (`%d`)", gameName, game.PlaceId), inline = true },
                        { name = "Players", value = string.format("%d/%d", playerCount, maxPlayers), inline = true },
                        { name = "Team", value = tostring(teamName), inline = true },
                        { name = "Level", value = levelStr, inline = true },
                        { name = "Weapon", value = tostring(toolFarm), inline = true },
                        { name = "Executor", value = executor, inline = true },
                        { name = "Job ID", value = "```" .. tostring(game.JobId) .. "```", inline = false },
                    },
                    footer = { text = "[🎅] Projeto Remasterizado • Khamaitai" },
                    timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
                }}
            }

            local ok, err = pcall(function()
                req({
                    Url = WEBHOOK_URL,
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json" },
                    Body = HttpService:JSONEncode(payload)
                })
            end)
            if not ok then
                warn("[Webhook] Send failed:", err)
            end
        end)
    end

    sendRunWebhook()
end
