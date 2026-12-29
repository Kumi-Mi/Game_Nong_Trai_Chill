extends SceneTree
## P1a-08 · Luật phiên, bàn phím, ghi lỗi và nâng v9 trong hồ sơ riêng.
const FARM := preload("res://farm.tscn")
const Data := preload("res://save_data.gd")
const Garden := preload("res://garden.gd")
const P := Vector2i(22,9)
const NEW := Vector2i(11,14)
var tmp := DirAccess.create_temp("chill-silt")
var now := 1000
var scene: Node
var failed := 0

func check(ok: bool, why: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", why)

func _initialize() -> void:
	call_deferred("_run")

func key(code: Key) -> void:
	for pressed in [true,false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.pressed = pressed
		root.push_input(e, true)

func open() -> void:
	if scene:
		scene.free()
	scene = FARM.instantiate()
	scene.save_dir = tmp.get_current_dir()
	scene.utc_now = func() -> int: return now
	root.add_child(scene)
	scene.set_physics_process(false)
	key(KEY_ENTER)
	scene.session.quick.slots = scene.session.Quick.TOOLS.duplicate()

func aim(p: Vector2i) -> void:
	scene.cell = p + Vector2i.DOWN
	scene.facing = Vector2i.UP
	scene.get_node("Farmer").position = scene.cell * 16
	scene._refresh()

func finish() -> void:
	scene._physics_process(0.65)

func _run() -> void:
	open()
	check(scene.session.get("silt") == false, "Vườn mới chưa có phù sa")
	check(scene.session.get("wide_can") == false, "Bình thường một ô")
	check(scene.has_node("Screen/Overlay/Dialogs/Upgrade"), "Bảng mua chỉnh được trong Godot")
	if failed == 0:
		_compare_gates()
		_silt()
		_purchase()
		_water()
		_saves()
	scene.free()
	print("SILT failed=", failed)
	quit(1 if failed else 0)

func _block(on: bool) -> void:
	var path := tmp.get_current_dir().path_join("farm.json.tmp")
	var err := DirAccess.make_dir_recursive_absolute(path) if on else DirAccess.remove_absolute(path)
	check(err == OK, "Mô phỏng ổ đĩa")

func _compare_gates() -> void:
	for choice: StringName in [&"drain", &"hold"]:
		var s := Data.Session.new(now, func(_a: int, _b: int) -> int: return 17, true)
		s.end_day(1)
		s.choose_gate(choice)
		s.end_day(2)
		var kept := choice == &"hold"
		check(s.harvest(Vector2i(16,13)) + s.harvest(Vector2i(17,13)) == (2 if kept else 4), "So vụ cũ " + choice)
		s.coins = 100
		check(not s.buy_can() and s.coins == 100, "Hai lần thu cùng loại chưa mở bình")
		if s.raining:
			s.choose_gate(&"drain")
		var p := Vector2i(16,13)
		check(s.buy(&"cabbage_seed",1) and s.sow(p,&"cabbage_seed"), "Gieo vụ kế")
		s.water(p)
		s.apply_rest(now + 28800)
		check(s.harvest(p) == (3 if kept else 2), "So vụ bắp kế, cùng giá hạt " + choice)
		check(not s.silt, "Không sinh phù sa khi nghỉ")

func _silt() -> void:
	var s: RefCounted = scene.session
	s.garden.calendar.configure(17)
	check(s.harvest(Vector2i(16,8)) == 3 and not s.buy_can(), "Một loại chưa mở bình")
	check(s.end_day(1) and s.choose_gate(&"hold"), "Giữ ngày mưa")
	s.apply_rest(1001)
	check(not s.silt and not s.sow(Vector2i(16,13), &"carrot_seed"), "Chưa bồi giữa ngày")
	now = 1001
	check(s.end_day(2) and s.silt and not s.end_day(2), "Đêm Giữ không câu vẫn bồi đúng một lần")
	check(s.harvest(Vector2i(16,13)) == 1, "Phù sa không cộng vụ cũ")
	check(s.reshape(NEW,false,now) and not s.sow(NEW,&"carrot_seed") and s.silt, "Chưa xới")
	check(s.till(P) and s.sow(P,&"carrot_seed") and s.silt, "Bờ cao không dùng")
	check(s.till(NEW) and not s.sow(NEW,&"cabbage_seed") and s.silt, "Thiếu hạt")
	if s.raining:
		s.choose_gate(&"drain")
	aim(NEW)
	check(scene._save(), "Lưu phần bồi")
	open()
	s = scene.session
	key(KEY_E)
	check(scene.get_node("Screen/Overlay/Dialogs/Seeds/Tip").text.contains("phù sa"), "Báo trước khi gieo")
	_block(true)
	key(KEY_ENTER)
	finish()
	check(scene.save_message != "" and s.silt and s.items.get(&"carrot_seed") == 1, "Ghi lỗi hoàn hạt và phần bồi")
	_block(false)
	key(KEY_ENTER)
	check(not s.silt and s.garden.plots[NEW].silt, "Thử lại bồi luống mới")
	s.water(NEW)
	s.apply_rest(now + 14400)
	now += 14400
	check(s.garden.plots[NEW].locked_yield == 4 and scene._save(), "Khóa 4 củ khi nghỉ")
	open()
	s = scene.session
	check(not s.silt and s.harvest(NEW) == 4 and not s.garden.plots[NEW].silt, "Tải lại không bồi thêm")
	check(s.harvest(NEW) == 0 and s.harvested.size() == 2, "Hai loại tính cả cây ban đầu")
	for i in 2:
		while not s.raining or s.gate != &"":
			s.end_day(s.day)
		s.choose_gate(&"hold")
		s.end_day(s.day)
	if s.raining:
		s.choose_gate(&"drain")
	s.items[&"carrot_seed"] = 2
	var other := Vector2i(21,14)
	check(s.till(other) and s.sow(NEW,&"carrot_seed") and s.sow(other,&"carrot_seed"), "Gieo hai ô")
	check(s.garden.plots[NEW].forecast(s.day,s.gate) == s.garden.plots[other].forecast(s.day,s.gate) + 1 and not s.silt, "Không cộng dồn, vẫn tính chăm")

func _purchase() -> void:
	var s: RefCounted = scene.session
	s.coins = 79
	check(not s.buy_can() and s.coins == 79, "Thiếu tiền")
	s.coins = 80
	aim(Garden.MARKET)
	key(KEY_E)
	key(KEY_2)
	check(scene.get_node("Screen/Overlay/Dialogs/Upgrade").visible, "Hiện xác nhận")
	key(KEY_ENTER)
	check(not s.wide_can and s.coins == 80 and scene.market_row == 0, "Mặc định hủy")
	key(KEY_2)
	key(KEY_S)
	_block(true)
	key(KEY_ENTER)
	check(scene.save_message != "" and not s.wide_can and s.coins == 80, "Mua ghi lỗi hoàn xu")
	_block(false)
	key(KEY_ENTER)
	open()
	check(scene.session.wide_can and scene.session.coins == 0, "Mua một lần")
	scene.session.coins = 100
	check(not scene.session.buy_can() and scene.session.coins == 100, "Không mua trùng")

func _water() -> void:
	var s: RefCounted = scene.session
	while s.weather != "Trời êm":
		s.end_day(s.day)
	for d: Vector2i in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]:
		var plot: Garden.Plot = s.garden.plots[P+d]
		plot.clear_crop()
		plot.tilled = true
		plot.crop = &"carrot"
	for d: Vector2i in Garden.STEPS:
		var row: Array = s.water_targets(P,d)
		check(row.size() == (3 if d.y else 2) and row.has(P) and row.has(P + (Vector2i.LEFT if d.y else Vector2i.UP)), "Hàng vuông góc " + str(d))
	aim(P)
	key(KEY_2)
	key(KEY_SPACE)
	scene._physics_process(0.08)
	check(s.water_targets(P,Vector2i.UP).size() == 3, "Chưa tới khung chạm")
	_block(true)
	finish()
	check(scene.save_message != "" and s.water_targets(P,Vector2i.UP).size() == 3, "Hoàn cả hàng")
	_block(false)
	key(KEY_ENTER)
	open()
	s = scene.session
	check(s.water_targets(P,Vector2i.UP).is_empty() and not s.garden.plots[P+Vector2i.UP].watered, "Tải lại chỉ 3 ô, không lặp")
	for d: Vector2i in [Vector2i.LEFT,Vector2i.RIGHT]:
		s.garden.plots[P+d].watered = false
	check(s.water_targets(P,Vector2i.UP).size() == 2, "Bỏ giữa đủ ẩm")
	s.garden.remove_plot(P)
	aim(P)
	key(KEY_2)
	key(KEY_SPACE)
	var drops := scene.get_node("Farmer/Impact/Drops")
	check(not drops.get_node("Center").visible and drops.get_node("Minus").visible and drops.get_node("Plus").visible, "Giọt nước đúng hai bên")
	finish()
	check(s.garden.plots[P+Vector2i.LEFT].watered and s.garden.plots[P+Vector2i.RIGHT].watered, "Không có luống giữa")
	var low := Vector2i(22,14)
	s.garden.plots[low].crop = &"carrot"
	s.garden.plots[low].tilled = true
	var actual_day: int = s.day
	for day in range(1,29):
		s.day = day
		s.gate = &"hold" if s.raining else &""
		if s.weather != "Trời êm":
			check(s.water_targets(low,Vector2i.UP).is_empty(), "Không xóa ngập, rét hoặc tưới bãi hạn")
	s.day = actual_day
	s.gate = &""

func _saves() -> void:
	var d: Dictionary = scene._snapshot(now)
	var land: RefCounted = scene.board.land
	check(d.version == Data.P1A_VERSION and Data.valid(d,Data.P1A,land), "Save hiện tại")
	for patch in [{"silt":1},{"harvested":["carrot","carrot"]},{"harvested":["perch"]},{"harvested":[]},{"wide_can":1}]:
		var bad := d.duplicate(true)
		bad.merge(patch,true)
		check(not Data.valid(bad,Data.P1A,land), "Chặn " + str(patch))
	d.plots[0].silt = true
	check(not Data.valid(d,Data.P1A,land), "Không bồi bờ cao")
	d.plots[0].silt = "true"
	check(not Data.valid(d,Data.P1A,land), "Không nhận cờ bồi sai kiểu")
	for row: Dictionary in d.plots:
		row.erase("sown_season")
		row.erase("silt")
		row.locked_yield = mini(row.locked_yield,Garden.SPRING_YIELD.get(row.crop,0))
		row.care_day = 0
		row.missed_days = 0
	d.version = 9
	d.erase("quick")
	d.erase("fish_first")
	d.erase("pinned_fish")
	for field in ["silt","wide_can","harvested"]:
		d.erase(field)
	check(Data.valid(d,Data.P1A,land), "Đọc v9")
	Data.apply(d,scene.session)
	check(not scene.session.silt and not scene.session.wide_can and scene.session.harvested.is_empty(), "Không suy đoán thưởng từ túi")
