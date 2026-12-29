extends "res://tests/contributions.gd"

const SITE := Vector2i(15,8)
const NOW := 1900000000

func _run() -> void:
	open_farm()
	check(scene.session.has_method("pick_apples"), "Thiếu hái táo")
	check(scene.has_node("Screen/Overlay/Dialogs/Shop/Orchard"), "Thiếu mục vườn táo")
	if not failed:
		_rules()
		_play()
	scene.free()
	print("ORCHARD failed=", failed)
	quit(int(failed != 0))

func _rules() -> void:
	var s: Variant = Session.new(NOW, func(a: int, _b: int) -> int: return a, true)
	s.garden.use_land(scene.board.land)
	var player := SITE + Vector2i.DOWN
	check(s.buy(&"apple_tree", 1) and s.coins == 10 and not s.buy(&"apple_tree", 1), "Giá cây")
	check(not s.plant_tree(Vector2i(16,8),player,&"apple_tree"), "Không trồng lên luống")
	check(s.plant_tree(SITE,player,&"apple_tree"), "Trồng táo")
	s.day = 7
	for i in 3:
		s.end_day(s.day)
	var tree = s.garden.trees[SITE]
	check(tree.mature() and tree.fruit == 0, "Chưa có quả ngay lúc trưởng thành")
	for count in [2,4,6,6]:
		s.end_day(s.day)
		check(tree.fruit == count, "Giới hạn quả")
	check(s.chop(SITE) == "" and not s.uproot(SITE), "Không mất quả khi dời")
	s.day = 21
	s.end_day(21)
	check(s.pick_apples(SITE) == 6 and s.pick_apples(SITE) == 0, "Giữ qua Đông, hái một lần")
	check(s.sell(&"apple",6) and s.coins == 28, "Giá bán")
	s.end_day(22)
	check(tree.fruit == 0, "Mùa Đông")
	s.day = 28
	s.end_day(28)
	check(tree.fruit == 0, "Mùa Xuân")

func _play() -> void:
	var s = scene.session
	var old: Dictionary = scene._snapshot()
	old.version = 19
	old.erase("apple_ages")
	check(Data.valid(old,Data.P1A,scene.board.land), "Đọc v19")
	warp(SHOP,Vector2i.UP)
	key(KEY_E)
	tap("Dialogs/Shop/Orchard")
	tap("Dialogs/Shop/Row15/Pick")
	tap("Dialogs/Shop/Order/Action/Pick")
	check(s.items.get(&"apple_tree") == 1, "Mua qua sạp")
	if not s.items.has(&"apple_tree"):
		return
	s.buy(&"forest_seed",1)
	warp(SITE + Vector2i.DOWN,Vector2i.UP)
	key(KEY_E)
	tap("Dialogs/PlantTree/Switch")
	tap("Dialogs/PlantTree/Row1/Pick")
	scene._physics_process(0.65)
	check(s.garden.trees.has(SITE) and s.items.has(&"forest_seed"), "Chọn đúng táo")
	if not s.garden.trees.has(SITE):
		return
	s.apply_rest(NOW+14400)
	key(KEY_E)
	tap("Dialogs/Uproot/Row1/Pick")
	scene._physics_process(0.65)
	open_farm()
	s = scene.session
	check(s.apple_ages == [14400], "Bứng giữ tuổi qua save")
	s.apply_rest(NOW+86400)
	check(s.plant_tree(SITE,scene.cell,&"apple_tree") and s.garden.trees[SITE].age == 14400, "Trong túi không lớn")
	s.apply_rest(NOW+172800)
	check(s.garden.trees[SITE].mature() and s.garden.trees[SITE].fruit == 0, "Nghỉ chỉ tăng tuổi")
	s.day = 14
	s.end_day(14)
	check(scene._save(), "Lưu đúng mùa")
	open_farm()
	s = scene.session
	check(s.garden.trees[SITE].fruit == 2, "Đọc quả mùa Thu")
	var bad: Dictionary = scene._snapshot()
	for row: Dictionary in bad.trees:
		if row.has("fruit"):
			row.fruit = 7
	check(not Data.valid(bad,Data.P1A,s.garden.land), "Từ chối quá 6 quả")
	var blocker := temp.get_current_dir().path_join("farm.json.tmp")
	check(DirAccess.make_dir_absolute(blocker) == OK, "Chặn ghi khi hái")
	key(KEY_E)
	scene._physics_process(0.65)
	check(scene.save_message != "" and not s.items.has(&"apple") and s.garden.trees[SITE].fruit == 2, "Hoàn tác hái")
	check(DirAccess.remove_absolute(blocker) == OK, "Mở ghi")
	key(KEY_ENTER)
	check(s.items.get(&"apple") == 2 and s.garden.trees[SITE].fruit == 0, "Hái bằng tay")
	warp(SHOP,Vector2i.UP)
	key(KEY_E)
	tap("Dialogs/Shop/Orchard")
	tap("Dialogs/Shop/Row16/Pick")
	tap("Dialogs/Shop/Order/Plus")
	tap("Dialogs/Shop/Order/Action/Pick")
	open_farm()
	check(scene.session.coins == 11 and not scene.session.items.has(&"apple"), "Bán đúng hai quả và lưu")
