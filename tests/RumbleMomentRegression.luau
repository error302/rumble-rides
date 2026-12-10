local Rules = assert(modules.RumbleMomentRules, 'RumbleMomentRules missing')

assert(Rules.next('idle', 'activate') == nil)
assert(Rules.next('idle', 'warn') == 'warning')
assert(Rules.next('warning', 'activate') == 'active')
assert(Rules.next('active', 'cool') == 'cooldown')
assert(Rules.next('cooldown', 'reset') == 'idle')
for _, phase in ipairs({'idle', 'warning', 'active', 'cooldown'}) do
    assert(Rules.next(phase, 'reset') == 'idle')
end
assert(Rules.next('invalid', 'warn') == nil)

local payload = Rules.payload(3, 'warning', 24.5)
assert(payload.RoundId == 3 and payload.Phase == 'warning' and payload.EndsAt == 24.5)
assert(not pcall(Rules.payload, -1, 'warning', 10))
assert(not pcall(Rules.payload, 1, 'invalid', 10))
assert(not pcall(Rules.payload, 1, 'warning', math.huge))
print('RumbleMomentRules checks passed')
