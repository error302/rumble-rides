-- Run on the Studio Server after joining a single-player test race.
-- Replaces that test player's vehicle; does not represent a full driving test.
local player=assert(game.Players:GetPlayers()[1],'Join a test race first')
assert(player.Character and player.Character.Humanoid.SeatPart,'Initial seat missing')
local service=require(game.ServerScriptService.RumbleRidesServer.Services.VehicleSpawnerService)
local before=assert(service.GetVehicle(player))
service.DespawnVehicle(player)
local after=assert(service.SpawnVehicleForPlayer(player,player.Character),'Respawn failed')
assert(after~=before and after.Parent,'Returned a stale vehicle')
task.wait(2)
assert(player.Character.Humanoid.SeatPart==after.DriverSeat,'Driver not reseated')
return {freshVehicle=true,seated=true}
