--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ApexCoastShared = (ReplicatedStorage:FindFirstChild("RumbleRides") or ReplicatedStorage:WaitForChild("ApexCoast"))
local Config = require(ApexCoastShared:WaitForChild("Config") :: any)

local CheckpointService = {}
CheckpointService.__index = CheckpointService

export type PlayerProgress = {
    CurrentLap: number,
    NextCheckpointIndex: number,
    LapStartTick: number,
    RaceStartTick: number,
    BestLapTime: number?,
    TotalRaceTime: number?,
    Finished: boolean,
    FinishPosition: number?
}

local playerProgress: { [Player]: PlayerProgress } = {}
local totalCheckpoints = Config.TOTAL_CHECKPOINTS
local totalLaps = Config.TOTAL_LAPS
local finishRank = 0

function CheckpointService.Init(onLapCompleted: (Player, number) -> (), onRaceFinished: (Player, number, number) -> ())
    CheckpointService.OnLapCompleted = onLapCompleted
    CheckpointService.OnRaceFinished = onRaceFinished
    
    Players.PlayerRemoving:Connect(function(player)
        playerProgress[player] = nil
    end)
end

function CheckpointService.ResetProgress(player: Player)
    playerProgress[player] = {
        CurrentLap = 1,
        -- Racers spawn BEHIND the start/finish gate, so the first CP1 crossing
        -- begins lap 1 rather than completing it. Expect CP2 next to avoid a
        -- phantom "Lap 2" the moment the race starts.
        NextCheckpointIndex = 2,
        LapStartTick = os.clock(),
        RaceStartTick = os.clock(),
        BestLapTime = nil,
        TotalRaceTime = nil,
        Finished = false,
        FinishPosition = nil
    }
end

function CheckpointService.SetTotalCheckpoints(count: number)
    totalCheckpoints = count
end

function CheckpointService.ResetAll(players: { Player })
    finishRank = 0
    table.clear(playerProgress)
    local ok, world = pcall(function()
        local ws = game:GetService("Workspace") :: any
        return ws and ws.FindFirstChild and (ws:FindFirstChild("RumbleRidesWorld") or ws:FindFirstChild("ApexCoastWorld") or ws:FindFirstChild("ApexBayCircuit")) or nil
    end)
    if ok and world then
        local cpAttr = world:GetAttribute("TotalCheckpoints")
        if typeof(cpAttr) == "number" and cpAttr > 0 then
            totalCheckpoints = cpAttr
        end
    end
    for _, player in ipairs(players) do
        CheckpointService.ResetProgress(player)
    end
end

function CheckpointService.RemovePlayer(player: Player)
    playerProgress[player] = nil
end

function CheckpointService.GetProgress(player: Player): PlayerProgress?
    return playerProgress[player]
end

function CheckpointService.HandleCheckpointHit(player: Player, checkpointIndex: number)
    local progress = playerProgress[player]
    if not progress or progress.Finished then
        return
    end

    -- Strict validation: racer must cross checkpoints in ascending order
    if checkpointIndex == progress.NextCheckpointIndex then
        if checkpointIndex == totalCheckpoints then
            -- Hit the final checkpoint of the lap; next is the start/finish gate (index 1)
            progress.NextCheckpointIndex = 1
        elseif checkpointIndex == 1 and progress.NextCheckpointIndex == 1 then
            -- Crossed start/finish gate after having hit checkpoint totalCheckpoints
            local lapTime = os.clock() - progress.LapStartTick
            if not progress.BestLapTime or lapTime < progress.BestLapTime then
                progress.BestLapTime = lapTime
            end

            if progress.CurrentLap >= totalLaps then
                -- Finished the entire race!
                finishRank += 1
                progress.Finished = true
                progress.FinishPosition = finishRank
                progress.TotalRaceTime = os.clock() - progress.RaceStartTick
                
                if CheckpointService.OnRaceFinished then
                    CheckpointService.OnRaceFinished(player, finishRank, progress.TotalRaceTime)
                end
            else
                -- Next lap
                progress.CurrentLap += 1
                progress.NextCheckpointIndex = 2
                progress.LapStartTick = os.clock()

                if CheckpointService.OnLapCompleted then
                    CheckpointService.OnLapCompleted(player, progress.CurrentLap)
                end
            end
        else
            -- Normal checkpoint progression (e.g. 2 -> 3 -> 4)
            progress.NextCheckpointIndex = checkpointIndex + 1
        end
    end
end

return CheckpointService
