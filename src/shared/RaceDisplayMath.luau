-- Pure presentation policy; no invented transmission, RPM, or lap records.
local M={}
function M.kmh(studsPerSecond)
    return math.max(0,studsPerSecond)*0.28*3.6
end
function M.fov(speed,base,reduced)
    base=math.clamp(base or 68,55,80)
    return base+(reduced and 0 or math.clamp(speed/140,0,1)*8)
end
function M.alpha(rate,dt) return 1-math.exp(-rate*math.max(0,dt)) end
function M.time(seconds)
    local ms=math.floor(math.max(0,seconds)*1000)
    return string.format("%02d:%02d.%03d",math.floor(ms/60000),math.floor(ms/1000)%60,ms%1000)
end
function M.newClock(now) return {start=now,lapStart=now,lap=1,best=nil,last=nil,finish=nil} end
function M.lap(clock,lap,now)
    if lap<=clock.lap or clock.finish then return false end
    -- If intermediate laps were missed, do not label their combined time a lap.
    if lap==clock.lap+1 then
        clock.last=math.max(0,now-clock.lapStart)
        clock.best=clock.best and math.min(clock.best,clock.last) or clock.last
    end
    clock.lap,clock.lapStart=lap,now
    return true
end
function M.project(x,z,minX,minZ,maxX,maxZ,width,height,padding)
    local dx,dz=math.max(1,maxX-minX),math.max(1,maxZ-minZ)
    local factor=math.min((width-padding*2)/dx,(height-padding*2)/dz)
    return (width-dx*factor)/2+(x-minX)*factor,(height-dz*factor)/2+(z-minZ)*factor
end
return M
