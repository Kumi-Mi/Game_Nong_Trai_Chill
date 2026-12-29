extends "res://tests/contributions.gd"
## Ngoài sân, vị trí thế giới phải khớp ô bấm khi thay camera.
const Map := preload("res://garden.gd")
const NE := Vector2i(1,-1)

func _run() -> void:
	open_farm()
	var view := scene.get_node("Ground/Plots/Plot_16_8")
	var border: Control = view.get_node("Border")
	check(Rect2(0,0,16,16).encloses(border.get_rect()), "Viền tràn ô")
	check(view.get_node("Basket").scale.x < 1, "Giỏ quá lớn")
	check(scene.get_node("Farmer/Grip/Swing").scale.x < 1, "Giảm dụng cụ")
	check(scene.y_sort_enabled and scene.get_node("Ground/Forest").y_sort_enabled, "Xếp theo chân")
	check(scene.board.trees.size() > 30 and not scene.get_node("Ground/Forest/Oak_25_4").has_node("Band"), "Bỏ đai, có rừng ven biên")
	check(scene.has_node("Ground/Terrace") and scene.has_node("Farmer/Camera") and scene.has_node("Screen/Overlay"), "Bờ đất, camera và HUD")
	check(scene.board.land.is_low(Vector2i(0,12)) and scene.board.land.restriction(Vector2i(0,8)) == "", "Đất mới ở biên")
	check(scene._snapshot().version == Data.P1A_VERSION, "Save phiên bản hiện tại")
	if not failed:
		_stairs()
		_camera()
		_directions()
		_eight_plots()
		_old_garden()
		check(scene.has_node("Ground/Light/Lowland"), "Tông màu riêng cho bãi thấp")
		var shade: Sprite2D = scene.get_node("Farmer/Shadow")
		check(shade.texture.get_image().get_pixelv(Vector2i(shade.region_rect.position) if shade.region_enabled else Vector2i.ZERO).a == 0, "Bóng chân bo góc")
	scene.free()
	print("POLISH failed=", failed)
	quit(int(failed != 0))

func _stairs() -> void:
	for x in [12, 19, 27, 30, 14, 18, 20]:
		var upper := Vector2i(x, 11)
		var lower := upper + Vector2i.DOWN
		var stairs: bool = x in [12, 19, 27, 30]
		check(scene._can_step(upper, Vector2i.DOWN) == stairs, "Xuống đúng thang %d" % x)
		check(scene._can_step(lower, Vector2i.UP) == stairs, "Lên đúng thang %d" % x)
		check(not scene._can_step(lower, NE), "Chặn cắt chéo bờ %d" % x)
	check(scene._can_step(Vector2i(10,17), Vector2i.DOWN), "Còn lối ra cầu tre")
	warp(Vector2i(14,11), Vector2i.DOWN)
	scene._step(Vector2i.DOWN)
	check(scene.cell == Vector2i(14,11), "Không bước xuyên bờ")
	scene._physics_process(0.5)

func _camera() -> void:
	var crown: Sprite2D = scene.get_node("Ground/Forest/Oak_26_6/Crown")
	warp(Vector2i(26,5),Vector2i.DOWN)
	check(crown.self_modulate.a < 0.6, "Nhìn được người dưới tán")
	warp(Vector2i(26,7),Vector2i.UP)
	check(crown.self_modulate.a == 1.0, "Ra trước tán trở lại đậm")
	var cam: Camera2D = scene.get_node("Farmer/Camera")
	check(cam.enabled and cam.zoom.x > 1, "Bám nhân vật")
	warp(Vector2i(15,10), Vector2i.UP)
	cam.force_update_scroll()
	var tile := Vector2i(16,9)
	scene.session.quick.slots = scene.session.Quick.TOOLS.duplicate()
	key(KEY_1)
	click(root.canvas_transform * Vector2(tile*16+Vector2i(8,8)))
	check(scene._working() and scene.facing == NE, "Click chéo đúng ô sau zoom")
	scene._physics_process(0.7)
	check(scene.board.plots[tile].tilled, "Cuốc chéo")
	key(KEY_M)
	check(root.canvas_transform.is_equal_approx(Transform2D.IDENTITY), "Toàn cảnh")
	var legend := scene.get_node_or_null("Screen/Overlay/HUD/Levels")
	check(legend != null and legend.visible, "Chú thích cao độ ở toàn cảnh")
	var hud := scene.get_node("Screen/Overlay")
	check(not hud.covers(Vector2(568,180)) and hud.covers(Vector2(568,141)), "Chỉ nhãn che chuột trên mặt hồ")
	var legacy := Data.capture(Session.new(0, Callable()), Map.HOME + Vector2i.DOWN, NE, 100, 1)
	check(Data.valid(legacy) and legacy.facing == [1,0], "P0 vẫn lưu được khi vừa đi chéo")
	key(KEY_M)
	scene._show_room(true)
	scene._refresh()
	check(root.canvas_transform.is_equal_approx(Transform2D.IDENTITY), "Trong nhà")
	scene._show_room(false)
	scene._refresh()

func _press(code: Key, down: bool, turn := false) -> void:
	var e := InputEventKey.new()
	e.pressed = down
	e.keycode = code
	e.shift_pressed = turn
	root.push_input(e,true)

func _directions() -> void:
	var origin := Vector2i(16,10)
	warp(origin,Vector2i.UP)
	for x in [-1,0,1]:
		for y in [-1,0,1]:
			var dir := Vector2i(x,y)
			if dir == Vector2i.ZERO:
				continue
			warp(origin,Vector2i.UP)
			scene._step(dir)
			check(scene.cell == origin + dir and is_equal_approx(scene._remaining, scene.STEP * Vector2(dir).length()), "Vận tốc %s" % dir)
			scene._physics_process(0.5)
	warp(origin,Vector2i.UP)
	for down in [true,false]:
		_press(KEY_W,down,true)
		_press(KEY_D,down,true)
	check(scene.cell == origin and scene.facing == NE, "Quay tại chỗ chéo")
	check(scene._save(), "Lưu hướng chéo")
	open_farm()
	check(scene.facing == NE and scene.cell == origin, "Đọc hướng chéo")
	for down in [true,false]:
		_press(KEY_W,down)
		_press(KEY_D,down)
	check(scene.cell == origin+NE, "W+D đi chéo")
	scene._physics_process(0.6)
	warp(Vector2i(14,6), Vector2i.UP)
	scene._step(NE)
	check(scene.cell == Vector2i(14,6), "Không xuyên chéo hàng rào")
	var s = scene.session
	s.wide_can = true
	for p in [Vector2i(17,8),Vector2i(16,8),Vector2i(17,9)]:
		var plot = scene.board.plots[p]
		plot.crop = &"cabbage"
		plot.tilled = true
		plot.watered = false
		plot.locked_yield = 0
		plot.progress = 0
	var cells: Array = s.water_targets(Vector2i(17,8), NE)
	check(cells.size() == 3 and Vector2i(16,8) in cells and Vector2i(17,9) in cells, "Bình chéo chỉ tưới ba ô kề")
	open_farm()

func _eight_plots() -> void:
	var center := Vector2i(14,9)
	warp(center, Vector2i.UP)
	scene.session.quick.slots = scene.session.Quick.TOOLS.duplicate()
	key(KEY_4)
	for x in [-1,0,1]:
		for y in [-1,0,1]:
			if x == 0 and y == 0:
				continue
			var p := center + Vector2i(x,y)
			click(root.canvas_transform * Vector2(p*16 + Vector2i(8,8)))
			scene._physics_process(0.7)
			check(scene.board.plots.has(p), "Cào ô kề %s" % p)
			var edge := scene.get_node_or_null("Ground/Plots/Plot_%d_%d/Border" % [p.x,p.y]) as Control
			check(edge != null and Rect2(0,0,16,16).encloses(edge.get_rect()), "Viền ô mới %s" % p)
	open_farm()

func _old_garden() -> void:
	var s = scene.session
	var old: Dictionary = scene._snapshot()
	old.version = 16
	old.facing = [0,-1]
	old.trees = [{"cell":[27,4],"hits":2,"age":43200}]
	Data.apply(old,s)
	check(not scene.board.trees.has(Vector2i(25,4)) and scene.board.trees[Vector2i(27,4)].hits == 2, "Không hồi cây cũ")
	check(scene.board.trees.size() > 20 and scene.board.keeps_access(scene.cell), "Nhập rừng mới an toàn")
	var edge: Vector2i = scene.board.land.edge_trees[0]
	check(scene.board.trees.has(edge), "Có cây biên")
	for i in 4:
		check(s.chop(edge) != "", "Chặt biên")
	check(not scene.board.trees.has(edge) and s.items.get(&"wood") == 3, "Dọn gốc và nhận gỗ")
	check(scene._save(), "Lưu rừng")
	open_farm()
	check(not scene.board.trees.has(edge) and not scene.board.trees.has(Vector2i(25,4)), "Không sinh lại cây")
