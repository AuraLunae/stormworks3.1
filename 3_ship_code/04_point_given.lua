-- between "Target standard" and the two launchers that fly to a point. It never thinks of a point itself.
-- no point (0, 0), no shot. And from the red button on, for 20 s, the last point stays if the target is lost: lids and hinges take their time, and a round that leaves meanwhile would go to 0, 0.
-- numbers in: X Y of Guillotine, X Y of the fourth weapon; on/off in: the two red buttons. numbers out: the same four, to the launchers; on/off out: the red buttons, let through
P,T={{0,0},{0,0}},{0,0}
function onTick() for i=1,2 do local x,y=input.getNumber(2*i-1),input.getNumber(2*i) local fire=input.getBool(i)
 if x~=0 or y~=0 then P[i]={x,y} elseif T[i]<=0 then P[i]={0,0} end local go=fire and (P[i][1]~=0 or P[i][2]~=0) T[i]=go and 1200 or math.max(0,T[i]-1)
 output.setNumber(2*i-1,P[i][1]) output.setNumber(2*i,P[i][2]) output.setBool(i,go) end end
