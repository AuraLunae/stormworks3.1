-- 使い方（2_test の中で）:  lua test.lua ../1_write/target_standard.lua ../1_write/cannon_target.lua     （Lua 5.3 以上）
-- 前半は決まりを1つずつ、後半は本物の船で取った信号をそのまま流して確かめます。
local A,B,DIR=(arg and arg[1]) or FILE_A,(arg and arg[2]) or FILE_B,DIR or "../4_signals/"
local ok,all=0,0
local function machine(file)
  local IN,ON,OUT,OB={}, {}, {}, {}
  local env=setmetatable({input={getNumber=function(i) return IN[i] or 0 end,getBool=function(i) return ON[i] or false end},output={setNumber=function(i,v) OUT[i]=v end,setBool=function(i,v) OB[i]=v end},property={getNumber=function() return 0 end,getBool=function() return false end,getText=function() return "" end}},{__index=_G})
  assert(loadfile(file,"t",env))()
  return {IN=IN,ON=ON,OUT=OUT,OB=OB,tick=function(n) for _=1,n or 1 do for k in pairs(OUT) do OUT[k]=nil end for k in pairs(OB) do OB[k]=nil end env.onTick() end end}
end
local function verdict(good,name,lines) all=all+1 if good then ok=ok+1 print("合格    "..name) else print("不合格  "..name) for _,l in ipairs(lines) do print("          "..l) end end end
local function check(name,got,want,why)
  local good,a,b=true,{},{} for i=1,#want do if type(want[i])=="number" then good=good and type(got[i])=="number" and math.abs(got[i]-want[i])<=0.01 else good=good and got[i]==want[i] end a[i]=tostring(got[i]) b[i]=tostring(want[i]) end
  verdict(good,name,{"出た値:     "..table.concat(a,", "),"正しい値:   "..table.concat(b,", "),"理由:       "..why})
end
-- 標的一覧を入れる。list = {{番号,X,Y,高さ[,印]}, ...} 最大6組
local function contacts(m,list) for k=1,6 do local c=list[k] or {0,0,0,0} m.IN[4*k-3],m.IN[4*k-2],m.IN[4*k-1],m.IN[4*k]=c[2],c[3],c[4],c[1]+1000*(c[5] or 0) end end
local NUM,ENTER={g=31,m=32,c=25},{g=19,m=20,c=21}
-- 決定ボタンを押す（船と同じ順番）: ボタンがオン → 次のティックに番号が変わる → 4ティックで離す → 離してから12ティック
local function order(m,t,list) for w in pairs(t) do m.ON[ENTER[w]]=true end if list then contacts(m,list) end m.tick() for w,n in pairs(t) do m.IN[NUM[w]]=n if w=="g" then m.IN[27],m.IN[28]=0,0 elseif w=="m" then m.IN[29],m.IN[30]=0,0 end end m.tick(3) for w in pairs(t) do m.ON[ENTER[w]]=false end m.tick(12) end
local function point(m,w,x,y) local a=w=="g" and 27 or 29 m.ON[ENTER[w]]=true m.tick() m.IN[NUM[w]],m.IN[a],m.IN[a+1]=0,x,y m.tick(3) m.ON[ENTER[w]]=false m.tick(12) end
local function o(m) local r={} for i=1,6 do r[i]=m.OUT[i] end return r end
local L1={{3,-9500,-30800,1},{7,-8400,-31039.2,2},{12,-7551.1,-30388.2,1},{5,-9000,-29000,300},{9,-10000,-32000,0},{21,-8000,-28000,0}}
local L2={{30,-6000,-31000,1},{31,-5000,-31000,1}}

print("== target_standard: 決まり ==")
local m=machine(A) contacts(m,L1) m.tick(5)
check("1 まだ何も決めていない",o(m),{0,0,0,0,0,0},"番号も座標も0なら、全部0")
point(m,"g",-5500,12850) point(m,"m",-8000,-28000)
check("2 座標を打った",o(m),{-5500,12850,-8000,-28000,0,0},"番号が0の兵装は、27〜30をそのまま出す")
order(m,{g=7})
check("3 Guillotineだけ7番",o(m),{-8400,-31039.2,-8000,-28000,0,0},"7番の位置。MK41は座標のまま")
m=machine(A) order(m,{g=7,m=12,c=3},L1)
check("4 3つの兵装に別々の番号",o(m),{-8400,-31039.2,-7551.1,-30388.2,-9500,-30800},"それぞれの番号の位置")
m=machine(A) order(m,{g=7,c=7},{{7,-8400,-31039.2,2,2}})
check("5 印つき（値は2007）も7番",o(m),{-8400,-31039.2,0,0,-8400,-31039.2},"番号は 値 % 1000")
m=machine(A) order(m,{g=99,m=7},L1)
check("6 一覧にいない番号",o(m),{0,0,-8400,-31039.2,0,0},"見つからない兵装は 0,0")
m=machine(A) contacts(m,{{0,-8400,-31039.2,2}}) m.tick(5)
check("7 番号0の組と「指定なし」を混同しない",o(m),{0,0,0,0,0,0},"番号0の組は空。位置が残っていても使わない")
m=machine(A) for i=1,6 do contacts(m,i%2==1 and L1 or L2) m.tick() end
do local n=0 local t=m.tick m.tick=function(k) for _=1,k or 1 do n=n+1 contacts(m,n%2==1 and L1 or L2) t() end end end order(m,{g=7,m=30,c=12})
check("8 一覧が2ティックに分かれて来る",o(m),{-8400,-31039.2,-6000,-31000,-7551.1,-30388.2},"7番がいないティックでも、最後に見た位置を出し続ける")
m=machine(A) order(m,{g=7,c=7},{{7,-8400,-31039.2,2}}) for i=1,600 do contacts(m,{{7,-8400+i*0.4,-31039.2-i*0.2,2}}) m.tick() end
check("9 動く標的（10秒で268m）",o(m),{-8160,-31159.2,0,0,-8160,-31159.2},"毎ティック、最新の位置。最初の位置のまま止まってはいけない")

print("== target_standard: 番号が付け替わる（本物の船でも起きる） ==")
local SHIP,OTHER={-8400,-31000},{-7000,-30000}
m=machine(A) order(m,{g=1,m=2,c=1},{{1,SHIP[1],SHIP[2],1},{2,OTHER[1],OTHER[2],1}}) contacts(m,{{2,SHIP[1]+3,SHIP[2]+2,1},{1,OTHER[1],OTHER[2],1}}) m.tick(30)
check("10 番号が入れ替わっても、同じ船を追う",o(m),{-8397,-30998,-7000,-30000,-8397,-30998},"番号を見るのは決定の時だけ。その後は、前の位置から150m以内でいちばん近い組を追う")
m=machine(A) order(m,{g=1},{{1,SHIP[1],SHIP[2],1},{2,OTHER[1],OTHER[2],1}}) contacts(m,{{1,OTHER[1],OTHER[2],1}}) m.tick(30)
check("11 船が消え、その番号が別の船に付いた",o(m),{-8400,-31000,0,0,0,0},"1番は、もう別の船（1,720m先）。移ってはいけない。最後の位置を出す")
m.tick(120) check("12a 消えて150ティック: まだ出す",o(m),{-8400,-31000,0,0,0,0},"180ティックまでは最後の位置を出す")
m.tick(50) check("12b 消えて200ティック: 0,0",o(m),{0,0,0,0,0,0},"180ティックを超えたら 0,0。古い位置は撃たせない")
contacts(m,{{5,SHIP[1]+90,SHIP[2]+40,1},{1,OTHER[1],OTHER[2],1}}) m.tick()
check("13 近くに戻ってきたら、番号が違っても再開",o(m),{-8310,-30960,0,0,0,0},"98m動いた所に現れた。600ティックまでは位置を覚えておく")
contacts(m,{{1,OTHER[1],OTHER[2],1}}) m.tick(620) contacts(m,{{1,SHIP[1]+90,SHIP[2]+40,1}}) m.tick(20)
check("14 620ティック消えていたら、戻ってきても0,0",o(m),{0,0,0,0,0,0},"600ティックを超えたら忘れる。人がもう一度決定するまで 0,0")
order(m,{g=1}) check("15 もう一度、同じ番号で決定",o(m),{-8310,-30960,0,0,0,0},"番号が同じままでも、決定ボタンで位置を取り込み直す")
m=machine(A) order(m,{g=1},{{1,SHIP[1],SHIP[2],1}}) contacts(m,{{1,SHIP[1]+200,SHIP[2],1}}) m.tick(20)
check("16 200m離れた所に現れたのは、別の船",o(m),{-8400,-31000,0,0,0,0},"150mを超えたら同じ船とみなさない")
m=machine(A) order(m,{g=1},{{1,SHIP[1],SHIP[2],1},{2,SHIP[1]+100,SHIP[2],1}}) contacts(m,{{1,SHIP[1]+102,SHIP[2],1},{2,SHIP[1]+2,SHIP[2],1}}) m.tick()
check("17 150m以内に2隻: 近いほう",o(m),{-8398,-31000,0,0,0,0},"いちばん近い組（2mのほう）。先に見つけた組ではない")
m=machine(A) order(m,{g=1,c=1},{{1,SHIP[1],SHIP[2],1}}) m.IN[25]=0 m.tick() point(m,"g",100,-200)
check("18 番号から座標へ、砲は取り消し",o(m),{100,-200,0,0,0,0},"前の船の位置を残してはいけない")
order(m,{g=1}) check("19 座標から番号へ戻す",o(m),{-8400,-31000,0,0,0,0},"決定した時の1番の位置")

print("== target_standard: 本物の信号 ==")
local function record(f) local r={} for l in assert(io.open(DIR..f)):lines() do local q={} for x in l:gmatch("[^,\r]+") do q[#q+1]=tonumber(x) end if #q>30 then r[#r+1]=q end end return r end
for _,q in ipairs{{"straight_calm.csv","20 直進中・静かな海（2〜3km、20秒）"},{"straight_rough.csv","21 直進中・荒れた海（2〜3km、20秒）"},{"turning_near.csv","22 急旋回中（1〜1.5km、10秒）"}} do
  local R=record(q[1]) local m=machine(A) local first,W,wrong,seen,total,worst=R[1],{"g","m","c"},0,0,0,"" local boat,num={},{}
  for k=1,3 do local n,x,y=first[4*k+1]%1000,first[4*k-2],first[4*k-1] num[k]=n local d=1e9 for j=1,3 do local e=((x-first[26+3*j])^2+(y-first[27+3*j])^2)^.5 if e<d then d,boat[k]=e,j end end end
  for i,r in ipairs(R) do for c=1,24 do m.IN[c]=r[c+1] end for k,w in ipairs(W) do m.ON[ENTER[w]]=i<=4 if i>=2 then m.IN[NUM[w]]=num[k] end end m.tick()
    if i>20 then for k=1,3 do local x,y=m.OUT[2*k-1],m.OUT[2*k] total=total+1 if type(x)~="number" or type(y)~="number" then wrong=wrong+1 worst="出力がありません" elseif x~=0 or y~=0 then local b=boat[k] local e=((x-r[26+3*b])^2+(y-r[27+3*b])^2)^.5 if e>150 then wrong=wrong+1 if worst=="" then worst=string.format("最初の間違い: tick %d、%d番と決めた船から %.0f m 離れた所を出した",r[1],num[k],e) end else seen=seen+1 end end end end end
  verdict(wrong==0 and seen/total>=0.7,q[2],{string.format("別の場所を出した: %d回 / %d回（0回でないといけない）",wrong,total),string.format("正しい船を出していた: %.0f%%（70%%以上が必要）",100*seen/total),worst})
end

print("== cannon_target ==")
local function c(m) return {m.OUT[1],m.OUT[2],m.OUT[3],m.OB[1]} end
local function set(m,...) for i,v in ipairs{...} do m.IN[i]=v end end
local k=machine(B) set(k,-8400,-31039,2,0,0,0) k.tick()
check("23 指定なし: そのまま通して、撃てる",c(k),{-8400,-31039,2,true},"番号（6）が0の時は、今までどおり")
k=machine(B) set(k,-8400,-31039,2,-8390,-31030,7) k.tick()
check("24 見ているのが頼まれた標的（ずれ13m）",c(k),{-8400,-31039,2,true},"近ければ、砲のレーダーの値を使う（正確なので）")
k=machine(B) set(k,-8410,-31140,2,-8400,-31039,7) k.tick()
check("25 ずれ101m: 同じ標的",c(k),{-8410,-31140,2,true},"150m以内は同じ標的")
k=machine(B) set(k,-8400,-31239,2,-8400,-31039,7) k.tick()
check("26 ずれ200m: 別の標的",c(k),{-8400,-31039,0,false},"150mを超えたら別の標的。頼まれた位置と高さ0を出して、撃てない")
k=machine(B) set(k,-8960,-30050,10,-8400,-31039,7) k.tick()
check("27 何も見えていない（自分の近くの値）",c(k),{-8400,-31039,0,false},"頼まれた位置を出して砲塔をそちらへ向ける。撃てない")
set(k,-8401,-31041,2,-8400,-31039,7) k.tick()
check("28 向いたら見えた",c(k),{-8401,-31041,2,true},"砲のレーダーの値に切り替えて、撃てる")
set(k,-8401,-31041,2,0,0,7) k.tick()
check("29 番号はあるが、位置が0,0（見失った）",c(k),{-8401,-31041,2,false},"「指定なし」ではない。別の船かもしれないので撃てない。0,0へは向けず、1〜3をそのまま出す")
set(k,-8401,-31041,2,0,0,0) k.tick()
check("30 指定を取り消した",c(k),{-8401,-31041,2,true},"番号が0なら、指定なし")
print(string.format("\n%d / %d 合格",ok,all)) PASSED,TOTAL=ok,all
