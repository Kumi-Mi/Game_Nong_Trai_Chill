extends Control
## Giao diện đọc trạng thái, không thực hiện giao dịch.
const FarmSession := preload("res://farm_session.gd")
const Garden := preload("res://garden.gd")
const FishingCast := preload("res://fishing_cast.gd")
const FONT := preload("res://art/BeVietnamPro-Bold.ttf")
const INK := Color("203d34")
const PAPER := Color("fff6d9")
const GOLD := Color("ffcf65")
const RUST := Color("984428")
const LEAF := Color("356643")
const MOISTURE := {&"dry": "Đất khô", &"moist": "Đủ ẩm", &"pending": "Chờ chọn nước", &"flooded": "Ngập nước"}
var farm: Node
var _active: Panel
@onready var _title: String = $HUD/Title/Name.text

func bind(controller: Node) -> void:
	farm = controller
	for page: Panel in $Dialogs.get_children():
		page.hide()

func refresh() -> void:
	var s: FarmSession = farm.session
	$HUD.visible = not s.finished or farm.save_message != ""
	if $HUD.visible:
		var clock := $HUD/Clock
		var rain := s.day == 2
		clock.get_node("Sun").visible = not rain
		clock.get_node("Cloud").visible = rain
		clock.get_node("Day").text = "Xuân   ·   Ngày %d" % s.day
		clock.get_node("Time").text = _time_text()
		clock.get_node("Weather").text = s.weather
		clock.get_node("Elapsed").size.x = floorf(clock.get_node("Track").size.x * (s.minute_of_day - 360) / 960.0)
		$HUD/Title/Name.text = "Thử · " + farm.TRIAL_NAMES[farm.trial_row] if farm.in_trial else _title
		$HUD/Tool/Name.text = s.TOOLS[farm.tool]
		$HUD/Tool/Hoe.visible = farm.tool == 0
		$HUD/Tool/Water.visible = farm.tool == 1
		$HUD/Tool/Rod.visible = farm.tool == 2
		$HUD/Tool/Cursor.position.x = 93 + farm.tool * 9
		$HUD/Notice.visible = farm.notice != "" and s.line == null
		$HUD/Notice/Text.text = farm.notice
		$HUD/Hints.visible = farm.panel == "" and s.line == null
		if $HUD/Hints.visible:
			_hints()
	if _active:
		_active.hide()
	_active = _dialog()
	if _active:
		_active.show()
	queue_redraw()

func _box(r: Rect2, bg: Color, rim: Color) -> void:
	draw_rect(Rect2(r.position + Vector2(0,2), r.size).grow(1), Color("18283144"))
	draw_rect(r, rim)
	draw_rect(r.grow(-1), bg)

func _text(at: Vector2, s: String, size: int = 9, color: Color = INK) -> void:
	draw_string(FONT, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _draw() -> void:
	if farm == null:
		return
	if not $HUD.visible:
		draw_rect(Rect2(0,0,640,360), Color("0e273399"))
		return
	var line: FishingCast = farm.session.line
	if line != null:
		_fishing(line)
	else:
		_float(Vector2(200,310), false)
	if _active:
		draw_rect(Rect2(0,0,640,360), Color("0e273379"))
	elif line == null and farm.target() != "":
		var p: Vector2i = farm.cell + farm.facing
		var rect := Rect2(Vector2(p*16), Vector2(16,16))
		draw_rect(rect.grow(1), INK, false, 1)
		draw_rect(rect, GOLD, false, 1.5)
		draw_rect(rect.grow(-1), Color("ffed811c"))
		# Hai góc sáng vẫn thấy được khi vành nón che nửa ô phía trên.
		for x in [0,12]:
			draw_rect(Rect2(rect.position + Vector2(x,0),Vector2(4,2)),PAPER)
			draw_rect(Rect2(rect.position + Vector2(x if x == 0 else 14,0),Vector2(2,4)),PAPER)

func _hints() -> void:
	var name_here: String = farm.target()
	var p: Vector2i = farm.cell + farm.facing
	if name_here != "":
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
		$HUD/Hints/Action.text = heading
		$HUD/Hints/Detail.text = detail
	else:
		$HUD/Hints/Action.text = "WASD   Di chuyển"
		var place := ""
		if farm.cell.y >= 16 and farm.cell.x in range(26,29):
			place = "Bến thuyền · Chưa mở"
		elif farm.cell.x == 5 or (farm.cell.y == 7 and farm.cell.x in range(25,30)):
			place = "Rừng · Chưa khai thác"
		$HUD/Hints/Detail.text = "E   Xem           Space   Dụng cụ           " + place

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

func _dialog() -> Panel:
	if farm.save_message != "":
		$Dialogs/Save/Title.text = farm.panel
		$Dialogs/Save/Info.text = farm.save_message
		$Dialogs/Save/Keys.text = farm.save_actions
		return $Dialogs/Save
	if farm.session.finished:
		if farm.trial_menu:
			_select($Dialogs/Trials, farm.trial_row)
			return $Dialogs/Trials
		_results($Dialogs/Results)
		return $Dialogs/Results
	if farm.panel == "":
		return null
	if farm.panel == farm.board.targets[Garden.HOME]:
		_home($Dialogs/Home)
		return $Dialogs/Home
	if farm.panel == farm.board.targets[Garden.GATE]:
		_gate($Dialogs/Gate)
		return $Dialogs/Gate
	if farm.seed_row >= 0:
		_seeds($Dialogs/Seeds)
		return $Dialogs/Seeds
	if farm.market_row >= 0:
		_market($Dialogs/Shop)
		return $Dialogs/Shop
	if farm.panel == "Túi đồ":
		$Dialogs/Bag/Right.text = "%d xu" % farm.session.coins
		for i: int in farm.GOODS.size():
			var count: Label = $Dialogs/Bag.get_node("Row%d/Count" % i)
			var stock: int = farm.session.items.get(farm.GOODS[i], 0)
			count.text = "× %d" % stock
			count.add_theme_color_override("font_color", LEAF if stock else Color("806f59"))
		return $Dialogs/Bag
	_message($Dialogs/Message, farm.cell + farm.facing)
	return $Dialogs/Message

func _select(page: Panel, selected: int) -> void:
	page.get_node("Row0/Selected").visible = selected == 0
	page.get_node("Row1/Selected").visible = selected == 1

func _home(page: Panel) -> void:
	var last: bool = farm.session.day == 2
	page.get_node("Right").text = "Ngày %d   ·   %s" % [farm.session.day, _time_text()]
	page.get_node("Summary").text = "Đêm cuối   ·   Ngủ sẽ kết thúc lượt chơi" if last else "Dự báo ngày mai   ·   Mưa lớn"
	page.get_node("Summary").add_theme_color_override("font_color", RUST if last else LEAF)
	var tip := "Ngủ đến 06:00. Cây chưa chín sẽ lớn thêm một bước."
	if last:
		tip = "Chưa chọn nước. Ngủ sẽ tự xả và lưu kết quả." if farm.session.gate == &"" else "Mở lại chỉ xem kết quả. Rau trên đất sẽ không tự bán."
	page.get_node("Info").text = tip
	page.get_node("Row1/Name").text = "Ngủ và xem kết quả" if last else "Ngủ đến sáng mai"
	_select(page, int(farm.sleep_selected))

func _gate(page: Panel) -> void:
	var s: FarmSession = farm.session
	var limit := FarmSession.FIELD_BONUS_LIMIT
	var reward := FarmSession.FIELD_BONUS
	var choosing := s.day == 2 and s.gate == &""
	page.get_node("Right").text = "Bãi thấp   ·   Ngày %d" % s.day
	for part in ["Summary", "Row0", "Row1", "Cost", "Bonus", "Tip"]:
		page.get_node(part).visible = choosing
	page.get_node("Info").visible = not choosing
	page.get_node("Keys").text = "W/S   Chọn        Enter   Chốt        E / Esc   Để sau" if choosing else "E   /   Enter   /   Esc      Đóng bảng"
	if choosing:
		var preview := s.gate_preview()
		_select(page, int(farm.hold_selected))
		page.get_node("Row0/Count").text = str(preview.drain)
		page.get_node("Row1/Count").text = str(preview.hold)
		page.get_node("Row1/Info").text = "%d ô ngập, không thể gieo   ·   Thêm bờ câu" % preview.blocked
		page.get_node("Cost").text = "Giữ nước giảm %d sản phẩm   ·   %d xu nếu bán" % [preview.drain - preview.hold, preview.loss] if preview.loss else "Hai hướng cho sản lượng như nhau"
		page.get_node("Bonus").text = "Câu ở ruộng   ·   %d con đầu được %d xu/con, tối đa %d xu" % [limit, reward, reward * limit]
		return
	var held := s.gate == &"hold"
	var lines := [
		"Ngày mai mưa lớn", "Ngày mai hãy quay lại để chọn hướng nước.",
		"Xả   ·   Bãi thấp đủ ẩm, có thể gieo hạt.", "Giữ   ·   Ngập bãi, giảm sản lượng, mở điểm câu ruộng.",
		"", "Hết ngày mưa mà chưa chọn, cống sẽ tự xả."
	]
	if s.day == 2:
		lines = [
			"Đã giữ nước" if held else "Đã xả nước",
			"12 ô ngập, không thể gieo thêm." if held else "12 ô đủ ẩm, có thể gieo trên luống đã xới.",
			"Cây đã chín vẫn thu được. Bờ cao luôn đủ ẩm.",
			"Bờ câu ở lối giữa hai bãi thấp, nhìn sang trái." if held else "Điểm câu ở cầu tre vẫn mở.",
			"Đã nhận %d xu thưởng   ·   Còn %d lượt" % [s.bonus_fish * reward, limit - s.bonus_fish] if held else "",
			"Đã chốt đến hết ngày."
		]
	for i in lines.size():
		page.get_node("Info/Line%d" % i).text = lines[i]

func _results(page: Panel) -> void:
	var s: FarmSession = farm.session
	var totals := {&"carrot": 0, &"cabbage": 0}
	for plot: Garden.Plot in s.garden.plots.values():
		if plot.locked_yield > 0:
			totals[plot.crop] += plot.locked_yield
	var title: String = "Vườn thử   ·   " + farm.TRIAL_NAMES[farm.trial_row] if farm.in_trial else "Vườn chính"
	page.get_node("Right").text = title
	var reason := "Bạn đã chọn giữ nước. Điểm câu ở bờ ruộng đã mở."
	match s.drain_reason:
		&"night": reason = "Tự xả vì hết ngày 2 mà bạn chưa chọn hướng nước."
		&"rest": reason = "Tự xả vì cây ở bãi thấp chín khi bạn nghỉ."
		&"manual": reason = "Bạn đã chọn xả nước cho 12 ô bãi thấp."
		&"unknown": reason = "Đã xả nước. Bản lưu cũ không ghi lý do."
	page.get_node("Reason").text = reason
	for i in 2:
		var crop: StringName = farm.GOODS[i]
		page.get_node("Crop%d/Count" % i).text = "%s    × %d" % [farm.NAMES[crop], totals[crop]]
	for i: int in farm.GOODS.size():
		page.get_node("Row%d/Count" % i).text = "× %d" % s.items.get(farm.GOODS[i], 0)
	page.get_node("Coins").text = "Ví    %d xu" % s.coins
	var bonus := s.bonus_fish * FarmSession.FIELD_BONUS
	page.get_node("Bonus").text = "Đã gồm %d xu thưởng câu ruộng" % bonus if bonus else "Chưa nhận thưởng câu ruộng"
	page.get_node("Tip").add_theme_color_override("font_color", RUST if farm.restart_trial else LEAF)
	if farm.restart_trial:
		page.get_node("Tip").text = "Chơi lại sẽ thay kết quả của riêng vườn thử này."
		page.get_node("Keys").text = "Enter   Xác nhận chơi lại               Esc   Giữ kết quả"
	else:
		page.get_node("Tip").text = "Rau và cá chưa bán không tính vào ví."
		page.get_node("Keys").text = "Enter   Chơi lại mẫu này               Esc   Về menu" if farm.in_trial else "Enter   Thử lại ngày mưa               Esc   Thoát game"

func _message(page: Panel, p: Vector2i) -> void:
	page.get_node("Title").text = farm.panel
	page.get_node("Keys").text = "E   /   Enter   /   Esc      Đóng bảng"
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
				page.get_node("Info").text = "Vườn thử   ·   " + farm.TRIAL_NAMES[farm.trial_row]
				page.get_node("Status").text = "Vườn sẽ tính giờ nghỉ từ lúc rời đi."
				page.get_node("Keys").text = "E   Lưu và về menu       Esc   Tiếp tục chơi"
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
	page.get_node("Info").text = line
	page.get_node("Status").text = status

func _seeds(page: Panel) -> void:
	page.get_node("Right").text = farm.board.targets[farm.cell + farm.facing]
	_select(page, farm.seed_row)
	for i: int in farm.SEED_CHOICES.size():
		var seed: StringName = farm.SEED_CHOICES[i]
		var crop: StringName = FarmSession.SEEDS[seed]
		var stock: int = farm.session.items.get(seed, 0)
		var row := page.get_node("Row%d" % i)
		row.get_node("Count").text = str(stock)
		row.get_node("Count").add_theme_color_override("font_color", LEAF if stock else RUST)
		row.get_node("Stages").text = str(Garden.STAGES[crop])
		row.get_node("Yield").text = "%d %s" % [Garden.SPRING_YIELD[crop], "củ" if crop == &"carrot" else "bắp"]
	var available: bool = farm.session.items.get(farm.SEED_CHOICES[farm.seed_row], 0) > 0
	page.get_node("Tip").text = "Mưa đã cấp đủ nước" if farm.session.day == 2 else "Sau khi gieo, chọn bình tưới bằng phím 2 rồi nhấn Space."
	page.get_node("Keys").text = "W/S   Chọn hạt         %s         Esc   Hủy" % ("Enter   Gieo 1 hạt" if available else "Hết hạt · Mua ở sạp")

func _market(page: Panel) -> void:
	page.get_node("Right").text = "%d xu" % farm.session.coins
	for i: int in farm.GOODS.size():
		var key: StringName = farm.GOODS[i]
		var buy := FarmSession.BUY.has(key)
		var price: int = FarmSession.BUY[key] if buy else FarmSession.SELL[key]
		var row := page.get_node("Row%d" % i)
		row.get_node("Selected").visible = i == farm.market_row
		row.get_node("Price").text = "%d xu" % price
		row.get_node("Count").text = str(farm.session.items.get(key, 0))
		page.get_node("Order/Icon%d" % i).visible = i == farm.market_row
		if i == farm.market_row:
			_order(page.get_node("Order"), key, price, buy)

func _order(order: Panel, item: StringName, price: int, buying: bool) -> void:
	var total: int = price * farm.quantity
	var stock: int = farm.session.items.get(item, 0)
	var balance: int = farm.session.coins + (-total if buying else total)
	order.get_node("Name").text = ("Mua " if buying else "Bán ") + farm.NAMES[item].to_lower()
	order.get_node("Quantity").text = "Số lượng     %d" % farm.quantity
	order.get_node("Total").text = ("Trả  %d xu" if buying else "Nhận  %d xu") % total
	order.get_node("Total").add_theme_color_override("font_color", RUST if buying else LEAF)
	var warning := ""
	if buying and balance < 0:
		warning = "Thiếu %d xu" % -balance
	elif not buying and farm.quantity > stock:
		warning = "Không đủ hàng"
	order.get_node("Balance").text = "Số dư mới   %d xu" % balance if warning == "" else ""
	order.get_node("Action").color = LEAF if warning == "" else RUST
	order.get_node("Action/Text").text = "Enter   Xác nhận" if warning == "" else warning
