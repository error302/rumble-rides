-- Device-independent held-input state. Each key/finger owns its own contribution.
local Input = {}
Input.__index = Input
function Input.new() return setmetatable({actions={}, axis=0},Input) end
function Input:set(action,source,value)
    local sources=self.actions[action]
    if not sources then sources={};self.actions[action]=sources end
    sources[source]=value>0 and math.clamp(value,0,1) or nil
end
function Input:release(source)
    for _,sources in pairs(self.actions) do sources[source]=nil end
end
function Input:axisValue(value)
    local magnitude=math.abs(value)
    self.axis=magnitude<=.15 and 0 or math.sign(value)*math.clamp((magnitude-.15)/.85,0,1)
end
function Input:clear() table.clear(self.actions);self.axis=0 end
function Input:strength(action)
    local result=0
    for _,value in pairs(self.actions[action] or {}) do result=math.max(result,value) end
    return result
end
function Input:read()
    local steering=self:strength("SteerLeft")-self:strength("SteerRight")
    if steering==0 then steering=self.axis end
    return self:strength("ThrottleForward")-self:strength("ThrottleBackward"),steering,self:strength("Drift")>0
end
return Input
