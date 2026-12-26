extends SceneTree

const SCREENS=["01_positions","02_formation","03_battle","04_scale","05_novgorod","06_livonia","07_assets"]
class Board extends Node2D:
	const INK=Color("#2e222f")
	const BACK=Color("#3e3546")
	const GOLD=Color("#fbb954")
	const BEIGE=Color("#fdcbb0")
	const SILVER=Color("#c7dcd0")
	const BRASS=Color("#ab947a")
	const BROWN=Color("#6e2727")
	const RED=Color("#9e4539")
	const GREEN=Color("#165a4c")
	const PINE=Color("#374e4a")
	const BLUE=Color("#323353")
	const WHITE=Color("#ffffff")
	const TEAMS=["order","bishop","chud","druzhina","archers"]
	var font=load("res://assets/fonts/MrPixel.ttf")
	var dir:String
	var screen=0
	var art={}
	func tex(key):
		if not art.has(key):
			var image=Image.load_from_file(dir+"/"+key+".png")
			assert(image!=null and not image.is_empty(),key)
			art[key]=ImageTexture.create_from_image(image)
		return art[key]
	func put(key,x,y,alpha=1.0):
		draw_texture(tex(key),Vector2(x,y),Color(1,1,1,alpha))
	func mouse(x,y):
		put("icons/icon_archive_cursor",x,y)
	func rect(x,y,w,h,c):
		draw_rect(Rect2(x,y,w,h),c)
	func label(s,x,cy,sz,col,center=true):
		var length=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
		draw_string(font,Vector2(roundf(x-length*0.5) if center else x,roundf(cy+0.36*sz)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
		return length
	func frame(key,x,y,w,h):
		var box=StyleBoxTexture.new()
		box.texture=tex("ui/"+key)
		box.set_texture_margin_all(6)
		box.draw(get_canvas_item(),Rect2(x,y,w,h))
	func item(key,x,y,w,h,title,size=12):
		frame(key,x-w/2,y,w,h)
		if not title.is_empty():
			var n=label(title,x,y+h/2-1,size,BEIGE)
			if n>w-8: print("Wide: ",title," ",n,"/",w)
	func unit(id,x,y,h,selected=false):
		var path="../../ui/battle-reconstruction/units/ui_"+TEAMS[id] if h==48 else "units/%d/%s"%[h,TEAMS[id]]
		if selected: path+="_selected"
		put(path,x-tex(path).get_width()/2,y-h-1)
	func header(title,step):
		put("backgrounds/bg_lake",0,0)
		var heading=label(title,320,29,17,PINE)
		for s in [-1,1]:
			put("ui/title_diamond",roundi(320+s*(heading/2+13))-4,25)
		put("ui/progress_rule",233,43)
		for i in 4:
			put("ui/step_"+("active" if step==i else "done" if i<step else "pending"),260+34*i,41)
	func footer(is_student,line1,line2):
		frame("dialog",0,283,640,77)
		put("portraits/portrait_"+("student_surprised" if is_student else "lidia_smirk"),11,292)
		label("Студент" if is_student else "Лидия Марковна",87,301,13,BEIGE,false)
		for j in 2:
			var n=label([line1,line2][j],87,322+j*17,12,SILVER,false)
			if n>383: print("Long phrase ",n)
		item("action",554,310,136,30,"Продолжить" if is_student else "Проверить")
	func positions():
		header("Стрелки и дружина",0)
		unit(0,160,197,86)
		item("order",160,205,126,24,"Рыцари ордена")
		unit(3,478,197,86)
		item("rus",478,205,114,24,"Дружина")
		put("markers/attack",220,162)
		label("Атака",244,155,11,BLUE)
		put("markers/drop_empty",285,174)
		put("markers/place",327,145)
		unit(4,335,143,76,true)
		item("selected",334,217,106,24,"Стрелки")
		mouse(357,130)
		footer(false,"Кто первым встретил натиск рыцарей?","Расставь стрелков и дружину.")
	func formation():
		header("Строй противника",1)
		unit(1,173,136,64)
		unit(2,173,206,64)
		unit(0,251,173,64,true)
		put("markers/attack",292,138)
		unit(4,390,173,64)
		unit(3,472,173,64)
		for i in 3:
			var x=320+(i-1)*153
			item("selected" if i==1 else "normal",x,227,144,42,"")
			put("icons/formation_"+["line","wedge_selected","column"][i],x-64,233)
			put("ui/divider",x-35,236)
			label(["Шеренга","Клин","Колонна"][i],x+18,247,13,BEIGE)
		mouse(364,252)
		footer(false,"Каким строем наступали немцы и чудь?","Поищи подсказку в источниках.")
	func army(arrows):
		if arrows:
			put("markers/encircle_top",217,56)
			put("markers/encircle_bottom",217,157)
		unit(3,389,110,48)
		unit(4,450,140,48)
		unit(3,186,160,48)
		unit(3,450,192,48)
		unit(3,389,217,48)
		unit(1,276,138,48)
		unit(0,342,164,48)
		unit(2,276,188,48)
	func timeline():
		header("Ход сражения",2)
		army(true)
		var names=["Атака","Бой со стрелками","Прорыв","Окружение","Погоня"]
		var widths=[77,151,87,111,84]
		var x=45
		for i in 5:
			var w=widths[i]
			item("selected" if i==3 else "complete" if i<3 else "normal",x+w/2,234,w,34,names[i],11)
			x+=w
			if i<4: put("icons/sequence",x,245)
			x+=10
		mouse(472,254)
		footer(false,"Хронист пишет, что войско ордена окружили.","Расставь события по порядку.")
	func totals():
		header("Масштаб битвы",3)
		army(false)
		item("order",84,106,134,60,"")
		label("Орден и союзники",84,121,11,BEIGE)
		label("3 000",84,145,19,WHITE)
		item("rus",557,106,142,60,"")
		label("Войско Александра",557,121,11,BEIGE)
		label("5 000",557,145,19,WHITE)
		item("toolbar",320,227,510,45,"")
		label("Воинов на фишку",143,248,12,BEIGE)
		for i in 3: item("selected" if i==2 else "normal",250+66*i,235,61,28,["10","100","1 000"][i])
		put("ui/divider",422,238)
		label("Всего",461,248,12,BEIGE)
		label("8 000",529,248,17,GOLD)
		mouse(398,252)
		footer(true,"Было восемьсот, а теперь восемь тысяч.","Я ведь даже фишки не двигал!")
	func tabs(active):
		for i in 2:
			var x=12 if i==0 else 461
			var key=["novgorod","livonia"][i]
			frame(key+("_active" if i==active else ""),x,12,168,47)
			put("reader/"+key+"_cover",x+8,17)
			label(["Н","Л"][i],x+24,30,12,BEIGE)
			label(["Новгородская","Ливонская"][i],x+98,27,12,BEIGE)
			label(["летопись","хроника"][i],x+98,42,12,BEIGE)
			if i==active: put("ui/tab_pointer",x+77,55)
	func read_book(i):
		formation()
		draw_texture_rect(tex("reader/veil"),Rect2(0,0,640,360),false,Color(1,1,1,0.64))
		rect(0,285,640,75,INK)
		put("reader/open_book",54,63)
		var key=["novgorod","livonia"][i]
		var accent=[BROWN,GREEN][i]
		put("reader/"+key+"_bookmark",274,70)
		label("Н" if i==0 else "Л",285,84,12,BEIGE)
		label(["На Узмени","Перед боем"][i],180,99,15,accent)
		label(["На льду","Первый удар"][i],442,99,15,accent)
		for x in [104,346]: put("reader/"+key+"_rule",x,110)
		# Modern retelling for the layout only. No words are drawn on the texture.
		var left=[["Князь отступил на озеро.","Немцы и чудь пошли за","ним. Увидев это, князь","Александр и новгородцы","поставили войско на","Чудском озере, на Узмени,","у Вороньего камня."],["Епископ велел своим","людям спешить на помощь","братьям ордена. Вскоре","они присоединились к","ним. Дерптцев пришло","мало, да и у братьев","войско было невелико."]][i]
		var right=[["Немцы и чудь напали на","русское войско и","прорвались сквозь его","ряды «свиньёй».","Началась жестокая битва.","Немцы пали, а чудь","обратилась в бегство."],["Вместе они решили","атаковать русских.","У русских было много","стрелков. Они приняли","первый удар перед","дружиной князя. Отряд","братьев пробился","сквозь ряды стрелков."]][i]
		for page in 2:
			var lines=left if page==0 else right
			var x=98 if page==0 else 345
			for j in lines.size():
				var length=label(lines[j],x,134+j*16,12,INK,false)
				if length>210: print("Book too wide ",length,lines[j])
		draw_texture_rect(tex("reader/underline"),Rect2(387 if i==0 else 345,189 if i==0 else 221,74 if i==0 else 115,3),false)
		label("3",194,275,11,accent)
		label("4",443,275,11,accent)
		tabs(i)
		for j in 2:
			frame("normal",212+184*j,321,32,31)
			put("icons/"+["previous","next"][j],220+184*j,328)
		item("action",320,321,136,31,"К карте")
		if i==0:
			item("normal",58,321,96,31,"Оригинал",11)
			item("selected",153,321,94,31,"Перевод",11)
		else: label("Перевод",101,336,12,SILVER)
		label("2 из 3",473,336,11,BEIGE)
		for j in 2:
			frame("selected" if j==0 else "normal",530+43*j,321,37,31)
			put("icons/"+["pencil","eraser"][j],540+43*j,327)
		mouse(420,341)
	func sheet():
		rect(0,0,640,360,INK)
		label("ЛЕДОВОЕ ПОБОИЩЕ",20,21,17,BEIGE,false)
		label("К4   /   Масштаб битвы",505,21,13,GOLD)
		rect(20,39,600,1,BRASS)
		for i in 5:
			var x=80+120*i
			unit(i,x,145,94,i==0)
			label(["Орден","Дерпт","Чудь","Дружина","Стрелки"][i],x,159,12,SILVER)
		rect(20,176,600,1,BACK)
		rect(21,239,359,38,SILVER)
		rect(400,248,138,29,SILVER)
		for i in 3:
			var x=79+123*i
			frame("selected" if i==1 else "normal",x-57,193,114,39)
			put("icons/formation_"+["line","wedge_selected","column"][i],x-52,199)
			label(["Шеренга","Клин","Колонна"][i],x+13,211,11,BEIGE)
			put("markers/drop_"+["empty","valid","invalid"][i],x-48,242)
			item(["disabled","action","incorrect"][i],x,295,114,32,["Далее","Проверить","Ещё раз"][i],11)
		rect(387,191,1,145,BACK)
		put("reader/novgorod_cover",405,195)
		put("reader/livonia_cover",454,195)
		put("reader/novgorod_bookmark",503,196)
		put("reader/livonia_bookmark",544,196)
		for px in [420,514]: label("Н",px,209,12,BEIGE)
		for px in [469,555]: label("Л",px,209,12,BEIGE)
		put("icons/pencil",594,202)
		put("markers/attack",410,254)
		put("markers/retreat",480,254)
		put("icons/epiphany_k4",541,249)
		for i in 4: put("ui/step_"+["done","done","active","pending"][i],406+i*33,295)
	func _draw():
		match screen:
			0: positions()
			1: formation()
			2: timeline()
			3: totals()
			4,5: read_book(screen-4)
			6: sheet()
		if screen<4: tabs(-1)

func _initialize():
	render.call_deferred()
func render():
	var board=Board.new()
	board.dir=ProjectSettings.globalize_path(get_script().resource_path.get_base_dir().get_base_dir())
	board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(board)
	for i in SCREENS.size():
		board.screen=i
		board.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		assert(img.get_size()==Vector2i(640,360))
		var path=board.dir+"/preview/"+SCREENS[i]+".png"
		var err=img.save_png(path)
		assert(err==OK)
		print("Saved ",path)
	quit()
