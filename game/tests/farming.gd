extends SceneTree
## G03. Mỗi vụ được xét riêng, kể cả khi thu và gieo lại trong ngày.
const Session := preload("res://farm_session.gd")
const Store := preload("res://save_store.gd")
const HIGH := Vector2i(17, 8)
const LOW := Vector2i(18, 13)
const CABBAGE := Vector2i(16, 13)
const SEED := &"carrot_seed"
var failed := 0

func check(ok: bool, reason: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", reason)

func _initialize() -> void:
	var s := Session.new(100, Callable())
	for action in [&"till", &"sow", &"water"]:
		check(s.has_method(action), "Thiếu thao tác %s" % action)
	var plot := s.garden.plots[HIGH]
	check(plot.has_method("forecast") and plot.has_method("grow_for_day"), "Thiếu dự báo và xét chăm")
	if failed == 0:
		_new_crop(s)
		_rain(Session.new(100, Callable()))
		_last_step(Session.new(100, Callable()))
	print("FARMING failed=", failed)
	quit(1 if failed else 0)

func _new_crop(s: RefCounted) -> void:
	var p: RefCounted = s.garden.plots[HIGH]
	check(not s.till(Vector2i.ZERO) and not s.water(Vector2i.ZERO), "Ngoài vườn")
	check(not s.sow(HIGH, SEED) and s.items[SEED] == 2, "Chưa cuốc không trừ hạt")
	check(s.till(HIGH) and not s.till(HIGH) and not s.water(HIGH), "Cuốc một lần, chưa có cây để tưới")
	check(not s.sow(HIGH, &"cabbage_seed") and not s.sow(HIGH, &"carrot"), "Thiếu hạt hoặc sai loại")
	check(s.sow(HIGH, SEED) and not s.sow(HIGH, SEED) and s.items[SEED] == 1, "KT02 không gieo trùng")
	check(p.crop == &"carrot" and p.progress == 0 and not p.watered, "Cà rốt non khô")
	check(not s.garden.detail(HIGH).contains("Đã chín"), "Cà rốt vừa gieo chưa chín")
	check(p.forecast(1, &"") == 2 and p.missed_days == 0 and p.care_day == 0, "Dự báo khô chỉ đọc")
	check(s.water(HIGH) and not s.water(HIGH) and p.forecast(1, &"") == 3, "Tưới một lần")
	p.rest_seconds = 7300
	check(p.grow_for_day(1, &"") and p.locked_yield == 3 and p.rest_seconds == 0, "Chín khóa 3, bỏ giờ dư")
	check(not s.water(HIGH) and not s.till(HIGH) and not p.grow_for_day(2, &"hold"), "Bảo vệ cây chín")
	check(s.harvest(HIGH) == 3 and s.sow(HIGH, SEED) and not s.items.has(SEED), "Gieo lại trong ngày")
	check(p.care_day == 0 and p.missed_days == 0 and p.progress == 0 and p.rest_seconds == 0 and not p.watered, "Vụ mới không thừa kế")
	check(p.grow_for_day(1, &"") and p.locked_yield == 2 and p.missed_days == 1, "Vụ mới được xét độc lập")
	check(s.harvest(HIGH) == 2 and p.missed_days == 0 and p.care_day == 0, "Thu xóa phạt cũ")

func _rain(s: RefCounted) -> void:
	s.day = 2
	s.till(HIGH)
	s.till(LOW)
	check(s.sow(HIGH, SEED) and s.garden.plots[HIGH].watered and not s.water(HIGH), "Mưa tưới bờ cao")
	check(not s.sow(LOW, SEED) and s.items[SEED] == 1, "Bãi chờ chốt")
	var p: RefCounted = s.garden.plots[CABBAGE]
	p.progress = 1
	check(not p.grow_for_day(2, &"") and p.care_day == 0, "Không chốt hộ cống")
	check(p.forecast(2, &"drain") == 2 and p.forecast(2, &"hold") == 1, "Hai dự báo độc lập")
	s.gate = &"hold"
	check(not s.sow(LOW, SEED) and p.grow_for_day(2, s.gate) and p.locked_yield == 1, "Giữ gây úng dù đã tưới hôm qua")
	check(p.forecast(2, &"drain") == 1 and s.harvest(CABBAGE) == 1, "Cây chín giữ sản lượng, thu được khi ngập")
	s.gate = &"drain"
	check(s.sow(LOW, SEED) and s.garden.plots[LOW].watered, "Xả cho gieo và tự cấp ẩm")

func _last_step(s: RefCounted) -> void:
	var temp := DirAccess.create_temp("chill-care")
	var store := Store.new(temp.get_current_dir())
	var p: RefCounted = s.garden.plots[CABBAGE]
	p.watered = false
	p.rest_seconds = 7199
	check(p.grow_for_day(1, &"") and p.progress == 1 and p.missed_days == 1, "Thiếu chăm ngày đầu")
	check(store.commit(store.snapshot(s, Vector2i(8,8), Vector2i.UP, 101)), "Lưu giữa vụ")
	var copy := Session.new(0, Callable())
	Store.new(temp.get_current_dir()).restore(copy)
	p = copy.garden.plots[CABBAGE]
	check(p.rest_seconds == 7199 and p.care_day == 1 and p.missed_days == 1, "Giữ giờ lẻ và ngày xét chăm")
	check(not p.grow_for_day(1, &"") and p.progress == 1 and p.missed_days == 1, "Không xét hai lần khi tải")
	check(p.forecast(2, &"hold") == 1 and p.grow_for_day(2, &"hold"), "Phạt ở lượt cuối")
	check(p.locked_yield == 1 and p.missed_days == 2 and p.rest_seconds == 0, "Tối thiểu một bắp")
