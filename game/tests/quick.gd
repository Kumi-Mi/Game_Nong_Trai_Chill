extends "res://tests/contributions.gd"

func drag(source: Control,dest: Control) -> void:
	var button := InputEventMouseButton.new()
	button.position = source.get_global_rect().get_center()
	button.button_index = MOUSE_BUTTON_LEFT
	button.pressed = true
	root.push_input(button,true)
	var motion := InputEventMouseMotion.new()
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	motion.relative = dest.get_global_rect().get_center()-button.position
	motion.position = button.position + motion.relative
	root.push_input(motion,true)
	button.pressed = false
	button.position = motion.position
	root.push_input(button,true)

func _inventory() -> void:
	var s = scene.session
	var bag = scene.get_node("Screen/Overlay/Dialogs/Bag")
	key(KEY_TAB)
	tap("Dialogs/Bag/Group1")
	drag(bag.get_node("Row4/Pick"),bag.get_node("Tools/Slot2"))
	check(s.quick.slots[1]=="carrot_seed" and s.items.wood==4,"Kéo đè giữ gỗ trong túi")
	click(bag.get_node("Tools/Slot1").get_global_rect().get_center(),MOUSE_BUTTON_RIGHT)
	check(s.quick.slots[0]=="" and scene.panel=="Túi đồ","Gỡ không đóng túi")
	key(KEY_2)
	var bed := Vector2i(18,9)
	warp(bed+Vector2i.DOWN,Vector2i.UP)
	for i in 2:
		check(s.till(bed),"Cuốc trước gieo")
		click(root.canvas_transform*Vector2(bed*16+Vector2i(8,8)))
		check(scene.panel=="" and s.items.carrot_seed==2-i,"Không mở bảng, chưa trừ hạt")
		scene._physics_process(0.7)
		check(s.garden.plots[bed].crop==&"carrot","Gieo khi chạm")
		bed.x -= 1
	check(s.quick.slots[1]=="" and scene.selected=="","Hết hạt, trống ô")
	var before: Dictionary = scene._snapshot()
	check(s.buy(&"forest_seed",1) and scene._save(before) and s.quick.slots[0]=="forest_seed","Mua tự gán")
	warp(Vector2i(14,10),Vector2i.UP)
	key(KEY_1)
	click(root.canvas_transform*Vector2(232,152))
	scene._physics_process(0.7)
	check(scene.board.trees.has(Vector2i(14,9)) and scene.panel=="","Trồng rừng trực tiếp")
	s.quick.slots = Session.Quick.TOOLS.duplicate()
	before = scene._snapshot()
	check(s.buy(&"forest_seed",1) and scene._save(before) and s.quick.slots==Session.Quick.TOOLS and s.items.forest_seed==1,"Đầy thanh vẫn mua")
	s.meals["1"] = 1
	key(KEY_TAB)
	tap("Dialogs/Bag/Meals")
	var kitchen = scene.kitchen
	if kitchen.has_node("Shortcuts"):
		drag(kitchen.get_node("Row1"),kitchen.get_node("Shortcuts/Slot1"))
	check(s.quick.slots[0]=="meal1","Gán món ăn")
	key(KEY_ESCAPE)
	var old: Dictionary = scene._snapshot()
	old.version = 25
	old.erase("quick")
	old.erase("removed")
	old.cell = [8,8]
	check(Data.valid(old,Data.P1A,s.garden.land),"Đọc v25")
	var bad: Dictionary = scene._snapshot()
	bad.quick[1] = bad.quick[0]
	check(not Data.valid(bad,Data.P1A,s.garden.land),"Từ chối gán trùng")

func _run() -> void:
	open_farm()
	var s = scene.session
	var p := Vector2i(18,6)
	s.items[&"wood"] = 4
	check(s.toggle_fence(p,p+Vector2i.UP) and s.items.wood == 4 and s.garden.can_walk(p),"Tháo rào cũ không hoàn gỗ")
	check(s.toggle_fence(p,p+Vector2i.UP) and s.items.wood == 2,"Nối rào cũ")
	check(s.garden.can_walk(Vector2i(7,4)) and not s.garden.can_walk(Vector2i(7,7)), "Mái nhà và thân nhà")
	check(s.garden.can_walk(Vector2i(7,10)) and not s.garden.can_walk(Vector2i(7,12)), "Mái quầy và thân quầy")
	check(s.get("quick") != null,"Có thanh nhanh")
	if not failed:
		check(s.quick.slots == ["","","","","",""],"Sáu ô trống")
		key(KEY_TAB)
		tap("Dialogs/Bag/Group4")
		var source: Control = scene.get_node("Screen/Overlay/Dialogs/Bag/Palette/Slot6")
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = source.get_global_rect().get_center()
		event.double_click = true
		event.pressed = true
		root.push_input(event,true)
		event.pressed = false
		root.push_input(event,true)
		check(s.quick.slots[0]=="fence","Nhấp đúp gán rào")
		key(KEY_ESCAPE)
		key(KEY_1)
		check(scene.tool == 5,"Cầm rào")
		key(KEY_1)
		check(scene.tool == -1,"Bỏ chọn")
		key(KEY_1)
		warp(p+Vector2i.UP,Vector2i.DOWN)
		click(root.canvas_transform * Vector2(p*16+Vector2i(8,8)),MOUSE_BUTTON_RIGHT)
		scene._physics_process(0.7)
		check(s.items.wood == 4 and s.quick.slots[1]=="wood","Tháo rào tự dựng và nhận gỗ")
		open_farm()
		check(scene.session.quick.slots.slice(0,2)==["fence","wood"] and scene.tool==-1 and scene.board.can_walk(p),"Giữ bố cục và rào đã tháo")
		warp(p,Vector2i.DOWN)
		check(scene._save(),"Lưu trên ô vừa tháo")
		open_farm()
		check(scene.cell == p and scene.save_message == "","Đọc lại ô rào đã tháo")
		warp(p+Vector2i.UP,Vector2i.DOWN)
		key(KEY_1)
		var point := root.canvas_transform * Vector2(p*16+Vector2i(8,8))
		click(point)
		scene._physics_process(0.7)
		click(point)
		scene._physics_process(0.7)
		check(scene.board.fences.has(p) and scene.session.items.wood==2,"Trái chỉ đặt, không tháo")
		click(point,MOUSE_BUTTON_RIGHT)
		scene._physics_process(0.7)
		check(not scene.board.has_fence(p) and scene.session.items.wood==4,"Phải tháo")
		warp(Vector2i(8,4),Vector2i.DOWN)
		check(scene.get_node("Ground/House").modulate.a<1,"Mờ mái nhà")
		warp(Vector2i(7,10),Vector2i.DOWN)
		check(scene.get_node("Ground/Shop/Awning").modulate.a<1 and scene.get_node("Ground/Shop/SenAwning").modulate.a==1,"Chỉ mờ đúng quầy")
		_inventory()
	scene.free()
	print("QUICK failed=",failed)
	quit(int(failed != 0))
