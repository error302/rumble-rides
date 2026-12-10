Service.Init(remotes)
assert(player.attributes.CarPaintIndex==1)
clock=1;remote.OnServerEvent:Fire(player,2);assert(player.attributes.CarPaintIndex==2)
remote.OnServerEvent:Fire(player,3);assert(player.attributes.CarPaintIndex==2,"spam accepted")
clock=2
for _,bad in ipairs({0,-1,9,1.5,"2",{},math.huge,-math.huge,0/0}) do
 remote.OnServerEvent:Fire(player,bad);assert(player.attributes.CarPaintIndex==2,"invalid accepted")
end
remote.OnServerEvent:Fire(player,nil);assert(player.attributes.CarPaintIndex==2)
for index=1,8 do clock+=1;remote.OnServerEvent:Fire(player,index);assert(player.attributes.CarPaint==palette[index].Color) end
Players.PlayerRemoving:Fire(player)
remote.OnServerEvent:Fire(player,1);assert(player.attributes.CarPaintIndex==1,"limiter not cleaned")
print("Paint service: valid palette, malformed payloads, spam and leave cleanup passed")
