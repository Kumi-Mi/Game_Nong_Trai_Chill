extends Node2D
## Giao diện đọc trạng thái, không thực hiện giao dịch.
const FarmSession := preload("res://farm_session.gd")
const Garden := preload("res://garden.gd")
const FishingCast := preload("res://fishing_cast.gd")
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
const MOISTURE := {&"dry": "Đất khô", &"moist": "Đủ ẩm", &"pending": "Chờ chọn nước", &"flooded": "Ngập nước"}
@onready var farm: Node = get_parent()

func _box(r: Rect2, bg: Color, rim: Color) -> void:
	draw_rect(Rect2(r.position + Vector2(0,2), r.size).grow(1), Color("18283144"))
	draw_rect(r, rim)
	draw_rect(r.grow(-1), bg)

func _text(at: Vector2, s: String, size: int = 9, color: Color = INK) -> void:
	draw_string(FONT, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _draw() -> void:
	if farm.session.finished and farm.save_message == "":
		if farm.trial_menu:
			_trial_menu()
		else:
			_results()
		return
	_box(Rect2(9,7,112,21), PAPER, INK)
	draw_rect(Rect2(20,10,2,15), Color("cd813e"))
	draw_rect(Rect2(14,17,15,2), Color("cd813e"))
	draw_circle(Vector2(21,17), 5, Color("c16c39"))
	draw_circle(Vector2(21,17), 4, GOLD)
	_text(Vector2(32,21), "Thử · " + farm.TRIAL_NAMES[farm.trial_row] if farm.in_trial else "Nông Trại Chill", 10)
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
	var line: FishingCast = farm.session.line
	if line != null:
		_fishing(line)
		if farm.panel != "":
			_modal(farm.cell + farm.facing)
		return
	_float(Vector2(200,310), false)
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
		var detail := _detail(p)
		if farm.tool == 2 and farm.session.can_fish(farm.cell, farm.facing):
			heading = "Space   Thả cần"
			if p != Garden.FISHING:
				detail = "Bờ câu ruộng   ·   " + detail
		_text(Vector2(12,351), heading, 10, GOLD)
		_text(Vector2(124,351), detail, 9, PAPER)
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

func _float(at: Vector2, sunk: bool) -> void:
	draw_rect(Rect2(at + Vector2(-7,0), Vector2(14,2)), Color("d2ffff"))
	if sunk:
		draw_rect(Rect2(at + Vector2(-2,1), Vector2(4,2)), Color("cc5c46"))
		return
	draw_rect(Rect2(at + Vector2(-3,-8), Vector2(6,10)), INK)
	draw_rect(Rect2(at + Vector2(-2,-7), Vector2(4,8)), Color("fa5039"))
	draw_rect(Rect2(at + Vector2(-2,-3), Vector2(4,2)), Color.WHITE)

func _ripple(at: Vector2, phase: float) -> void:
	var w := roundi(5 + 11 * phase)
	var h := roundi(2 + 4 * phase)
	var color := Color(0.84,1,1,1.0 - phase)
	for side in [-1,1]:
		draw_rect(Rect2(at + Vector2(-w+4,side*h), Vector2(w*2-8,1)), color)
		draw_rect(Rect2(at + Vector2(side*w,1-h), Vector2(1,h*2-1)), color)
		draw_rect(Rect2(at + Vector2(-w+1,side*(h-1)), Vector2(3,1)), color)
		draw_rect(Rect2(at + Vector2(w-3,side*(h-1)), Vector2(3,1)), color)

func _fishing(line: FishingCast) -> void:
	var bite := line.biting
	var t := line.elapsed
	var left: bool = farm.facing == Vector2i.LEFT
	var hand := Vector2(farm.cell * 16) + (Vector2(3,9) if left else Vector2(13,9))
	var tip := hand + (Vector2(-19,-19) if left else Vector2(22,-20))
	var water := Vector2(134,312) if left else Vector2(221,312)
	if line.field:
		water = Vector2(282,222)
	var bob := water + Vector2(0,2 if bite else roundi(sin(t*5.0)*1.5))
	draw_line(hand, tip, Color("553631"), 3)
	draw_line(hand, tip, Color("f4bd68"), 1)
	draw_line(tip, bob + Vector2(0,0 if bite else -7), Color("fff3d8dc"), 1)
	var phase := fposmod(t * (2.5 if bite else 0.85), 1.0)
	_ripple(water, phase)
	if bite:
		_ripple(water, fposmod(phase+0.5,1.0))
		_box(Rect2(water.x-6,water.y-26,13,16), GOLD, INK)
		_text(water + Vector2(-1.5,-14), "!", 11, RUST)
	_float(bob, bite)
	var accent := GOLD if bite else Color("9ae3f4")
	var x := 331 if line.field else 254
	var y := 193 if line.field else 269
	_box(Rect2(x,y,156,49), INK, accent)
	_text(Vector2(x+10,y+15), "BỜ RUỘNG" if line.field else "CẦU TRE", 8, accent)
	if line.guided:
		_text(Vector2(x+91,y+15), "Lần đầu", 8, GOLD)
	elif line.field:
		var remaining: int = FarmSession.FIELD_BONUS_LIMIT - farm.session.bonus_fish
		_text(Vector2(x+74,y+15), "Còn %d lượt thưởng" % remaining if remaining else "Đã hết thưởng", 8, GOLD)
	_text(Vector2(x+10,y+32), "Cá cắn!   Giật ngay" if bite else "Chờ phao chìm…", 12, PAPER)
	if bite:
		var fraction := 1.0 - (t - line.wait_seconds) / FishingCast.WINDOW
		draw_rect(Rect2(x+10,y+39,136,4), Color("4b6c63"))
		draw_rect(Rect2(x+10,y+39,ceilf(136 * fraction),4), GOLD)
	else:
		for i in 3:
			draw_rect(Rect2(x+10+i*8,y+39,5,3), accent if floori(t*3) % 3 == i else Color("587972"))
	draw_rect(Rect2(0,334,640,26), INK)
	draw_rect(Rect2(0,334,640,1), accent)
	var hint := "Nhả Space   ·   Chờ cá cắn rồi nhấn lại" if not bite else "Space   Giật cần ngay   ·   Nhấn hoặc giữ"
	_text(Vector2(12,351), hint, 10, accent)
	if not farm.session.playable:
		_text(Vector2(264,351), "Lượt cuối ngày", 9, GOLD)
	elif line.guided:
		_text(Vector2(264,351), "Có hỗ trợ bắt cá", 9, GOLD)
	_text(Vector2(440,351), "Tab   Túi đồ", 9, PAPER)
	_text(Vector2(533,351), "Esc   Hủy câu", 9, PAPER)

func _detail(p: Vector2i) -> String:
	var s: FarmSession = farm.session
	if s.garden.plots.has(p):
		var surface := s.garden.plots[p].surface(s.day, s.gate)
		return s.garden.detail(p, MOISTURE[surface])
	if p == Garden.GATE and s.gate != &"":
		return "Đã giữ nước   ·   Bãi thấp ngập" if s.gate == &"hold" else "Đã xả nước   ·   Bãi thấp đủ ẩm"
	if p == Garden.FISHING:
		return "Chọn cần bằng 3   ·   Space thả câu"
	return s.garden.detail(p)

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
		var tip := "Chưa chọn nước. Ngủ sẽ tự xả và lưu kết quả." if farm.session.gate == &"" else "Mở lại chỉ xem kết quả. Rau trên đất sẽ không tự bán."
		_text(Vector2(166,155), tip, 10)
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

func _gate() -> void:
	var s: FarmSession = farm.session
	var limit := FarmSession.FIELD_BONUS_LIMIT
	var reward := FarmSession.FIELD_BONUS
	var choosing := s.day == 2 and s.gate == &""
	var blue := Color("255871")
	_box(Rect2(124,49,392,262), PAPER, INK)
	draw_rect(Rect2(126,51,388,39), INK)
	_text(Vector2(143,76), "Cống điều tiết", 15, PAPER)
	_text(Vector2(346,75), "Bãi thấp   ·   Ngày %d" % s.day, 11, GOLD)
	if not choosing:
		var held := s.gate == &"hold"
		var title := "Đã giữ nước" if held else "Đã xả nước"
		_text(Vector2(143,116), title if s.day == 2 else "Ngày mai mưa lớn", 13, blue)
		if s.day == 1:
			_text(Vector2(143,142), "Ngày mai hãy quay lại để chọn hướng nước.", 11)
			_text(Vector2(143,167), "Xả   ·   Bãi thấp đủ ẩm, có thể gieo hạt.", 11, LEAF)
			_text(Vector2(143,189), "Giữ   ·   Ngập bãi, giảm sản lượng, mở điểm câu ruộng.", 11, blue)
			_text(Vector2(143,228), "Hết ngày mưa mà chưa chọn, cống sẽ tự xả.", 10, RUST)
		else:
			_text(Vector2(143,144), "12 ô ngập, không thể gieo thêm." if held else "12 ô đủ ẩm, có thể gieo trên luống đã xới.", 11)
			_text(Vector2(143,169), "Cây đã chín vẫn thu được. Bờ cao luôn đủ ẩm.", 11, LEAF)
			_text(Vector2(143,199), "Bờ câu ở lối giữa hai bãi thấp, nhìn sang trái." if held else "Điểm câu ở cầu tre vẫn mở.", 11, blue)
			if held:
				_text(Vector2(143,220), "Đã nhận %d xu thưởng   ·   Còn %d lượt" % [
					s.bonus_fish * reward, limit - s.bonus_fish], 10, LEAF)
			_text(Vector2(143,244), "Đã chốt đến hết ngày.", 10, RUST)
	else:
		var preview := s.gate_preview()
		_text(Vector2(143,108), "Sản lượng dự kiến trên bãi thấp, gồm cả cây đã chín", 10, LEAF)
		for i in 2:
			var y := 117 + i * 47
			var selected: bool = farm.hold_selected == (i == 1)
			draw_rect(Rect2(138,y,364,44), Color("ffe198") if selected else Color("fffdf0"))
			if selected:
				draw_rect(Rect2(138,y,4,44), RUST)
			_text(Vector2(152,y+17), "Xả nước" if i == 0 else "Giữ nước", 12, LEAF if i == 0 else blue)
			_text(Vector2(152,y+34), "Đủ ẩm, có thể gieo   ·   Điểm câu ở cầu tre" if i == 0 else "%d ô ngập, không thể gieo   ·   Thêm bờ câu" % preview.blocked, 10)
			draw_texture(BASKET, Vector2(445,y+14))
			_text(Vector2(468,y+28), str(preview.drain if i == 0 else preview.hold), 14)
		_text(Vector2(143,227), "Giữ nước giảm %d sản phẩm   ·   %d xu nếu bán" % [preview.drain - preview.hold, preview.loss] if preview.loss else "Hai hướng cho sản lượng như nhau", 11, RUST)
		_text(Vector2(143,245), "Câu ở ruộng   ·   %d con đầu được %d xu/con, tối đa %d xu" % [
			limit, reward, reward * limit], 10, blue)
		_text(Vector2(143,263), "Chỉ chốt một lần. Nếu chưa chọn, cuối ngày sẽ tự xả.", 10)
	draw_rect(Rect2(126,276,388,33), INK)
	_text(Vector2(146,297), "W/S   Chọn        Enter   Chốt        E / Esc   Để sau" if choosing else "E   /   Enter   /   Esc      Đóng bảng", 11, PAPER)

func _results() -> void:
	var s: FarmSession = farm.session
	var totals := {&"carrot": 0, &"cabbage": 0}
	for plot: Garden.Plot in s.garden.plots.values():
		if plot.locked_yield > 0:
			totals[plot.crop] += plot.locked_yield
	draw_rect(Rect2(0,0,640,360), Color("0e273399"))
	_box(Rect2(92,22,456,316), PAPER, INK)
	draw_rect(Rect2(94,24,452,39), INK)
	draw_texture(BASKET, Vector2(111,35))
	_text(Vector2(137,49), "Sáng ngày 3", 16, PAPER)
	var title: String = "Vườn thử   ·   " + farm.TRIAL_NAMES[farm.trial_row] if farm.in_trial else "Vườn chính"
	_text(Vector2(401,48), title, 11, GOLD)
	var reason := "Bạn đã chọn giữ nước. Điểm câu ở bờ ruộng đã mở."
	match s.drain_reason:
		&"night": reason = "Tự xả vì hết ngày 2 mà bạn chưa chọn hướng nước."
		&"rest": reason = "Tự xả vì cây ở bãi thấp chín khi bạn nghỉ."
		&"manual": reason = "Bạn đã chọn xả nước cho 12 ô bãi thấp."
		&"unknown": reason = "Đã xả nước. Bản lưu cũ không ghi lý do."
	_text(Vector2(111,84), reason, 11, Color("255871"))
	_text(Vector2(111,106), "RAU CHÍN TRÊN LUỐNG", 9, LEAF)
	for i in 2:
		var crop: StringName = farm.GOODS[i]
		var x := 111 + i * 214
		_box(Rect2(x,112,204,36), Color("fffdf0"), LINE)
		_icon(crop, Vector2(x+5,114), 2)
		_text(Vector2(x+45,134), "%s    × %d" % [farm.NAMES[crop], totals[crop]], 12)
	_text(Vector2(111,166), "TRONG TÚI", 9, LEAF)
	for i: int in farm.GOODS.size():
		var item: StringName = farm.GOODS[i]
		var x := 111 + (i % 2) * 214
		var y := 170 + floori(i / 2.0) * 22
		_icon(item, Vector2(x+2,y+2), 1)
		_text(Vector2(x+26,y+14), farm.NAMES[item], 10)
		_text(Vector2(x+103,y+14), "× %d" % s.items.get(item, 0), 10, LEAF)
	draw_rect(Rect2(111,240,418,1), LINE)
	_text(Vector2(111,263), "Ví    %d xu" % s.coins, 13, RUST)
	var bonus := s.bonus_fish * FarmSession.FIELD_BONUS
	_text(Vector2(323,262), "Đã gồm %d xu thưởng câu ruộng" % bonus if bonus else "Chưa nhận thưởng câu ruộng", 10, LEAF)
	draw_rect(Rect2(94,301,452,35), INK)
	if farm.restart_trial:
		_text(Vector2(111,285), "Chơi lại sẽ thay kết quả của riêng vườn thử này.", 10, RUST)
		_text(Vector2(111,322), "Enter   Xác nhận chơi lại               Esc   Giữ kết quả", 11, GOLD)
	else:
		_text(Vector2(111,285), "Rau và cá chưa bán không tính vào ví.", 10, LEAF)
		var action := "Enter   Chơi lại mẫu này               Esc   Về menu" if farm.in_trial else "Enter   Thử lại ngày mưa               Esc   Thoát game"
		_text(Vector2(111,322), action, 11, GOLD)

func _trial_menu() -> void:
	draw_rect(Rect2(0,0,640,360), Color("0e273399"))
	_box(Rect2(117,51,406,258), PAPER, INK)
	draw_rect(Rect2(119,53,402,39), INK)
	_text(Vector2(138,79), "Thử lại ngày mưa", 15, PAPER)
	_text(Vector2(394,78), "Ngày 2   ·   Xuân", 11, GOLD)
	_text(Vector2(138,113), "Mỗi mẫu lưu riêng. Vườn chính giữ nguyên kết quả.", 10, LEAF)
	for i in 2:
		var y := 124 + i * 58
		var selected: bool = farm.trial_row == i
		_box(Rect2(136,y,368,52), Color("ffe198") if selected else Color("fffdf0"), RUST if selected else LINE)
		if selected:
			draw_rect(Rect2(136,y,4,52), RUST)
			_text(Vector2(451,y+29), "Enter", 11, RUST)
		_text(Vector2(153,y+21), farm.TRIAL_NAMES[i], 12)
		var initial := "12 ô bãi thấp chưa xới" if i == 0 else "12 cây bắp cải đã lớn 1/2"
		_text(Vector2(153,y+39), "Lúc đầu   ·   " + initial, 10, LEAF)
	_text(Vector2(138,258), "Chọn mẫu đã chơi để tiếp tục hoặc xem kết quả.", 10)
	draw_rect(Rect2(119,273,402,34), INK)
	_text(Vector2(138,294), "W/S   Chọn         Enter   Mở vườn         Esc   Về kết quả", 10, GOLD)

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
	if farm.panel == farm.board.targets[Garden.GATE]:
		_gate()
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
		"Cầu tre":
			status = "Nhả Space, chờ phao chìm rồi nhấn lại để giật."
		"Tạm dừng":
			if farm.in_trial:
				_text(Vector2(199,168), "Vườn thử   ·   " + farm.TRIAL_NAMES[farm.trial_row], 11, LEAF)
				_text(Vector2(199,185), "Vườn sẽ tính giờ nghỉ từ lúc rời đi.", 10)
				_box(Rect2(197,199,246,24), INK, INK)
				_text(Vector2(208,215), "E   Lưu và về menu       Esc   Tiếp tục chơi", 9, PAPER)
				return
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
				elif plot.lowland and session.gate == &"hold" and plot.crop == &"":
					status = "Ngập đến hết ngày, không thể gieo hạt"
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
