extends "res://tests/contributions.gd"

const HIGH := Vector2i(16, 9)
const LOW := Vector2i(18, 14)
const NOW := 1900000000

func _run() -> void:
	open_farm()
	check(scene.session.has_method("improve_soil"), "Thiếu cải tạo đất")
	check(scene.has_node("Screen/Overlay/Dialogs/Message/Improve"), "Thiếu nút cải tạo")
	if not failed:
		_harvests()
		_purchase()
		_reclaim()
	scene.free()
	print("SOIL failed=", failed)
	quit(int(failed != 0))

func _harvests() -> void:
	for crop in [&"carrot", &"pumpkin", &"tomato"]:
		for rich in [false, true]:
			for improved in [false, true]:
				var s := Session.new(NOW, func(a: int, _b: int) -> int: return a, true)
				s.garden.use_land(scene.board.land)
				s.day = 21 if crop == &"pumpkin" else 1
				s.coins = 100
				s.silt = rich
				if improved:
					check(s.improve_soil(LOW), "Nâng luống chưa cuốc")
				var seed := StringName(String(crop) + "_seed")
				check(s.till(LOW) and s.buy(seed, 1) and s.sow(LOW, seed, NOW), "Gieo " + crop)
				check(not s.improve_soil(LOW), "Chặn nâng giữa vụ")
				s.water(LOW)
				var amount := Session.Catalog.base_yield(crop, s.season) + int(rich) + int(improved)
				check(s.garden.plots[LOW].forecast(s.day, s.gate) == amount, "Dự báo " + crop)
				s.apply_rest(NOW + 28800)
				if crop == &"pumpkin":
					s.end_day(s.day)
				var data := Data.capture(s, HIGH, Vector2i.UP, s.last_utc, 1)
				check(Data.valid(data, Data.P1A, s.garden.land), "Lưu sản lượng " + crop)
				Data.apply(data, s)
				check(s.harvest(LOW) == amount and s.harvest(LOW) == 0, "Thu một lần " + crop)
	for flood in [false, true]:
		var s := Session.new(NOW, func(a: int, _b: int) -> int: return a, true)
		s.garden.use_land(scene.board.land)
		check(s.improve_soil(LOW) and s.till(LOW) and s.buy(&"tomato_seed", 1) and s.sow(LOW, &"tomato_seed", NOW), "Gieo cà chua")
		if flood:
			s.water(LOW)
			s.end_day(1)
			check(s.choose_gate(&"hold"), "Giữ nước")
		s.ripen_due(NOW + 120)
		check(s.harvest(LOW) == 1, "Thiếu chăm hoặc ngập mất thưởng")

	for cared in [false, true]:
		var s := Session.new(NOW, func(a: int, _b: int) -> int: return a, true)
		s.garden.use_land(scene.board.land)
		s.coins = 100
		check(s.improve_soil(LOW) and s.till(LOW) and s.buy(&"cabbage_seed", 1) and s.sow(LOW, &"cabbage_seed", NOW), "Gieo bắp cải")
		if cared:
			s.water(LOW)
		s.end_day(1)
		check(s.choose_gate(&"drain" if not cared else &"hold"), "Điều tiết ngày 2")
		s.end_day(2)
		check(s.harvest(LOW) == maxi(1, Session.Catalog.base_yield(&"cabbage", "Xuân") - 1), "Không thưởng khi bỏ chăm hoặc ngập một ngày")

func _purchase() -> void:
	warp(HIGH + Vector2i.DOWN, Vector2i.UP)
	var s = scene.session
	var old: Dictionary = scene._snapshot()
	old.version = 18
	old.erase("improved")
	check(Data.valid(old, Data.P1A, scene.board.land), "Đọc vườn v18")
	key(KEY_E)
	check(s.coins == 40, "Xem trước chưa mất xu")
	var blocker := temp.get_current_dir().path_join("farm.json.tmp")
	check(DirAccess.make_dir_absolute(blocker) == OK, "Chặn ghi")
	tap("Dialogs/Message/Improve")
	check(scene.save_message != "" and s.coins == 40 and not s.garden.plots[HIGH].improved, "Lỗi ghi hoàn xu và đất")
	check(DirAccess.remove_absolute(blocker) == OK, "Mở ghi")
	key(KEY_ENTER)
	open_farm()
	s = scene.session
	check(s.coins == 10 and s.garden.plots[HIGH].improved, "Thử lại chỉ trừ 30 xu")
	check(not s.improve_soil(LOW) and s.coins == 10, "Thiếu tiền")
	s.coins = 60
	check(not s.improve_soil(HIGH) and s.coins == 60, "Không mua hai lần")
	s.till(LOW)
	warp(LOW + Vector2i.DOWN, Vector2i.UP)
	key(KEY_E)
	tap("Dialogs/Seeds/Soil")
	tap("Dialogs/Message/Improve")
	check(s.coins == 30 and s.garden.plots[LOW].improved, "Cải tạo luống đã cuốc")
	var bad: Dictionary = scene._snapshot()
	bad.improved.append({"cell": [-1, -1]})
	check(not Data.valid(bad, Data.P1A, s.garden.land), "Không nhận tọa độ ngoài bản đồ")
	bad.improved.pop_back()
	bad.improved.append(bad.improved[0])
	check(not Data.valid(bad, Data.P1A, s.garden.land), "Không nhận tọa độ trùng")

func _reclaim() -> void:
	var s = scene.session
	check(s.reshape(HIGH, true, NOW) and scene._save(), "Lấp ô đã nâng")
	open_farm()
	s = scene.session
	s.garden.expire_grass(NOW + 120)
	s.items[&"forest_seed"] = 1
	check(s.plant_tree(HIGH, HIGH + Vector2i.DOWN) and scene._save(), "Lưu dưới cây")
	open_farm()
	s = scene.session
	s.garden.trees[HIGH].grow(43200)
	for hit in 4:
		s.chop(HIGH)
	check(s.reshape(HIGH, false, NOW + 120) and s.garden.plots[HIGH].improved, "Cào lại giữ cấp đất")
