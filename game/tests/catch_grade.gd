extends "res://tests/contributions.gd"

const PIER := Vector2i(10,18)
const MENU := "Dialogs/Kitchen/"
var size_roll := 81
var rarity_roll := 96

func _run() -> void:
	open_farm()
	check(scene.session.has_method("eat_meal"),"Chưa ăn cá kho")
	check(scene.has_node("Screen/Overlay/HUD/Stew"),"Thiếu đồng hồ cá kho")
	if not failed:
		_windows()
		_storage()
	scene.free()
	print("CATCH_GRADE failed=",failed)
	quit(int(failed != 0))

func _roll(low: int, high: int) -> int:
	if high != 100:
		return low
	var value := size_roll
	size_roll = rarity_roll
	return value

func _windows() -> void:
	var s: Variant = Session.new(1900000000,_roll,true)
	s.pier_taught = true
	var successes := [0,0]
	for grade in 4:
		for assisted in 2:
			size_roll = 81 if grade & 1 else 80
			rarity_roll = 96 if grade & 2 else 95
			s.stew_seconds = 0.1 if assisted else 0.0
			check(s.cast_line(PIER,Vector2i.DOWN),"Thả")
			var line = s.line
			check(line.grade == grade and line.fish == &"perch","Chốt trước khi cắn")
			var width: float = [0.28,0.22,0.18,0.16][grade]
			if assisted:
				width = minf(0.28,width+0.06)
			s.advance_time(1)
			check(s.stew_seconds == 0 and is_equal_approx(line.green_width,width),"Khóa đến cuối lượt")
			for i in 1000:
				line.elapsed = line.wait_seconds + (i+0.5)*0.0015
				successes[assisted] += int(line.in_green)
			line.hook()
			check(s.finish_cast() == &"miss" and s.fish_book.stats.is_empty(),"Hụt không ghi sổ")
	check(successes == [840,1020],"Cùng 4000 thời điểm giật mỗi bên")
	print("WINDOW hits/4000 ", successes)
	for id in range(3,6):
		s.meals[str(id)] = 2
		check(s.eat_meal(id,true) and s.stew_seconds == [180,300,420][id-3],"Thời hạn cá kho")
		check(not s.eat_meal(id) and s.meals[str(id)] == 1,"Hỏi trước khi thay")

func _storage() -> void:
	var s = scene.session
	s.items[&"perch"] = 3
	var old: Dictionary = scene._snapshot()
	old.version = 23
	old.erase("stew_us")
	old.erase("fish_stats")
	check(Data.valid(old,Data.P1A,scene.board.land),"Đọc v23")
	Data.apply(old,s)
	check(s.items.perch == 3 and s.fish_book.stats.is_empty(),"Không gán thành tích cũ")
	s.meals["0"] = 1
	s.meals["4"] = 2
	s.eat_meal(0)
	key(KEY_TAB)
	tap("Dialogs/Bag/Meals")
	tap(MENU+"Row4")
	tap(MENU+"Action")
	scene._physics_process(0.1)
	check(s.stew_seconds == 0,"Chờ chạm miệng")
	scene._physics_process(0.5)
	scene._physics_process(0.8)
	check(s.stew_seconds > 298 and s.soup_seconds > 178 and s.meals["4"] == 1,"Hai hiệu lực song song")
	key(KEY_TAB)
	tap("Dialogs/Bag/Meals")
	tap(MENU+"Action")
	var remaining: float = s.stew_seconds
	scene._physics_process(3)
	check(scene.kitchen.replacing and s.stew_seconds == remaining,"Dừng và xác nhận")
	tap(MENU+"Cancel")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	warp(PIER,Vector2i.DOWN)
	s.random_int = _roll
	size_roll = 81
	rarity_roll = 96
	s.cast_line(PIER,Vector2i.DOWN)
	s.line.advance(10)
	check(s.finish_cast() == &"perch" and s.items.perch == 4 and s.sell_price(&"perch") == 8,"Cá gộp, giữ giá")
	check(scene._save(),"Ghi v24")
	open_farm()
	s = scene.session
	var row: Dictionary = s.fish_book.stats.perch
	check(row.large == 1 and row.rare == 1 and row.grade == 3 and row.zone == "pier","Lớn hiếm ghi cả hai")
	check(s.stew_seconds > 298 and s.soup_seconds > 178,"Đọc hai đồng hồ")
	var bad: Dictionary = scene._snapshot()
	bad.fish_stats.perch.grade = 4
	check(not Data.valid(bad,Data.P1A,scene.board.land),"Chặn hạng sai")
	bad = scene._snapshot()
	bad.stew_us = 420000001
	check(not Data.valid(bad,Data.P1A,scene.board.land),"Chặn thời gian sai")
	s.apply_rest(s.last_utc+14400)
	check(s.stew_seconds > 298 and s.soup_seconds > 178,"Nghỉ không trừ hiệu lực")
	warp(PIER,Vector2i.DOWN)
	var blocker := temp.get_current_dir().path_join("farm.json.tmp")
	check(DirAccess.make_dir_absolute(blocker) == OK,"Chặn ghi")
	s.random_int = _roll
	size_roll = 80
	rarity_roll = 95
	s.cast_line(PIER,Vector2i.DOWN)
	s.line.advance(s.line.target_time)
	s.line.hook()
	scene._resolve_cast()
	check(scene.save_message != "" and s.items.perch == 4 and s.fish_book.stats.perch.grade == 3,"Hoàn tác cá và sổ")
	check(DirAccess.remove_absolute(blocker) == OK,"Mở ghi")
	key(KEY_ENTER)
	check(s.items.perch == 5 and s.fish_book.stats.perch.grade == 0 and s.fish_book.stats.perch.rare == 1,"Thử lại một lần, giữ thành tích")
	s.advance_time(301)
	check(s.stew_seconds == 0 and s.soup_seconds == 0,"Hết hạn")
