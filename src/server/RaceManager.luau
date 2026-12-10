--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local ApexCoastShared = ReplicatedStorage:WaitForChild("ApexCoast")
local Config = require(ApexCoastShared:WaitForChild("Config") :: any)
local CheckpointService = require(script.Parent:WaitForChild("CheckpointService") :: any)

local RaceManager = {}

local currentState = Config.RACE_STATES.WAITING
local activeRacers: { Player } = {}
local remotes: { [string]: RemoteEvent } = {}
local roundId = 0
local stateListener: ((string, { Player }, number) -> ())? = nil

function RaceManager.Init(remotesFolder: Folder, onStateChanged: ((string, { Player }, number) -> ())?)
    stateListener = onStateChanged
    ApexCoastShared:SetAttribute("RaceState", currentState)
    remotes.StateChanged = remotesFolder:WaitForChild("RaceStateChanged") :: RemoteEvent
    remotes.ProgressUpdated = remotesFolder:WaitForChild("ProgressUpdated") :: RemoteEvent
    remotes.CountdownTick = remotesFolder:WaitForChild("CountdownTick") :: RemoteEvent
    remotes.RaceFinished = remotesFolder:WaitForChild("RaceFinished") :: RemoteEvent

    CheckpointService.Init(
        function(player: Player, newLap: number)
            remotes.ProgressUpdated:FireClient(player, {
                Lap = newLap,
                TotalLaps = Config.TOTAL_LAPS
            })
        end,
        function(player: Player, rank: number, totalTime: number)
            remotes.RaceFinished:FireAllClients({
                Winner = player.DisplayName,
                UserId = player.UserId,
                Rank = rank,
                Time = totalTime
            })
            -- Check if all finished
            RaceManager.CheckRaceCompletion()
        end
    )

    -- Hook up checkpoints in workspace
    task.spawn(function()
        local world = Workspace:WaitForChild("ApexCoastWorld", 10)
        if world then
            local checkpointsFolder = world:WaitForChild("Checkpoints", 10) :: Folder?
            if checkpointsFolder then
                for _, cp in ipairs(checkpointsFolder:GetChildren()) do
                    if cp:IsA("BasePart") then
                        cp.Touched:Connect(function(hit)
                            if currentState ~= Config.RACE_STATES.RACING then return end
                            local char = hit:FindFirstAncestorOfClass("Model")
                            if char then
                                local player = Players:GetPlayerFromCharacter(char)
                                if not player and char:GetAttribute("DriverUserId") then
                                    player = Players:GetPlayerByUserId(char:GetAttribute("DriverUserId") :: number)
                                end
                                if player then
                                    local index = cp:GetAttribute("Index") or tonumber(cp.Name:match("%d+")) or 1
                                    CheckpointService.HandleCheckpointHit(player, index)
                                end
                            end
                        end)
                    end
                end
            end
        end
    end)

    Players.PlayerRemoving:Connect(function(player)
        local index = table.find(activeRacers, player)
        if index then table.remove(activeRacers, index) end
        if #activeRacers == 0 then
            roundId += 1 -- Invalidate countdown, timeout, and restart callbacks.
            RaceManager.SetState(Config.RACE_STATES.WAITING)
        else
            RaceManager.CheckRaceCompletion()
        end
    end)

    -- Periodic live leaderboard loop
    task.spawn(function()
        while true do
            task.wait(0.25)
            if currentState == Config.RACE_STATES.RACING then
                RaceManager.UpdateStandings()
            end
        end
    end)
end

function RaceManager.SetState(newState: string)
    currentState = newState
    ApexCoastShared:SetAttribute("RaceState", newState)
    if stateListener then stateListener(newState, activeRacers, roundId) end
    remotes.StateChanged:FireAllClients(newState)
end

function RaceManager.GetState(): string
    return currentState
end

function RaceManager.StartCountdown()
    if currentState ~= Config.RACE_STATES.WAITING and currentState ~= Config.RACE_STATES.FINISHED then return end
    activeRacers = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player:GetAttribute("RaceReady") == true then table.insert(activeRacers, player) end
    end
    while #activeRacers > Config.MAX_PLAYERS do table.remove(activeRacers) end
    if #activeRacers == 0 then
        RaceManager.SetState(Config.RACE_STATES.WAITING)
        return
    end
    roundId += 1
    local thisRound = roundId

    RaceManager.SetState(Config.RACE_STATES.COUNTDOWN)

    -- 3, 2, 1, RUMBLE!
    for count = Config.COUNTDOWN_SECONDS, 1, -1 do
        if thisRound ~= roundId then return end
        remotes.CountdownTick:FireAllClients(tostring(count))
        task.wait(1)
    end

    if thisRound ~= roundId then return end
    CheckpointService.ResetAll(activeRacers)
    RaceManager.SetState(Config.RACE_STATES.RACING)
    remotes.CountdownTick:FireAllClients("GO!")
    task.delay(Config.MAX_RACE_SECONDS, function()
        if thisRound == roundId and currentState == Config.RACE_STATES.RACING then
            RaceManager.EndRace()
        end
    end)
end

function RaceManager.UpdateStandings()
    local totalCheckpoints = 5
    pcall(function()
        if Config and Config.TOTAL_CHECKPOINTS then
            totalCheckpoints = Config.TOTAL_CHECKPOINTS
        end
        if Workspace and typeof(Workspace.FindFirstChild) == "function" then
            local world = Workspace:FindFirstChild("ApexCoastWorld") or Workspace:FindFirstChild("RumbleRidesWorld")
            if world and typeof(world.GetAttribute) == "function" then
                local attr = world:GetAttribute("TotalCheckpoints")
                if typeof(attr) == "number" then
                    totalCheckpoints = attr
                elseif typeof(world.FindFirstChild) == "function" then
                    local cps = world:FindFirstChild("Checkpoints")
                    if cps and typeof(cps.GetChildren) == "function" then
                        totalCheckpoints = #cps:GetChildren()
                    end
                end
            end
        end
    end)

    local standings = {}
    for _, player in ipairs(activeRacers) do
        local progress = CheckpointService.GetProgress(player)
        if progress then
            -- Next CP1 means the final sector, not the beginning of the lap.
            local sector = progress.NextCheckpointIndex == 1 and totalCheckpoints or progress.NextCheckpointIndex - 1
            local score = (progress.CurrentLap - 1) * totalCheckpoints + sector
            table.insert(standings, {
                Player = player,
                Score = score,
                Finished = progress.Finished,
                FinishPosition = progress.FinishPosition
            })
        end
    end

    table.sort(standings, function(a, b)
        if a.Finished and b.Finished then
            return (a.FinishPosition or 99) < (b.FinishPosition or 99)
        elseif a.Finished then
            return true
        elseif b.Finished then
            return false
        end
        if a.Score == b.Score then return a.Player.UserId < b.Player.UserId end
        return a.Score > b.Score
    end)

    for rank, entry in ipairs(standings) do
        remotes.ProgressUpdated:FireClient(entry.Player, {
            Rank = rank,
            TotalRacers = #standings,
            Lap = CheckpointService.GetProgress(entry.Player).CurrentLap,
            TotalLaps = Config.TOTAL_LAPS
        })
    end
end

function RaceManager.CheckRaceCompletion()
    if currentState ~= Config.RACE_STATES.RACING then return end
    local allDone = true
    for _, player in ipairs(activeRacers) do
        local progress = CheckpointService.GetProgress(player)
        if progress and not progress.Finished then
            allDone = false
            break
        end
    end

    if allDone then
        RaceManager.EndRace()
    end
end

function RaceManager.EndRace()
    if currentState ~= Config.RACE_STATES.RACING then return end
    RaceManager.UpdateStandings()
    RaceManager.SetState(Config.RACE_STATES.FINISHED)
    local thisRound = roundId
    task.delay(Config.INTERMISSION_SECONDS, function()
        if thisRound == roundId and currentState == Config.RACE_STATES.FINISHED then
            RaceManager.StartCountdown()
        end
    end)
end

return RaceManager
