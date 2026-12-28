extends SceneTree
## Lịch nhiều vườn, chăm theo thời tiết và giao diện trên bản lưu tạm.
const Session := preload("res://farm_session.gd")
const Data := preload("res://save_data.gd")
const FARM := preload("res://farm.tscn")
const HIGH := Vector2i(16, 9)
const LOW := Vector2i(16, 14)
const WEATHER := ["Trời êm", "Hạn", "Mưa lớn", "Rét"]
const COUNTS := [[4,1,2,0], [3,3,1,0], [3,1,2,1], [3,1,0,3]]
var failed := 0
var temp := DirAccess.create_temp("chill-weather")
var scene: Node

func check(ok: bool, why: String) -> void:
	if not ok:
		failed += 1
		if failed < 12:
			printerr("FAIL ", why)

func _initialize() -> void:
	call_deferred("_run")

func _new(seed_value: int) -> RefCounted:
	return Session.new(100, func(_a: int, _b: int) -> int: return seed_value, true)

func _run() -> void:
	var s := _new(11)
	check(s.has_method("weather_on"), "Thiếu lịch dự báo theo vườn")
	check(s.has_method("cover"), "Thiếu phủ rơm")
	if s.has_method("weather_on"):
		_calendar()
		_save()
	if s.has_method("cover"):
		_care()
		_interface()
	print("WEATHER failed=", failed)
	quit(1 if failed else 0)

func _calendar() -> void:
	var months := {}
	for seed_value in range(1, 21):
		var s := _new(seed_value)
		var other := _new(seed_value)
		check(s.weather == "Trời êm" and s.weather_on(2) == "Mưa lớn", "Hai ngày hướng dẫn")
		for month in 3:
			var layout := ""
			for season in 4:
				var count := [0,0,0,0]
				var last := ""
				var bad := 0
				for index in 7:
					var day := month * 28 + season * 7 + index + 1
					var kind: String = s.weather_on(day)
					var code := WEATHER.find(kind)
					check(code >= 0 and kind == other.weather_on(day), "Dự báo ổn định")
					count[code] += 1
					layout += str(code)
					bad = 0 if code == 0 else bad + 1
					check(bad < 3 and (code == 0 or kind != last), "Chuỗi bất lợi")
					last = kind
				check(last == "Trời êm" and count == COUNTS[season], "Số ngày mùa %d" % season)
			months[layout] = true
		check(s.day == 1, "Xem lịch không trôi ngày")
	check(months.size() > 20, "Đổi lịch giữa tháng và vườn")

func _day(kind: String, start := 3) -> RefCounted:
	var s := _new(17)
	while s.day < 29 and (s.day < start or s.weather != kind):
		s.end_day(s.day)
	check(s.weather == kind and s.day < 29, "Tìm ngày " + kind)
	return s

func _record(s: RefCounted) -> Dictionary:
	return Data.capture(s, Vector2i(8,8), Vector2i.UP, 100, 1)

func _save() -> void:
	var s := _day("Mưa lớn")
	check(s.day > 2 and s.choose_gate(&"hold"), "Giữ nước ngoài ngày 2")
	var d := _record(s)
	check(Data.valid(d, Data.P1A), "Bản lưu cống ngày mưa")
	var t := _new(3)
	Data.apply(d, t)
	check(t.raining and t.can_fish(Vector2i(19,13), Vector2i.LEFT), "Tải lại còn câu ruộng")
	for day in range(1, 57):
		check(s.weather_on(day) == t.weather_on(day), "Mở lại không xáo lịch")
	d.day = 7
	check(not Data.valid(d, Data.P1A), "Chặn cống khi trời êm")
	d = _record(_day("Rét"))
	d.version = 5
	d.erase("fish_first")
	d.erase("pinned_fish")
	d.erase("trees")
	for field in ["silt","wide_can","harvested"]:
		d.erase(field)
	d.erase("layout_id")
	d.erase("regrowing")
	d.erase("weather_seed")
	d.erase("calm_until")
	for row: Dictionary in d.plots:
		row.erase("sown_season")
		row.erase("covered")
	check(Data.valid(d, Data.P1A), "Đọc bản v5")
	Data.apply(d, t)
	check(t.weather == "Trời êm", "V5 giữ nguyên ngày đang chơi")
	var upgraded := _record(t)
	check(upgraded.version == Data.P1A_VERSION and Data.valid(upgraded, Data.P1A), "Lưu lại thành bản mới")
	Data.apply(upgraded, s)
	check(s.weather == t.weather and s.weather_on(s.day + 1) == t.weather_on(t.day + 1), "Giữ dự báo khi nâng bản")
	upgraded.weather_seed = -1
	check(not Data.valid(upgraded, Data.P1A), "Từ chối mã lịch sai")

func _care() -> void:
	var s := _day("Hạn")
	for p in [HIGH, LOW]:
		check(s.till(p) and s.sow(p, &"carrot_seed"), "Gieo trong hạn")
	check(s.garden.plots[LOW].surface(s.day, s.gate) == &"moist" and not s.water(LOW), "Mương tự tưới")
	check(s.water(HIGH) and not s.water(HIGH) and not s.cover(HIGH), "Tưới bờ cao một lần")
	s.end_day(s.day)
	check(s.harvest(HIGH) == 3 and s.harvest(LOW) == 3 and s.coins == 40, "Không mất xu hay sản lượng")
	s = _day("Rét")
	var cabbage := HIGH + Vector2i.RIGHT
	check(s.buy(&"cabbage_seed", 1) and s.till(cabbage) and s.sow(cabbage, &"cabbage_seed"), "Gieo bắp cải")
	check(not s.water(cabbage) and not s.cover(cabbage), "Bắp cải chịu rét")
	for p in [HIGH, LOW]:
		check(s.till(p) and s.sow(p, &"carrot_seed") and not s.water(p), "Bình không thay rơm")
	check(s.cover(HIGH) and not s.cover(HIGH) and s.coins == 26, "Phủ miễn phí một lần")
	check(s.garden.plots[HIGH].forecast(s.day, s.gate) == 2 and s.garden.plots[LOW].forecast(s.day, s.gate) == 1, "Dự báo rét")
	var t := _new(27)
	Data.apply(_record(s), t)
	t.apply_rest(14500)
	check(t.harvest(HIGH) == 2 and t.harvest(LOW) == 1, "Rét khi đóng game")
	s.end_day(s.day)
	check(s.harvest(HIGH) == 2 and s.harvest(LOW) == 1, "Rét khi ngủ")
	check(s.garden.plots[cabbage].missed_days == 0 and not s.garden.plots[HIGH].covered, "Hết phủ khi sang ngày")
	var rain := _new(17)
	while rain.day < 28 and (rain.day < 3 or rain.weather_on(rain.day + 1) != "Mưa lớn"):
		rain.end_day(rain.day)
	check(rain.buy(&"cabbage_seed", 1) and rain.till(LOW) and rain.sow(LOW, &"cabbage_seed"), "Gieo bắp cải trước mưa")
	if rain.weather == "Trời êm":
		check(rain.water(LOW), "Tưới trước mưa")
	rain.end_day(rain.day)
	rain.apply_rest(14500)
	check(rain.gate == &"drain" and rain.drain_reason == &"rest" and rain.harvest(LOW) == 2, "Tự xả khi nghỉ ngày mưa sau")

func _key(code: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = pressed
		root.push_input(event, true)

func _open() -> void:
	if scene:
		scene.free()
	scene = FARM.instantiate()
	scene.save_dir = temp.get_current_dir()
	scene.utc_now = func() -> int: return 100
	root.add_child(scene)
	scene.set_physics_process(false)
	_key(KEY_ENTER)

func _interface() -> void:
	_open()
	var s: RefCounted = scene.session
	var held := false
	for day in range(1, 29):
		if not held and day > 2 and s.raining:
			scene.cell = Vector2i(30,13)
			scene.facing = Vector2i.RIGHT
			_key(KEY_E)
			_key(KEY_S)
			_key(KEY_ENTER)
			_open()
			s = scene.session
			check(s.day == day and s.gate == &"hold" and scene.get_node("Screen/Rain").visible, "Giữ rồi tải lại đúng ngày mưa sau")
			held = true
		if day in [1, 6, 7, 14, 21, 27, 28]:
			_key(KEY_ESCAPE)
			var preview: String = scene.get_node("Screen/Overlay/Dialogs/Message/Info").text
			_key(KEY_ESCAPE)
			scene.panel = "Giường"
			scene._refresh()
			check(scene.get_node("Screen/Overlay/Dialogs/Home/Summary").text == preview, "Hai nơi cùng dự báo")
			_key(KEY_ESCAPE)
			for i in [1,2]:
				var date := "%d/%d" % [(day + i - 1) % 28 + 1, 1 if day + i <= 28 else 2]
				check(preview.contains(date + "  " + s.weather_on(day+i)), "Dự báo " + date)
		if s.weather == "Rét" and s.garden.plots[HIGH].crop == &"":
			check(s.till(HIGH) and s.sow(HIGH, &"carrot_seed"), "Cây chờ phủ")
			scene.cell = HIGH + Vector2i.DOWN
			scene.facing = Vector2i.UP
			scene._refresh()
			check(scene.get_node("Screen/Overlay/HUD/Hints/Action").text.contains("Phủ"), "Gợi ý phủ")
			_key(KEY_0)
			_key(KEY_SPACE)
			check(scene.get_node("Farmer").action == &"cover", "Clip phủ rơm")
			scene._physics_process(0.08)
			check(not s.garden.plots[HIGH].covered, "Trước khung chạm")
			var blocker := temp.get_current_dir().path_join("farm.json.tmp")
			check(DirAccess.make_dir_recursive_absolute(blocker) == OK, "Chặn ghi phủ rơm")
			scene._physics_process(0.20)
			check(scene.save_message != "" and not s.garden.plots[HIGH].covered, "Hoàn tác rơm khi lỗi ghi")
			check(DirAccess.remove_absolute(blocker) == OK, "Cho ghi lại")
			_key(KEY_ENTER)
			check(s.garden.plots[HIGH].covered and scene.save_message == "", "Ghi lại đúng ô đã chạm")
			_open()
			s = scene.session
			check(s.day == day and s.garden.plots[HIGH].covered, "Mở lại giữ rơm")
			check(scene.get_node("Ground/Plots/Plot_16_9/Status").visible, "Có dấu phủ rơm")
			check(scene.get_node("Screen/Overlay/HUD/Hints/Detail").text.contains("Đã phủ"), "Đọc được trạng thái phủ")
			_key(KEY_E)
			check(scene.panel == "Bờ cao", "E xem cây")
			_key(KEY_ESCAPE)
			var next := HIGH + Vector2i.RIGHT
			check(s.till(next) and s.sow(next, &"carrot_seed"), "Gieo ô bên cạnh")
			scene.cell = next + Vector2i.DOWN
			_key(KEY_SPACE)
			scene._physics_process(0.26)
			check(s.garden.plots[next].covered and scene.save_message == "", "Phủ đúng thời điểm tiếp xúc")
			scene._physics_process(0.30)
			check(not scene.get_node("Farmer/Impact/Straw").visible, "Rơm rời tay sau động tác")
		scene._physics_process(720.0)
	check(held and s.day == 29, "Đã thử cống và đi tới tháng mới")
	scene.free()
