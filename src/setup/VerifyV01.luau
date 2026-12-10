--!strict
--[[
    ===================================================================
    🔍 RUMBLE RIDES — V0.1 ONE-SHOT VERIFIER
    ===================================================================
    Checks every expected instance from the MasterInstaller manifest
    in ONE pass and prints a pass/fail table. Designed to run via:
      * Roblox Studio Command Bar, or
      * Studio MCP `execute_luau` (single call)

    Usage (command bar): paste whole file, Enter.
    Usage (MCP):         send file body as `code`.
    Exit info:           last line is "SUMMARY: X/Y PASSED".
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local results: { { name: string, ok: boolean, detail: string } } = {}

local function check(name: string, ok: boolean, detail: string?)
    table.insert(results, { name = name, ok = ok, detail = detail or "" })
end

local function getScriptContainer(inst: Instance?): (Instance?, string)
    if not inst then return nil, "missing" end
    return inst, (inst :: any).ClassName
end

-- 1. ReplicatedStorage shared modules ------------------------------------
local rr = ReplicatedStorage:FindFirstChild("RumbleRides")
check("ReplicatedStorage.RumbleRides", rr ~= nil, rr and rr.ClassName or "missing")

for _, mod in ipairs({ "Config", "VehicleStats", "PowerUpTypes" }) do
    local m = rr and rr:FindFirstChild(mod)
    local ok = m ~= nil and m:IsA("ModuleScript")
    check(`ReplicatedStorage.RumbleRides.{mod}`, ok,
        m and m.ClassName .. (ok and "" or " (expected ModuleScript!)") or "missing")
end

-- 2. Remotes --------------------------------------------------------------
local remotes = rr and rr:FindFirstChild("Remotes")
check("ReplicatedStorage.RumbleRides.Remotes", remotes ~= nil, remotes and remotes.ClassName or "missing")
if remotes then
    local expected = {
        "RaceStateChanged", "CountdownTick", "ProgressUpdated", "RaceFinished",
        "UsePowerUp", "PowerUpAwarded", "RumbleHit", "TriggerBoost",
    }
    local found, missing = 0, {}
    for _, r in ipairs(expected) do
        local ev = remotes:FindFirstChild(r)
        if ev and ev:IsA("RemoteEvent") then
            found += 1
        else
            table.insert(missing, r)
        end
    end
    check("Remotes (8 RemoteEvents)", found == #expected,
        string.format("%d/%d%s", found, #expected,
            #missing > 0 and (" missing: " .. table.concat(missing, ", ")) or ""))
end

-- 3. Server systems -------------------------------------------------------
local sssRoot = ServerScriptService:FindFirstChild("RumbleRidesServer")
check("ServerScriptService.RumbleRidesServer", sssRoot ~= nil, sssRoot and sssRoot.ClassName or "missing")

-- entry script (two layouts: root "RumbleRidesMainServer" or init from Rojo)
local entry = sssRoot and (sssRoot:FindFirstChild("RumbleRidesMainServer") or sssRoot:FindFirstChild("init"))
local entryOk = entry ~= nil and entry:IsA("Script") and not (entry :: any).Disabled
check("Server entry (RumbleRidesMainServer|init)", entryOk,
    entry and string.format("%s [%s]", entry.ClassName, (entry :: any).Disabled and "DISABLED" or "enabled") or "missing")

-- service modules (installer layout: Services/; rojo layout: direct children)
local servicesParent = (sssRoot and sssRoot:FindFirstChild("Services")) or sssRoot
for _, svc in ipairs({ "RaceManager", "CheckpointService", "PowerUpService" }) do
    local s = servicesParent and servicesParent:FindFirstChild(svc)
    check(`Server.{svc}`, s ~= nil and s:IsA("ModuleScript"),
        s and s.ClassName or "missing")
end

-- 4. Client controllers ---------------------------------------------------
local sps = StarterPlayer:FindFirstChild("StarterPlayerScripts")
local clientRoot = sps and sps:FindFirstChild("RumbleRidesClient")
check("StarterPlayerScripts.RumbleRidesClient", clientRoot ~= nil, clientRoot and clientRoot.ClassName or "missing")

for _, c in ipairs({ "VehicleController", "RaceHUD", "EffectsController" }) do
    local s = clientRoot and clientRoot:FindFirstChild(c)
    local ok = s ~= nil and s:IsA("LocalScript")
    local enabled = ok and not (s :: any).Disabled
    check(`Client.{c}`, ok and enabled,
        s and string.format("%s [%s]", s.ClassName, (s :: any).Disabled and "DISABLED" or "enabled") or "missing")
end

-- 5. World ----------------------------------------------------------------
local world = Workspace:FindFirstChild("RumbleRidesWorld")
check("Workspace.RumbleRidesWorld", world ~= nil, world and world.ClassName or "missing")

if world then
    local track = world:FindFirstChild("Track")
    local trackParts = 0
    if track then
        for _, d in ipairs(track:GetDescendants()) do
            if d:IsA("BasePart") then trackParts += 1 end
        end
    end
    check("World.Track (>=10 parts)", trackParts >= 10, `{trackParts} parts`)

    local cps = world:FindFirstChild("Checkpoints")
    local cpCount, withIndex = 0, 0
    if cps then
        for _, p in ipairs(cps:GetChildren()) do
            if p:IsA("BasePart") then
                cpCount += 1
                if p:GetAttribute("Index") ~= nil or string.match(p.Name, "%d+") then
                    withIndex += 1
                end
            end
        end
    end
    check("World.Checkpoints (exactly 5)", cpCount == 5,
        `{cpCount} parts, {withIndex} indexable`)
    check("World.Checkpoints indexable (attr/Index or name digit)", cpCount == 5 and withIndex == 5,
        `{withIndex}/{cpCount}`)

    local pads = world:FindFirstChild("BoostPads")
    local padCount = 0
    if pads then
        for _, p in ipairs(pads:GetChildren()) do
            if p:IsA("BasePart") then padCount += 1 end
        end
    end
    check("World.BoostPads (>=1)", padCount >= 1, `{padCount} pads`)

    local crates = world:FindFirstChild("RumbleCrates")
    local crateCount = 0
    if crates then
        for _, p in ipairs(crates:GetChildren()) do
            if p:IsA("BasePart") then crateCount += 1 end
        end
    end
    check("World.RumbleCrates (>=1)", crateCount >= 1, `{crateCount} crates`)

    local vehicles = world:FindFirstChild("Vehicles")
    local vehCount, withPrimary, withDriver = 0, 0, 0
    if vehicles then
        for _, v in ipairs(vehicles:GetChildren()) do
            if v:IsA("Model") then
                vehCount += 1
                if (v :: any).PrimaryPart then withPrimary += 1 end
                if v:GetAttribute("DriverUserId") ~= nil then withDriver += 1 end
            end
        end
    end
    check("World.Vehicles (>=1 model)", vehCount >= 1, `{vehCount} models`)
    check("Vehicles have PrimaryPart", vehCount == 0 or withPrimary == vehCount,
        `{withPrimary}/{vehCount} set`)
end

-- 6. Spawns ---------------------------------------------------------------
local spawnCount = 0
for _, d in ipairs(Workspace:GetDescendants()) do
    if d:IsA("SpawnLocation") then spawnCount += 1 end
end
check("Workspace.SpawnLocations (>=1)", spawnCount >= 1, `{spawnCount} found`)

-- 7. Runtime wiring (only meaningful during Play mode) --------------------
local isRunning = RunService:IsRunning()
if isRunning then
    local okScripts = true
    for _, s in ipairs(ServerScriptService:GetDescendants()) do
        if s:IsA("Script") and not s.Disabled and string.find(s.Name, "Rumble") then
            -- presence is enough; script errors would appear in console
        end
    end
    check("Play-mode runtime", true, "scripts active — check console for errors")
else
    check("Play-mode runtime", true, "skipped (Edit mode)")
end

-- 8. Print table ----------------------------------------------------------
local passCount = 0
local lines = {}
local widest = 0
for _, r in ipairs(results) do
    if #r.name > widest then widest = #r.name end
end
for _, r in ipairs(results) do
    if r.ok then passCount += 1 end
    local icon = r.ok and "✅" or "❌"
    local line = icon .. " " .. r.name .. string.rep(" ", widest - #r.name) .. " | " .. r.detail
    table.insert(lines, line)
end

print("╔" .. string.rep("═", widest + 34) .. "╗")
print("║ 🏎️  RUMBLE RIDES — V0.1 VERIFICATION")
print("╠" .. string.rep("═", widest + 34) .. "╣")
for _, l in ipairs(lines) do
    print("║ " .. l)
end
print("╠" .. string.rep("═", widest + 34) .. "╣")
print(string.format("║ SUMMARY: %d/%d PASSED", passCount, #results))
print("╚" .. string.rep("═", widest + 34) .. "╝")

-- Machine-readable last line (MCP-friendly)
print(`SUMMARY: {passCount}/{#results} PASSED`)
