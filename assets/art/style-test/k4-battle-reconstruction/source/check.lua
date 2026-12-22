local d=app.params.dir..'/'
local colors=Palette{fromFile=d..'source/resurrect-64.gpl'}
local palette=Palette(65)
local paletteRGB={}
palette:setColor(0,Color{r=46,g=34,b=47,a=0})
for i=0,63 do
  local c=colors:getColor(i)
  palette:setColor(i+1,c)
  paletteRGB[i+1]={c.red,c.green,c.blue}
end
local pc=app.pixelColor
local cache={}
local function nearest(r,g,b)
  local key=(r//3)*65536+(g//3)*256+(b//3)
  if cache[key] then return cache[key] end
  local best=1
  local dist=1e8
  for i,t in ipairs(paletteRGB) do
    local x,y,z=t[1]-r,t[2]-g,t[3]-b
    local norm=3*x*x+4*y*y+2*z*z
    if norm<dist then best=i;dist=norm end
  end
  cache[key]=best
  return best
end
local paths={}
for path in io.lines(d.."source/images.txt") do table.insert(paths,path) end
assert(#paths>100)
table.sort(paths)
local count=0
for _,path in ipairs(paths) do
 local file=d..path
 local preview=path:match('^preview/')
 local ref=app.open(file)
 local w,h=ref.width,ref.height
 local original=Image(w,h,ColorMode.RGB)
 original:drawSprite(ref,1);ref:close()
 if path:match('^backgrounds/') or preview then assert(w==640 and h==360,path) end
 local clean=Image(w,h,ColorMode.INDEXED)
 local px=0
 local changed=0
 for p in original:pixels() do
   local c=p()
   local a=pc.rgbaA(c)
   if a>0 then
    local r,g,b=pc.rgbaR(c),pc.rgbaG(c),pc.rgbaB(c)
    local ix=nearest(r,g,b)
    local rgb=paletteRGB[ix]
    if a~=255 or r~=rgb[1] or g~=rgb[2] or b~=rgb[3] then changed=changed+1 end
    clean:drawPixel(p.x,p.y,ix)
    px=px+1
   end
 end
 assert(px>0,path)
 if preview then
   local s=Sprite(w,h,ColorMode.INDEXED)
   s:setPalette(palette);s.transparentColor=0;s.cels[1].image=clean
   s:saveCopyAs(file);s:close()
 else
   if changed>0 then print('Palette mismatch',path,changed) end
   assert(changed==0,path)
   count=count+1
 end
end
print('Checked '..count..' art assets and '..(#paths-count)..' previews.')
