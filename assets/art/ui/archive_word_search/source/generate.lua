-- Aseprite batch export of the archive word-search artwork and static mockups.
local root=assert(app.params.root, 'Pass the project root')
local out=root..'/assets/art/ui/archive_word_search/'
local original=Palette{fromFile=root..'/assets/palette/resurrect-64.gpl'}
local palette=Palette(#original+1)
palette:setColor(0,Color{r=46,g=34,b=47,a=0})
local lookup={}
for i=0,#original-1 do
  local c=original:getColor(i)
  palette:setColor(i+1,c)
  lookup[string.format('%02x%02x%02x',c.red,c.green,c.blue)]=i+1
end
local function c(hex) return (assert(lookup[hex],hex)) end
local ink,red,russet,light,paper=c('2e222f'),c('6e2727'),c('9e4539'),c('ab947a'),c('fdcbb0')
local teal,green,gold,ochre=c('165a4c'),c('374e4a'),c('fbb954'),c('cd683d')
local assets,groups={},{}
local function image(w,h) return Image(w,h,ColorMode.INDEXED) end
local function pixel(im,x,y,v)
  assert(x>=0 and y>=0 and x<im.width and y<im.height,'Pixel outside canvas')
  im:drawPixel(x,y,v)
end
local function rect(im,x,y,w,h,v)
  assert(w>=0 and h>=0 and x>=0 and y>=0 and x+w<=im.width and y+h<=im.height,'Rectangle outside canvas')
  for yy=y,y+h-1 do for xx=x,x+w-1 do im:drawPixel(xx,yy,v) end end
end
local function border(im,x,y,w,h,v)
  rect(im,x,y,w,1,v);rect(im,x,y+h-1,w,1,v)
  rect(im,x,y,1,h,v);rect(im,x+w-1,y,1,h,v)
end
local function paste(dst,src,x,y)
  assert(x>=0 and y>=0 and x+src.width<=dst.width and y+src.height<=dst.height,'Paste outside canvas')
  for yy=0,src.height-1 do for xx=0,src.width-1 do
    local p=src:getPixel(xx,yy)
    if p~=0 then dst:drawPixel(x+xx,y+yy,p) end
  end end
end
local function sprite(im)
  local s=Sprite(im.width,im.height,ColorMode.INDEXED)
  s:setPalette(palette);s.transparentColor=0;s.cels[1].image=im
  return s
end
local function save(name,im,group,state,slice)
  local s=sprite(im);s:saveAs(out..name..'.png');s:close()
  local item={name=name,image=im,group=group,state=state or 'default',slice=slice}
  table.insert(assets,item)
  groups[group]=groups[group] or {};table.insert(groups[group],item)
  return im
end

local function diamond(im,x,y,r,v)
  for j=-r,r do
    local a=r-math.abs(j)
    rect(im,x-a,y+j,2*a+1,1,v)
  end
end

-- Map the opaque book to the shared UI palette (index 0 is reserved for transparency).
local source=app.open(out..'source/chronicle.aseprite')
assert(source.width==640 and source.height==360)
local rgb=Image(640,360,ColorMode.RGB)
rgb:drawSprite(source,1)
source:close()
local book=image(640,360)
local allowed={}
for i=1,#palette-1 do
  local p=palette:getColor(i)
  allowed[app.pixelColor.rgba(p.red,p.green,p.blue,255)]=i
end
for it in rgb:pixels() do
  book:drawPixel(it.x,it.y,assert(allowed[it()],'Check chronicle palette'))
end
save('../../backgrounds/bg_archive_chronicle',book,'background')

local ornament=image(185,9)
rect(ornament,1,4,183,1,ochre)
rect(ornament,81,4,23,1,paper)
for _,x in ipairs({84,100}) do diamond(ornament,x,4,1,ochre) end
diamond(ornament,92,4,4,red)
diamond(ornament,92,4,2,gold)
for _,x in ipairs({1,183}) do diamond(ornament,x,4,1,russet) end
save('panels/ui_archive_ornament',ornament,'ornament')

-- The last column and row of rules belong to the frame. Every cell supplies top and left.
local frame=image(203,203)
border(frame,3,3,197,197,russet)
rect(frame,197,5,1,193,light)
rect(frame,5,197,193,1,light)
for _,x in ipairs({3,199}) do for _,y in ipairs({3,199}) do
  diamond(frame,x,y,3,red)
  diamond(frame,x,y,1,gold)
end end
save('panels/ui_archive_grid_frame',frame,'frame')

local function band(w,h,selected)
  local im=image(w,h)
  local body,edge,highlight=green,teal,c('547e64')
  if selected then body,edge,highlight=gold,ochre,c('fbff86') end
  rect(im,2,0,w-4,h,edge)
  rect(im,0,2,w,h-4,edge)
  rect(im,1,1,w-2,h-2,body)
  rect(im,3,1,w-6,1,highlight)
  return im
end
local cells={}
for _,state in ipairs({'normal','hover','selected','found'}) do
  local im=image(32,32)
  rect(im,0,0,32,32,paper)
  rect(im,0,0,32,1,light)
  rect(im,0,0,1,32,light)
  if state=='hover' then
    border(im,2,2,29,29,ochre)
    border(im,3,3,27,27,gold)
  elseif state~='normal' then
    local patch=band(27,27,state=='selected')
    save('panels/ui_archive_band_'..state,patch,'bands',state,4)
    paste(im,patch,3,3)
  end
  cells[state]=save('cells/ui_archive_cell_'..state,im,'cells',state)
end

local marks,segments={},{}
for _,state in ipairs({'empty','found','missing'}) do
  local im=image(16,16)
  local color=state=='empty' and c('966c6c') or state=='found' and teal or russet
  border(im,2,2,12,12,color)
  if state=='found' then
    rect(im,7,2,7,5,0)
    for i=0,3 do rect(im,3+i,7+i,2,2,teal) end
    for i=0,7 do rect(im,7+i,10-i,2,2,teal) end
  elseif state=='missing' then
    for i=0,5 do
      rect(im,4+i,4+i,2,2,russet)
      rect(im,9-i,4+i,2,2,russet)
    end
  end
  marks[state]=save('icons/icon_archive_'..state,im,'marks',state)
  local segment=image(12,6)
  if state=='empty' then border(segment,0,0,12,6,light)
  else rect(segment,0,0,12,6,color) end
  segments[state]=save('progress/ui_archive_progress_'..state,segment,'progress',state)
end

local mouse=image(16,16)
rect(mouse,4,0,7,15,red)
rect(mouse,2,2,11,11,red)
rect(mouse,4,2,7,11,0)
rect(mouse,3,1,4,6,russet)
rect(mouse,7,0,1,8,red)
rect(mouse,2,7,11,1,red)
save('icons/icon_archive_mouse',mouse,'mouse')
local cursor=image(16,16)
local rows={'x','xx','xox','xoox','xooox','xoooox','xooooox','xoooooox',
  'xooooooox','xoooooxxxx','xooxoox','xox xoox','xx  xoox','x    xoox','     xoox','     xxxx'}
for y,row in ipairs(rows) do
  for x=1,#row do
    local ch=row:sub(x,x)
    if ch~=' ' then pixel(cursor,x-1,y-1,ch=='x' and ink or c('ffffff')) end
  end
end
save('icons/icon_archive_cursor',cursor,'cursor')
local rules={}
for _,state in ipairs({'divider','found','missing'}) do
  local im=image(161,1)
  rect(im,0,0,161,1,({divider=light,found=teal,missing=russet})[state])
  rules[state]=save('panels/ui_archive_line_'..state,im,'lines',state)
end

-- Editable source documents, with a frame tag for every state.
for name,items in pairs(groups) do
  if name~="background" then
    local s=sprite(items[1].image)
    s.layers[1].name='Artwork only; labels belong in Godot'
    for i,item in ipairs(items) do
      assert(item.image.width==s.width and item.image.height==s.height,'Group dimensions differ: '..name)
      if i>1 then s:newFrame() end
      s.cels[i].image=item.image
      local tag=s:newTag(i,i);tag.name=item.state;s.frames[i].duration=0.2
    end
    s:saveAs(out..'source/'..name..'.aseprite');s:close()
  end
end

-- Export mapping for the editor; all paths are relative to this pack.
local entriesJson={}
for _,item in ipairs(assets) do
  local slice=item.slice and ',"nine_slice":['..item.slice..','..item.slice..','..item.slice..','..item.slice..']' or ''
  table.insert(entriesJson,string.format('{"file":"%s.png","width":%d,"height":%d,"group":"%s","state":"%s"%s}',
    item.name,item.image.width,item.image.height,item.group,item.state,slice))
end
local manifest=assert(io.open(out..'manifest.json','w'))
manifest:write('{"base_viewport":[640,360],"palette":"Resurrect 64","text_in_textures":false,"assets":[\n'..table.concat(entriesJson,',\n')..'\n]}\n')
manifest:close()


-- Use pre-rendered MrPixel text only in the documentation. No game code or random layout.
local function preview(name,im)
  local s=sprite(im)
  local path=out..'preview/word_search_'..name
  s:saveAs(path..'.png')
  app.command.SpriteSize{ui=false,width=im.width*2,height=im.height*2,method='nearest-neighbor'}
  s:saveAs(path..'_2x.png')
  s:close()
end

local text=app.open(out..'source/preview_text.aseprite')
local strikes={85,85,59,57,45,59,101}
for k,state in ipairs({'initial','layout','result'}) do
  local im=book:clone()
  paste(im,ornament,106,55)
  paste(im,ornament,351,55)
  paste(im,frame,97,67)
  for y=0,5 do for x=0,5 do paste(im,cells.normal,102+32*x,72+32*y) end end
  if k>=2 then
    paste(im,band(123,27),105,107)
    paste(im,band(27,123),265,107)
  end
  if k==2 then paste(im,band(91,27,true),105,171) end
  if k==3 then
    paste(im,band(187,27),105,235)
    paste(im,band(27,187),233,75)
    paste(im,band(123,27),105,171)
    paste(im,band(91,27),137,75)
  end
  paste(im,mouse,110,282)
  local caption=image(640,360)
  caption:drawSprite(text,k)
  paste(im,caption,0,0)
  for n=1,7 do
    local done=(k==2 and (n==3 or n==6)) or (k==3 and n<=6)
    local missing=(k==3 and n==7)
    local mark=done and 'found' or missing and 'missing' or 'empty'
    local y=84+(n-1)*27
    if n<7 then paste(im,rules.divider,363,y+14) end
    paste(im,marks[mark],365,y-8)
    if mark~='empty' then
      paste(im,Image(rules[mark],Rectangle(0,0,strikes[n],1)),393,y)
    end
    local filled=(k==2 and n<=2) or (k==3 and n<=6)
    paste(im,segments[filled and 'found' or missing and 'missing' or 'empty'],391+(n-1)*15,266)
  end
  if k==2 then paste(im,cursor,190,188) end
  preview(state,im)
end
text:close()

local sheet=image(640,360)
rect(sheet,0,0,640,360,ink)
local label=dofile(root..'/assets/art/ui/notebook/source/preview_font.lua')
label(sheet,'АРХИВ / ПОИСК СЛОВ В ЛЕТОПИСИ',20,16,paper)
local function panel(x,y,w,h,caption)
  rect(sheet,x,y,w,h,paper)
  label(sheet,caption,x+10,y+9,red)
end
panel(20,40,222,235,'РАМКА / 203 Х 203')
paste(sheet,frame,30,64)
panel(254,40,185,85,'КЛЕТКИ / 32 Х 32')
for i,name in ipairs({'normal','hover','selected','found'}) do
  paste(sheet,cells[name],266+42*(i-1),76)
end
panel(451,40,169,85,'ПОЛОСЫ / 9-SLICE')
paste(sheet,band(123,27,true),473,64)
paste(sheet,band(123,27),473,94)
panel(254,137,185,64,'ОТМЕТКИ И КУРСОР')
panel(451,137,169,64,'ПРОГРЕСС')
for i,state in ipairs({'empty','found','missing'}) do
  paste(sheet,marks[state],272+30*(i-1),169)
  paste(sheet,segments[state],494+34*(i-1),173)
end
paste(sheet,mouse,367,169)
paste(sheet,cursor,397,169)
panel(254,213,366,62,'ОРНАМЕНТ И ЛИНИИ')
paste(sheet,ornament,264,248)
for i,state in ipairs({'divider','found','missing'}) do
  paste(sheet,rules[state],453,236+10*i)
end
label(sheet,'ФОН / РАЗВОРОТ ЛЕТОПИСИ / 640 Х 360',20,297,paper)
label(sheet,'RESURRECT 64 / MRPIXEL / GODOT',20,324,gold)
preview('asset_sheet',sheet)

-- Reopen the files to verify exported dimensions and alpha, including empty frames.
for _,item in ipairs(assets) do
  local s=assert(app.open(out..item.name..'.png'))
  assert(s.width==item.image.width and s.height==item.image.height and s.colorMode==ColorMode.INDEXED,item.name)
  local im=Image(s.width,s.height,ColorMode.RGB)
  im:drawSprite(s,1)
  for it in im:pixels() do
    local expected=item.image:getPixel(it.x,it.y)
    assert((expected==0 and app.pixelColor.rgbaA(it())==0) or allowed[it()]==expected,item.name)
  end
  s:close()
end
print('Verified '..#assets..' indexed textures, exact pixels and alpha.')
