--[[
    Fuck ykiel
--]]
local repo = "https://raw.githubusercontent.com/Kielthienthan/NexoraHub/refs/heads/main/games/"

local games = {
    [537413528] = "Babft.lua",
    [3351674303] = "DrivingEmpire.lua",
    [286090429] = "Aimbot.lua", -- Arsenal
    [73956553001240] = "VolleyballLegends.lua",
    [142823291] = "MurderMystery2.lua",
    -- Blox Fruits
    [2753915549] = "Pvp.lua", -- Sea 1
    [85211729168715] = "Pvp.lua", -- Sea 1 (alt)
    [4442272183] = "Pvp.lua", -- Sea 2
    [79091703265657] = "Pvp.lua", -- Sea 2 (alt)
    [7449423635] = "Pvp.lua", -- Sea 3
    [100117331123089] = "Pvp.lua", -- Sea 3 (alt)
}

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local function executorName()
    if type(identifyexecutor) == "function" then
        local ok, name = pcall(identifyexecutor)
        if ok and name then return tostring(name) end
    end
    if type(getexecutorname) == "function" then
        local ok, name = pcall(getexecutorname)
        if ok and name then return tostring(name) end
    end
    return "unknown"
end

if type(loadstring) ~= "function" then
    return warn("[NexoraHub] " .. executorName() .. " has no loadstring")
end

local function httpGet(url)
    if type(game.HttpGet) == "function" then
        local ok, body = pcall(game.HttpGet, game, url)
        if ok and type(body) == "string" and #body > 0 then
            return body
        end
    end
    if type(game.HttpGetAsync) == "function" then
        local ok, body = pcall(game.HttpGetAsync, game, url)
        if ok and type(body) == "string" and #body > 0 then
            return body
        end
    end
    local requestFn
    if type(syn) == "table" and type(syn.request) == "function" then
        requestFn = syn.request
    elseif type(http) == "table" and type(http.request) == "function" then
        requestFn = http.request
    elseif type(http_request) == "function" then
        requestFn = http_request
    elseif type(request) == "function" then
        requestFn = request
    end
    if requestFn then
        local ok, res = pcall(requestFn, { Url = url, Method = "GET" })
        if ok and type(res) == "table" then
            local body = res.Body or res.body or res.ResponseBody
            if type(body) == "string" and #body > 0 then
                return body
            end
        end
    end
    return nil
end

if not httpGet(repo .. "nonexistent_test") then
    return warn("[NexoraHub] " .. executorName() .. " cannot make HTTP requests")
end

local globalEnv
if type(getgenv) == "function" then
    local ok, result = pcall(getgenv)
    if ok and type(result) == "table" then
        globalEnv = result
    end
end

local route = globalEnv and globalEnv.__ykiel__
local scriptName
if type(route) == "string" and route:match("%S") then
    scriptName = route:match("%.lua$") and route or (route .. ".lua")
else
    scriptName = games[game.PlaceId]
end

if not scriptName then
    return warn("[NexoraHub] unsupported PlaceId: " .. tostring(game.PlaceId))
end

local env = globalEnv or _G
if env.NexoraHubLoaded == game.PlaceId then
    return warn("[NexoraHub] already loaded in this place")
end
env.NexoraHubLoaded = game.PlaceId

local function download(scriptName)
    local url = repo .. scriptName
    for attempt = 1, 3 do
        local body = httpGet(url)
        if body and #body > 0 then
            if body:match("^404") or body:match("^%s*<") then
                warn("[NexoraHub] " .. scriptName .. " not found on the server")
                return nil
            end
            local fn, compileErr = loadstring(body, scriptName)
            if not fn then
                warn("[NexoraHub] " .. scriptName .. " compile error: " .. tostring(compileErr))
                return nil
            end
            return fn
        end
        if attempt < 3 then task.wait(1) end
    end
    warn("[NexoraHub] failed to download " .. scriptName .. " after 3 tries")
    return nil
end

local run = download(scriptName)

if not run then
    env.NexoraHubLoaded = nil
    return
end

local ok, err = pcall(run)
if not ok then
    env.NexoraHubLoaded = nil
    warn("[NexoraHub] " .. scriptName .. " crashed: " .. tostring(err))
end
