-- Creator Store rock candidates. Loading failures never block the game.
local player=game:GetService('Players').LocalPlayer
local SoundService=game:GetService('SoundService')
local TweenService=game:GetService('TweenService')
local sound=Instance.new('Sound');sound.Name='ApexMotorsportSoundtrack';sound.Volume=0;sound.Looped=false;sound.Parent=SoundService
local tracks={140150120541456,140101756508377,139672639644481}
if player:GetAttribute('MusicEnabled')==nil then player:SetAttribute('MusicEnabled',true)end
local fade
local function volume()
 if fade then fade:Cancel()end
 local level=player:GetAttribute('MusicEnabled') and (player:GetAttribute('FrontendOpen')==false and .28 or .16) or 0
 fade=TweenService:Create(sound,TweenInfo.new(.6),{Volume=level});fade:Play()
end
player:GetAttributeChangedSignal('MusicEnabled'):Connect(volume)
player:GetAttributeChangedSignal('FrontendOpen'):Connect(volume)
task.spawn(function()
 local index=1
 while sound.Parent do
  sound.SoundId='rbxassetid://'..tracks[index]
  local deadline=os.clock()+12
  repeat task.wait(.1) until sound.IsLoaded or os.clock()>deadline
  if sound.IsLoaded then
   player:SetAttribute('MusicStatus','Playing');sound:Play();volume()
   repeat task.wait(.5) until not sound.IsPlaying or not sound.Parent
  else player:SetAttribute('MusicStatus','Unavailable') end
  index=index%#tracks+1
  if index==1 and not sound.IsLoaded then task.wait(30)end
 end
end)
