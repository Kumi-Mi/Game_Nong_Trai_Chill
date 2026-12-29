extends Control
## Giao diện đọc trạng thái, không thực hiện giao dịch.
const FarmSession := preload("res://farm_session.gd")
const Garden := preload("res://garden.gd")
const FishingCast := preload("res://fishing_cast.gd")
const INK := Color("203d34")
const PAPER := Color("fff6d9")
const GOLD := Color("ffcf65")
const RUST := Color("984428")
const LEAF := Color("356643")
const Calendar := FarmSession.Calendar
const FishBook := FarmSession.FishBook
const MOISTURE := {
	&"dry": "Đất khô", &"moist": "Đủ ẩm", &"pending": "Chờ chọn nước", &"flooded": "Ngập nước",
	&"cold": "Đất lạnh", &"covered": "Đã phủ rơm", &"hardy": "Tự chịu rét"
}
var farm: Node
const QuickView := preload("res://quick_view.gd")
var quick_view: QuickView

func clear_at(point: Vector2) -> bool:
	return quick_view.clear_at(point)

var _active: Panel
@onready var _title: String = $HUD/Title/Name.text

func bind(controller: Node) -> void:
	farm = controller
	for page: Panel in $Dialogs.get_children():
		page.hide()
		if page.has_node("Close"):
			page.get_node("Close").pressed.connect(farm.command.bind(&"back"))
	$Dialogs/Results/Submit.pressed.connect(farm.command.bind(&"confirm"))
	$Dialogs/Save/Submit.pressed.connect(farm.command.bind(&"confirm"))
	$Dialogs/Message/Improve.pressed.connect(farm.use_soil_button)
	$Dialogs/TraderShop.ordered.connect(farm.buy_offer)
	$Dialogs/Seeds/Soil.pressed.connect(farm.show_soil)
	$Dialogs/Message/Return.pressed.connect(farm.command.bind(&"interact"))
	for page: Panel in [$Dialogs/Home, $Dialogs/Gate, $Dialogs/Seeds, $Dialogs/Fill, $Dialogs/PlantTree, $Dialogs/Uproot, $Dialogs/Upgrade, $Dialogs/Trials]:
		for i in (farm.SEED_CHOICES.size() if page == $Dialogs/Seeds else 2):
			page.get_node("Row%d/Pick" % i).pressed.connect(_choose_row.bind(page, i))
	for strip: Control in [$HUD/Hints/Bar, $Dialogs/Bag/Tools]:
		for slot: Button in strip.get_children():
			slot.pressed.connect(farm.select_tool.bind(slot.get_index()))
	$Dialogs/Bag.bind(farm.BAG_ITEMS)
	quick_view = QuickView.new(farm,$Dialogs/Bag,$HUD/Hints/Bar)
	$Dialogs/Bag/Meals.visible = farm.session.continuous
	$Dialogs/Contributions.bind(farm)
	$Dialogs/FishBook/Page.pressed.connect(_turn_book)
	$Dialogs/Seeds/Page.pressed.connect(_turn_seeds)
	$Dialogs/Shop/Orchard.pressed.connect(_toggle_orchard)
	$Dialogs/PlantTree/Switch.pressed.connect(farm.switch_tree)
	$Dialogs/Shop/OldPier.pressed.connect(farm.toggle_contributions)
	$Dialogs/Bag/Book.pressed.connect(farm.toggle_book)
	$Dialogs/FishBook/Pin.pressed.connect(farm.command.bind(&"confirm"))
	$Dialogs/FishBook/Weed.pressed.connect(farm.request_weed)
	$Dialogs/Weed/Accept.pressed.connect(farm.accept_weed)
	for i in FishBook.SPECIES.size():
		$Dialogs/FishBook.get_node("Row%d" % i).pressed.connect(_choose_row.bind($Dialogs/FishBook,i))
	for i: int in farm.GOODS.size():
		$Dialogs/Shop.get_node("Row%d/Pick" % i).pressed.connect(_choose_row.bind($Dialogs/Shop, i))
	$HUD/Hints/Bag.pressed.connect(farm.command.bind(&"bag"))
	$HUD/Pause.pressed.connect(farm.command.bind(&"back"))
	$HUD/Map.pressed.connect(farm.toggle_map)
	$Dialogs/Shop/UpgradeHint/Pick.pressed.connect(farm.command.bind(&"water"))
	$Dialogs/Shop/Order/Minus.pressed.connect(farm.command.bind(&"walk_left"))
	$Dialogs/Shop/Order/Plus.pressed.connect(farm.command.bind(&"walk_right"))
	$Dialogs/Shop/Order/Action/Pick.pressed.connect(farm.command.bind(&"confirm"))

func _turn_book() -> void:
	_choose_row($Dialogs/FishBook,0 if farm.book_row >= 4 else 4)

func _turn_seeds() -> void:
	farm.seed_row = 0 if farm.seed_row >= 5 else 5
	refresh()

func _choose_row(page: Panel, index: int) -> void:
	if page == $Dialogs/FishBook:
		farm.book_row = index
	elif page == $Dialogs/Shop:
		farm.market_row = index
		farm.quantity = 1
	elif page == $Dialogs/Seeds:
		farm.seed_row = index
		farm.command(&"confirm")
		return
	else:
		farm.command(&"walk_up" if index == 0 else &"walk_down")
		if _active == page:
			farm.command(&"confirm")
		return
	refresh()

func scroll_list(point: Vector2, down: bool) -> bool:
	if not _active or not _active.get_global_rect().has_point(point):
		return false
	if _active == $Dialogs/Bag:
		$Dialogs/Bag.change_group(1 if down else -1)
	elif _active in [$Dialogs/Shop, $Dialogs/Seeds, $Dialogs/FishBook] or (
			_active == $Dialogs/Contributions and not $Dialogs/Contributions/Swap.visible and not $Dialogs/Contributions/Design.visible):
		farm.command(&"walk_down" if down else &"walk_up")
	else:
		return false
	return true

func update_effects() -> void:
	_timer($HUD/Soup,farm.session.soup_seconds)
	_timer($HUD/Stew,farm.session.stew_seconds)

func _timer(panel: Panel, seconds: float) -> void:
	panel.visible = seconds > 0
	if seconds > 0:
		panel.get_node("Time").text = FarmSession.Recipes.duration(seconds)
		panel.modulate.a = 0.72 if seconds <= 10 and ceili(seconds) % 2 else 1.0

func refresh() -> void:
	var s: FarmSession = farm.session
	update_effects()
	$HUD/Visit.visible = s.continuous and s.trader.active()
	$HUD.visible = not s.finished or farm.save_message != ""
	if $HUD.visible:
		_fish_pin(s)
		var clock := $HUD/Clock
		var rain := s.raining
		clock.get_node("Sun").visible = not rain and s.weather != Calendar.COLD
		clock.get_node("Sun").self_modulate = Color("ff9056") if s.weather == Calendar.DROUGHT else Color.WHITE
		clock.get_node("Frost").visible = s.weather == Calendar.COLD
		clock.get_node("Cloud").visible = rain
		clock.get_node("Day").text = _date_text(s)
		clock.get_node("Time").text = _time_text()
		clock.get_node("Weather").text = s.weather
		clock.get_node("Elapsed").size.x = floorf(clock.get_node("Track").size.x * (s.minute_of_day - 360) / 960.0)
		$HUD/Title/Name.text = "Thử · " + farm.TRIAL_NAMES[farm.trial_row] if farm.in_trial else _title
		$HUD/Title.visible = not s.continuous
		$HUD/Map.visible = s.continuous and not farm.get_node("Interior").visible
		$HUD/Map.text = "Theo chân" if farm._overview else "Toàn vườn"
		$HUD/Map.disabled = farm.panel != "" or s.line != null
		$HUD/Levels.visible = $HUD/Map.visible and farm._overview and not $HUD/Map.disabled
		$HUD/Tool/Name.text = ["Tay không","Cuốc","Bình tưới","Cần tre","Cào đất","Rìu","Hàng rào"][farm.tool + 1]
		$HUD/Tool/Fence.visible = farm.tool == 5
		if farm.tool == 1 and s.wide_can:
			$HUD/Tool/Name.text = "Bình 3 ô"
		$HUD/Tool/Axe.visible = farm.tool == 4
		$HUD/Tool/Rake.visible = farm.tool == 3
		$HUD/Tool/Hand.visible = farm.tool < 0
		$HUD/Tool/Hoe.visible = farm.tool == 0
		$HUD/Tool/Water.visible = farm.tool == 1
		$HUD/Tool/Rod.visible = farm.tool == 2
		$HUD/Tool/Coins.text = str(s.coins) if s.coins < 100000 else "99k+"
		for strip: Control in [$HUD/Hints/Bar, $Dialogs/Bag/Tools]:
			for slot: Button in strip.get_children():
				slot.set_pressed_no_signal(slot.get_index() == farm.tool + 1)
				slot.disabled = s.line != null or farm._working() or (not s.continuous and slot.get_index() > 3)
		if s.continuous:
			quick_view.refresh($HUD/Tool)
		var message: String = farm.notice
		var warning := _drain_warning()
		if warning != "" and farm.panel == "":
			message = "Dì Mận cảm ơn!   ·   Tự xả sau %s" % _remaining_time(farm.get_node("Ground").drain_at) if message == farm.THANKS else warning
		$HUD/Notice.visible = message != "" and s.line == null
		$HUD/Notice/Text.text = message
		$HUD/Hints.visible = farm.panel == ""
		$HUD/Pause.visible = $HUD/Hints.visible
		$HUD/Pause.text = "Ⅱ" if s.line == null else "Hủy câu"
		$HUD/Pause.tooltip_text = "Tạm dừng" if s.line == null else ""
		if s.line != null:
			_fishing_hints(s.line)
		elif $HUD/Hints.visible:
			_hints()
	$Bite.visible = s.line != null and s.line.biting and farm.panel == ""
	if $Bite.visible:
		var line: FishingCast = s.line
		var track: ColorRect = $Bite/Track
		$Bite/Time.visible = line.guided
		$Bite/Green.visible = not line.guided
		$Bite/Needle.visible = not line.guided
		if line.guided:
			$Bite/Prompt.text = "Cá cắn!   Giật ngay!"
			$Bite/Time.size.x = track.size.x * (1.0 - line.needle)
		else:
			$Bite/Prompt.text = "Giật ngay!" if line.in_green else "Canh vùng xanh"
			$Bite/Green.position.x = track.position.x + track.size.x * line.green_start
			$Bite/Green.size.x = track.size.x * line.green_width
			$Bite/Needle.position.x = track.position.x + track.size.x * line.needle - $Bite/Needle.size.x / 2
	if _active:
		_active.hide()
	_active = _dialog()
	if _active:
		_active.show()
	queue_redraw()

func covers(point: Vector2) -> bool:
	for control: Control in $HUD.get_children():
		if control == $HUD/Levels:
			for label: Label in control.get_children():
				if label.is_visible_in_tree() and label.get_global_rect().has_point(point):
					return true
			continue
		if control.visible and control.get_global_rect().has_point(point):
			return true
	return false

func _draw() -> void:
	if farm == null:
		return
	if not $HUD.visible:
		draw_rect(Rect2(0,0,640,360), Color("0e273399"))
		return
	draw_set_transform_matrix(get_viewport().canvas_transform)
	var line: FishingCast = farm.session.line
	if line != null:
		_fishing(line)
	if _active:
		draw_set_transform_matrix(Transform2D.IDENTITY)
		draw_rect(Rect2(0,0,640,360), Color("0e273379"))
		if _active == $Dialogs/Weed:
			draw_set_transform_matrix(get_viewport().canvas_transform)
			var plot := Rect2(Vector2((farm.cell + farm.facing) * 16),Vector2(16,16))
			draw_rect(plot.grow(2),INK,false,2)
			draw_rect(plot,GOLD,false,2)
	elif line == null and farm.aiming_outside() and farm.tool == 1 and farm.session.wide_can:
		for cell: Vector2i in farm.session.water_targets(farm.cell + farm.facing, farm.facing):
			var tile := Rect2(Vector2(cell * 16), Vector2(16,16))
			draw_rect(tile.grow(1), INK, false, 1)
			draw_rect(tile, Color("96f5ff"), false, 1.5)
	elif line == null and farm.aiming_outside() and farm.at_field_bank():
		if farm.session.can_fish(farm.cell, farm.facing):
			draw_rect(Rect2(Vector2(farm.session.nearest_field() * 16), Vector2(16,16)), GOLD, false, 1.5)
	elif line == null and farm.target() == FarmSession.Trader.TITLE:
		return # Không vẽ viền ô ngang mặt người bán.
	elif line == null and (farm.target() != "" or (farm.aiming_outside() and (farm.tool in [3,4,5] or _tree_aim()))):
		var p: Vector2i = farm.cell + farm.facing
		var rect := Rect2(Vector2(p*16), Vector2(16,16))
		draw_rect(rect.grow(1), INK, false, 1)
		var blocked: bool = farm.tool == 3 and farm.rake_hint() != ""
		if farm.tool == 5:
			blocked = farm.session.fence_reason(p) != ""
		elif farm.tool == 4:
			blocked = not farm.board.trees.has(p) or farm.board.trees[p].is_apple() or not farm.board.trees[p].mature()
		elif farm.tool < 0 and _tree_aim() and not farm.board.trees.has(p):
			blocked = farm.session.tree_site(p, StringName(farm.selected) if farm.selected != "" else farm.session.default_tree()) != ""
		draw_rect(rect, Color("f07856") if blocked else GOLD, false, 1.5)
		draw_rect(rect.grow(-1), Color("ffed811c"))
		# Hai góc sáng vẫn thấy được khi vành nón che nửa ô phía trên.
		for x in [0,12]:
			draw_rect(Rect2(rect.position + Vector2(x,0),Vector2(4,2)),PAPER)
			draw_rect(Rect2(rect.position + Vector2(x if x == 0 else 14,0),Vector2(2,4)),PAPER)

func _tree_aim() -> bool:
	var p: Vector2i = farm.cell + farm.facing
	if farm.tool < 0 and farm.selected != "":
		return farm.selected in ["forest_seed","apple_tree"] and not farm.board.targets.has(p)
	return farm.board.trees.has(p) or (farm.tool < 0 and (farm.session.items.has(&"forest_seed") or farm.session.items.has(&"apple_tree")) and not farm.board.targets.has(p))

func _hints() -> void:
	var name_here: String = farm.target()
	if farm.get_node("Interior").visible:
		$HUD/Hints/Action.text = name_here if name_here != "" else "Trong nhà"
		$HUD/Hints/Detail.text = "Giường trái   ·   Bếp phải   ·   Cửa dưới" if farm.session.continuous else "Giường bên trái   ·   Cửa phía dưới"
		return
	var p: Vector2i = farm.cell + farm.facing
	if farm.tool < 0 and farm.selected != "":
		var key: String = farm.selected
		$HUD/Hints/Action.text = quick_view.title(key)
		var detail := "Chuột phải để tương tác"
		if key in FarmSession.SEEDS:
			detail = "Gieo trên đất đã cuốc"
		elif key in ["forest_seed","apple_tree"]:
			detail = "Trồng trên cỏ trống"
		elif key == "compost":
			detail = "Bón cho rau mùa chưa chín"
		elif key.begins_with("meal"):
			detail = "Bấm ô cạnh bên để ăn"
		$HUD/Hints/Detail.text = detail
		return
	if farm.tool == 5:
		var why: String = farm.session.fence_reason(p)
		$HUD/Hints/Action.text = "Tháo rào   ·   +2 gỗ" if farm.board.fences.has(p) else ("Tháo rào" if farm.board.has_fence(p) else "Dựng rào   ·   2 gỗ")
		$HUD/Hints/Detail.text = why if why != "" else ("Chuột phải để tháo" if farm.board.has_fence(p) else "Trong túi   ·   %d gỗ" % farm.session.items.get(&"wood", 0))
		return
	if farm.session.weed.occupies(p) and not farm.at_field_bank():
		$HUD/Hints/Action.text = "Bèo   ·   " + farm.NAMES[farm.session.weed.fish]
		$HUD/Hints/Detail.text = "Đã nhận cá   ·   Bèo tan sáng mai" if farm.session.weed.used else "Tự giật ở cầu tre hôm nay   ·   Bèo tan sáng mai"
		return
	if farm.tool == 2 and farm.session.continuous and (farm.at_field_bank() or Garden.lakeside(farm.cell)):
		_rod_hints()
		return
	if farm.aiming_outside() and farm.tool == 1 and farm.session.wide_can:
		var count: int = farm.session.water_targets(p, farm.facing).size()
		if count:
			$HUD/Hints/Action.text = "Tưới %d ô" % count
			$HUD/Hints/Detail.text = "Nhắm các ô viền xanh"
			return
	if farm.board.trees.has(p) and farm.tool != 3:
		var tree: Garden.ForestTree = farm.board.trees[p]
		$HUD/Hints/Action.text = ("Chặt" if farm.tool == 4 else "Chọn rìu") if tree.mature() else "Cây non"
		if tree.is_apple():
			$HUD/Hints/Action.text = "Hái táo" if tree.fruit > 0 else "Bứng táo"
		$HUD/Hints/Detail.text = tree.detail()
		return
	if farm.tool == 4 and name_here == "":
		$HUD/Hints/Action.text = "Rìu"
		$HUD/Hints/Detail.text = "Bấm vào thân cây bên cạnh"
		return
	if name_here == FarmSession.Trader.TITLE:
		$HUD/Hints/Action.text = name_here
		$HUD/Hints/Detail.text = "Xem hàng tại bến"
		return
	if farm.tool < 0 and _tree_aim():
		var why: String = farm.session.tree_site(p, farm.session.default_tree())
		$HUD/Hints/Action.text = "Trồng cây"
		$HUD/Hints/Detail.text = "Chọn cây để trồng   ·   Cây sẽ chặn lối" if why == "" else why
		return
	if farm.tool == 3:
		var reason: String = farm.rake_hint()
		var existing: bool = farm.board.plots.has(p)
		$HUD/Hints/Action.text = "Cào đất" if reason != "" else ("Lấp luống" if existing else "Cào đất")
		if reason != "":
			$HUD/Hints/Detail.text = reason
		elif existing:
			$HUD/Hints/Detail.text = "Lấp luống trống   ·   Cỏ hồi sau 2 phút"
		else:
			var elevation := "Bãi thấp" if farm.board.land.is_low(p) else "Bờ cao"
			$HUD/Hints/Detail.text = elevation + ("   ·   Dễ ngập" if farm.board.land.is_low(p) else "")
		return
	if name_here != "":
		var heading := "Vào nhà" if p == Garden.HOME else name_here
		if farm.board.plots.has(p):
			var plot: Garden.Plot = farm.board.plots[p]
			if plot.locked_yield > 0:
				heading = "Thu hoạch"
			elif not plot.tilled:
				heading = "Cuốc đất"
			elif plot.can_sow(farm.session.day, farm.session.gate):
				heading = "Chọn hạt"
			elif plot.needs_cover(farm.session.day):
				heading = "Phủ rơm"
			elif plot.needs_water(farm.session.day, farm.session.gate):
				heading = "Tưới"
		var detail := "Thu mua món đã nấu" if name_here == farm.Kitchen.CHEF else _detail(p)
		if farm.session.continuous and farm.board.plots.has(p):
			var plant: Garden.Plot = farm.board.plots[p]
			if plant.ripe_at:
				detail += "   ·   Còn %s" % _remaining_time(plant.ripe_at)
			elif plant.crop != &"" and not plant.locked_yield:
				var left: int = plant.steps() - plant.progress
				var seconds := ceili(FarmSession.DAY_SECONDS - farm.session.active_seconds)
				detail += "   ·   Còn %d bước   ·   Bước tới %02d:%02d" % [left,floori(seconds/60.0),seconds%60]
			elif plant.crop == &"" and farm.session.weed_reason(p) == "":
				detail += "   ·   Có thể thả bèo"
		if farm.tool == 2 and farm.session.can_fish(farm.cell, farm.facing):
			heading = "Thả cần"
			if p == Garden.FISHING:
				detail = "Chọn mặt nước để thả câu"
			else:
				detail = "Bờ câu ruộng   ·   " + detail
		$HUD/Hints/Action.text = heading
		$HUD/Hints/Detail.text = detail
	else:
		if farm.tool == 2 and Garden.lakeside(farm.cell):
			$HUD/Hints/Action.text = "Thả câu"
			$HUD/Hints/Detail.text = "Chọn mặt hồ   ·   Tầm ném tối đa 6 ô"
			return
		if farm.tool == 2 and farm.session.continuous:
			$HUD/Hints/Action.text = "Ngoài tầm câu"
			$HUD/Hints/Detail.text = "Đến cầu tre, bờ hồ hoặc bờ ruộng ngập"
			return
		var place := ""
		if farm.cell.y >= 16 and farm.cell.x in range(26,29):
			place = "Chú Hải ở bến" if farm.session.trader.active() else "Bến thuyền · Chưa mở"
		if farm.session.continuous and place == "":
			place = "Bãi thấp" if farm.board.land.is_low(farm.cell) else "Bờ cao"
		$HUD/Hints/Action.text = place if place != "" else "Nông trại"
		$HUD/Hints/Detail.text = ""

func _rod_hints() -> void:
	var s: FarmSession = farm.session
	var action: Label = $HUD/Hints/Action
	var detail: Label = $HUD/Hints/Detail
	if farm.at_field_bank():
		action.text = "Bờ câu ruộng"
		if s.can_fish(farm.cell, farm.facing):
			action.text = FishBook.ZONES.field
			detail.text = "Chọn ô ngập trong %d ô" % FarmSession.CAST_RANGE
		elif s.gate == &"hold":
			detail.text = "Ngoài tầm   ·   Cần luống ngập trong %d ô hoặc ra hồ" % FarmSession.CAST_RANGE
		elif s.raining and s.gate == &"" and s.garden.lowland_count() > 0:
			detail.text = "Ruộng chỉ ngập khi chọn Giữ nước ở cống"
		else:
			detail.text = "Chưa có ruộng ngập   ·   Ra hồ hoặc cầu tre để câu"
		return
	var zone: String = FishBook.ZONES.pier if Garden.PIER.has_point(farm.cell) else FishBook.ZONES.lake
	action.text = zone + "   ·   Thả câu"
	detail.text = "Chọn mặt nước trống   ·   Tầm ném tối đa %d ô" % FarmSession.CAST_RANGE
	if s.weed.active():
		var species: String = farm.NAMES[s.weed.fish]
		if not s.targeting_weed():
			detail.text = "Bèo nhắm %s tại cầu tre · %s" % [species,FishBook.hours(FishBook.SPECIES.find(s.weed.fish))]
			return
		detail.text = "Bèo   ·   Tự giật để nhận %s một lần" % species if Garden.PIER.has_point(farm.cell) else "Bèo nhắm %s chỉ có tác dụng ở cầu tre" % species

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
	if line.elapsed >= 0.46:
		var phase := fposmod(line.elapsed * (2.5 if line.biting else 0.85), 1.0)
		_ripple(line.water, phase)
		if line.biting:
			_ripple(line.water, fposmod(phase + 0.5, 1.0))

func _fishing_hints(line: FishingCast) -> void:
	var hint := "Chờ cá cắn hẳn…"
	if line.biting:
		hint = "Giật ngay!" if line.guided or line.in_green else "Giật khi kim vào vùng xanh"
	var info: String = FishBook.ZONES[line.zone]
	if not farm.session.playable:
		info += "   ·   Lượt cuối ngày"
	elif line.zone == "pier" and farm.session.weed.active() and line.fish == farm.session.weed.fish:
		info += "   ·   Bèo nhắm " + farm.NAMES[farm.session.weed.fish]
	elif line.field:
		var remaining: int = FarmSession.FIELD_BONUS_LIMIT - farm.session.bonus_fish
		info += "   ·   Còn %d lượt thưởng" % remaining
	elif line.guided:
		info += "   ·   Lượt đầu có hỗ trợ"
	$HUD/Hints/Action.text = hint
	$HUD/Hints/Detail.text = info

func _detail(p: Vector2i) -> String:
	var s: FarmSession = farm.session
	if s.garden.plots.has(p):
		var surface := s.garden.plots[p].surface(s.day, s.gate)
		return s.garden.detail(p, MOISTURE[surface]) + ("  ·  Phù sa +1" if s.garden.plots[p].silt else "")
	if p == Garden.GATE and s.gate != &"":
		return "Đã giữ nước   ·   Bãi thấp ngập" if s.gate == &"hold" else "Đã xả nước   ·   Bãi thấp đủ ẩm"
	if p == Garden.FISHING:
		return "Dùng cần tre để câu cá"
	return s.garden.detail(p)

func _drain_warning() -> String:
	var deadline: int = farm.get_node("Ground").drain_at
	if deadline == 0:
		return ""
	return "Cà chua bãi thấp   ·   Tự xả sau %s" % _remaining_time(deadline)

func _remaining_time(deadline: int) -> String:
	var seconds := maxi(0,deadline - maxi(farm.crop_time,farm.session.last_utc))
	return "%02d:%02d" % [floori(seconds / 60.0),seconds % 60]

func _date_text(s: FarmSession) -> String:
	if not s.continuous:
		return "%s  ·  Ngày %d" % [s.season, s.day_of_month]
	var format := "%s · Ngày %d · Tháng %d" if s.month < 100 else "%s · %d/%d"
	return format % [s.season, s.day_of_month, s.month]

func _time_text() -> String:
	var minute: int = farm.session.minute_of_day
	return "%02d:%02d" % [floori(minute / 60.0), minute % 60]

func _dialog() -> Panel:
	if farm.save_message != "":
		$Dialogs/Save/Title.text = farm.panel
		$Dialogs/Save/Info.text = farm.save_message
		$Dialogs/Save/Submit.text = farm.save_submit
		$Dialogs/Save/Submit.visible = farm.save_submit != ""
		$Dialogs/Save/Close.text = farm.save_cancel
		return $Dialogs/Save
	if farm.session.finished:
		if farm.trial_menu:
			_select($Dialogs/Trials, farm.trial_row)
			return $Dialogs/Trials
		_results($Dialogs/Results)
		return $Dialogs/Results
	if farm.panel == "":
		return null
	if farm.panel == FarmSession.Trader.TITLE:
		$Dialogs/TraderShop.refresh()
		return $Dialogs/TraderShop
	if farm.panel in [farm.Kitchen.STOVE, farm.Kitchen.CHEF, farm.Kitchen.BAG]:
		farm.kitchen.refresh()
		return farm.kitchen
	if farm.panel == "Giường":
		_home($Dialogs/Home)
		return $Dialogs/Home
	if farm.CONFIRM_WORK.has(farm.panel):
		var page: Panel = {&"fill": $Dialogs/Fill, &"plant_tree": $Dialogs/PlantTree, &"uproot": $Dialogs/Uproot}[farm.CONFIRM_WORK[farm.panel]]
		if page == $Dialogs/PlantTree:
			var apple: bool = farm.tree_seed == &"apple_tree"
			var both: bool = farm.session.items.has(&"forest_seed") and farm.session.items.has(&"apple_tree")
			$Dialogs/PlantTree/Switch.visible = both
			$Dialogs/PlantTree/Switch.text = "Chọn hạt rừng" if apple else "Chọn táo"
			$Dialogs/PlantTree/Right.visible = not both
			$Dialogs/PlantTree/Right.text = "1 cây táo" if apple else "1 hạt rừng"
			$Dialogs/PlantTree/Title.text = "Trồng táo?" if apple else "Trồng cây rừng?"
			$Dialogs/PlantTree/Summary.text = "Hạ và Thu   ·   2 quả/ngày, giữ tối đa 6 quả." if apple else "Cây lớn sau 3 đêm hoặc 12 giờ nghỉ."
			$Dialogs/PlantTree/Info.text = "Trồng lại cây đã bứng trước, giữ nguyên tuổi." if apple and not farm.session.apple_ages.is_empty() else "Cây chặn lối ngay. Lớn sau 3 đêm hoặc 12 giờ nghỉ."
		elif page == $Dialogs/Uproot:
			var apple: bool = farm.board.trees[farm.cell + farm.facing].is_apple()
			$Dialogs/Uproot/Title.text = "Bứng táo?" if apple else "Nhổ cây non?"
			$Dialogs/Uproot/Right.text = "1 cây táo" if apple else "1 hạt rừng"
			$Dialogs/Uproot/Summary.text = "Cây giữ nguyên tuổi khi chuyển vào túi." if apple else "Bạn sẽ nhận lại hạt. Cây non chưa cho gỗ."
			$Dialogs/Uproot/Info.text = "Cây ngừng lớn và ra quả đến khi trồng lại." if apple else "Nếu trồng lại, cây sẽ lớn từ đầu."
			$Dialogs/Uproot/Row1/Name.text = "Bứng về túi" if apple else "Nhổ và lấy lại hạt"
		_select(page, int(farm.work_selected))
		return page
	if farm.panel == farm.board.targets[Garden.GATE]:
		_gate($Dialogs/Gate)
		return $Dialogs/Gate
	if farm.seed_row >= 0:
		_seeds($Dialogs/Seeds)
		return $Dialogs/Seeds
	if farm.market_row >= 0:
		if farm.panel == farm.CONTRIBUTIONS:
			$Dialogs/Contributions.refresh()
			return $Dialogs/Contributions
		if farm.panel == farm.UPGRADE:
			_upgrade($Dialogs/Upgrade)
			return $Dialogs/Upgrade
		_market($Dialogs/Shop)
		return $Dialogs/Shop
	if farm.panel == "Sổ cá":
		_fish_book($Dialogs/FishBook, farm.session)
		return $Dialogs/FishBook
	if farm.panel == "Thả bèo?":
		var page := $Dialogs/Weed
		var fish: StringName = FishBook.SPECIES[farm.book_row]
		page.get_node("Title").text = "%s   ·   Thả bèo ở ô %s?" % [farm.NAMES[fish], farm.cell + farm.facing]
		page.get_node("Info").text = "Cầu tre · %s · Tự giật một lần" % FishBook.hours(farm.book_row) if fish in FishBook.TIMED else "Tự giật ở cầu tre hôm nay để nhận đúng loài một lần."
		page.get_node("Cursor").position.x = page.get_node("Accept" if farm.work_selected else "Close").position.x
		return page
	if farm.panel == "Túi đồ":
		$Dialogs/Bag.refresh(farm.session)
		return $Dialogs/Bag
	_message($Dialogs/Message, farm.cell + farm.facing)
	return $Dialogs/Message

func _fish_pin(s: FarmSession) -> void:
	var fish := s.fish_book.pinned
	$HUD/FishPin.visible = s.continuous and fish != &"" and farm.panel == ""
	if not $HUD/FishPin.visible:
		return
	for i in FishBook.SPECIES.size():
		$HUD/FishPin.get_node("Fish%d" % i).visible = FishBook.SPECIES[i] == fish
	var hours := s.fish_book.window(fish,s.minute_of_day,true)
	$HUD/FishPin/Hours.text = "%s   ·   %s" % [farm.NAMES[fish],hours]

func _fish_book(page: Panel, s: FarmSession) -> void:
	var book := s.fish_book
	var index: int = farm.book_row
	var fish: StringName = FishBook.SPECIES[index]
	page.get_node("Page").text = "‹ Trang 2/2" if index >= 4 else "Trang 1/2 ›"
	page.get_node("Header/Progress").text = "Đã câu    %d / %d loài" % [book.first.size(),FishBook.SPECIES.size()]
	for i in FishBook.SPECIES.size():
		var species: StringName = FishBook.SPECIES[i]
		var row: Button = page.get_node("Row%d" % i)
		row.visible = (i >= 4) == (index >= 4)
		row.set_pressed_no_signal(i == index)
		row.get_node("Fish").modulate = Color.WHITE if book.first.has(species) else Color("455950")
		row.get_node("Name").text = farm.NAMES[species] if book.first.has(species) else "???"
	var detail := page.get_node("Detail")
	var known := book.first.has(fish)
	detail.get_node("Title").text = farm.NAMES[fish] if known else "Dấu cá"
	detail.get_node("Hint").text = "Mùa %s   ·   %s   ·   %s" % [FishBook.SEASONS[index],FishBook.hours(index),FishBook.WATER[index]] if known else "Gợi ý    ·    " + FishBook.WATER[index]
	if fish in FishBook.TIMED:
		var zones := "Hồ, cầu, ruộng" if fish == &"catfish" else "Hồ, cầu"
		detail.get_node("Hint").text = "%s · %s · %s · %s" % [zones,FishBook.hours(index),FishBook.SEASONS[index],FishBook.WATER[index]]
	detail.get_node("Hour").text = book.window(fish,s.minute_of_day) if known and book.first.size() >= FishBook.UNLOCK else ""
	var entry: Dictionary = book.first.get(fish,{})
	detail.get_node("When").text = "Ngày %d   ·   Tháng %d   ·   %s" % [Calendar.day_of_month(entry.day),Calendar.month(entry.day),FishBook.clock(entry.minute)] if known else "Chưa ghi nhận"
	detail.get_node("Where").text = "%s   ·   %s" % [FishBook.ZONES[entry.zone],entry.weather] if known else "Thử câu theo gợi ý ở trên."
	var stats: Dictionary = book.stats.get(fish,{})
	detail.get_node("Latest").text = ""
	if not stats.is_empty():
		detail.get_node("Title").text += "   ·   Lớn %d   ·   Hiếm %d" % [stats.large,stats.rare]
		detail.get_node("Latest").text = "Gần nhất %d/%d   ·   %s   ·   %s" % [Calendar.day_of_month(stats.day),Calendar.month(stats.day),FishBook.ZONES[stats.zone],FishingCast.GRADES[int(stats.grade)]]
	var pin: Button = page.get_node("Pin")
	var reason: String = farm.weed_hint()
	page.get_node("Weed").disabled = reason != ""
	if s.weed.active():
		reason = "Bèo ở ô %s   ·   %s   ·   Tự giật ở cầu tre hôm nay." % [s.weed.cell,farm.NAMES[s.weed.fish]]
	if s.weed.fish in FishBook.TIMED:
			reason = "Bèo · %s · Cầu tre %s" % [farm.NAMES[s.weed.fish],FishBook.hours(FishBook.SPECIES.find(s.weed.fish))]
	elif reason == "":
		reason = "Giữ ô %s đến sáng mai để nhắm %s ở cầu tre hôm nay." % [farm.cell + farm.facing,String(farm.NAMES[fish]).to_lower()]
	page.get_node("WeedTip").text = reason
	pin.disabled = true
	if book.first.size() < FishBook.UNLOCK:
		pin.text = "Câu 2 loài để mở ghim"
	elif not known:
		pin.text = "Chưa câu được"
	elif s.line != null:
		pin.text = "Đang thả câu"
	else:
		pin.disabled = false
		pin.text = "Bỏ ghim" if book.pinned == fish else "Ghim"

func _select(page: Panel, selected: int) -> void:
	page.get_node("Row0/Selected").visible = selected == 0
	page.get_node("Row1/Selected").visible = selected == 1

func _forecast(s: FarmSession) -> String:
	var dates: PackedStringArray = []
	for day in [s.day + 1, s.day + 2]:
		dates.append("%d/%d  %s" % [Calendar.day_of_month(day), Calendar.month(day), s.weather_on(day)])
	return "Dự báo    " + "    ·    ".join(dates)

func _home(page: Panel) -> void:
	var s: FarmSession = farm.session
	var last := not s.continuous and s.day == 2
	page.get_node("Right").text = "Ngày %d/%d  ·  %s" % [s.day_of_month, s.month, _time_text()]
	page.get_node("Summary").text = _forecast(s) if s.continuous else ("Đêm cuối   ·   Ngủ sẽ kết thúc lượt chơi" if last else "Dự báo ngày mai   ·   Mưa lớn")
	page.get_node("Summary").add_theme_color_override("font_color", RUST if last else LEAF)
	var tip := "Ngủ thêm 1 bước cho cây mùa. Cà chua đếm giờ thực."
	if last:
		tip = "Chưa chọn nước. Ngủ sẽ tự xả và lưu kết quả." if farm.session.gate == &"" else "Mở lại chỉ xem kết quả. Rau trên đất sẽ không tự bán."
	elif s.raining and s.gate == &"" and s.garden.lowland_count() > 0:
		tip = "Chưa chọn nước. Ngủ sẽ tự xả cho bãi thấp."
	page.get_node("Info").text = tip
	page.get_node("Row1/Name").text = "Ngủ và xem kết quả" if last else "Ngủ đến sáng mai"
	_select(page, int(farm.sleep_selected))

func _gate(page: Panel) -> void:
	var s: FarmSession = farm.session
	var limit := FarmSession.FIELD_BONUS_LIMIT
	var reward := FarmSession.FIELD_BONUS
	var choosing := s.raining and s.gate == &"" and s.garden.lowland_count() > 0
	var reachable := s.nearest_field() != Garden.BANK
	page.get_node("Right").text = "Bãi thấp   ·   Ngày %d" % s.day_of_month
	for part in ["Summary", "Row0", "Row1", "Cost", "Bonus", "Tip"]:
		page.get_node(part).visible = choosing
	page.get_node("Info").visible = not choosing
	if choosing:
		var preview := s.gate_preview()
		var tip := "Chỉ chốt một lần. Nếu chưa chọn, cuối ngày sẽ tự xả."
		if s.continuous:
			tip = ("Đã có phù sa, không cộng dồn." if s.silt else "Giữ nước để sáng mai có 1 phần phù sa.") + " Chưa chọn sẽ tự xả."
		if _drain_warning() != "":
			tip = _drain_warning()
		page.get_node("Tip").text = tip
		_select(page, int(farm.hold_selected))
		page.get_node("Row0/Count").text = str(preview.drain)
		page.get_node("Row1/Count").text = str(preview.hold)
		page.get_node("Row1/Info").text = "%d ô ngập, không thể gieo   ·   %s" % [preview.blocked, "Thêm bờ câu" if reachable else "Ngoài tầm câu"]
		page.get_node("Cost").text = "Giữ giảm %d sản phẩm   ·   %d xu theo giá hôm nay" % [preview.drain - preview.hold, preview.loss] if preview.loss else "Hai hướng cho sản lượng như nhau"
		page.get_node("Bonus").text = "Câu ở ruộng   ·   %d con đầu được %d xu/con, tối đa %d xu" % [limit, reward, reward * limit] if reachable else "Muốn câu ruộng, mở luống thấp trong 6 ô quanh bờ câu."
		return
	var held := s.gate == &"hold"
	var lines := [
		"Ngày mai mưa lớn", "Ngày mai hãy quay lại để chọn hướng nước.",
		"Xả   ·   Bãi thấp đủ ẩm, có thể gieo hạt.", "Giữ   ·   Mở câu ruộng. Lúa chịu ngập, cây khác giảm vụ." if s.continuous else "Giữ   ·   Ngập bãi, giảm sản lượng, mở điểm câu ruộng.",
		"", "Hết ngày mưa mà chưa chọn, cống sẽ tự xả."
	]
	if s.weather_on(s.day + 1) != Calendar.RAIN:
		lines[0] = s.weather
		lines[1] = "Chỉ chọn hướng nước vào ngày mưa lớn."
	if s.raining:
		var count := s.garden.lowland_count()
		lines = [
			"Đã giữ nước" if held else "Đã xả nước",
			"%d ô ngập, không thể gieo thêm." % count if held else "%d ô đủ ẩm, có thể gieo trên luống đã xới." % count,
			"Cây đã chín vẫn thu được. Bờ cao luôn đủ ẩm.",
			"Bờ câu ở lối giữa hai bãi thấp." if held and reachable else "Điểm câu ở cầu tre vẫn mở.",
			"Đã nhận %d xu thưởng   ·   Còn %d lượt" % [s.bonus_fish * reward, limit - s.bonus_fish] if held else "",
			"Đã chốt đến hết ngày."
		]
		if s.gate == &"":
			lines = ["Chưa có luống thấp", "Mở luống ở bãi thấp rồi quay lại chọn nước.", "Dùng cào để mở luống.", "", "Bạn vẫn có thể ra hồ câu cá.", ""]
	if s.silt:
		lines[5 if s.raining else 4] = "Có phù sa   ·   Gieo ở bãi thấp để thêm 1 sản phẩm."
	elif held and s.continuous:
		lines[5] = "Sáng mai nhận phù sa dù không câu cá."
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
	for i: int in farm.P0_GOODS.size():
		page.get_node("Row%d/Count" % i).text = "× %d" % s.items.get(farm.GOODS[i], 0)
	page.get_node("Coins").text = "Ví    %d xu" % s.coins
	var bonus := s.bonus_fish * FarmSession.FIELD_BONUS
	page.get_node("Bonus").text = "Đã gồm %d xu thưởng câu ruộng" % bonus if bonus else "Chưa nhận thưởng câu ruộng"
	page.get_node("Tip").add_theme_color_override("font_color", RUST if farm.restart_trial else LEAF)
	# Lần bấm thứ hai cùng chỗ sẽ giữ kết quả, tránh đặt lại vườn khi nhấp đúp.
	var submit := page.get_node("Submit") as Button
	var close := page.get_node("Close") as Button
	if (submit.position.x < close.position.x) == farm.restart_trial:
		var left := submit.position.x
		submit.position.x = close.position.x
		close.position.x = left
	if farm.restart_trial:
		page.get_node("Tip").text = "Chơi lại sẽ thay kết quả của riêng vườn thử này."
		submit.text = "Xác nhận chơi lại"
		close.text = "Giữ kết quả"
	else:
		page.get_node("Tip").text = "Rau và cá chưa bán không tính vào ví."
		submit.text = "Chơi lại mẫu này" if farm.in_trial else "Thử lại ngày mưa"
		close.text = "Về menu" if farm.in_trial else "Thoát game"

func _message(page: Panel, p: Vector2i) -> void:
	page.get_node("Title").text = farm.panel
	var improve: Button = page.get_node("Improve")
	improve.hide()
	page.get_node("Return").visible = farm.in_trial and farm.panel == "Tạm dừng"
	var line: String
	var session: FarmSession = farm.session
	var status := "%s  ·  Ngày %d  ·  %02d:%02d  ·  %s" % [
		session.season, session.day_of_month, floori(session.minute_of_day / 60.0),
		session.minute_of_day % 60, session.weather]
	match farm.panel:
		"Cầu tre":
			status = "Cá cắn, giật khi kim vào vùng xanh."
		"Tạm dừng":
			if farm.in_trial:
				page.get_node("Info").text = "Vườn thử   ·   " + farm.TRIAL_NAMES[farm.trial_row]
				page.get_node("Status").text = "Vườn sẽ tính giờ nghỉ từ lúc rời đi."
				return
			line = _forecast(session) if session.continuous else "Vườn đang nghỉ."
		_:
			line = _detail(p)
			if session.garden.plots.has(p):
				var plot := session.garden.plots[p]
				if plot.crop != &"" and plot.locked_yield == 0:
					var amount := plot.forecast(session.day, session.gate)
					var unit: String = Garden.Catalog.UNITS[plot.crop]
					if amount == 0:
						status = "Chờ chọn hướng nước tại cống"
					elif plot.ripe_at:
						status = "Dự kiến %d quả nếu giữ mức chăm hiện tại" % amount
					elif plot.progress + 1 == plot.steps():
						status = "Nếu hết ngày lúc này, cây sẽ cho %d %s" % [amount, unit]
					else:
						status = "Dự kiến %d %s nếu chăm đủ từ ngày mai" % [amount, unit]
				elif plot.lowland and session.gate == &"hold" and plot.crop == &"":
					status = "Ngập đến hết ngày, không thể gieo hạt"
				elif not plot.tilled:
					status = "Dùng cuốc để xới đất"
				elif plot.can_sow(session.day, session.gate):
					status = "Đất đã sẵn sàng để gieo"
				elif plot.crop == &"":
					status = "Cần xả nước trước khi gieo ở bãi thấp"
				if plot.fertilized:
					page.get_node("Title").text += "  ·  Đã bón"
				elif session.can_fertilize(p):
					improve.show()
					improve.disabled = false
					improve.text = "Bón phân  × %d" % session.trader.compost
				if plot.improved:
					page.get_node("Title").text += "  ·  Đất cấp 1"
				elif session.can_improve(p):
					var price := FarmSession.SOIL_PRICE
					improve.show()
					improve.disabled = session.coins < price
					improve.text = "Cải tạo  ·  %d xu" % price
					status = "Có %d xu  ·  +1 mỗi vụ chăm đủ, không ngập" % session.coins
	page.get_node("Info").text = line
	page.get_node("Status").text = status

func _seeds(page: Panel) -> void:
	var enriched: bool = farm.session.silt and farm.board.plots[farm.cell + farm.facing].lowland
	var improved: bool = farm.board.plots[farm.cell + farm.facing].improved
	page.get_node("Page").visible = farm.session.continuous
	page.get_node("Page").text = "‹ Trang 2/2" if farm.seed_row >= 5 else "Trang 1/2 ›"
	page.get_node("Soil").visible = farm.session.continuous
	page.get_node("Right").text = farm.board.targets[farm.cell + farm.facing] + (" · Cấp 1" if improved else "")
	var s: FarmSession = farm.session
	for i: int in farm.SEED_CHOICES.size():
		var seed: StringName = farm.SEED_CHOICES[i]
		var crop: StringName = FarmSession.SEEDS[seed]
		var stock: int = farm.session.items.get(seed, 0)
		var row := page.get_node("Row%d" % i)
		row.visible = ((i >= 5) == (farm.seed_row >= 5)) if s.continuous else i < 2
		row.get_node("Selected").visible = i == farm.seed_row
		row.get_node("Count").text = str(stock)
		row.get_node("Count").add_theme_color_override("font_color", LEAF if stock else RUST)
		var date: int = s.day + Garden.STAGES[crop]
		var season: String = Garden.Catalog.SEASON[crop]
		row.get_node("Stages").text = "02:00" if crop == &"tomato" else "%d/%d" % [Calendar.day_of_month(date), Calendar.month(date)]
		row.get_node("Season").text = season + (" +1" if season == s.season else "")
		row.get_node("Yield").text = "%d %s" % [Garden.Catalog.base_yield(crop,s.season) + int(enriched) + int(improved), Garden.Catalog.UNITS[crop]]
	var chosen: StringName = farm.SEED_CHOICES[farm.seed_row]
	var available: bool = s.items.get(chosen, 0) > 0
	var tip := "Dùng bình tưới sau khi gieo."
	if s.raining:
		tip = "Mưa đã cấp đủ nước."
	elif s.weather == Calendar.COLD:
		tip = "Bắp cải chịu rét. Cây khác cần phủ rơm."
	elif s.weather == Calendar.DROUGHT:
		tip = "Bãi thấp đã đủ ẩm." if farm.board.plots[farm.cell + farm.facing].lowland else "Ngô chịu hạn. Cây khác cần tưới."
	page.get_node("Tip").text = ("Dùng phù sa +1 · " if enriched else "") + tip
	page.get_node("Forecast").text = "Bí đỏ cần 3 lần lớn, vượt dự báo 2 ngày." if chosen == &"pumpkin_seed" else "Ngày thu dự kiến nếu ngủ mỗi đêm. Nghỉ có thể giúp chín sớm."
	if farm.seed_row >= 5:
		page.get_node("Forecast").text = "Lúa chịu ngập. Nho cho 2 lứa, lứa sau cần thêm 2 lần lớn."
	if chosen == &"tomato_seed":
		page.get_node("Forecast").text = "2 phút thực kể cả khi nghỉ. Chăm 1 lần. Ngập lúc chín giảm 1 quả."
	if not available:
		page.get_node("Tip").text = "Hết hạt   ·   Mua tại sạp Dì Mận"

func _upgrade(page: Panel) -> void:
	var s: FarmSession = farm.session
	_select(page, int(farm.work_selected))
	page.get_node("Right").text = "Có %d xu" % s.coins
	var action := "Nâng cấp   ·   %d xu   ·   Còn %d xu" % [FarmSession.CAN_PRICE, s.coins - FarmSession.CAN_PRICE]
	if s.harvested.size() < FarmSession.CAN_CROPS:
		action = "Cần tự thu 2 loại rau" if s.harvested.is_empty() else "Cần thu thêm một loại rau khác"
	elif s.coins < FarmSession.CAN_PRICE:
		action = "Thiếu %d xu" % (FarmSession.CAN_PRICE - s.coins)
	page.get_node("Row1/Name").text = action
	page.get_node("Row1/Pick").disabled = s.harvested.size() < FarmSession.CAN_CROPS or s.coins < FarmSession.CAN_PRICE

func _toggle_orchard() -> void:
	_choose_row($Dialogs/Shop, 0 if farm.market_row >= farm.SHOP_ORDER.size() else farm.SHOP_ORDER.size())

func _market(page: Panel) -> void:
	var orchard: bool = farm.market_row >= farm.SHOP_ORDER.size()
	$Dialogs/Shop/Orchard.visible = farm.session.continuous
	$Dialogs/Shop/Orchard.text = "‹ Trang 2/2" if orchard else "Trang 1/2 ›"
	page.get_node("OldPier").visible = farm.session.continuous
	page.get_node("Right").text = "%d xu" % farm.session.coins
	var hint := page.get_node("UpgradeHint")
	hint.visible = farm.session.continuous
	hint.get_node("Pick").visible = not farm.session.wide_can
	hint.text = "Đã có bình 3 ô" if farm.session.wide_can else "Nâng bình 3 ô   ·   %d xu" % FarmSession.CAN_PRICE
	for i: int in farm.GOODS.size():
		var key: StringName = farm.GOODS[i]
		var buy := FarmSession.BUY.has(key)
		var price: int = FarmSession.BUY[key] if buy else farm.session.sell_price(key)
		var row := page.get_node("Row%d" % i)
		row.visible = (i >= farm.SHOP_ORDER.size()) == orchard and (farm.session.continuous or i < farm.P0_GOODS.size())
		row.get_node("Selected").visible = i == farm.market_row
		row.get_node("Price").text = "%d xu" % price
		row.get_node("Count").text = str(farm.session.items.get(key, 0))
		page.get_node("Order/Icon%d" % i).visible = i == farm.market_row
		if i == farm.market_row:
			var note := "Giá cố định"
			if key == &"rice_seed":
				note = "Xuân · Chịu ngập\nChín sau 2 lần lớn"
			elif key == &"grape_seed":
				note = "Thu · Hai lứa\n3 rồi 2 lần lớn"
			elif key in FishBook.TIMED:
				note = FishBook.hours(FishBook.SPECIES.find(key))
			elif key == &"apple_tree":
				note = "3 đêm hoặc 12 giờ nghỉ\nRa quả Hạ và Thu"
			elif key == &"forest_seed":
				note = "Trồng trên cỏ trống\n3 đêm hoặc 12 giờ nghỉ"
			elif key == &"tomato_seed":
				note = "Vụ chính   Hạ\nChín sau 2 phút thực"
			elif Garden.STAGES.has(key) and key != &"tomato":
				note = "Giá chuẩn   %d xu\nHôm nay   %d xu" % [FarmSession.SELL[key], price]
			elif buy:
				var crop: StringName = FarmSession.SEEDS[key]
				note = "Vụ chính   %s\nChín sau %d lần lớn" % [Garden.Catalog.SEASON[crop], Garden.STAGES[crop]]
			if farm.session.continuous:
				var next: int = farm.session.trader.next_day
				var date := "%d/%d" % [FarmSession.Calendar.day_of_month(next),FarmSession.Calendar.month(next)]
				note += ("\nHải ở bến · Hẹn " if farm.session.trader.active() else "\nHải ghé bến ") + date
			page.get_node("Pricing").text = note
			_order(page.get_node("Order"), key, price, buy)

func _order(order: Panel, item: StringName, price: int, buying: bool) -> void:
	var total: int = price * farm.quantity
	var stock: int = farm.session.items.get(item, 0)
	var balance: int = farm.session.coins + (-total if buying else total)
	order.get_node("Name").text = ("Mua " if buying else "Bán ") + farm.NAMES[item].to_lower()
	order.get_node("Quantity").text = str(farm.quantity)
	order.get_node("Total").text = ("Trả  %d xu" if buying else "Nhận  %d xu") % total
	order.get_node("Total").add_theme_color_override("font_color", RUST if buying else LEAF)
	var warning := ""
	if buying and balance < 0:
		warning = "Thiếu %d xu" % -balance
	elif not buying and farm.quantity > stock:
		warning = "Không đủ hàng"
	order.get_node("Balance").text = "Số dư mới   %d xu" % balance if warning == "" else ""
	order.get_node("Action").color = LEAF if warning == "" else RUST
	order.get_node("Action/Pick").visible = warning == ""
	order.get_node("Action/Text").text = ("Mua" if buying else "Bán") if warning == "" else warning
