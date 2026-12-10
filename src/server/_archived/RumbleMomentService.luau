--!strict
-- Owns one announced shortcut event per race. The outside road is never touched.

local Service = {}

local rules: any = nil
local remote: RemoteEvent? = nil
local bridge: Instance? = nil
local surface: BasePart? = nil
local gate: BasePart? = nil
local timeNow: () -> number = function() return workspace:GetServerTimeNow() end
local schedule: any = task.delay
local generation = 0
local roundId = 0
local phase = "idle"
local closureGeneration = 0

-- Include the entrance and a run-up margin, not just wheel contact with the deck.
local function bridgeOccupied(): boolean
    if not surface then return false end
    local query = OverlapParams.new()
    query.FilterType = Enum.RaycastFilterType.Exclude
    query.FilterDescendantsInstances = if bridge then { bridge } else {}
    local parts = workspace:GetPartBoundsInBox(surface.CFrame + Vector3.new(0, 7, 0), surface.Size + Vector3.new(12, 18, 40), query)
    for _, part in ipairs(parts) do
        if not part.Anchored then return true end
    end
    return false
end
local isOccupied: () -> boolean = bridgeOccupied

local function updateEntrance(open: boolean)
    closureGeneration += 1
    local token = closureGeneration
    if not gate then return end
    if open then
        gate.CanCollide = false
        gate.Transparency = 1
        return
    end
    local function closeWhenClear()
        if token ~= closureGeneration or not gate then return end
        if isOccupied() then
            gate.CanCollide = false
            gate.Transparency = 1
            schedule(0.25, closeWhenClear)
            return
        end
        gate.CanCollide = true
        gate.Transparency = 0
    end
    closeWhenClear()
end

local function setPhase(nextPhase: string, duration: number)
    phase = nextPhase
    if surface then
        surface.CanCollide = true
        surface.Transparency = 0
    end
    updateEntrance(nextPhase == "active")
    if bridge then bridge:SetAttribute("Phase", nextPhase) end
    if remote and bridge then
        remote:FireAllClients(rules.payload(roundId, nextPhase, timeNow() + duration))
    end
end

function Service.Init(world: Instance, eventRemote: RemoteEvent, eventRules: any, clock: (() -> number)?, delayFn: any?, occupancyFn: (() -> boolean)?)
    bridge = world:FindFirstChild("RumbleBridge")
    surface = if bridge then bridge:FindFirstChild("ShortcutSurface") :: BasePart? else nil
    gate = if bridge then bridge:FindFirstChild("EntryGate") :: BasePart? else nil
    remote = eventRemote
    rules = eventRules
    timeNow = clock or function() return workspace:GetServerTimeNow() end
    schedule = delayFn or task.delay
    isOccupied = occupancyFn or bridgeOccupied
    generation += 1
    setPhase("idle", 0)
end

function Service.Reset()
    generation += 1
    setPhase("idle", 0)
end

function Service.OnRaceState(state: string, newRoundId: number)
    roundId = newRoundId
    Service.Reset()
    if state ~= "Racing" or not surface or not gate then return end

    local thisGeneration = generation
    schedule(15, function()
        if thisGeneration ~= generation then return end
        local nextPhase = rules.next(phase, "warn")
        if not nextPhase then return end
        setPhase(nextPhase, 5)

        schedule(5, function()
            if thisGeneration ~= generation then return end
            local activePhase = rules.next(phase, "activate")
            if not activePhase then return end
            setPhase(activePhase, 15)

            schedule(15, function()
                if thisGeneration ~= generation then return end
                local coolPhase = rules.next(phase, "cool")
                if coolPhase then setPhase(coolPhase, 0) end
            end)
        end)
    end)
end

return Service
