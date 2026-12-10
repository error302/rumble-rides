-- Edit-mode engine check. Pass the unmodified production modules as arguments.
-- This checks spatial queries and lifecycle, not driving physics or replication.
return function(Service, Rules)
    local root = assert(workspace:FindFirstChild("ChaosCupBridgePrototype"))
    local bridge = root.RumbleBridge
    local clock = 0
    local jobs = {}
    local sent = {}
    local function delay(seconds, callback)
        table.insert(jobs, {at = clock + seconds, callback = callback})
    end
    local function advance(seconds)
        local target = clock + seconds
        while true do
            table.sort(jobs, function(a, b) return a.at < b.at end)
            if #jobs == 0 or jobs[1].at > target then break end
            local job = table.remove(jobs, 1)
            clock = job.at
            job.callback()
        end
        clock = target
    end
    local probe = Instance.new("Part")
    probe.Name = "BridgeOccupancyTestProbe"
    probe.Size = Vector3.new(8, 4, 12)
    probe.Anchored = false
    probe.CanCollide = false
    probe.CFrame = bridge.ShortcutSurface.CFrame + Vector3.new(0, 5, 0)
    probe.Parent = workspace
    local ok, result = pcall(function()
        Service.Init(root, {FireAllClients = function(_, payload) table.insert(sent, payload) end}, Rules, function() return clock end, delay)
        assert(bridge.ShortcutSurface.CanCollide and not bridge.EntryGate.CanCollide, "occupied initialization blocked car")
        Service.OnRaceState("Racing", 1)
        advance(15)
        assert(bridge:GetAttribute("Phase") == "warning")
        advance(5)
        assert(bridge:GetAttribute("Phase") == "active" and not bridge.EntryGate.CanCollide)
        advance(15)
        assert(bridge.ShortcutSurface.CanCollide and not bridge.EntryGate.CanCollide, "cooldown trapped car")
        Service.OnRaceState("Finished", 1)
        assert(not bridge.EntryGate.CanCollide, "reset trapped car")
        probe.CFrame = bridge.ShortcutSurface.CFrame + Vector3.new(0, 200, 0)
        advance(0.25)
        assert(bridge.EntryGate.CanCollide and bridge.ShortcutSurface.CanCollide, "empty bridge failed to close")
        return {occupiedCooldown = true, occupiedReset = true, emptyClosure = true, permanentFloor = true, payloadCount = #sent}
    end)
    probe:Destroy()
    Service.Reset()
    assert(ok, result)
    return result
end
