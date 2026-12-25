I,f,Z=input.getNumber,string.format,math
C={} t=0 S={20,10,5,50} k=1 held=false O={0,0,0} H=0 typed=0 long=0
M={} mheld=false K={0,0,0,0,0,0,0,0,0,0,1,0,0} F={} for i=1,13 do F[i]=-999 end
SEG={[0]=119,36,93,109,46,107,123,37,127,111}
function onTick() t=t+1 for i=1,24,4 do local q=I(i+3) local id=q%1000 if id>0 then local f=M[id] if f then if (f[1]-I(i))^2+(f[2]-I(i+1))^2>2250000 then M[id]=nil else f[1],f[2],f[3]=I(i),I(i+1),t end end C[id]={I(i),I(i+1),I(i+2),t,Z.floor(q/1000)%10==2} end end
 for id,c in pairs(C) do if t-c[4]>60 then C[id]=nil end end
 for id,f in pairs(M) do if t-f[3]>220 then M[id]=nil end end
 O={I(29),I(31),I(30)} H=I(25) typed=I(26) local q,v=I(27),I(28) if q>=1 and q<=13 and v~=K[q] then K[q]=v if t>60 then F[q]=t end end local b=input.getBool(17) if b and not held then k=k%#S+1 end held=b
 local w=K[3]==0 and K[2]>0 and K[2]<4 and K[1] or -1 long=w==was and long+1 or 0 was=w if long>60 and C[w] then pin=w end if pin and not C[pin] then pin=nil end
 local m=input.getBool(18) if m and not mheld and C[typed] then M[typed]=not M[typed] and {C[typed][1],C[typed][2],t} or nil end mheld=m end
function xy(a,b) return f(b==0 and a>0 and a<1000 and "  NUMBER%6.0f" or "%7.0f%7.0f",a,b) end
function tx(...) screen.drawText(...) end
function col(r,g,b,a) screen.setColor(r,g,b,a or 255) end
function digit(x,y,n) local s,m=screen,SEG[n] local function on(b) return m>>b&1==1 end
 if on(0) then s.drawRectF(x,y,5,1) end if on(1) then s.drawRectF(x,y,1,5) end if on(2) then s.drawRectF(x+4,y,1,5) end if on(3) then s.drawRectF(x,y+4,5,1) end
 if on(4) then s.drawRectF(x,y+4,1,5) end if on(5) then s.drawRectF(x+4,y+4,1,5) end if on(6) then s.drawRectF(x,y+8,5,1) end end
function big(x,y,n) if n>9 then digit(x,y,Z.floor(n/10)%10) end digit(x+6,y,Z.floor(n)%10) end
function onDraw() local s=screen local W,Y=s.getWidth(),s.getHeight() local E=W>200 and W-68 or W local R=Z.floor((Y-19)/2) local cx,cy,m=R+1,R+9,S[k]*1000
 col(1,5,8) s.drawClear() col(0,70,60) for i=1,4 do s.drawCircle(cx,cy,R*i/4) end s.drawLine(cx-R,cy,cx+R,cy) s.drawLine(cx,cy-R,cx,cy+R)
 col(0,120,100) tx(cx-2,10,"N") local a=(-H-0.25)*6.28318 col(0,200,230) s.drawLine(cx,cy,cx+Z.sin(a)*R*.3,cy-Z.cos(a)*R*.3) s.drawRectF(cx-1,cy-1,3,3)
 local a2=(t*.04)%6.28318 for i=0,8 do col(0,220,120,90-i*10) local b=a2-i*.05 s.drawLine(cx,cy,cx+Z.sin(b)*R,cy-Z.cos(b)*R) end
 local L={} for id,c in pairs(C) do local dx,dy=c[1]-O[1],c[2]-O[2] L[#L+1]={id,Z.sqrt(dx*dx+dy*dy),Z.floor(Z.deg(Z.atan(dx,dy))%360),c[3],c[5],dx,dy} end table.sort(L,function(p,q) if p[5]~=q[5] then return p[5] end return p[2]<q[2] end) typing(2*R+5,Y-77,E) local many=#L>4
 local now=K[3]==0 and K[2]>0 and K[2]<4 and K[1] or -1 local off=t%20>=11 for i=#L,1,-1 do local c=L[i] local d=Z.min(1,c[2]/m) local e=Z.atan(c[6],c[7]) local x,y=cx+Z.sin(e)*d*(R-2),cy-Z.cos(e)*d*(R-2) local hot=c[1]==now if hot then local r=4+t%20/2 col(255,255,255) s.drawCircle(x,y,r) end if not (hot and off) then
  if c[5] then col(255,45,30) s.drawRect(x-3,y-3,6,6) elseif M[c[1]] then col(40,230,90) s.drawCircle(x,y,3) else col(255,190,40) end s.drawRectF(x-1,y-1,3,3)
  local w=c[1]>9 and 11 or 5 local u=x+4 if u+w>2*R+1 then u=x-5-w end local v=Z.max(9,Z.min(Y-19,y-4)) col(1,5,8,200) s.drawRectF(u-1,v-1,w+2,11) if c[5] then col(255,90,70) elseif M[c[1]] then col(40,230,90) elseif c[1]==typed then col(255,255,255) else col(255,190,40) end if many and not c[5] and c[1]~=typed then tx(u,v+2,f("%.0f",c[1])) else big(u-(c[1]>9 and 0 or 6),v,c[1]) end end end
 local x=2*R+5 col(0,60,75) s.drawLine(x-2,9,x-2,Y-10) col(0,150,170) tx(x,10,"NO") tx(x+17,10," KM") tx(x+40,10,"DIR") tx(x+58,10,"ALT")
 local rows,step=many and Z.floor((Y-100)/7) or 4,many and 7 or 14 local fix=many and L[1][5] and 1 or 0 local per=rows-fix local pages=Z.max(1,Z.ceil((#L-fix)/per)) local pg=Z.floor(t/240)%pages
 for q=1,rows do local i=q<=fix and q or q+pg*per local c,y=L[i],17+(q-1)*step if c and not (c[1]==now and off) then if c[5] or c[1]==now then if c[1]==now then col(0,90,110) else col(130,15,10) end s.drawRectF(x-1,y-1,E-x,step-1) end
  if M[c[1]] then col(40,230,90) elseif c[5] or c[1]==typed then col(255,255,255) else col(255,190,40) end if many then tx(x+(c[1]>9 and 0 or 5),y,f("%.0f",c[1])) else big(x,y,c[1]) end
  local v=many and y or y+2 if M[c[1]] then col(40,230,90) else col(200,225,235) end tx(x+15,v,f(c[2]<99950 and "%4.1f" or "%4.0f",c[2]/1000)) tx(x+40,v,f("%03.0f",c[3])) tx(x+58,v,f(c[4]<9950 and "%3.1f" or "%3.0f",Z.max(0,c[4])/1000)) end end
 if #L==0 then col(0,120,100) tx(x,30,"NO CONTACTS") end
 local z=C[now] and now or pin or L[1] and L[1][5] and L[1][1] if z then local c=C[z] if z==now or z==pin then col(255,255,255) else col(255,90,70) end tx(1,10,f("X%.0f",c[1])) tx(1,17,f("Y%.0f",c[2])) tx(1,24,f("NO%.0f",z)) end
 local bad for i,l in ipairs({"G","M"}) do local u,v=K[2+2*i],K[3+2*i] if v~=0 then local dx,dy=u-O[1],v-O[2] local d=Z.sqrt(dx*dx+dy*dy) if d<500 then bad="POINT IS NEAR US" end for id in pairs(M) do local c=C[id] if c and (c[1]-u)^2+(c[2]-v)^2<250000 then bad="POINT IS NEAR A FRIEND" end end
  if d<m then local a,b=cx+dx/m*(R-2),cy-dy/m*(R-2) col(220,120,255) s.drawLine(a-3,b,a+4,b) s.drawLine(a,b-3,a,b+4) tx(a+3,b+2,l) end end end
 if L[1] and L[1][5] and M[L[1][1]] then if t%30<20 then col(255,45,30) s.drawRectF(0,9,E,9) col(255,255,255) tx(30,11,"FRIEND SELECTED - DO NOT FIRE") end return end
 if bad and t%30<20 then col(255,45,30) s.drawRectF(0,Y-19,2*R+3,9) col(255,255,255) tx(Z.floor(R-#bad*2.5),Y-17,bad) return end
 col(0,150,170) tx(2,Y-16,f("%.0fKM",S[k])) if pages>1 then tx(2,Y-23,f("%.0f/%.0f",pg+1,pages)) end end
function typing(x,y,E) local s=screen col(0,60,75) s.drawRectF(x-1,y,E-x,11)
 local n=K[2] col(255,255,255) if n==9 then tx(x,y+3,f("%7.0f%7.0f",K[8],K[12])) elseif n>0 then local w=f("%.0f",K[1]) for i=1,n-#w do digit(x,y+1,0) x=x+6 end for i=1,#w do digit(x,y+1,tonumber(w:sub(i,i))) x=x+6 end if t%30<15 then s.drawRectF(x,y+9,4,1) end x=x-6*Z.max(n,#w) end
 local function row(yy,h,...) local on=false for _,i in ipairs({...}) do on=on or t-F[i]<180 end if on then col(0,200,230) s.drawRectF(x-1,yy-1,E-x,h) col(2,7,11) else col(0,200,230) end return on end
 for i=1,3 do local k=i<3 and 8+i or 13 local yy,u=y+5+i*8,K[k] local on=row(yy,7,k) local z=C[u] tx(x,yy,i==1 and "MISSILE" or i<3 and "GUN" or "CANNON") if not on then col(255,255,255) end if u>0 then tx(x+40,yy,f("%2.0f",Z.min(99,u))) end
  local q=u<1 and (i==3 and "NEAR" or "") or not z and "NONE" or M[u] and "FRND" or z[5] and "LOCK" or "SEEN" if not on then if q=="NONE" or q=="LOCK" then col(255,60,40) elseif q=="FRND" then col(40,230,90) else col(255,190,40) end end tx(x+54,yy,q) if K[11]==i then col(0,200,230) s.drawRectF(x-2,yy,1,5) end end
 local function head(yy,a) col(0,40,52) s.drawRectF(x-1,yy-1,E-x,7) col(200,225,235) tx(x,yy,a) end
 head(y+37,"GUILLOT   X   Y") row(y+45,7,4,5) tx(x,y+45,xy(K[4],K[5]))
 head(y+53,"MK41      X   Y") row(y+61,7,6,7) tx(x,y+61,xy(K[6],K[7])) end
