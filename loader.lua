--[[
    fuck ykiel
--]]
local repo = "https://raw.githubusercontent.com/Kielthienthan/NexoraHub/refs/heads/main/games/"

local games = {
    [537413528] = "Babft.lua",
    [3351674303] = "DrivingEmpire.lua",
    [286090429] = "Aimbot.lua", --Arsenal
    [73956553001240] = "VolleyballLegends.lua",
    [142823291] = "MurderMystery2.lua"
    -- Blox Fruits
    [2753915549] = "Pvp.lua", -- Sea 1
    [85211729168715] = "Pvp.lua", -- Sea 1
    [4442272183] = "Pvp.lua", -- Sea 2
    [79091703265657] = "Pvp.lua", -- Sea 2
    [7449423635] = "Pvp.lua", -- Sea 3
    [100117331123089] = "Pvp.lua", -- Sea 3
    }
}

if not game:IsLoaded() then
  game.Loaded:Wait()
end

local hasHttp = pcall(function()
    assert(type(game.HttpGet) == "function")
end)

if not hasHttp or type(loadstring) ~= "function" then
  local executor = identifyexecutor and identifyexecutor() or "your executor"
  return warn("[Nexora] " .. tostring(executor) .. " is not supported")
end

local env = getgenv and getgenv() or _G
if env.NexoraLoaded == game.PlaceId then
  return warn("[Nexora] already loaded")
end
  env.NexoraLoaded = game.PlaceId

local function getScript(name)
  for try = 1, 3 do
  local ok, body = pcall(function()
        return game:HttpGet(repo .. name)
      end)

    if ok and body ~= "" then
      if body:match("^404: Not Found") or body:match("^%s*<") then
        break
      end

      local func, err = loadstring(body)
      if not func then
        warn("[Nexora] " .. name .. " has an error: " .. tostring(err))
      end
        return func
    end

    if try < 3 then
      task.wait(1)
    end
    end

  warn("[Nexora] couldn't download " .. name)
end

local name = games[game.PlaceId] or "Aimbot.lua"
local func = getScript(name)

if not func then
  env.NexoraLoaded = nil
  return
end

local ok, err = pcall(func)
if not ok then
    env.NexoraLoaded = nil
    warn("[Nexora] " .. name .. " crashed: " .. tostring(err))
end
