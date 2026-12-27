extends Node2D
## Giao diện đọc trạng thái, không thực hiện giao dịch.
const FarmSession := preload("res://farm_session.gd")
const FONT := preload("res://art/BeVietnamPro-Bold.ttf")
const INK := Color("203d34")
const PAPER := Color("fff6d9")
const GOLD := Color("ffcf65")
const ICONS := [preload("res://art/hoe.png"), preload("res://art/water.png")]
@onready var farm: Node = get_parent()

func _box(r: Rect2, bg: Color, rim: Color) -> void:
	draw_rect(Rect2(r.position + Vector2(0,2), r.size).grow(1), Color("18283144"))
	draw_rect(r, rim)
	draw_rect(r.grow(-1), bg)

func _text(at: Vector2, s: String, size: int = 9, color: Color = INK) -> void:
	draw_string(FONT, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _draw() -> void:
	_box(Rect2(9,7,112,21), PAPER, INK)
	draw_rect(Rect2(20,10,2,15), Color("cd813e"))
	draw_rect(Rect2(14,17,15,2), Color("cd813e"))
	draw_circle(Vector2(21,17), 5, Color("c16c39"))
	draw_circle(Vector2(21,17), 4, GOLD)
	_text(Vector2(32,21), "Nông Trại Chill", 10)
	_box(Rect2(506,7,125,21), PAPER, INK)
	if farm.tool < 2:
		draw_texture(ICONS[farm.tool], Vector2(511,9))
	else:
		draw_line(Vector2(513,22),Vector2(522,11),Color("a15a36"),2)
		draw_line(Vector2(522,11),Vector2(525,21),INK)
		draw_rect(Rect2(524,19,3,4),Color("de493b"))
	_text(Vector2(533,21), farm.session.TOOLS[farm.tool])
	_text(Vector2(600,21), "1  2  3", 8)
	draw_rect(Rect2(599+farm.tool*9,23,7,1), Color("ac5131"))
	draw_rect(Rect2(0,334,640,26), INK)
	draw_rect(Rect2(0,334,640,1), GOLD)
	var name_here: String = farm.target()
	var p: Vector2i = farm.cell + farm.facing
	if name_here != "":
		var rect := Rect2(Vector2(p*16), Vector2(16,16))
		draw_rect(rect.grow(1), INK, false, 1)
		draw_rect(rect, GOLD, false, 1.5)
		draw_rect(rect.grow(-1), Color("ffed811c"))
		# Hai góc sáng vẫn thấy được khi vành nón che nửa ô phía trên.
		for x in [0,12]:
			draw_rect(Rect2(rect.position + Vector2(x,0),Vector2(4,2)),PAPER)
			draw_rect(Rect2(rect.position + Vector2(x if x == 0 else 14,0),Vector2(2,4)),PAPER)
		var heading := "E   " + name_here
		_text(Vector2(12,351), heading, 10, GOLD)
		_text(Vector2(124,351), farm.board.detail(p), 9, PAPER)
	else:
		_text(Vector2(12,351), "WASD   Di chuyển", 9, PAPER)
		_text(Vector2(133,351), "E   Xem", 9, GOLD)
		_text(Vector2(199,351), "Space   Dụng cụ", 9, PAPER)
		if farm.cell.y >= 16 and farm.cell.x in range(26,29):
			_text(Vector2(320,351), "Bến thuyền · Chưa mở", 9, GOLD)
		elif farm.cell.x == 5 or (farm.cell.y == 7 and farm.cell.x in range(25,30)):
			_text(Vector2(320,351), "Rừng · Chưa khai thác", 9, GOLD)
	_text(Vector2(472,351), "Tab   Túi đồ", 9, PAPER)
	_text(Vector2(550,351), "Esc   Dừng", 9, PAPER)
	if farm.panel != "":
		_modal(p)

func _modal(p: Vector2i) -> void:
	draw_rect(Rect2(0,0,640,360), Color("0e273379"))
	_box(Rect2(182,120,276,116), PAPER, INK)
	_text(Vector2(199,147), farm.panel, 14)
	var line: String
	var session: FarmSession = farm.session
	var status := "%s  ·  Ngày %d  ·  %02d:%02d  ·  %s" % [
		session.season, session.day, floori(session.minute_of_day / 60.0),
		session.minute_of_day % 60, session.weather]
	match farm.panel:
		"Tạm dừng":
			line = "WASD hoặc phím mũi tên để đi bốn hướng."
		"Túi đồ":
			line = "%d xu     ·     %d hạt cà rốt" % [session.coins, session.items.get(&"carrot_seed", 0)]
			status = "1  %s      2  %s      3  %s" % session.TOOLS
		_:
			line = farm.board.detail(p)
	_text(Vector2(199,168), line, 10)
	_text(Vector2(199,185), status, 9, Color("526854"))
	_box(Rect2(197,199,246,24), INK, INK)
	_text(Vector2(239,215), "E   /   Enter   /   Esc      Đóng bảng", 9, PAPER)
