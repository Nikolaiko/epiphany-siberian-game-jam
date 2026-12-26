import fs from 'node:fs'
import {fileURLToPath} from 'node:url'
process.chdir(fileURLToPath(new URL('../',import.meta.url)))
const units=['archers','bishop','chud','druzhina','order']
const gameUI='../../ui/battle-reconstruction/'
const smallUnits=gameUI+'units/ui_'
const files=fs.readdirSync('.',{recursive:true}).filter(s=>s.endsWith('.png'))
files.push(gameUI+'ui_check.png',gameUI+'ui_cross.png')
for(const name of units) files.push(smallUnits+name+'.png',smallUnits+name+'_selected.png')
files.sort()
const catalog={canvas:[640,360],palette:'Resurrect 64',font:'res://assets/fonts/MrPixel.ttf',filter:'nearest',units,assets:[],previews:[]}
for(const file of files) {
  const b=fs.readFileSync(file)
  const width=b.readUInt32BE(16),height=b.readUInt32BE(20)
  const [group,sub]=file.split('/')
  if(['backgrounds','preview'].includes(group) && (width!==640 || height!==360)) throw Error(file)
  if(group==='preview'){catalog.previews.push(file);continue}
  const a={file,width,height}
  if(group==='units' || file.startsWith(smallUnits)){
    const state=file.endsWith('_selected.png')?'selected':'normal'
    if(height!==(group==='units'?Number(sub):48)+2)throw Error(file)
    a.state=state
    a.anchor=[Math.floor(width/2),height-1]
    a.pair=state==='normal'?file.replace('.png','_selected.png'):file.replace('_selected.png','.png')
    if(!files.includes(a.pair))throw Error(file)
  }
  if(group==='ui' && width===32 && height===24){
    a.patch_margins=[6,6,6,6]
    a.style=file.replace('.png','.tres')
    fs.writeFileSync(a.style,`[gd_resource type="StyleBoxTexture" format=3]

[ext_resource type="Texture2D" path="${sub}" id="1_frame"]

[resource]
texture = ExtResource("1_frame")
texture_margin_left = 6.0
texture_margin_top = 6.0
texture_margin_right = 6.0
texture_margin_bottom = 6.0
`)
  }
  if(file==='reader/open_book.png'){
    a.position=[54,63]
    a.text_rects=[[98,126,207,144],[345,126,207,144]]
    a.line_step=16
  }
  catalog.assets.push(a)
}
fs.writeFileSync('manifest.json',JSON.stringify(catalog,null,2)+'\n')
fs.writeFileSync('source/images.txt',files.join('\n')+'\n')
console.log('Assets',catalog.assets.length,'styles',catalog.assets.filter(a=>a.style).length,'previews',catalog.previews.length)
