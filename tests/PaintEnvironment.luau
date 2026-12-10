local clock=0
local os={clock=function() return clock end}
local function event()
 local e={listeners={}}
 function e:Connect(fn) table.insert(self.listeners,fn) end
 function e:Fire(...) for _,fn in ipairs(self.listeners) do fn(...) end end
 return e
end
local player={attributes={}}
function player:SetAttribute(k,v) self.attributes[k]=v end
local Players={PlayerAdded=event(),PlayerRemoving=event()}
function Players:GetPlayers() return {player} end
local remote={OnServerEvent=event()}
local remotes={FindFirstChild=function() return remote end}
local shared={WaitForChild=function(_,name) return name end}
local game={GetService=function(_,name) if name=="Players" then return Players end return {FindFirstChild=function(_,name) return name=="RumbleRides" and shared or nil end,WaitForChild=function() return shared end} end}
local Color3={fromRGB=function(r,g,b) return {r,g,b} end}
