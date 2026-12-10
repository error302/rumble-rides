local P = require('../src/shared/SessionPresentation')
assert(P.speedKmh(100) == 101, '100 studs/s uses 0.28 metres per stud')
assert(P.targetFov(1000, true, true) == 70, 'reduced motion locks FOV')
assert(P.targetFov(1000, true, false) <= 82, 'boost FOV stays restrained')
local a, b = 70, 70
for _ = 1, 30 do a = P.smooth(a, 80, 1/30) end
for _ = 1, 144 do b = P.smooth(b, 80, 1/144) end
assert(math.abs(a-b) < 0.00001, 'camera smoothing must be frame-rate independent')
assert(P.formatTime(61.239) == '1:01.23')
assert(P.formatTime(nil) == '--:--.--')
print('Session presentation: 6 checks passed')
