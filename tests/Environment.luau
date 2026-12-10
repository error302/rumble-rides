-- Engine boundary only: production module bodies are embedded unchanged by tools/test.py.
local now = 0
local jobs = {}
local modules = {}
local function signal()
    local callbacks = {}
    return {
        Connect = function(_, callback) table.insert(callbacks, callback) end,
        Fire = function(_, ...) for _, callback in ipairs(callbacks) do callback(...) end end,
    }
end
local task = {}
function task.wait(seconds) return coroutine.yield(seconds or 0) end
local function resume(thread, ...)
    local ok, delay = coroutine.resume(thread, ...)
    assert(ok, delay)
    if coroutine.status(thread) ~= 'dead' then
        table.insert(jobs, {at = now + delay, thread = thread})
    end
end
function task.spawn(callback, ...) resume(coroutine.create(callback), ...) end
function task.delay(seconds, callback)
    table.insert(jobs, {at = now + seconds, thread = coroutine.create(callback)})
end
local function advance(seconds)
    local target = now + seconds
    while true do
        table.sort(jobs, function(a, b) return a.at < b.at end)
        if #jobs == 0 or jobs[1].at > target then break end
        local job = table.remove(jobs, 1)
        now = job.at
        resume(job.thread)
    end
    now = target
end
local os = {clock = function() return now end}
local players = {}
local Players = {PlayerRemoving = signal(), PlayerAdded = signal()}
function Players:GetPlayers() return table.clone(players) end
local Config = {
    MAX_PLAYERS = 8, TOTAL_CHECKPOINTS = 5, TOTAL_LAPS = 3,
    COUNTDOWN_SECONDS = 3, INTERMISSION_SECONDS = 10, MAX_RACE_SECONDS = 300,
    RACE_STATES = {WAITING = 'Waiting', COUNTDOWN = 'Countdown', RACING = 'Racing', FINISHED = 'Finished'},
}
modules.Config = Config
local function node()
    return {WaitForChild = function(_, name) return name end}
end
local shared = node()
function shared:SetAttribute() end
local services = {
    Players = Players, RunService = {},
    ReplicatedStorage = {WaitForChild = function() return shared end},
    Workspace = {WaitForChild = function() return nil end, FindFirstChild = function() return nil end},
}
local game = {GetService = function(_, name) return services[name] end}
local script = {Parent = node()}
local function require(name) return assert(modules[name], name) end
local events = {}
local remotes = {WaitForChild = function(_, name)
    return {
        FireAllClients = function(_, ...) table.insert(events, {name = name, args = {...}}) end,
        FireClient = function(_, player, ...) table.insert(events, {name = name, player = player, args = {...}}) end,
    }
end}
