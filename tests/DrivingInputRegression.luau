local input=Input.new()
local function close(a,b) assert(math.abs(a-b)<.00001,tostring(a).." ~= "..tostring(b)) end
input:set("ThrottleForward","R2",.4)
local throttle,steer,drift=input:read();close(throttle,.4);assert(steer==0 and not drift)
input:set("ThrottleBackward","L2",.25);close(input:read(),.15)
input:set("ThrottleForward","W",1);close(input:read(),.75)
input:release("W");close(input:read(),.15) -- releasing W must not release the trigger
input:axisValue(.1);local _,s=input:read();assert(s==0)
input:axisValue(-.575);_,s=input:read();close(s,-.5)
input:set("SteerLeft","A",1);_,s=input:read();assert(s==1)
input:release("A");_,s=input:read();close(s,-.5)
local finger1,finger2={},{}
input:set("Drift",finger1,1);input:set("Drift",finger2,1)
input:release(finger1);local _,_,held=input:read();assert(held)
input:release(finger2);_,_,held=input:read();assert(not held)
input:clear();throttle,steer,drift=input:read();assert(throttle==0 and steer==0 and not drift)
input:set("ThrottleForward","R2",9);assert(input:read()==1)
input:set("ThrottleForward","R2",0);assert(input:read()==0)
print("Driving input: analog pedals, deadzone, mixed-device holds, multi-touch release and reset passed")
