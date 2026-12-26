local d=app.params.dir..'/'
local colors=Palette{fromFile=d..'source/resurrect-64.gpl'}
local palette=Palette(65)
palette:setColor(0,Color{r=46,g=34,b=47,a=0})
for i=0,63 do palette:setColor(i+1,colors:getColor(i)) end
local ink,shadow,iron,clay,bronze,mauve,fog,steel,light,white=1,2,3,4,5,6,7,8,9,10
local wine,red,scarlet,plum,rust,wood,orange,gold=11,12,13,20,21,22,23,24
local skin=64
local img
local function dot(x,y,c)
 if x>=0 and x<img.width and y>=0 and y<img.height then img:drawPixel(x,y,c) end
end
local function rect(x,y,w,h,c)
 for j=y,y+h-1 do for i=x,x+w-1 do dot(i,j,c) end end
end
local function line(x,y,a,b,c,k)
 local n=math.max(math.abs(x-a),math.abs(y-b),1)
 for i=0,n do
  rect(x+math.floor((a-x)*i/n+.5),y+math.floor((b-y)*i/n+.5),k or 1,k or 1,c)
 end
end
local function oval(x,y,w,h,c)
 for j=-h,h do
  local m=math.floor(w*math.sqrt(1-(j/(h+.35))^2)+.25)
  rect(x-m,y+j,2*m+1,1,c)
 end
end
local function poly(points,c)
 local ymin,ymax=999,-999
 for i=2,#points,2 do ymin=math.min(ymin,points[i]);ymax=math.max(ymax,points[i]) end
 for y=ymin,ymax do
   local nodes={}
   for i=1,#points,2 do
    local j=i+2; if j>#points then j=1 end
    local x1,y1,x2,y2=points[i],points[i+1],points[j],points[j+1]
    if (y1<=y and y2>y) or (y1>y and y2<=y) then
      table.insert(nodes,math.floor(x1+(x2-x1)*(y-y1)/(y2-y1)+.5))
    end
   end
   table.sort(nodes)
   for i=1,#nodes-1,2 do rect(nodes[i],y,nodes[i+1]-nodes[i]+1,1,c) end
 end
end
local function star(x,y,c)
 line(x-4,y,x+4,y,c)
 line(x,y-4,x,y+4,c)
 line(x-3,y-3,x+3,y+3,c)
 line(x-3,y+3,x+3,y-3,c)
 oval(x,y,2,2,c)
end
local function make(id)
 img=Image(116,94,ColorMode.INDEXED)
 local scheme=({{iron,steel,light,white,ink},{45,46,47,48,gold},{30,36,37,38,gold},{wine,rust,red,scarlet,gold},{wine,wood,orange,gold,ink}})[id+1]
 local dk,lo,mid,hi,mark=table.unpack(scheme)
 -- Turned wood base, gold rim and inset
 oval(58,84,54,9,ink)
 oval(58,83,53,9,wine)
 oval(58,82,53,9,wood)
 oval(58,81,53,9,plum)
 for i=11,104,4 do local y=math.floor(81+9*math.sqrt(1-((i-58)/53)^2));rect(i,y,1,2,ink) end
 oval(58,80,54,10,ink)
 oval(58,80,53,9,gold)
 oval(58,79,53,9,orange)
 oval(58,79,51,8,ink)
 oval(58,79,50,7,bronze)
 oval(58,79,46,6,clay)
 line(32,87,46,88,skin)
 rect(50,88,10,1,skin)
 -- Tall standard above the centre of each unit
 rect(39,5,4,70,ink);rect(40,5,2,68,wood);rect(40,6,1,57,gold)
 for y=-4,4 do rect(41-(4-math.abs(y))//2,y+5,1+(4-math.abs(y))//2*2,1,ink) end
 line(41,3,41,6,gold)
 for i=0,47 do
  local dy=math.floor(-1.9*math.sin(i/6)+.5)
  local col=mid
  if i<4 or i>=13 and i<16 or i>=33 and i<39 then col=lo end
  if i>=4 and i<10 or i>41 then col=hi end
  if i==14 or i==34 then col=dk end
  for j=0,20 do
   if i<47-math.floor(1.45*(10-math.abs(10-j))) or i<34 then
    local c=col
    if j==0 or j==20 then c=ink
    elseif j==1 or j==19 then c=(id==0 and steel or orange)
    elseif j==2 then c=hi
    elseif j>16 and col==mid then c=lo end
    dot(43+i,5+dy+j,c)
   end
  end
 end
 if id==0 then
    rect(56,6,4,17,ink);rect(50,11,16,4,ink)
 elseif id==1 then
    oval(56,9,4,4,gold);oval(56,9,2,2,lo);line(56,12,65,21,gold,2);line(63,18,66,15,gold,2);dot(54,7,skin)
 elseif id==2 then
    for i=0,6 do local k=6-i; for _,s in ipairs({1,-1}) do rect(58+s*k,13-i,2,2,gold);rect(58+s*k,13+i,2,2,gold) end end
    rect(57,12,3,3,gold)
 elseif id==4 then
    line(53,19,64,8,ink,2);rect(60,8,6,2,ink);rect(64,8,2,6,ink)
    line(52,15,53,19,ink);line(53,20,58,21,ink)
 else
    star(58,13,gold);oval(58,13,2,2,skin)
    for _,p in ipairs({{58,7},{58,19},{52,13},{64,13}}) do dot(p[1],p[2],gold) end
 end
 local function spear(x,y,a,b)
   line(x-1,y,a-1,b,ink,3);line(x,y,a,b,orange)
   poly({x,y-12,x-3,y-2,x,y+3,x+3,y-2},ink)
   line(x,y-8,x-1,y-2,light);line(x,y-6,x+1,y-2,iron);line(x,y-3,x,y,steel)
   rect(x-1,y+2,3,2,wine);rect(x-1,y+2,2,1,gold)
 end
 if id~=4 then spear(12,21,17,79);spear(101,20,96,79)
 if id~=0 then spear(30,18,32,71) end end
 local function shield(cx,cy)
  local function house(w,h,c)
   poly({cx-w,cy-h+2,cx-3,cy-h,cx+3,cy-h,cx+w,cy-h+2,cx+w-1,cy+3,cx+w-4,cy+8,cx,cy+h+2,cx-w+4,cy+8,cx-w+1,cy+3},c)
  end
  if id==2 then
   oval(cx,cy,12,12,ink);oval(cx,cy,11,11,orange);oval(cx-1,cy-1,10,10,gold);oval(cx,cy,10,10,dk)
   oval(cx,cy,9,9,mid)
   for j=-8,8,4 do local h=math.floor(math.sqrt(83-j*j));rect(cx+j,cy-h,1,2*h,lo) end
   oval(cx,cy,5,5,ink);oval(cx,cy,4,4,bronze);oval(cx,cy,3,3,iron);oval(cx-1,cy-1,2,2,steel);dot(cx-2,cy-2,white)
   for _,a in ipairs({-7,7}) do for _,b in ipairs({-7,7}) do dot(cx+a,cy+b,skin) end end
  else
   local k=id==3 and 14 or 12
   house(11,k,ink);house(10,k-1,id==0 and iron or orange);house(9,k-2,id==0 and steel or gold);house(8,k-3,mid)
   rect(cx-6,cy-6,5,11,hi);rect(cx+5,cy-6,2,9,lo)
   if id==0 then
    rect(cx-2,cy-9,4,19,ink);rect(cx-8,cy-4,17,4,ink)
   elseif id==1 then
    poly({cx-8,cy-6,cx-6,cy-8,cx+8,cy+3,cx+6,cy+7},gold)
    line(cx-6,cy-6,cx+7,cy+4,skin)
   else
    star(cx,cy-2,gold);oval(cx,cy-2,2,2,skin)
    rect(cx,cy+3,1,6,gold);rect(cx,cy-10,1,4,gold)
   end
   dot(cx-8,cy-k+3,white);dot(cx+8,cy-k+3,bronze)
  end
 end
 local function man(x,y,side)
   local function R(a,b,w,h,c) rect(x+a,y+b,w,h,c) end
   local function L(a,b,u,v,c,k) line(x+a,y+b,x+u,y+v,c,k) end
   local function O(a,b,u,v,c) oval(x+a,y+b,u,v,c) end
   local function P(t,c) for i=1,#t do t[i]=t[i]+(i%2==1 and x or y) end;poly(t,c) end
   O(0,52,15,2,ink)
   for _,s in ipairs({-1,1}) do
    local z=s*6
    L(z-3,37,z-3+s*2,46,ink,7)
    L(z-2,38,z-2+s*2,46,clay,4)
    L(z-1,38,z-1+s*2,46,bronze)
    R(z-3+s*2,45,7,7,ink);R(z-2+s*2,45,4,6,wine);R(z-2+s*2,46,2,3,wood)
    R(z-3+s*2,50,9,3,ink);R(z-2+s*2,50,6,1,rust)
   end
   P({-7,13,-13,17,-16,32,-14,34,-16,43,-5,41,4,42,16,40,13,17,8,14},ink)
   P({-6,14,-12,18,-15,41,-5,38,12,39,12,18},dk)
   P({-8,17,-13,40,-9,38,-6,20},mid)
   R(-9,18,19,21,ink);R(-8,18,16,19,iron)
   for j=18,37,2 do for i=-8+j%4//2,6,3 do R(i,j,1,1,steel) end end
   P({-7,16,7,16,9,39,-7,38,-4,30},lo)
   P({-6,18,2,16,0,38,-5,37,-3,27},mid)
   R(-5,28,10,3,wine);R(-2,29,3,2,gold)
   L(-9,17,-14,25,ink,7);L(-9,18,-13,25,iron,5)
   for j=0,3 do L(-10-j,18+2*j,-8-j,19+2*j,steel) end
   O(-13,28,4,4,ink);O(-13,28,3,3,rust);R(-15,26,4,1,orange);R(-15,28,4,1,wood)
   if id==4 then L(-16,3,7,32,wine,5);L(-16,3,7,32,wood,2);L(-19,0,-12,9,ink);L(-15,-1,-8,8,ink);L(-18,1,-14,6,light,2) elseif side==0 then L(-12,23,-14,50,ink,3);L(-11,24,-13,49,steel);R(-15,32,8,2,gold) end
   O(0,11,9,10,ink);O(0,12,8,8,iron)
   for j=12,18,2 do for i=-6+(j%4)//2,6,3 do R(i,j,1,1,steel) end end
   if id==0 then
     P({-9,0,-6,-2,6,-2,9,0,8,14,2,17,-7,15},ink)
     P({-8,1,-6,-1,6,-1,8,1,7,13,2,15,-6,14},iron)
     R(-7,1,7,12,steel);R(-5,1,2,12,light);R(0,1,5,13,fog)
     R(-6,0,13,1,light);R(-5,0,4,1,white)
     R(-7,5,15,3,ink);R(-7,4,15,1,bronze);R(1,1,2,14,bronze);R(1,1,1,12,gold)
     for j=9,12,2 do for i=-5,-1,2 do R(i,j,1,1,shadow) end;R(5,j,1,1,ink) end
   else
     O(2,10,6,7,ink);R(-3,9,10,5,wood);R(-2,11,8,2,skin);R(-3,9,10,2,ink)
     R(-3,13,9,2,wine);R(-2,15,7,2,ink);R(-2,14,2,2,rust)
     if id==2 or id==4 then O(0,4,8,6,ink);O(0,4,7,5,iron);O(-2,3,4,3,steel)
     else
       P({-9,7,-7,1,-2,-4,0,-9,2,-4,8,1,10,8},ink)
       P({-8,6,-6,1,0,-5,7,1,8,6},iron)
       P({-7,6,-4,1,0,-4,3,6},steel)
       L(-1,-2,-4,4,light,2);R(-5,4,2,2,white);L(1,-2,2,5,bronze)
     end
     R(-9,6,19,3,ink);R(-8,6,17,1,bronze);R(-7,6,10,1,gold)
     R(2,7,2,7,iron);R(2,7,1,6,light)
   end
   if id==4 then
     L(4,20,13,25,ink,5);L(3,21,14,25,rust,3)
     R(12,24,5,5,ink);R(13,25,3,3,skin)
     L(-6,18,0,24,ink,4);L(-5,19,0,24,clay,2)
     L(5,9,-2,25,ink);L(-2,25,5,45,ink)
     for i=-18,18 do
       local v=math.floor(16-11*(i/18)^2)
       R(v-1,27+i,4,1,ink)
       R(v,27+i,2,1,orange)
       R(v+1,27+i,1,24)
     end
     R(-5,25,28,2,ink);R(-5,25,27,1,bronze)
     R(22,23,2,6,ink);R(24,24,2,4,ink);R(26,25,2,2,ink)
     R(22,24,2,2,white)
     R(14,26,4,3,ink);R(14,26,3,2,skin)
   else shield(x+8,y+30) end
 end
 man(28,26,-1);man(81,26,1);man(54,33,0)
end
-- Indexed asset export. Index zero is transparent.
local green,jade,pine,sage,blue,paper=30,31,36,38,45,64
local function new(w,h) img=Image(w,h,ColorMode.INDEXED);img:clear(0) end
local function sprite(im)
 local s=Sprite(im.width,im.height,ColorMode.INDEXED)
 s:setPalette(palette);s.transparentColor=0;s.cels[1].image=im:clone()
 return s
end
local all={}
local function save(name)
 local s=sprite(img)
 assert(s.width==img.width and s.height==img.height)
 local path=name:gsub('^units/48/', '../../ui/battle-reconstruction/units/ui_')
 if name=='icons/check' or name=='icons/cross' then
  path=name:gsub('^icons/', '../../ui/battle-reconstruction/ui_')
 end
 s:saveCopyAs(d..path..'.png')
 s:close()
 all[name]=img:clone()
end
local function master(name)
 local s=sprite(img)
 s:saveAs(d..'source/'..name..'.aseprite');s:close()
end
local function paste(src,x,y)
 for p in src:pixels() do if p()~=0 then dot(x+p.x,y+p.y,p()) end end
end
local function diamond(x,y,r,c)
 for j=-r,r do local k=r-math.abs(j);rect(x-k,y+j,2*k+1,1,c) end
end
local function box(x,y,w,h,c)
 rect(x+2,y,w-4,h,c);rect(x,y+2,w,h-4,c);rect(x+1,y+1,w-2,h-2,c)
end
local units={'order','bishop','chud','druzhina','archers'}
local sizes={48,64,76,86,94}
for id=0,4 do
 make(id)
 if id>=3 then img:flip(FlipType.HORIZONTAL) end
 local full=img:clone()
 for _,h in ipairs(sizes) do
  local s=sprite(full)
  if h~=94 then s:resize(math.floor(116*h/94+.5),h) end
  -- Pad both states by 1 px, preserving their common anchor.
  local frame=Image(s.width,s.height,ColorMode.INDEXED)
  frame:drawImage(s.cels[1].image,s.cels[1].position)
  s:close()
  local function state(selected)
   new(frame.width+2,h+2)
   if selected then
    for p in frame:pixels() do
     if p()~=0 then
      local x,y=1+p.x,1+p.y
      dot(x-1,y,gold);dot(x+1,y,gold);dot(x,y-1,gold);dot(x,y+1,gold)
     end
    end
   end
   paste(frame,1,1)
  end
  local path='units/'..h..'/'..units[id+1]
  state(false);save(path)
  state(true);save(path..'_selected')
 end
end
new(600,200)
for i,name in ipairs(units) do
 for row,ending in ipairs({'','_selected'}) do
  paste(all['units/94/'..name..ending],(i-1)*120+1,(row-1)*100+2)
 end
end
master('units')
-- Shared frames with a flexible middle. Padding is 6 on all sides.
local styles={
 normal={shadow,bronze},hover={iron,gold},pressed={ink,orange},selected={green,gold},
 disabled={shadow,iron},correct={pine,jade},incorrect={wine,scarlet},focus={0,gold},
 action={green,gold},action_hover={jade,gold},action_pressed={pine,orange},
 order={blue,bronze},rus={wine,bronze},toolbar={ink,bronze},complete={pine,bronze},
 novgorod={wine,bronze},novgorod_active={wine,gold},livonia={pine,bronze},livonia_active={green,gold}
}
for name,pair in pairs(styles) do
 new(32,24)
 if name~='focus' then box(1,2,31,22,ink) end
 box(0,0,31,22,ink);box(1,1,29,20,pair[2]);box(2,2,27,18,pair[1])
 if name:find('active') then rect(4,2,23,1,wood);rect(4,19,23,1,wood) end
 if name=='pressed' or name=='action_pressed' then rect(3,2,25,2,ink) end
 if name=='focus' then rect(2,2,27,18,0) end
 save('ui/'..name)
end
new(32,24);rect(0,0,32,24,ink);rect(0,1,32,2,bronze);save('ui/dialog')
new(8,20);rect(3,0,1,20,bronze);save('ui/divider')
new(175,15);rect(2,7,171,1,pine);diamond(2,7,1,pine);diamond(172,7,1,pine);save('ui/progress_rule')
for i,name in ipairs({'pending','active','done'}) do
 new(19,19)
 local r=i==2 and 7 or 5
 diamond(9,9,r+2,light);diamond(9,9,r,pine);diamond(9,9,r-2,({light,gold,green})[i])
 if i==2 then diamond(9,9,2,wine) end
 save('ui/step_'..name)
end
new(9,9);diamond(4,4,3,pine);diamond(4,4,1,paper);save('ui/title_diamond')
new(15,9);for i=0,6 do rect(i,1+i,13-2*i,1,gold) end;save('ui/tab_pointer')
-- Formations and navigation.
for i,name in ipairs({'line','wedge','column'}) do
 local pts=({{{0,-10},{0,-5},{0,0},{0,5},{0,10}},{{-7,-10},{0,-5},{7,0},{0,5},{-7,10}},{{-10,0},{-5,0},{0,0},{5,0},{10,0}}})[i]
 for j,tint in ipairs({light,gold}) do
  new(26,26)
  for _,p in ipairs(pts) do rect(p[1]+11,p[2]+11,3,3,tint) end
  save('icons/formation_'..name..(j==1 and '' or '_selected'))
 end
end
for n,dir in ipairs({-1,1}) do
 new(16,16);for j=-5,5 do rect(7+(2-math.abs(j))*dir,j+7,3,2,paper) end
 save(n==1 and 'icons/previous' or 'icons/next')
end
new(10,12);for j=-4,4 do rect(6-math.abs(j),5+j,2,2,wine) end;save('icons/sequence')
new(16,16);line(2,7,6,11,jade,3);line(6,11,13,3,jade,3);save('icons/check')
new(16,16);line(2,2,12,12,scarlet,3);line(2,12,12,2,scarlet,3);save('icons/cross')
new(16,16);for i=0,1 do for j=0,2 do rect(4+5*i,2+5*j,3,3,bronze) end end;save('icons/grip')
new(16,16);line(3,11,12,2,ink,4);line(4,11,12,3,orange,2);line(5,11,12,4,gold);rect(2,13,3,2,ink);rect(1,15,12,1,red);save('icons/pencil')
new(16,16);poly({1,10,9,1,15,7,8,15,5,15},ink);poly({3,10,9,3,13,7,7,14},skin);line(7,6,10,9,clay,2);rect(8,14,7,1,iron);save('icons/eraser')
for i,tint in ipairs({green,jade,red}) do
 new(96,32)
 for a=0,359 do if a%20<12 then
  local f=math.rad(a);rect(math.floor(47.5+46*math.cos(f)),math.floor(15.5+13*math.sin(f)),2,2,tint)
 end end
 if i==3 then line(43,11,51,19,tint,2);line(43,19,51,11,tint,2)
 else rect(41,15,14,2,tint);rect(47,9,2,14,tint) end
 save('markers/drop_'..({'empty','valid','invalid'})[i])
end
new(96,22);oval(48,11,46,9,ink);save('markers/shadow')
new(52,16);rect(2,7,46,2,blue);line(41,2,48,7,blue,2);line(41,12,48,7,blue,2);save('markers/attack')
new(16,25);for j=0,2 do rect(7,2+j*6,2,4,green) end;line(2,14,7,21,green,2);line(12,14,7,21,green,2);save('markers/place')
new(52,16);for j=0,5 do rect(2+j*7,7,4,2,red) end;line(41,2,48,7,red,2);line(41,12,48,7,red,2);save('markers/retreat')
for i=1,2 do
 new(164,76)
 for a=0,180 do
  local t=a/180
  local x=158*(1-t)^2+14*t*(1-t)+2*t*t
  local y=25*(1-t)^2-44*t*(1-t)+69*t*t
  if i==2 then y=73-y end
  rect(math.floor(x+.5),math.floor(y+.5),2,2,red)
 end
 local by=i==1 and 69 or 4;local sy=i==1 and -1 or 1
 line(2,by,0,by+7*sy,red,2);line(2,by,8,by+6*sy,red,2)
 save(i==1 and 'markers/encircle_top' or 'markers/encircle_bottom')
end
-- Reader components. The caller supplies the initials as labels.
for i,src in ipairs({'novgorod','livonia'}) do
 local main=i==1 and red or green
 local shade=i==1 and wine or pine
 local glow=i==1 and scarlet or jade
 local shine=i==1 and 63 or light
 new(30,37)
 box(0,0,29,34,ink);box(1,3,27,30,shade)
 rect(3,26,24,5,bronze);rect(4,26,23,2,paper);rect(5,29,22,1,paper)
 box(1,0,27,27,ink);box(2,1,25,24,main)
 rect(3,2,2,22,glow);rect(5,1,1,24,shade)
 rect(7,2,19,21,shade);rect(8,3,17,19,main);rect(8,3,17,1,glow)
 for _,x in ipairs({3,22}) do for _,y in ipairs({3,20}) do rect(x,y,4,2,gold);rect(x,y,2,1,paper) end end
 for k=0,5 do
  local h=math.floor(math.abs(k-2.5))
  rect(16+k,26,1,8+h,ink);rect(16+k,26,1,7+h,k==1 and glow or main)
 end
 save('reader/'..src..'_cover')
 new(24,30)
 for dx=-10,10 do
   local len=22+math.floor(math.abs(dx)*.55)
   rect(12+dx,2,1,len+1,ink);rect(11+dx,1,1,len,ink)
   if math.abs(dx)<=9 then
    rect(11+dx,2,1,len-2,main)
    if dx==-9 or dx==8 then rect(11+dx,2,1,len-2,glow) end
    if dx==9 or dx==-8 then rect(11+dx,2,1,len-2,shade) end
    dot(11+dx,len-2,glow)
   end
 end
 rect(0,0,23,5,ink);rect(1,1,21,3,shade);rect(2,1,19,1,shine);rect(3,2,17,1,glow)
 rect(3,2,2,2,gold);rect(19,2,2,2,gold)
 save('reader/'..src..'_bookmark')
 new(185,9);rect(2,4,181,1,shade);rect(85,4,15,1,0)
 for _,x in ipairs({2,85,99,182}) do diamond(x,4,1,shade) end
 diamond(92,4,4,shade);diamond(92,4,2,gold);save('reader/'..src..'_rule')
end
new(10,12);rect(2,0,2,11,ink);rect(0,3,7,2,ink);rect(4,6,3,1,ink);rect(7,7,2,3,ink);rect(4,9,3,2,ink);save('reader/glyph_yat')
new(32,3);rect(0,1,31,1,red);rect(25,0,7,1,red);rect(1,2,4,1,red);save('reader/underline')
new(24,16);box(0,1,24,14,gold);save('reader/highlight')
new(24,25);rect(0,0,24,25,ink);save('reader/veil')
local src=app.open(d..'source/chronicle.aseprite')
assert(src.width==640 and src.height==360)
local full=Image(640,360,ColorMode.RGB);full:drawSprite(src,1);src:close()
local lookup={}
for n=1,64 do local c=palette:getColor(n);lookup[app.pixelColor.rgba(c.red,c.green,c.blue,255)]=n end
new(640,360)
for p in full:pixels() do dot(p.x,p.y,assert(lookup[p()])) end
local paperArt=img
-- One uninterrupted spread for the overlay, without the desktop.
new(532,258)
for y=0,242 do
 for x=0,531 do
  local sy=y+2+(y>=118 and 97 or 0)
  local left=math.max(0,5-y,y-237)
  if x>=left and x<532-left then dot(x,y,paperArt:getPixel(54+x,sy)) end
 end
end
for j=0,14 do for i=-8,8 do
 if j<10+math.abs(i)*0.63 then dot(266+i,243+j,paperArt:getPixel(320+i,342+j)) end
end end
save('reader/open_book');master('open_book')
-- Compact emblem for the K4 card, no lettering.
new(79,61)
local function flag(x,y,sgn,bg,trim)
 rect(x-1,y,3,47,ink);rect(x,y,1,45,orange);diamond(x,y,3,ink);diamond(x,y,2,gold)
 for u=1,27 do
  local dy=math.floor(math.sin(u*.21)*2+.5)
  for v=0,19 do
    if u<27-math.floor(9-math.abs(v-9)) then
      local color=bg
      if v==0 or v==19 or u==26-math.floor(9-math.abs(v-9)) then color=ink
      elseif u<4 or v==18 or v==1 or (u>=12 and u<15) then color=trim end
      dot(x+sgn*u,y+5+dy+v,color)
    end
  end
 end
 if sgn==1 then rect(x+10,y+9,4,14,ink);rect(x+5,y+13,14,4,ink)
 else star(x-10,y+16,gold) end
end
flag(6,7,1,light,steel);flag(72,7,-1,red,wine)
for _,n in ipairs({1,3,0}) do
 local u=all['units/48/'..units[n+1]]:clone()
 u:resize(29,24);paste(u,n==1 and 6 or n==3 and 44 or 25,n==0 and 34 or 29)
end
save('icons/epiphany_k4')
local ref=app.open(d..'backgrounds/bg_lake.png')
assert(ref.width==640 and ref.height==360)
ref:saveCopyAs(d..'source/board.aseprite');ref:close()
-- Editable UI sheet, one slice per component.
local keys={}
for key in pairs(all) do if not key:match('^units/') and key~='reader/open_book' then table.insert(keys,key) end end
table.sort(keys)
new(640,420)
local x,y,high=8,8,0
local bounds={}
for _,key in ipairs(keys) do
 local im=all[key]
 if x+im.width>632 then y=y+high+10;x=8;high=0 end
 assert(y+im.height<=420)
 paste(im,x,y);bounds[key]=Rectangle(x,y,im.width,im.height)
 high=math.max(high,im.height);x=x+im.width+10
end
local sheet=sprite(img)
for _,key in ipairs(keys) do local slice=sheet:newSlice(bounds[key]);slice.name=key:gsub('/','_') end
sheet:saveAs(d..'source/controls.aseprite');sheet:close()
print('Generated book, map, tokens and '..#keys..' UI slices.')
