-- in: composite of the touch screen (numbers 1-4 size and place, on/off 1 touched); numbers 7-8 what the keyboard holds; on/off 3-7 Enter for missiles, guns, Guillotine, the fourth weapon, the cannon, 8 pulse of the keyboard, 9-10 select buttons of missiles and guns
-- out: on/off 1 select, given on to the Pantsir a moment after its number; numbers 1 the number for the Pantsir (of missiles or guns, whichever was used last), 2-3 Guillotine X Y, 4-5 fourth weapon X Y, 7-8 a slot number and its value, one a tick, for the display, 9-11 target number of Guillotine, fourth weapon, cannon (0: none)
-- The touch screen only takes target numbers, up to three figures. Coordinates come from the keyboard, X and Y at once, and only for the two weapons that fly to a point. Ten seconds without a key and what was typed is gone.
-- W[i] = {number, X, Y} of weapon i: either a number or a point. last: the weapon entered last; Enter with nothing typed hands its target on. 0 and Enter for the cannon: no target given, it takes the nearest again.
W={{0,0,0},{0,0,0},{0,0,0},{0,0,0},{0,0,0}} last,idle=0,0
v,n,map,held,q,act,sel=0,0,false,{},0,1,0
T,lit,t={1,2,3,4,5,12,6,7,8,9,0,11},{},0
function clear() v,n,map=0,0,false end
function edge(i,b) local r=b and not held[i] held[i]=b return r end
function onTick() t=t+1 local N,D=input.getNumber,input.getBool local e={}
 if edge(1,D(1)) then local w,h,x,y=N(1),N(2),N(3),N(4) if h>0 then
  if y>=h*.2 and y<h*.72 then local c=math.floor(x/w*6)+(y>=h*.46 and 6 or 0)+1 if T[c] then e[T[c]]=true lit[c]=t end elseif y>=h*.72 then local c=math.floor(x/w*5) if c>=0 and c<5 then e[13+c]=true lit[13+c]=t end end end end
 for i=3,7 do if edge(i,D(i)) then e[10+i]=true lit[10+i]=t end end
 if sel>0 then sel=sel<12 and sel+1 or 0 end for i=9,10 do if edge(i,D(i)) then act=i-8 sel=1 end end output.setBool(1,sel>3)
 idle=next(e) and 0 or idle+1 if idle>600 then clear() end
 for i=0,9 do if e[i] and (n<3 or map) then if map then clear() end v=v*10+i n=n+1 end end
 if e[11] then if map or n<2 then clear() else v=v//10 n=n-1 end end
 if e[12] then clear() end
 if edge(8,D(8)) then clear() map=true idle=0 end
 local x,y=N(7),N(8) local no=map and y==0 and x>0 and x<1000 and x or not map and v or 0      -- no: what was entered is a target number
 for i=1,5 do if e[12+i] then local from=last>0 and last~=i and W[last]
  if no>0 then W[i]={no,0,0} last=i
  elseif n>0 or i==5 and map and x==0 and y==0 then if i==5 then W[5]={0,0,0} end      -- 0, on the screen or the keyboard: the cannon is free again
  elseif map then if i==3 or i==4 then W[i]={0,x,y} last=i end
  elseif from and (from[1]>0 or i==3 or i==4) then W[i]={from[1],from[2],from[3]} last=i end
  if i<3 and W[i][1]>0 then act,sel=i,1 end clear() end end
 local s={v,map and 9 or n,0,W[3][1]+W[3][2],W[3][3],W[4][1]+W[4][2],W[4][3],x,W[1][1],W[2][1],act,y,W[5][1]} q=q%13+1 local O=output.setNumber
 O(1,W[act][1]) O(2,W[3][2]) O(3,W[3][3]) O(4,W[4][2]) O(5,W[4][3]) O(6,0) O(7,q) O(8,s[q]) O(9,W[3][1]) O(10,W[4][1]) O(11,W[5][1]) end
SEG={[0]=119,36,93,109,46,107,123,37,127,111}
function digit(x,y,d) local r,m=screen.drawRectF,SEG[d] local function on(b) return m>>b&1==1 end if on(0) then r(x,y,5,1) end if on(1) then r(x,y,1,5) end if on(2) then r(x+4,y,1,5) end if on(3) then r(x,y+4,5,1) end if on(4) then r(x,y+4,1,5) end if on(5) then r(x+4,y+4,1,5) end if on(6) then r(x,y+8,5,1) end end
PIC={{16,16,56,124,511,443,16,56,68},{192,96,432,216,108,54,63,31,14},{0,16,48,56,120,511,254,124,0},{16,56,56,56,56,56,124,214,40},{384,192,96,48,28,62,127,127,62}}
function onDraw() local s=screen local W,H=s.getWidth(),s.getHeight() local c=s.setColor c(2,7,11) s.drawClear() c(0,45,56) s.drawRectF(0,0,W,12) c(255,255,255)
 local x=2 if map then s.drawText(x,4,"MAP POINT") else if n>0 then local d=string.format("%.0f",v) for i=1,n-#d do digit(x,2,0) x=x+7 end for i=1,#d do digit(x,2,tonumber(string.sub(d,i,i))) x=x+7 end end if t%30<15 then s.drawRectF(x,10,5,1) end end
 for i=1,12 do local a,b=((i-1)%6)*16,i>6 and 30 or 13 local on=t-(lit[i] or -99)<10 c(0,on and 200 or 60,on and 230 or 75) if on then s.drawRectF(a,b,15,16) else s.drawRect(a,b,14,15) end if on then c(2,7,11) else c(200,225,235) end
  local d=T[i] if d<10 then digit(a+5,b+4,d) elseif d==11 then s.drawRectF(a+5,b+7,7,2) s.drawLine(a+4,b+8,a+8,b+4) s.drawLine(a+4,b+7,a+8,b+12) else s.drawText(a+6,b+6,"C") end end
 for i=0,4 do local on=t-(lit[13+i] or -99)<10 if on then c(0,200,230) else c(0,45,56) end s.drawRectF(i*19+(i>0 and 1 or 0),47,18,17) if on then c(2,7,11) else c(200,225,235) end
  local p=PIC[i+1] for r=1,9 do for f=0,8 do if p[r]>>f&1==1 then s.drawRectF(i*19+5+f,46+r+3,1,1) end end end end end
