local Service = assert(modules.RumbleMomentService, 'RumbleMomentService missing')
local surface = {CanCollide = false, Transparency = 0.75}
local gate = {CanCollide = false, Transparency = 0}
local occupied = false
local phase = nil
local bridge = {
    FindFirstChild = function(_, name) return if name == 'ShortcutSurface' then surface elseif name == 'EntryGate' then gate else nil end,
    SetAttribute = function(_, name, value) if name == 'Phase' then phase = value end end,
}
local world = {FindFirstChild = function(_, name) return if name == 'RumbleBridge' then bridge else nil end}
local sent = {}
local remote = {FireAllClients = function(_, payload) table.insert(sent, payload) end}

Service.Init(world, remote, modules.RumbleMomentRules, function() return now end, task.delay, function() return occupied end)
Service.OnRaceState('Racing', 1)
advance(14)
assert(phase == 'idle' and surface.CanCollide and gate.CanCollide)
advance(1)
assert(phase == 'warning' and surface.CanCollide and gate.CanCollide)
assert(sent[#sent].RoundId == 1 and sent[#sent].Phase == 'warning')
advance(5)
assert(phase == 'active' and surface.CanCollide and not gate.CanCollide)
occupied = true
advance(15)
assert(phase == 'cooldown' and surface.CanCollide and not gate.CanCollide, 'closure trapped an occupied bridge')
Service.OnRaceState('Finished', 1)
assert(phase == 'idle' and surface.CanCollide and not gate.CanCollide, 'reset trapped an occupied bridge')
occupied = false
advance(0.25)
assert(gate.CanCollide and surface.CanCollide, 'empty bridge did not close safely')

Service.OnRaceState('Racing', 2)
advance(10)
Service.OnRaceState('Waiting', 2)
local before = #sent
advance(30)
assert(#sent == before and phase == 'idle' and surface.CanCollide and gate.CanCollide, 'stale event changed the bridge')

occupied = true
Service.Reset()
Service.OnRaceState('Racing', 3)
advance(20)
occupied = false
advance(0.25)
assert(phase == 'active' and not gate.CanCollide, 'old closure timer closed a newly active bridge')
Service.Reset()
local noBridge = {FindFirstChild = function() return nil end}
Service.Init(noBridge, remote, modules.RumbleMomentRules, function() return now end, task.delay, function() return false end)
local absentBefore = #sent
Service.OnRaceState('Racing', 4)
advance(40)
assert(#sent == absentBefore, 'missing bridge emitted an event')
print('RumbleMomentService lifecycle checks passed')
