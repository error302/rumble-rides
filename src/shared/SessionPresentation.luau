-- Pure display math; 1 Roblox stud represents 0.28 metres here.
local P = {}
function P.speedKmh(studsPerSecond)
    return math.floor(math.abs(studsPerSecond) * 1.008 + 0.5)
end
function P.targetFov(speed, boosting, reducedMotion)
    if reducedMotion then return 70 end
    return 70 + math.clamp(speed / 100, 0, 1) * 8 + (boosting and 4 or 0)
end
function P.smooth(current, target, dt)
    return current + (target - current) * (1 - math.exp(-6 * math.max(0, dt)))
end
function P.formatTime(seconds)
    if seconds == nil then return '--:--.--' end
    local ticks = math.floor(math.max(0, seconds) * 100 + 0.00001)
    return string.format('%d:%02d.%02d', math.floor(ticks/6000), math.floor(ticks/100)%60, ticks%100)
end
return P
