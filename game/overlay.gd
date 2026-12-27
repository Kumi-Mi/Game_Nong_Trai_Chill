extends Node2D
## Giao diện đọc trạng thái, không thực hiện giao dịch.
const FarmSession := preload("res://farm_session.gd")
const Garden := preload("res://garden.gd")
const FONT := preload("res://art/BeVietnamPro-Bold.ttf")
const INK := Color("203d34")
const PAPER := Color("fff6d9")
const GOLD := Color("ffcf65")
const ICONS := [preload("res://art/hoe.png"), preload("res://art/water.png")]
const CROPS := preload("res://art/plants.png")
const BASKET := preload("res://art/basket.png")
const RUST := Color("984428")
const LEAF := Color("356643")
const LINE := Color("d9c697")
@onready var farm: Node = get_parent()

func _box(r: Rect2, bg: Color, rim: Color) -> void:
	draw_rect(Rect2(r.position + Vector2(0,2), r.size).grow(1), Color("18283144"))
	draw_rect(r, rim)
	draw_rect(r.grow(-1), bg)

func _text(at: Vector2, s: String, size: int = 9, color: Color = INK) -> void:
	draw_string(FONT, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _draw() -> void:
	if farm.session.finished:
		_results()
		return
	_box(Rect2(9,7,112,21), PAPER, INK)
	draw_rect(Rect2(20,10,2,15), Color("cd813e"))
	draw_rect(Rect2(14,17,15,2), Color("cd813e"))
	draw_circle(Vector2(21,17), 5, Color("c16c39"))
	draw_circle(Vector2(21,17), 4, GOLD)
	_text(Vector2(32,21), "Nông Trại Chill", 10)
	_clock()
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
	if farm.notice != "":
		_box(Rect2(180,36,280,21), INK, GOLD)
		_text(Vector2(194,50), farm.notice, 10, PAPER)
	if farm.panel != "":
		_modal(farm.cell + farm.facing)
		return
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
		if farm.board.plots.has(p):
			var plot: Garden.Plot = farm.board.plots[p]
			if plot.locked_yield > 0:
				heading = "E   Thu hoạch"
			elif not plot.tilled:
				heading = "1 + Space   Cuốc"
			elif plot.can_sow(farm.session.day, farm.session.gate):
				heading = "E   Chọn hạt"
			elif plot.crop != &"" and not plot.watered and farm.session.day == 1:
				heading = "2 + Space   Tưới"
		_text(Vector2(12,351), heading, 10, GOLD)
		_text(Vector2(124,351), _detail(p), 9, PAPER)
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

func _detail(p: Vector2i) -> String:
	var line: String = farm.board.detail(p)
	var s: FarmSession = farm.session
	if s.day == 2 and s.gate == &"" and s.garden.plots.has(p) and s.garden.plots[p].lowland:
		return line.replace("Chưa tưới", "Chờ xả nước")
	return line

func _time_text() -> String:
	var minute: int = farm.session.minute_of_day
	return "%02d:%02d" % [floori(minute / 60.0), minute % 60]

func _clock() -> void:
	var s: FarmSession = farm.session
	var rain := s.day == 2
	var accent := Color("92dcf2") if rain else GOLD
	_box(Rect2(195,6,250,25), INK, PAPER)
	if rain:
		draw_circle(Vector2(208,15), 3, accent)
		draw_circle(Vector2(212,13), 4, accent)
		draw_rect(Rect2(207,14,11,4), accent)
		for x in [208,212,216]:
			draw_rect(Rect2(x,20,1,3), accent)
	else:
		draw_rect(Rect2(210,10,2,15), GOLD)
		draw_rect(Rect2(204,16,14,2), GOLD)
		draw_circle(Vector2(211,17), 5, GOLD)
	_text(Vector2(226,21), "Xuân   ·   Ngày %d" % s.day, 10, PAPER)
	_text(Vector2(316,21), _time_text(), 11, accent)
	_text(Vector2(369,21), s.weather, 10, PAPER)
	draw_rect(Rect2(198,27,244,2), Color("486659"))
	draw_rect(Rect2(198,27,floori(244.0 * (s.minute_of_day - 360) / 960.0),2), accent)

func _home() -> void:
	var last: bool = farm.session.day == 2
	_box(Rect2(148,78,344,204), PAPER, INK)
	draw_rect(Rect2(150,80,340,36), INK)
	_text(Vector2(166,103), "Nghỉ ngơi ở nhà", 14, PAPER)
	_text(Vector2(384,102), "Ngày %d   ·   %s" % [farm.session.day, _time_text()], 10, GOLD)
	if last:
		_text(Vector2(166,137), "Đêm cuối   ·   Ngủ sẽ kết thúc lượt chơi", 11, RUST)
		_text(Vector2(166,155), "Mở lại chỉ xem kết quả. Rau trên đất sẽ không tự bán.", 10)
	else:
		_text(Vector2(166,137), "Dự báo ngày mai   ·   Mưa lớn", 11, LEAF)
		_text(Vector2(166,155), "Ngủ đến 06:00. Cây chưa chín sẽ lớn thêm một bước.", 10)
	for i in 2:
		var y := 169 + i * 34
		var selected: bool = farm.sleep_selected == (i == 1)
		if selected:
			draw_rect(Rect2(161,y,318,30), Color("ffe198"))
			draw_rect(Rect2(161,y,3,30), RUST)
		var label := "Tiếp tục chơi" if i == 0 else ("Ngủ và xem kết quả" if last else "Ngủ đến sáng mai")
		_text(Vector2(176,y+19), label, 11)
		if selected:
			_text(Vector2(423,y+19), "Enter", 10, RUST)
	draw_rect(Rect2(150,247,340,33), INK)
	_text(Vector2(168,268), "W/S   Chọn         Enter   Xác nhận         Esc   Quay lại", 10, PAPER)

func _results() -> void:
	var s: FarmSession = farm.session
	var totals := {&"carrot": 0, &"cabbage": 0}
	for plot: Garden.Plot in s.garden.plots.values():
		if plot.locked_yield > 0:
			totals[plot.crop] += plot.locked_yield
	draw_rect(Rect2(0,0,640,360), Color("0e273384"))
	_box(Rect2(137,72,366,216), PAPER, INK)
	draw_rect(Rect2(139,74,362,41), INK)
	draw_texture(BASKET, Vector2(154,86))
	_text(Vector2(179,100), "Sáng ngày 3", 15, PAPER)
	_text(Vector2(355,99), "Đã kết thúc lượt chơi", 11, GOLD)
	_text(Vector2(157,139), "Rau chín trên đất", 11, LEAF)
	_text(Vector2(387,139), "Giữ nước" if s.gate == &"hold" else "Xả nước", 10)
	for i in 2:
		var crop: StringName = &"carrot" if i == 0 else &"cabbage"
		var x := 157 + i * 167
		_box(Rect2(x,149,159,47), Color("fffdf0"), LINE)
		_icon(crop, Vector2(x+6,156), 2)
		_text(Vector2(x+47,177), "%s   × %d" % [farm.NAMES[crop], totals[crop]], 11)
	_text(Vector2(157,218), "Trong ví   ·   %d xu" % s.coins, 12)
	_text(Vector2(157,238), "Rau chưa bán vẫn ở trên luống. Kết quả đã được lưu.", 10, LEAF)
	draw_rect(Rect2(139,254,362,32), INK)
	_text(Vector2(276,274), "Esc   Thoát game", 10, PAPER)

func _modal(p: Vector2i) -> void:
	draw_rect(Rect2(0,0,640,360), Color("0e273379"))
	if farm.save_message != "":
		_box(Rect2(104,118,432,124), PAPER, INK)
		_text(Vector2(121,147), farm.panel, 14, RUST)
		_text(Vector2(121,174), farm.save_message, 10)
		_box(Rect2(120,194,400,31), INK, INK)
		_text(Vector2(136,213), farm.save_actions, 10, PAPER)
		return
	if farm.panel == farm.board.targets[Garden.HOME]:
		_home()
		return
	if farm.seed_row >= 0:
		_seed_panel(p)
		return
	if farm.market_row >= 0 or farm.panel == "Túi đồ":
		_goods_panel()
		return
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
		_:
			line = _detail(p)
			if session.garden.plots.has(p):
				var plot := session.garden.plots[p]
				if plot.crop != &"" and plot.locked_yield == 0:
					var amount := plot.forecast(session.day, session.gate)
					var unit := "củ" if plot.crop == &"carrot" else "bắp"
					if amount == 0:
						status = "Chờ chọn hướng nước tại cống"
					elif plot.progress + 1 == Garden.STAGES[plot.crop]:
						status = "Nếu hết ngày lúc này, cây sẽ cho %d %s" % [amount, unit]
					else:
						status = "Dự kiến %d %s nếu chăm đủ từ ngày mai" % [amount, unit]
				elif not plot.tilled:
					status = "Chọn cuốc bằng phím 1 rồi nhấn Space"
				elif plot.can_sow(session.day, session.gate):
					status = "Nhấn E trên luống để chọn hạt giống"
				elif plot.crop == &"":
					status = "Cần xả nước trước khi gieo ở bãi thấp"
	_text(Vector2(199,168), line, 10)
	_text(Vector2(199,185), status, 9, Color("526854"))
	_box(Rect2(197,199,246,24), INK, INK)
	_text(Vector2(239,215), "E   /   Enter   /   Esc      Đóng bảng", 9, PAPER)

func _seed_panel(p: Vector2i) -> void:
	_box(Rect2(143,84,354,192), PAPER, INK)
	draw_rect(Rect2(145,86,350,34), INK)
	draw_texture(BASKET, Vector2(158,95))
	_text(Vector2(181,108), "Chọn hạt giống", 14, PAPER)
	_text(Vector2(416,107), farm.board.targets[p], 10, GOLD)
	_text(Vector2(161,138), "Hạt giống", 9, LEAF)
	_text(Vector2(258,138), "Trong túi", 9, LEAF)
	_text(Vector2(317,138), "Số lần lớn", 9, LEAF)
	_text(Vector2(385,138), "Nếu chăm đủ", 9, LEAF)
	for i: int in farm.SEED_CHOICES.size():
		var seed: StringName = farm.SEED_CHOICES[i]
		var crop: StringName = FarmSession.SEEDS[seed]
		var stock: int = farm.session.items.get(seed, 0)
		var y := 144 + i*34
		if i == farm.seed_row:
			draw_rect(Rect2(155,y,330,33), Color("ffe198"))
			draw_rect(Rect2(155,y,3,33), RUST)
		draw_rect(Rect2(155,y+33,330,1), LINE)
		_icon(seed, Vector2(164,y+8), 1)
		_text(Vector2(187,y+20), farm.NAMES[crop], 10)
		_text(Vector2(271,y+20), str(stock), 11, LEAF if stock else RUST)
		_text(Vector2(337,y+20), str(Garden.STAGES[crop]), 11)
		var unit := "củ" if crop == &"carrot" else "bắp"
		_text(Vector2(408,y+20), "%d %s" % [Garden.SPRING_YIELD[crop], unit], 10)
	var available: bool = farm.session.items.get(farm.SEED_CHOICES[farm.seed_row], 0) > 0
	_text(Vector2(161,232), "Mưa đã cấp đủ nước" if farm.session.day == 2 else "Sau khi gieo, chọn bình tưới bằng phím 2 rồi nhấn Space.", 9, LEAF)
	draw_rect(Rect2(145,243,350,31), INK)
	_text(Vector2(161,263), "W/S   Chọn hạt", 10, PAPER)
	_text(Vector2(266,263), "Enter   Gieo 1 hạt" if available else "Hết hạt · Mua ở sạp", 10, GOLD)
	_text(Vector2(425,263), "Esc   Hủy", 10, PAPER)

func _goods_panel() -> void:
	_box(Rect2(122,46,396,268), PAPER, INK)
	draw_rect(Rect2(124,48,392,34), INK)
	draw_texture(BASKET, Vector2(137,57))
	_text(Vector2(161,70), farm.panel, 14, PAPER)
	draw_circle(Vector2(433,65), 6, Color("bc7134"))
	draw_circle(Vector2(433,64), 5, GOLD)
	_text(Vector2(446,69), "%d xu" % farm.session.coins, 12, GOLD)
	draw_rect(Rect2(124,283,392,29), INK)
	if farm.market_row >= 0:
		_market()
	else:
		_bag()

func _bag() -> void:
	for i: int in farm.GOODS.size():
		var item: StringName = farm.GOODS[i]
		var stock: int = farm.session.items.get(item, 0)
		var x := 136 + floori(i / 2.0) * 126
		var y := 94 + (i % 2) * 71
		_box(Rect2(x,y,116,61), Color("fffdf0") if stock else Color("f2e8cb"), LINE)
		_icon(item, Vector2(x+6,y+13), 2)
		_text(Vector2(x+42,y+24), farm.NAMES[item], 10)
		_text(Vector2(x+42,y+44), "× %d" % stock, 12, LEAF if stock else Color("806f59"))
	_text(Vector2(145,262), "1   %s          2   %s          3   %s" % FarmSession.TOOLS, 10)
	_text(Vector2(247,301), "Tab   /   Esc      Đóng túi", 10, PAPER)

func _market() -> void:
	_text(Vector2(139,101), "MẶT HÀNG", 9, LEAF)
	_text(Vector2(261,101), "Đơn giá", 9, LEAF)
	_text(Vector2(313,101), "Trong túi", 9, LEAF)
	for i: int in farm.GOODS.size():
		var key: StringName = farm.GOODS[i]
		var buy := FarmSession.BUY.has(key)
		var price: int = FarmSession.BUY[key] if buy else FarmSession.SELL[key]
		var y := 108 + i * 27
		if i == farm.market_row:
			draw_rect(Rect2(134,y,226,26), Color("ffe198"))
			draw_rect(Rect2(134,y,3,26), RUST)
		draw_rect(Rect2(134,y+26,226,1), LINE)
		_text(Vector2(142,y+17), "Mua" if buy else "Bán", 9, RUST if buy else LEAF)
		_icon(key, Vector2(168,y+5), 1)
		_text(Vector2(189,y+17), farm.NAMES[key], 10)
		_text(Vector2(262,y+17), "%d xu" % price, 10)
		_text(Vector2(323,y+17), str(farm.session.items.get(key, 0)), 10)
		if i == farm.market_row:
			_order(key, price, buy)
	_text(Vector2(144,301), "W/S   Chọn hàng      A/D   Số lượng      Enter   Xác nhận      Esc   Hủy", 9, PAPER)

func _order(item: StringName, price: int, buying: bool) -> void:
	var total: int = price * farm.quantity
	var stock: int = farm.session.items.get(item, 0)
	var balance: int = farm.session.coins + (-total if buying else total)
	_box(Rect2(371,93,134,177), Color("fffdf0"), LINE)
	_icon(item, Vector2(422,99), 2)
	_text(Vector2(383,145), ("Mua " if buying else "Bán ") + farm.NAMES[item].to_lower(), 11)
	_text(Vector2(383,165), "Số lượng     %d" % farm.quantity, 10)
	draw_rect(Rect2(382,176,112,1), LINE)
	_text(Vector2(383,197), ("Trả  %d xu" if buying else "Nhận  %d xu") % total, 12, RUST if buying else LEAF)
	var warning := ""
	if buying and balance < 0:
		warning = "Thiếu %d xu" % -balance
	elif not buying and farm.quantity > stock:
		warning = "Không đủ hàng"
	if warning == "":
		_text(Vector2(383,216), "Số dư mới   %d xu" % balance, 9)
	draw_rect(Rect2(379,232,118,28), LEAF if warning == "" else RUST)
	_text(Vector2(390,250), "Enter   Xác nhận" if warning == "" else warning, 10, PAPER)

func _icon(item: StringName, at: Vector2, scale_px: int) -> void:
	if item in [&"perch", &"crucian"]:
		_fish(at, scale_px, item == &"perch")
		return
	var row := 0 if item in [&"carrot", &"carrot_seed"] else 6
	var size := 16 * scale_px
	if FarmSession.BUY.has(item):
		draw_rect(Rect2(at + Vector2(1,1)*scale_px, Vector2(14,15)*scale_px), Color("a66a39"))
		draw_rect(Rect2(at + Vector2(2,3)*scale_px, Vector2(12,12)*scale_px), Color("f5ce80"))
		at += Vector2(3,3)*scale_px
		size = 10 * scale_px
	draw_texture_rect_region(CROPS, Rect2(at, Vector2(size,size)), Rect2(48,row*16,16,16))

# Hai hình cá tự vẽ trên lưới 16 × 16. Cá rô có sọc, cá diếc thân bạc, vây cam.
func _fish(at: Vector2, unit: int, perch: bool) -> void:
	const PERCH := [Color("33695c"), INK, Color("6ba481"), Color("fff1bb"), PAPER]
	const CRUCIAN := [Color("c06939"), INK, Color("96c3cf"), Color("fff1bb"), PAPER]
	const BLOCKS := [
		[5,3,5,2,0], [6,11,4,2,0], [12,6,2,4,0], [14,5,2,6,0],
		[1,6,12,4,1], [3,5,9,6,1], [4,4,6,8,1],
		[2,7,10,2,2], [4,6,7,4,2], [5,5,4,6,2],
		[4,9,6,1,3], [5,10,4,1,3], [3,6,3,3,4], [3,7,2,2,1], [7,8,2,1,0]
	]
	var colors := PERCH if perch else CRUCIAN
	for b: Array in BLOCKS:
		draw_rect(Rect2(at + Vector2(b[0],b[1])*unit, Vector2(b[2],b[3])*unit), colors[b[4]])
	if perch:
		for i in 3:
			draw_rect(Rect2(at + Vector2(7+i*2,5+i)*unit, Vector2(1,2)*unit), PERCH[0])
