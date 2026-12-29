extends SceneTree
## Cây trong scene, chặt và trồng qua phím thật, tách hồ sơ và thời gian.
const FARM := preload("res://farm.tscn")
const Data := preload("res://save_data.gd")
const Garden := preload("res://garden.gd")
const P := Vector2i(26,6)
const NEW := Vector2i(15,8)
var tmp := DirAccess.create_temp("chill-grove")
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

func confirm() -> void:
	key(KEY_S)
	key(KEY_ENTER)
	finish()

func _run() -> void:
	open()
	aim(P)
	key(KEY_5)
	check(scene.tool == 4 and InputMap.has_action("axe"), "Phím 5 chọn rìu")
	check(scene.has_node("Farmer/Grip/Swing/Axe"), "Có rìu trong scene")
	var grove := scene.get_node_or_null("Ground/Forest")
	check(grove != null and grove.get_child_count() == 5 + scene.board.land.edge_trees.size(), "Cây cũ và rừng ven biên")
	check(scene.board.can_walk(Vector2i(26,4)), "Mở lối giữa cây")
	if failed == 0:
		_chop()
		_plant()
		_growth()
		_routes()
		_saves()
		_fall()
		_buy_seeds()
		_fences()
	scene.free()
	print("FOREST failed=",failed)
	quit(1 if failed else 0)

func _fences() -> void:
	tmp = DirAccess.create_temp("chill-fences")
	open()
	var site := Vector2i(14, 9)
	aim(site)
	key(KEY_6)
	check(scene.tool == 5 and scene.has_node("Screen/Overlay/HUD/Hints/Bar/Slot6"), "Chọn hàng rào")
	if scene.tool != 5:
		return
	var s = scene.session
	check(not s.toggle_fence(site, scene.cell), "Thiếu gỗ")
	s.items[&"wood"] = 4
	var previous: Dictionary = scene._snapshot(now)
	previous.version = 17
	previous.erase("quick")
	previous.erase("fences")
	check(Data.valid(previous, Data.P1A, scene.board.land), "Đọc vườn v17 chưa có rào")
	for dir in Garden.STEPS:
		scene.board.fences[site + dir] = true
	check(not s.toggle_fence(site, site + Vector2i(-1,1)), "Không dựng đoạn rào bị vây kín")
	scene.board.fences.clear()
	Data.apply(previous, s)
	scene._refresh()
	scene.assign_slot("fence",5)
	key(KEY_6)
	s.items[&"forest_seed"] = 1
	check(not s.toggle_fence(Vector2i(15,10), scene.cell), "Chừa ô chéo cạnh luống")
	key(KEY_SPACE)
	scene._physics_process(0.08)
	check(s.items[&"wood"] == 4, "Chỉ tính gỗ lúc chạm")
	finish()
	check(s.items.get(&"wood") == 2 and not scene.board.can_walk(site), "Dựng rào chặn bước")
	check(not s.reshape(site + Vector2i(-1,-1), false, now), "Không cào sát rào")
	check(not s.plant_tree(site + Vector2i(-1,1), scene.cell), "Không trồng sát rào")
	check(s.toggle_fence(site + Vector2i.LEFT, scene.cell), "Nối rào")
	check(not s.items.has(&"wood") and scene._save(), "Trừ hết gỗ")
	open()
	check(scene.board.fences.size() == 2 and not scene.board.can_walk(site), "Khôi phục hai đoạn rào")
	scene.session.items[&"wood"] = Data.SAFE_INT - 1
	check(not scene.session.toggle_fence(site, scene.cell), "Không tháo nếu hoàn gỗ vượt giới hạn lưu")
	scene.session.items.erase(&"wood")
	var data: Dictionary = scene._snapshot()
	data.fences.append(data.fences[0])
	check(not Data.valid(data, Data.P1A, scene.board.land), "Chặn rào trùng")
	aim(site)
	key(KEY_6)
	var blocker := tmp.get_current_dir().path_join("farm.json.tmp")
	check(DirAccess.make_dir_absolute(blocker) == OK, "Chặn ghi lúc tháo rào")
	key(KEY_SPACE)
	finish()
	check(scene.save_message != "" and scene.board.fences.has(site) and not scene.session.items.has(&"wood"), "Lỗi lưu hoàn tác cả gỗ và rào")
	check(DirAccess.remove_absolute(blocker) == OK, "Mở lại ghi rào")
	key(KEY_ENTER)
	open()
	check(scene.board.can_walk(site) and scene.session.items.get(&"wood") == 2, "Tháo hoàn gỗ đúng một lần")

func _buy_seeds() -> void:
	tmp = DirAccess.create_temp("chill-seeds")
	open()
	var s = scene.session
	var count: int = scene.board.trees.size()
	s.items[&"forest_seed"] = Data.SAFE_INT
	check(not s.buy(&"forest_seed", 1), "Chặn mua vượt giới hạn lưu")
	s.items.erase(&"forest_seed")
	check(not s.buy(&"forest_seed", 9) and s.coins == 40, "Không đủ xu mua hạt")
	check(s.buy(&"forest_seed", 2), "Mua hạt rừng tại sạp")
	if not s.items.has(&"forest_seed"):
		return
	check(s.coins == 30 and s.items[&"forest_seed"] == 2, "5 xu mỗi hạt")
	check(s.plant_tree(NEW, NEW + Vector2i.DOWN), "Trồng thêm khi chưa chặt cây nào")
	check(scene.board.trees.size() == count + 1 and scene._save(), "Mở rộng rừng")
	open()
	check(scene.board.trees.size() == count + 1 and scene.session.items.get(&"forest_seed") == 1, "Lưu cây và hạt còn lại")

func _fall() -> void:
	tmp = DirAccess.create_temp("chill-fall")
	open()
	aim(P)
	key(KEY_5)
	for hit in 2:
		key(KEY_SPACE)
		finish()
	key(KEY_SPACE)
	var crown := scene.get_node("Ground/Forest/Oak_26_6/Crown") as Sprite2D
	for frame in 12:
		scene._physics_process(0.04)
		if scene.board.trees[P].hits == 3:
			break
	scene.get_node("Ground").refresh()
	scene._physics_process(0.2)
	check(crown.visible and crown.rotation > 0.1, "Cây nghiêng sau nhát ba dù cập nhật sân")
	finish()
	check(not crown.visible, "Chỉ còn gốc sau khi cây đổ")

func _chop() -> void:
	check(not scene.board.can_walk(P) and not scene.session.reshape(P,false,now), "Chặn bước và cào")
	key(KEY_SPACE)
	scene._physics_process(0.08)
	check(scene.get_node("Farmer").action == &"chop" and scene._save(), "Lưu trước chạm")
	open()
	check(scene.board.trees[P].hits == 0, "Không chặt trước chạm")
	key(KEY_5)
	key(KEY_SPACE)
	key(KEY_SPACE)
	finish()
	check(scene.board.trees[P].hits == 1, "Nhấn lặp chỉ một nhát")
	key(KEY_SPACE)
	finish()
	open()
	check(scene.board.trees[P].hits == 2 and not scene.session.items.has(&"wood"), "Nhớ hai nhát")
	key(KEY_5)
	var blocker := tmp.get_current_dir().path_join("farm.json.tmp")
	check(DirAccess.make_dir_recursive_absolute(blocker) == OK, "Chặn ghi")
	key(KEY_SPACE)
	finish()
	check(scene.save_message != "" and scene.board.trees[P].hits == 2 and not scene.session.items.has(&"forest_seed"), "Hoàn tác nhát ba")
	check(DirAccess.remove_absolute(blocker) == OK, "Mở ghi")
	key(KEY_ENTER)
	check(scene.board.trees[P].hits == 3 and not scene.board.can_walk(P), "Gốc còn chặn")
	check(not scene.session.reshape(P,false,now), "Chưa thể cào gốc")
	key(KEY_TAB)
	check(scene.get_node("Screen/Overlay/Dialogs/Bag/Row6/Count").text == "× 3", "Túi hiện gỗ")
	for i in [6,7]:
		check(scene.get_node("Screen/Overlay/Dialogs/Bag/Row%d/Icon" % i).get_child_count() == 0, "Không vẽ hạt rau đè vật phẩm rừng")
	check(not scene.session.sell(&"wood",1) and not scene.session.sell(&"forest_seed",1), "Không bán vật phẩm rừng")
	key(KEY_ESCAPE)
	open()
	key(KEY_5)
	key(KEY_SPACE)
	finish()
	key(KEY_SPACE)
	finish()
	check(scene.session.items.get(&"wood") == 3 and scene.session.items.get(&"forest_seed") == 1, "Không nhân đôi vật phẩm")
	check(not scene.board.trees.has(P) and scene.board.can_walk(P), "Dọn gốc")
	key(KEY_4)
	key(KEY_SPACE)
	finish()
	check(scene.board.plots.has(P), "Cào sau khi dọn")
	key(KEY_SPACE)
	confirm()
	now += 120
	open()
	check(not scene.board.trees.has(P) and not scene.board.plots.has(P) and not scene.board.regrowing.has(P), "Cỏ không tự sinh rừng")

func _plant() -> void:
	aim(NEW)
	key(KEY_0)
	key(KEY_E)
	key(KEY_ENTER)
	check(not scene.board.trees.has(NEW) and scene.session.items.get(&"forest_seed") == 1, "Hủy mặc định")
	key(KEY_E)
	var blocker := tmp.get_current_dir().path_join("farm.json.tmp")
	check(DirAccess.make_dir_recursive_absolute(blocker) == OK, "Chặn ghi lúc trồng")
	confirm()
	check(scene.save_message != "" and not scene.board.trees.has(NEW) and scene.session.items.get(&"forest_seed") == 1, "Hoàn tác khi trồng lỗi")
	check(DirAccess.remove_absolute(blocker) == OK, "Mở ghi lúc trồng")
	key(KEY_ENTER)
	check(scene.board.trees.has(NEW) and not scene.board.can_walk(NEW) and not scene.session.items.has(&"forest_seed"), "Trừ một hạt")
	key(KEY_5)
	key(KEY_SPACE)
	finish()
	check(scene.session.items.get(&"wood") == 3 and scene.board.trees.has(NEW), "Không lấy gỗ non")
	key(KEY_0)
	key(KEY_E)
	confirm()
	check(not scene.board.trees.has(NEW) and scene.session.items.get(&"forest_seed") == 1, "Nhổ hoàn hạt")
	key(KEY_E)
	confirm()
	open()
	check(scene.board.trees.has(NEW), "Mở lại còn cây non")

func _growth() -> void:
	var old: Dictionary = scene._snapshot(now)
	now += 43199
	open()
	check(scene.board.trees[NEW].age == 43199 and scene.session.offline_seconds_used == 28800, "Giờ rừng tách hạn rau")
	now += 1
	open()
	check(scene.board.trees[NEW].mature(), "Đủ 12 giờ")
	var s: RefCounted = scene.session
	Data.apply(old,s)
	s.end_day(s.day)
	s.apply_rest(int(old.utc) + 28800)
	check(s.garden.trees[NEW].mature(), "Một đêm và 8 giờ")
	Data.apply(old,s)
	for i in 3:
		s.end_day(s.day)
		check(s.garden.trees[NEW].mature() == (i == 2), "Tuổi cây đêm %d" % (i+1))

func _routes() -> void:
	var s: RefCounted = scene.session
	s.items[&"forest_seed"] = 8
	for p in [Garden.BANK, Vector2i(14,7), Vector2i(19,11), Vector2i(16,8), NEW, Vector2i(31,17)]:
		check(not s.plant_tree(p,p+Vector2i.DOWN), "Cấm trồng %s" % p)
	var center := Vector2i(22,9)
	for d in [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT]:
		s.garden.remove_plot(center+d)
		check(s.plant_tree(center+d,center), "Tạo vách cây")
	check(not s.plant_tree(center+Vector2i.DOWN,center), "Không nhốt người chơi")
	check(not s.plant_tree(center+Vector2i.DOWN,center+Vector2i(0,2)), "Không khóa luống")
	check(s.items[&"forest_seed"] == 5, "Không mất hạt khi bị chặn")
	var sealed: Dictionary = scene._snapshot(now)
	sealed.trees.append({"cell":[22,10],"age":0,"hits":0})
	var path := tmp.get_current_dir().path_join("farm.json")
	var orig := FileAccess.get_file_as_string(path)
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(sealed))
	file.close()
	var store := preload("res://save_store.gd").new(tmp.get_current_dir(),Data.P1A,s.garden.land)
	check(store.mode == &"blocked" and store.map_error.contains("lối"), "Không mở bản lưu chắn lối")
	file = FileAccess.open(path,FileAccess.WRITE)
	file.store_string(orig)
	file.close()

func _saves() -> void:
	open()
	var land: RefCounted = scene.board.land
	var d: Dictionary = scene._snapshot(now)
	check(d.version == Data.P1A_VERSION and Data.valid(d,Data.P1A,land), "Save hiện tại")
	for patch in [{"age":43201},{"hits":4},{"age":100,"hits":1},{"cell":d.cell},{"cell":[16,8]},{"cell":[19,13]}]:
		var bad := d.duplicate(true)
		bad.trees[0].merge(patch,true)
		check(not Data.valid(bad,Data.P1A,land), "Cấm " + str(patch))
	var dup := d.duplicate(true)
	dup.trees.append(dup.trees[0])
	check(not Data.valid(dup,Data.P1A,land), "Không trùng cây")
	d.erase("trees")
	for field in ["silt","wide_can","harvested"]:
		d.erase(field)
	d.items.erase("wood")
	d.version = 8
	d.erase("quick")
	d.erase("fish_first")
	d.erase("pinned_fish")
	for row: Dictionary in d.plots:
		row.erase("sown_season")
	check(Data.valid(d,Data.P1A,land), "Đọc v8")
	Data.apply(d,scene.session)
	check(scene.board.trees.size() == land.starting_trees.size() and scene.board.trees.has(P), "Nhận khoảnh rừng khi nâng cấp")
	scene.board.trees.clear()
	check(scene._save(), "Lưu khi chặt hết")
	open()
	check(scene.board.trees.is_empty(), "Không tự sinh lại rừng")
