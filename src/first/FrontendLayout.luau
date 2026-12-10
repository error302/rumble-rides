-- Pixel layouts use the available GUI area. Interactive targets never scale down.
local L={}
function L.calculate(w,h)
 local portrait=w<h
 local compact=not portrait and h<500
 local pad=portrait and 20 or compact and 20 or 36
 local result={mode=portrait and 'portrait' or compact and 'compact' or 'desktop',pad=pad}
 if portrait then
  local half=(w-pad*2-12)/2
  result.play={pad,h-220,w-pad*2,52}
  result.race={pad,h-150,half,52};result.garage={pad+half+12,h-150,half,52}
  result.controls={pad,h-86,half,52};result.settings={pad+half+12,h-86,half,52}
  result.info={pad,h-338,w-pad*2,92}
  result.continue={pad,h-82,w-pad*2,52}
  result.progress={pad,h-108,w-pad*2,2}
 else
  local navWidth=math.min(148,(w-2*pad-36)/4)
  local navY=h-(compact and 66 or 88)
  for i,name in ipairs({'race','garage','controls','settings'}) do result[name]={pad+(i-1)*(navWidth+12),navY,navWidth,48} end
  result.play={w-pad-(compact and 180 or 230),h-(compact and 130 or 174),compact and 180 or 230,52}
  result.info={pad,h-(compact and 170 or 242),w-pad*2-(compact and 200 or 280),compact and 90 or 124}
  result.continue={w-pad-200,h-78,200,52}
  result.progress={pad,h-98,w-pad*2,2}
 end
 return result
end
return L
