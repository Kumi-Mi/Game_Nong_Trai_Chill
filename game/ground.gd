extends Node2D
## Nền tĩnh chỉ được vẽ lại khi có yêu cầu. Mỗi ô gốc là 16 px.
const Map := preload("res://garden.gd")
const Session := preload("res://farm_session.gd")
const TILES := preload("res://art/tiles.png")
const PROPS := preload("res://art/props.png")
const HERO := preload("res://art/farmer.png")
const CROPS := preload("res://art/plants.png")
const BASKET := preload("res://art/basket.png")
const WOOD := Color("613833")
const PINE := Color("203d34")
var _rng := RandomNumberGenerator.new()
@onready var board: Map = get_parent().board
@onready var session: Session = get_parent().session

func _draw() -> void:
	_rng.seed = 2026
	_terrain()
	_forest()
	_village()
	_garden()
	_waterfront()

func _tile(index: int, x: int, y: int) -> void:
	draw_texture_rect_region(TILES, Rect2(x,y,16,16), Rect2(index%8*16, floori(index/8.0)*16,16,16))

func _prop(index: int, x: int, y: int, w: int = 16, h: int = 16) -> void:
	draw_texture_rect_region(PROPS, Rect2(x,y,w,h), Rect2(index%10*16,floori(index/10.0)*16,w,h))

func _bar(x: int, y: int, w: int, h: int, color: Color) -> void:
	draw_rect(Rect2(x,y,w,h),color)

func _box(x: int, y: int, w: int, h: int, fill: Color, edge: Color = WOOD) -> void:
	_bar(x,y,w,h,edge)
	_bar(x+1,y+1,w-2,h-2,fill)

func _rand(n: int) -> int:
	return _rng.randi_range(0,n-1)

func _terrain() -> void:
	var paths: Dictionary[Vector2i, bool] = {}
	var runs := [Rect2i(8,8,5,1), Rect2i(12,8,1,8), Rect2i(7,13,6,1),
		Rect2i(10,13,1,5), Rect2i(12,11,19,1), Rect2i(30,11,1,3),
		Rect2i(19,7,1,9), Rect2i(27,11,1,7)]
	for run: Rect2i in runs:
		for i in run.size.x:
			for j in run.size.y:
				paths[run.position + Vector2i(i,j)] = true
	var dirs := [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
	for j in 23:
		for i in 40:
			var p := Vector2i(i,j)
			if i > 32 or j > 18:
				_bar(i*16,j*16,16,16,Color("56839f"))
			elif i == 32 or j == 18:
				_tile(27 if i == 32 and j < 18 else 25,i*16,j*16)
			elif paths.has(p):
				var mask := 0
				for k in 4:
					if paths.has(p+dirs[k]):
						mask |= 1 << k
				_tile(8+mask,i*16,j*16)
			else:
				_tile([0,0,0,1,1,3][_rand(6)],i*16,j*16)
	_bar(0,0,512,288,Color("e9ee9451"))
	_bar(512,0,128,288,Color("81e1e653"))
	_bar(0,288,640,72,Color("81e1e653"))
	for i in 370:
		var x := _rand(505)
		var y := _rand(285)
		if not paths.has(Vector2i(x>>4,y>>4)):
			_bar(x,y,2,1,Color("e9eb9970"))
			_bar(x+2,y-1,1,2,Color("abd475b8"))
	for i in 175:
		var x := _rand(640)
		var y := _rand(334)
		if x > 522 or y > 298:
			_bar(x,y,3+_rand(7),1,Color("beeee583"))
			_bar(x+3,y-1,2,1,Color("dafbff85"))

func _tree(x: int, bottom: int) -> void:
	_bar(x+5,bottom-7,26,5,Color("26374358"))
	_prop(2 if _rand(4) == 0 else 0,x,bottom-48,32,48)

func _forest() -> void:
	for row in 3:
		for i in 20:
			_tree(i*25-13+_rand(7),6+row*21+_rand(8))
	for row in 11:
		for i in 3:
			_tree(i*24-3+_rand(7),62+row*21+_rand(9))
	for y in [66,90,112]:
		for x in range(Map.WOODS.position.x*16,Map.WOODS.end.x*16,23):
			_tree(x-4+_rand(5),y-_rand(5))
	for i in 25:
		_prop(4,i*20,31+_rand(6))
	for i in 14:
		_prop(4,62+_rand(6),48+i*16)
	for p in [Vector2i(78,241),Vector2i(92,254),Vector2i(219,89),Vector2i(370,66),
			Vector2i(217,219),Vector2i(465,222),Vector2i(402,115),Vector2i(125,258),
			Vector2i(217,251),Vector2i(303,61),Vector2i(400,250),Vector2i(91,145),
			Vector2i(209,123),Vector2i(470,145),Vector2i(362,248),Vector2i(287,80)]:
		_prop(5,p.x,p.y)
	for i in 14:
		_prop(4,400+_rand(68),89+_rand(10))
	for x in range(230, 386, 17):
		_prop(4,x,36+_rand(8))
		if _rand(3) > 0:
			_prop(5,x+6,40+_rand(7))
	for x in [247,271,304,358,379]:
		_prop(5,x,88+_rand(5))
		_prop(5,x-4,258+_rand(6))
	for x in [79,93,113,140,215,233,385,454,476,492]:
		_prop(5,x,271+_rand(5))
	for p: Vector2i in [Vector2i(208,96),Vector2i(380,124),Vector2i(243,219),Vector2i(405,213),
			Vector2i(456,139),Vector2i(84,223),Vector2i(190,254),Vector2i(236,66)]:
		for i in 5:
			var x := p.x+_rand(13)
			var y := p.y+_rand(11)
			_bar(x,y,2,3,Color("597d43"))
			_bar(x-1,y-1,3,2,Color("ffe5a3") if i%2 else Color("fff9db"))

func _village() -> void:
	var origin := Map.COTTAGE.position*16
	_bar(origin.x+6,origin.y+52,114,31,Color("24303350"))
	for i in 7:
		var x := origin.x + i*16
		var part := 0 if i == 0 else (2 if i == 6 else 1)
		_tile([49,50,52][part],x,origin.y+48)
		_tile(53+part,x,origin.y+64)
		for j in 3:
			_tile(40+j*3+part,x,origin.y+j*16)
	_tile(35,97,40)
	_tile(36,128,96)
	_tile(37,128,112)
	for x in [96,160]:
		_tile(38,x,100)
		_box(x,114,16,5,Color("bd7549"))
		_prop(5,x,104)
	for x in [78,91,102,150,162]:
		_prop(4,x,119)
		_prop(5,x+4,122)
	_prop(8,79,113)
	_prop(28,162,108,16,32)
	# Quầy gỗ, mái vải, Dì Mận với khăn và áo đỏ.
	var sx := Map.STALL.position.x*16
	var sy := Map.STALL.position.y*16
	_bar(sx+3,sy+14,80,34,Color("17382952"))
	for x in [sx+3,sx+71]:
		_box(x,sy+7,6,39,Color("c28254"))
		_box(x,sy+15,6,9,Color("ffd073"))
	for x in [sx+4,sx+70]:
		_bar(x,sy+7,1,7,WOOD)
		_box(x-3,sy+10,7,9,Color("f2af4d"))
		_bar(x-1,sy+12,3,4,Color("ffe392"))
	for i in 9:
		var x := sx+9*i
		var shade := Color("cf5648") if i%2 == 0 else Color("ffe2ab")
		_bar(x,sy-4,9,11,shade.darkened(0.21))
		_bar(x,sy-3,9,8,shade)
		_bar(x+1,sy+7,7,2,shade.darkened(0.25))
	_bar(sx,sy-5,81,2,WOOD)
	draw_texture_rect_region(HERO,Rect2(sx+32,sy+11,16,24),Rect2(0,0,16,24))
	_box(sx+33,sy+12,14,5,Color("cf4a52"))
	_bar(sx+35,sy+14,10,1,Color("ffd681"))
	_bar(sx+32,sy+15,3,7,Color("a63344"))
	_bar(sx+35,sy+25,10,8,Color("692e37"))
	_bar(sx+36,sy+26,8,6,Color("ba4851"))
	_bar(sx+38,sy+26,1,6,Color("ffcc79"))
	_bar(sx+35,sy+30,3,2,Color("edb77e"))
	_bar(sx+42,sy+30,3,2,Color("edb77e"))
	for i in 5:
		_prop(7,sx+16*i,sy+32)
	_box(sx+1,sy+31,78,4,Color("f4bd79"))
	_crop(sx+12,sy+18,3,0)
	_crop(sx+54,sy+18,3,6)

func _crop(x: int, y: int, stage: int, row: int) -> void:
	draw_texture_rect_region(CROPS,Rect2(x,y,16,16),Rect2(stage*16,row*16,16,16))

func _garden() -> void:
	for strip: Rect2i in Map.FENCES:
		for i in strip.size.x:
			_tile(56,(strip.position.x+i)*16,strip.position.y*16)
		_tile(58,strip.end.x*16-8,strip.position.y*16)
	for origin: Vector2i in Map.BEDS:
		var corner := origin*16
		_bar(corner.x-2,corner.y,55,38,Color("2c3d3655"))
		_box(corner.x-3,corner.y-3,54,38,Color("cf9458"))
		_bar(corner.x-2,corner.y-2,52,1,Color("ffcf87"))
		for i in 3:
			for j in 2:
				var p := origin+Vector2i(i,j)
				var x := p.x*16
				var y := p.y*16
				var plot := board.plots[p]
				var surface := plot.surface(session.day, session.gate)
				var soil := Color("bd8150") if plot.tilled else Color("e0ad70")
				match surface:
					&"moist": soil = Color("704435") if plot.tilled else Color("895745")
					&"pending": soil = Color("9b795c")
					&"flooded": soil = Color("54afc2")
				_bar(x,y,16,16,Color("326e8b") if surface == &"flooded" else Color("73442f"))
				_bar(x+1,y+1,15,15,soil)
				for k in 9:
					var fleck := Color("f7d78c48") if k%2 else Color("56302866")
					_bar(x+2+_rand(12),y+2+_rand(13),2,1,Color("a0f9ff62") if surface == &"flooded" else fleck)
				if plot.tilled and plot.crop == &"" and surface != &"flooded":
					for row in [5,10]:
						_bar(x+3,y+row,10,2,Color("512e2966"))
				if surface == &"dry":
					var crack := x + 3 + (i*3 + j*2) % 7
					_bar(crack,y+9,1,3,Color("884431"))
					_bar(crack+1,y+11,3,1,Color("884431"))
					_bar(crack+3,y+12,1,3,Color("884431"))
					_bar(crack-1,y+12,2,1,Color("884431"))
				if plot.crop != &"":
					var stage := 3 if plot.locked_yield > 0 else 1 + plot.progress
					_crop(x,y,stage,0 if plot.crop == &"carrot" else 6)
				if plot.locked_yield > 0:
					_box(x+7,y+1,8,8,Color("fff1c6"))
					draw_texture_rect(BASKET,Rect2(x+7,y+1,8,8),false)
				elif surface == &"moist":
					draw_circle(Vector2(x+12,y+5),3,Color("25516a"))
					draw_circle(Vector2(x+12,y+5),2,Color("68d6ee"))
					_bar(x+11,y+1,2,3,Color("80e3ff"))
					_bar(x+11,y+4,1,1,Color.WHITE)
				elif surface == &"pending":
					_bar(x+9,y+2,5,7,WOOD)
					_bar(x+11,y+3,1,3,Color("ffdc75"))
					_bar(x+11,y+7,1,1,Color("ffdc75"))
				if surface == &"flooded":
					_bar(x+1,y+11,15,5,Color("337ea696"))
					_bar(x+2,y+12,5,1,Color("d7fffe"))
					_bar(x+7,y+11,3,1,Color("d7fffe"))
					_bar(x+10,y+12,4,1,Color("d7fffe"))
					_bar(x+8,y+14,4,1,Color("7ce2eb"))
	if session.gate == &"hold":
		var bank := Map.BANK*16
		_box(bank.x+5,bank.y+2,6,11,Color("ef5838"))
		_bar(bank.x+6,bank.y+7,4,3,Color.WHITE)
		_bar(bank.x+3,bank.y+13,10,1,Color("fff1ad"))

func _waterfront() -> void:
	for p in [Vector2i(560,62),Vector2i(582,147),Vector2i(539,267),Vector2i(287,315),Vector2i(97,310)]:
		_bar(p.x-5,p.y-2,9,4,Color("30628288"))
		_bar(p.x-7,p.y-1,13,2,Color("30628288"))
		_bar(p.x+5,p.y-3,3,6,Color("30628288"))
		_bar(p.x-3,p.y-3,5,1,Color("92d3cf"))
	for i in 40:
		var x := 530+_rand(100)
		var y := 39+_rand(265)
		if i%3 == 0:
			x = _rand(629)
			y = 302+_rand(27)
		if Map.DOCK.has_point(Vector2i(x>>4,y>>4)) or Map.PIER.has_point(Vector2i(x>>4,y>>4)):
			continue
		_bar(x-5,y,11,3,Color("37675d"))
		_bar(x-4,y-1,9,4,Color("79ad66"))
		_bar(x-2,y-2,5,1,Color("9ac473"))
		_bar(x-4,y-1,4,1,Color("c0d079"))
		_bar(x+2,y+1,4,1,Color("467563"))
		if i%3 != 1:
			_bar(x-2,y-4,5,3,Color("f69b9c"))
			_bar(x-1,y-5,3,3,Color("ffeada"))
	for y in [48,63,112,118,160,185,238,272,278]:
		for j in 9:
			var h := 3+_rand(8)
			_bar(512+j,y-h,1,h,Color("385e41") if j%2 else Color("acbb50"))
			if h > 7:
				_bar(512+j,y-h-2,2,4,Color("994933"))
	for i in 26:
		var x := _rand(506)
		if x in range(143,207) or x in range(400,480):
			continue
		for j in 6:
			var h := 3+_rand(7)
			_bar(x+j*2,292-h,1,h,Color("385e41"))
			_bar(x+j*2+1,291-h,1,h,Color("acbb50"))
	for deck: Rect2i in [Map.PIER,Map.DOCK]:
		var x := deck.position.x*16
		var w := deck.size.x*16
		for j in 6:
			_box(x,286+j*6,w,7,Color("b47148"))
			_bar(x+2,287+j*6,w-4,1,Color("e1a967"))
			_bar(x+5+_rand(w-14),289+j*6,7,1,Color("965337"))
		for px in [x-2,x+w-4]:
			for py in [283,311]:
				_box(px,py,6,11,Color("75442d"))
				_box(px,py,6,6,Color("e0ab6b"))
	# Cọc neo và dây thừng ở bến dự kiến, khác với cầu tre có phao.
	for x in [421,448]:
		_box(x,288,4,22,Color("9e683b"))
	_bar(422,293,27,2,Color("ffe0a4"))
	_bar(193,310,14,2,Color("d2ffff"))
	_box(197,302,6,10,Color("ef5838"))
	_bar(198,307,4,2,Color.WHITE)
	var gate := Map.GATE*16
	for j in 3:
		_tile(33,gate.x+16*j,gate.y)
	for x in [gate.x,gate.x+32]:
		_box(x+2,gate.y-9,6,29,Color("bb7441"))
		_bar(x+3,gate.y-5,4,3,Color("f6c981"))
	_box(gate.x+4,gate.y-6,32,5,Color("eeb769"))
	if session.gate == &"hold":
		for j in 3:
			_box(gate.x+14,gate.y-1+j*5,20,6,Color("b77a49"))
	elif session.gate == &"drain":
		for j in 3:
			_bar(gate.x+17+j*2,gate.y+3+j*4,12,2,Color("adf6ff"))
	var pivot := Vector2(gate)+Vector2(9,5)
	draw_circle(pivot,9,WOOD)
	draw_circle(pivot,7,Color("ed9940"))
	draw_circle(pivot,5,WOOD)
	_bar(gate.x+2,gate.y+4,15,2,Color("ffda80"))
	_bar(gate.x+8,gate.y-2,2,15,Color("ffda80"))
	draw_circle(pivot,2,Color("ffedbb"))
