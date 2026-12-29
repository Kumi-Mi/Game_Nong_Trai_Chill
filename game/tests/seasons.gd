extends SceneTree
## Lượt thử dùng thư mục riêng, điều khiển qua bàn phím và tọa độ viewport.
const FARM := preload("res://farm.tscn")
const PLOT := Vector2i(16,9)
var failed := 0
var scene: Node
var temp := DirAccess.create_temp("chill-seasons")

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", message)

func open_farm() -> void:
	if scene:
		scene.free()
	scene = FARM.instantiate()
	scene.utc_now = func() -> int: return 1000
	scene.session.continuous = true
	scene.save_dir = temp.get_current_dir()
	scene.session.random_int = func(low: int, _high: int) -> int: return low
	root.add_child(scene)
	scene.set_physics_process(false)
	key(KEY_ENTER)

func key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event, true)

func click(p: Vector2, button := MOUSE_BUTTON_LEFT) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = button
		event.pressed = down
		event.position = p
		root.push_input(event, true)

func warp(p: Vector2i, face: Vector2i) -> void:
	scene.cell = p
	scene.facing = face
	scene.get_node("Farmer").position = p * 16
	scene._refresh()

func tap(path: String) -> void:
	var part := scene.get_node("Screen/Overlay/" + path) as Control
	check(part.is_visible_in_tree(), "Nút ẩn " + path)
	click(part.get_global_rect().get_center())

const Data := preload("res://save_data.gd")

func _run() -> void:
	open_farm()
	await process_frame
	check(scene.session.has_method("sell_price"), "Thiếu giá theo ngày")
	check(scene.has_node("Screen/Overlay/Dialogs/Seeds/Row3"), "Thiếu hàng bí đỏ")
	check(scene.has_node("Screen/Overlay/Dialogs/Bag/Group3"), "Thiếu nhóm vật liệu")
	if failed == 0:
		_growth()
		_prices()
		_save()
		_controls()
	scene.free()
	print("SEASONS failed=", failed)
	quit(1 if failed else 0)

func _session(day: int) -> RefCounted:
	var s := Data.Session.new(1000, func(_a: int, _b: int) -> int: return 17, true)
	s.day = day
	s.till(PLOT)
	return s

func _growth() -> void:
	for spec in [[7,&"carrot_seed",1,8], [14,&"corn_seed",2,16], [21,&"pumpkin_seed",3,24], [28,&"cabbage_seed",2,14]]:
		var s := _session(spec[0])
		check(s.buy(spec[1],1) and s.coins == 40 - spec[3] and s.sow(PLOT,spec[1]), "Hạt " + str(spec))
		for i in spec[2]:
			check(s.harvest(PLOT) == 0, "Không thu non")
			s.water(PLOT)
			s.cover(PLOT)
			s.end_day(s.day)
		check(s.harvest(PLOT) == 3 and s.harvest(PLOT) == 0, "Qua mùa " + str(spec))
	var early := _session(7)
	early.buy(&"corn_seed",1)
	early.sow(PLOT,&"corn_seed")
	early.water(PLOT)
	early.end_day(7)
	early.water(PLOT)
	early.apply_rest(15400)
	check(early.harvest(PLOT) == 2, "Không cộng thưởng khi chỉ chín đúng mùa")
	var dry := _session(8)
	while dry.weather != "Hạn" and dry.day < 14:
		dry.day += 1
	check(dry.weather == "Hạn", "Có ngày hạn trong mùa Hạ")
	dry.buy(&"corn_seed",1)
	dry.sow(PLOT,&"corn_seed")
	check(not dry.water(PLOT), "Ngô bờ cao chịu hạn")
	dry.apply_rest(29800)
	check(dry.harvest(PLOT) == 3, "Ngô đủ chăm")
	var low := Vector2i(18,14)
	var rich := _session(21)
	rich.silt = true
	rich.till(low)
	rich.buy(&"pumpkin_seed",1)
	rich.sow(low,&"pumpkin_seed")
	rich.water(low)
	rich.apply_rest(44200)
	check(rich.harvest(low) == 0, "Giới hạn nghỉ vẫn 8 giờ")
	rich.end_day(21)
	check(rich.harvest(low) == 4, "Bí đúng mùa cộng phù sa")
	var rain := _session(3)
	while not rain.raining and rain.day < 21:
		rain.day += 1
	var preview: Dictionary = rain.gate_preview()
	check(rain.raining and preview.loss == 2 * rain.sell_price(&"cabbage"), "Cống dùng đúng giá hôm nay")

func _prices() -> void:
	var s := _session(1)
	for crop: StringName in [&"carrot",&"corn",&"pumpkin",&"cabbage"]:
		var base: int = s.SELL[crop]
		var seen := {}
		for day in range(1,57):
			s.day = day
			var price: int = s.sell_price(crop)
			check(price >= roundi(base*0.85) and price <= roundi(base*1.15), "Biên giá")
			check(day > 2 or price == base, "Hai ngày đầu")
			seen[price] = true
			s.items[crop] = 3
			s.coins = 0
			check(s.sell(crop,3) and s.coins == price*3, "Nhân sau làm tròn")
		check(seen.size() > 1, "Giá có đổi")
	s.coins = 0
	s.items.clear()
	s.items[&"perch"] = 1
	check(s.sell(&"perch",1) and s.buy(&"carrot_seed",1), "Một cá mua lại được hạt")
	var old := Data.Session.new(0,Callable())
	check(not old.buy(&"corn_seed",1), "P0 chỉ có hai loại")

func _save() -> void:
	var s: RefCounted = scene.session
	var land: RefCounted = scene.board.land
	s.day = 21
	var d: Dictionary = scene._snapshot(1000)
	d.version = 10
	d.erase("fish_first")
	d.erase("pinned_fish")
	for row: Dictionary in d.plots:
		row.erase("sown_season")
	check(Data.valid(d,Data.P1A,land), "Đọc v10")
	var bad := d.duplicate(true)
	bad.items[&"corn_seed"] = 1
	check(not Data.valid(bad,Data.P1A,land), "Không nhận hạt mới trong v10")
	var winter := _session(22)
	winter.garden.use_land(land)
	d.day = 28
	Data.apply(d,winter)
	winter.apply_rest(winter.last_utc + 28800)
	check(winter.harvest(Vector2i(16,13)) == 2, "Vụ bắp cải cũ không tự được thưởng khi mở mùa Đông")
	d.day = 21
	Data.apply(d,s)
	check(s.garden.plots[Vector2i(16,13)].sown_season == "Xuân" and s.garden.plots[Vector2i(16,8)].locked_yield == 3, "Vụ cũ giữ sản lượng")
	s.till(PLOT)
	s.buy(&"pumpkin_seed",1)
	s.sow(PLOT,&"pumpkin_seed")
	s.water(PLOT)
	s.end_day(21)
	s.water(PLOT)
	s.cover(PLOT)
	var price: int = s.sell_price(&"pumpkin")
	d = scene._snapshot(1000)
	check(d.version == Data.P1A_VERSION and Data.valid(d,Data.P1A,land), "Lưu qua mùa")
	var copy := _session(1)
	copy.garden.use_land(land)
	Data.apply(d,copy)
	check(copy.sell_price(&"pumpkin") == price, "Không đổi giá khi tải")
	check(copy.apply_rest(copy.last_utc + 28800) == 28800, "Đủ 2 bước nghỉ")
	check(copy.harvest(PLOT) == 3, "Giữ mùa gieo sau tải")
	for row: Dictionary in d.plots:
		if row.crop == "pumpkin":
			row.sown_season = "Sai"
			check(not Data.valid(d,Data.P1A,land), "Chặn mùa sai")
			row.erase("sown_season")
			check(not Data.valid(d,Data.P1A,land), "Chặn thiếu mùa")

func _controls() -> void:
	var s: RefCounted = scene.session
	s.items[&"pumpkin"] = 2
	var price: int = s.sell_price(&"pumpkin")
	var bag := scene.get_node("Screen/Overlay/Dialogs/Bag")
	key(KEY_TAB)
	tap("Dialogs/Bag/Group0")
	tap("Dialogs/Bag/Row9")
	check(bag.get_node("Detail/Trade").text.ends_with("%d xu" % price), "Giá trong túi")
	key(KEY_Q)
	check(bag.get_node("Palette").visible,"Lùi vòng đến công cụ")
	key(KEY_Q)
	check(bag.get_node("Row6").visible and not bag.get_node("Row9").visible, "Lùi vòng đến gỗ")
	key(KEY_R)
	key(KEY_R)
	check(bag.get_node("Detail/Title").text == "Bí đỏ", "Nhớ lựa chọn")
	tap("Dialogs/Bag/Group1")
	tap("Dialogs/Bag/Row7")
	check(bag.get_node("Row11").visible and bag.get_node("Row13").visible, "Đủ 6 hạt kể cả rừng")
	key(KEY_R)
	check(bag.get_node("Row2").visible and not bag.get_node("Row7").visible, "Nhóm cá")
	key(KEY_TAB)
	warp(Vector2i(7,13),Vector2i.UP)
	key(KEY_E)
	tap("Dialogs/Shop/Row7")
	check(scene.get_node("Screen/Overlay/Dialogs/Shop/Pricing").text.contains("22 xu"), "Giá chuẩn của bí để so sánh")
	tap("Dialogs/Shop/Order/Plus")
	check(scene.get_node("Screen/Overlay/Dialogs/Shop/Order/Total").text.ends_with("%d xu" % (price*2)), "Tổng đơn")
	var coins: int = s.coins
	tap("Dialogs/Shop/Order/Action")
	check(s.coins == coins + price*2, "Giao dịch thật")
	key(KEY_E)
	key(KEY_W)
	key(KEY_W)
	key(KEY_W)
	check(scene.market_row == 9, "Chọn hạt bí trước cà chua")
	key(KEY_ENTER)
	check(s.items.get(&"pumpkin_seed",0) == 1, "Mua hạt bí")
	var next := PLOT + Vector2i.RIGHT
	s.till(next)
	warp(next + Vector2i.DOWN,Vector2i.UP)
	key(KEY_E)
	tap("Dialogs/Seeds/Row3")
	check(scene.get_node("Screen/Overlay/Dialogs/Seeds/Row3/Stages").text == "25/1", "Ngày dự kiến thu bí")
	check(scene._working(), "Bấm hạt bí một lần là gieo")
	scene._physics_process(0.7)
	check(s.garden.plots[next].crop == &"pumpkin" and s.garden.plots[next].sown_season == "Đông", "Gieo bí từ giao diện")
	open_farm()
	check(scene.board.plots[next].crop == &"pumpkin" and scene.session.sell_price(&"pumpkin") == price, "Đọc lại tệp sau giao dịch và gieo")
