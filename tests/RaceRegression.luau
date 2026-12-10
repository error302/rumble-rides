local CP, Race = modules.CheckpointService, modules.RaceManager
local failures, checks = 0, 0
local function check(name, callback)
    checks += 1
    local ok, message = pcall(callback)
    print((ok and 'PASS ' or 'FAIL ') .. name .. (ok and '' or ': ' .. tostring(message)))
    if not ok then failures += 1 end
end
local a = {Name = 'A', DisplayName = 'Driver A', UserId = 1, Parent = Players}
local b = {Name = 'B', DisplayName = 'Driver B', UserId = 2, Parent = Players}
function a:GetAttribute(name) return name == 'RaceReady' and self.ready == true end
function b:GetAttribute(name) return name == 'RaceReady' and self.ready == true end
function a:SetAttribute(name,value) if name=="RaceReady" then self.ready=value end end
function b:SetAttribute(name,value) if name=="RaceReady" then self.ready=value end end
a.ready, b.ready = true, true
local function lap(player, duration)
    advance(duration)
    for _, index in ipairs({2, 3, 4, 5, 1}) do CP.HandleCheckpointHit(player, index) end
end
check('reject start gate phantom lap and unordered checkpoints', function()
    CP.ResetAll({a})
    CP.HandleCheckpointHit(a, 1)
    CP.HandleCheckpointHit(a, 4)
    assert(CP.GetProgress(a).CurrentLap == 1)
    assert(CP.GetProgress(a).NextCheckpointIndex == 2)
end)
check('finish time includes all three laps', function()
    CP.ResetAll({a})
    lap(a, 10); lap(a, 20); lap(a, 30)
    assert(CP.GetProgress(a).TotalRaceTime == 60, 'expected 60 seconds, got ' .. tostring(CP.GetProgress(a).TotalRaceTime))
    assert(CP.GetProgress(a).BestLapTime == 10)
end)
check('reset removes previous race participants', function()
    CP.ResetAll({a, b})
    CP.ResetAll({a})
    assert(CP.GetProgress(b) == nil, 'previous participant retained')
end)
check('finished racers cannot get a second finish position', function()
    CP.ResetAll({a, b})
    lap(a, 1); lap(a, 1); lap(a, 1)
    lap(a, 1); lap(b, 1); lap(b, 1); lap(b, 1)
    assert(CP.GetProgress(a).FinishPosition == 1)
    assert(CP.GetProgress(b).FinishPosition == 2)
end)
players = {a, b}
local stateEvents = {}
Race.Init(remotes, function(state, racers, roundId)
    table.insert(stateEvents, {state = state, racers = racers, roundId = roundId})
end)
check('players reading the menu cannot start a race', function()
    a.ready, b.ready = false, false
    task.spawn(Race.StartCountdown)
    advance(4)
    assert(Race.GetState() == 'Waiting', 'menu players were put in a race')
    a.ready, b.ready = true, true
end)
task.spawn(Race.StartCountdown)
advance(4)
check('race starts after countdown', function() assert(Race.GetState() == 'Racing') end)
check('state listener receives current round identifier', function()
    local event = stateEvents[#stateEvents]
    assert(event.state == 'Racing' and event.roundId >= 1)
    assert(#event.racers == 2)
end)
check('standings retain lead after last checkpoint before finish line', function()
    CP.HandleCheckpointHit(a, 2); CP.HandleCheckpointHit(a, 3); CP.HandleCheckpointHit(a, 4); CP.HandleCheckpointHit(a, 5)
    CP.HandleCheckpointHit(b, 2)
    table.clear(events)
    Race.UpdateStandings()
    local rank
    for _, e in ipairs(events) do if e.player == a then rank = e.args[1].Rank end end
    assert(rank == 1, 'leader incorrectly ranked ' .. tostring(rank))
end)
check('standings payload contains real identities and authoritative elapsed time', function()
    table.clear(events)
    Race.UpdateStandings()
    local payload
    for _,e in ipairs(events) do if e.player==a then payload=e.args[1] end end
    assert(payload and #payload.Standings==2)
    assert(payload.Standings[1].UserId==a.UserId and payload.Standings[1].Name==a.DisplayName)
    assert(payload.Standings[2].UserId==b.UserId)
    assert(payload.Elapsed==now-CP.GetProgress(a).RaceStartTick)
end)
check('lap HUD receives a data table for that racer only', function()
    table.clear(events)
    CP.HandleCheckpointHit(a, 1)
    local e = events[1]
    assert(e and e.name == 'ProgressUpdated' and e.player == a and e.args[1].Lap == 2, 'incorrect HUD remote payload')
end)
check('countdown excluded from race timing', function()
    local p = CP.GetProgress(b)
    assert(p.RaceStartTick == now - 1, 'race timer must start at GO')
end)
check('disconnecting last unfinished racer ends round without blocking', function()
    lap(a, 1); lap(a, 1)
    players = {a}
    b.Parent = nil
    Players.PlayerRemoving:Fire(b)
    assert(Race.GetState() == 'Finished', 'race stuck after disconnect')
end)
check('results do not force another race', function()
    advance(Config.INTERMISSION_SECONDS + Config.COUNTDOWN_SECONDS + 1)
    assert(Race.GetState()=='Finished')
    assert(a.ready==false)
end)
check('explicit rejoin starts a fresh race', function()
    a.ready=true
    task.spawn(Race.StartCountdown);advance(Config.COUNTDOWN_SECONDS+1)
    assert(Race.GetState()=='Racing' and CP.GetProgress(a).CurrentLap==1)
end)
check('unfinished race times out', function()
    advance(Config.MAX_RACE_SECONDS)
    assert(Race.GetState() == 'Finished', 'round can remain stuck forever')
end)
check('withdraw cancels countdown and removes checkpoint eligibility', function()
    a.ready=true
    task.spawn(Race.StartCountdown);advance(1)
    assert(Race.GetState()=='Countdown')
    a.ready=false;Race.Withdraw(a)
    advance(Config.COUNTDOWN_SECONDS+1)
    assert(Race.GetState()=='Waiting' and CP.GetProgress(a)==nil)
    CP.HandleCheckpointHit(a,2)
    assert(CP.GetProgress(a)==nil)
end)
print(string.format('%d/%d checks passed', checks - failures, checks))
assert(failures == 0, 'Regression failures: ' .. failures)
