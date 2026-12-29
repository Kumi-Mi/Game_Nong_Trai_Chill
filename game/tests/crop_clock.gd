extends SceneTree
## P1a-10. Không chờ hai phút thật, mỗi lần nhảy giờ dùng cùng một mốc UTC.
const FARM := preload("res://farm.tscn")
const Data := preload("res://save_data.gd")
const HIGH := Vector2i(16,9)
const LOW := Vector2i(18,14)
const SEED := &"tomato_seed"
var temp := DirAccess.create_temp("chill-clock")
var scene: Node
var now := 1000
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ",message)

func key(code: Key) -> void:
	for down in [true,false]:
		var event := InputEventKey.new()
		event.pressed = down
		event.keycode = code
		root.push_input(event,true)

func open() -> void:
	if scene:
		scene.free()
	scene = FARM.instantiate()
	scene.save_dir = temp.get_current_dir()
	scene.utc_now = func() -> int: return now
	root.add_child(scene)
	scene.set_physics_process(false)
	key(KEY_ENTER)
	scene.session.quick.slots = scene.session.Quick.TOOLS.duplicate()

func _run() -> void:
	open()
	await process_frame
	check(scene.session.has_method("ripen_due"), "Thiếu xử lý chín theo giờ thực")
	check(scene.has_node("Ground/Plots/Plot_16_9/Countdown"), "Thiếu đồng hồ luống")
	check(scene.has_node("Screen/Overlay/Dialogs/Seeds/Row4"), "Thiếu hạt cà chua")
	if scene.session.has_method("ripen_due"):
		_growth()
		_rain()
	if failed == 0:
		_ui()
		_save()
		_boundaries()
	scene.free()
	print("CROP_CLOCK failed=",failed)
	quit(1 if failed else 0)

func planted(day: int, p: Vector2i) -> RefCounted:
	var s: RefCounted = Data.Session.new(1000,func(_a: int,_b: int) -> int: return 17,true)
	s.day = day
	check(s.buy(SEED,1) and s.coins == 37 and s.till(p) and s.sow(p,SEED,1000),"Gieo hạt 3 xu")
	return s

func _growth() -> void:
	var s := planted(14,HIGH)
	check(s.water(HIGH) and s.end_day(14), "Tưới một lần trước khi ngủ")
	check(not s.ripen_due(1119) and s.harvest(HIGH) == 0, "Ngủ không cộng bước")
	check(s.ripen_due(1120) and not s.ripen_due(1120), "Đúng mốc, không khóa hai lần")
	check(s.harvest(HIGH) == 3 and s.harvest(HIGH) == 0 and s.sell(&"tomato",3) and s.coins == 43,"Mùa gieo Hạ, bán 2 xu mỗi quả")
	check(s.sow(HIGH,&"carrot_seed") and not s.ripen_due(2000), "Vụ sau không nhận hạn cũ")
	s = planted(1,HIGH)
	s.offline_seconds_used = 28800
	s.apply_rest(1090)
	s.apply_rest(1080)
	check(s.harvest(HIGH) == 0 and s.last_utc == 1090,"Không tính lùi")
	s.apply_rest(1120)
	check(s.harvest(HIGH) == 1, "Trần nghỉ không chặn vụ khô, sàn 1 quả")
	s = planted(1,HIGH)
	s.water(HIGH)
	s.till(LOW)
	s.sow(LOW,&"carrot_seed")
	s.water(LOW)
	s.apply_rest(15400)
	check(s.harvest(HIGH) == 2 and s.harvest(LOW) == 3,"Hai đồng hồ trong một vườn")
	s = planted(21,HIGH)
	s.water(HIGH)
	s.end_day(21)
	s.ripen_due(1120)
	check(s.harvest(HIGH) == 2,"Qua đêm không cần chăm lại")

func _rain() -> void:
	for choice: StringName in [&"", &"hold", &"drain"]:
		var s := planted(1,LOW)
		s.water(LOW)
		s.end_day(1)
		s.offline_seconds_used = 28800
		check(s.drain_after(1090) == 30 and s.gate == &"", "Cảnh báo trước 30 giây")
		if choice != &"":
			s.choose_gate(choice)
		s.apply_rest(1119)
		check(s.gate == choice, "Chưa chín chưa tự xả")
		s.apply_rest(1120)
		check(s.gate == (&"hold" if choice == &"hold" else &"drain"),"Tôn trọng cống")
		check(s.harvest(LOW) == (1 if choice == &"hold" else 2), "Ngập chỉ giảm một lần")
	var rain := planted(1,LOW)
	rain.end_day(1)
	check(rain.ripen_due(1120) and rain.gate == &"drain" and rain.harvest(LOW) == 2,"Tự xả lúc đang chơi")
	var high := planted(1,HIGH)
	high.end_day(1)
	high.ripen_due(1120)
	check(high.gate == &"" and high.harvest(HIGH) == 2,"Mưa đủ ẩm, bờ cao không xả")

func _ui() -> void:
	var s: RefCounted = scene.session
	scene.cell = Vector2i(7,13)
	scene.facing = Vector2i.UP
	key(KEY_E)
	key(KEY_W)
	check(scene.market_row == 14, "Hạt rừng ở cuối sạp")
	key(KEY_W)
	key(KEY_ENTER)
	check(s.items.get(SEED,0) == 1,"Mua tại sạp")
	scene.cell = HIGH + Vector2i.DOWN
	s.till(HIGH)
	key(KEY_E)
	for i in 4:
		key(KEY_S)
	check(scene.seed_row == 4,"Chọn cà chua trên trang đầu")
	check(scene.get_node("Screen/Overlay/Dialogs/Seeds/Row4/Stages").text == "02:00","Bảng hạt")
	key(KEY_ENTER)
	scene._physics_process(0.07)
	check(s.garden.plots[HIGH].crop == &"", "Chưa chạm chưa gieo")
	now += 3
	scene._physics_process(0.7)
	var view := scene.get_node("Ground/Plots/Plot_16_9")
	var timer: Label = view.get_node("Countdown")
	check(timer.z_index + timer.get_parent().z_index == 0 and timer.get_global_rect().size.x < 16, "Đồng hồ dưới bảng và có khe giữa ô")
	check(timer.position.y + timer.size.y * timer.scale.y <= 16, "Không bị hàng dưới cắt số")
	check(timer.visible and timer.text == "02:00", "Bắt đầu ở khung chạm")
	key(KEY_2)
	key(KEY_SPACE)
	scene._physics_process(0.7)
	check(scene.get_node("Screen/Overlay/HUD/Hints/Detail").text.contains("02:00"), "Vẫn đọc được giờ khi bình che luống")
	key(KEY_TAB)
	var serial: int = scene._store.data.serial
	var elapsed: float = s.active_seconds
	now += 90
	scene._physics_process(0.1)
	check(scene.panel == "Túi đồ" and s.active_seconds == elapsed and timer.text == "00:30", "Trong túi chỉ cây nhanh tiếp tục")
	check(scene._store.data.serial == serial, "Không ghi mỗi giây")
	key(KEY_TAB)
	check(scene._save(), "Lưu lúc còn 30 giây")
	open()
	view = scene.get_node("Ground/Plots/Plot_16_9")
	check(view.get_node("Countdown").text == "00:30","Mở lại còn 30 giây")
	key(KEY_ESCAPE)
	now += 30
	scene._physics_process(0.1)
	check(view.get_node("Basket").visible and not view.get_node("Countdown").visible, "Hiện giỏ khi tạm dừng")
	open()
	check(scene.session.harvest(HIGH) == 2 and scene.session.harvest(HIGH) == 0,"Mở lại không cộng đôi")
	check(scene.get_node("Ground/Plots/Plot_16_13/Steps").visible,"Cây mùa có chỉ báo bước")

func _save() -> void:
	var s: RefCounted = scene.session
	var land: RefCounted = scene.board.land
	check(s.buy(SEED,1) and s.sow(HIGH,SEED,now) and scene._save(),"Lưu vụ trước khi chặn ghi")
	scene.get_node("Ground").refresh()
	var d: Dictionary = scene._snapshot(now)
	var prior: Dictionary = Data.capture(Data.Session.new(now,func(_a: int,_b: int) -> int: return 17,true),Vector2i(8,8),Vector2i.UP,now,1)
	prior.version = 11
	prior.erase("fish_first")
	prior.erase("pinned_fish")
	check(Data.valid(prior,Data.P1A,land),"Đọc save v11")
	prior.items[SEED] = 1
	check(not Data.valid(prior,Data.P1A,land),"Không nhận hạt mới trong v11")
	check(d.version == Data.P1A_VERSION and Data.valid(d,Data.P1A,land), "Save hiện tại")
	for row: Dictionary in d.plots:
		if row.crop == "tomato":
			row.ripe_at = now + 121
			check(not Data.valid(d,Data.P1A,land),"Chặn thời hạn sai")
			row.erase("ripe_at")
			check(not Data.valid(d,Data.P1A,land),"Chặn thiếu hạn")
	var path := temp.get_current_dir().path_join("farm.json.tmp")
	check(DirAccess.make_dir_recursive_absolute(path) == OK,"Giả lập lỗi ghi")
	now += 120
	scene._physics_process(0.1)
	check(scene.save_message != "" and s.harvest(HIGH) == 0,"Lỗi ghi hoàn tác")
	check(DirAccess.remove_absolute(path) == OK,"Gỡ lỗi ghi")
	key(KEY_ENTER)
	check(scene.save_message == "" and s.harvest(HIGH) == 1,"Thử lưu lại một lần")

func _boundaries() -> void:
	var s: RefCounted = scene.session
	s.silt = true
	check(s.till(LOW) and s.buy(SEED,2) and s.sow(LOW,SEED,now),"Cà chua nhận phù sa")
	s.end_day(1)
	check(scene._save(),"Lưu đầu ngày mưa")
	scene.get_node("Ground").refresh()
	now += 90
	scene._physics_process(0.1)
	check(scene.get_node("Screen/Overlay/HUD/Notice/Text").text.contains("00:30"),"Cảnh báo tự xả khi chơi")
	open()
	now += 30
	scene._physics_process(0.1)
	check(scene.session.gate == &"drain" and scene.session.drain_reason == &"timer","Bãi thấp tự xả đúng hạn")
	open()
	s = scene.session
	check(s.harvest(LOW) == 3 and not s.silt,"Tự xả và phù sa không nhân đôi")
	check(s.sow(HIGH,SEED,now),"Vụ gần 22 giờ")
	s.active_seconds = 719.9
	scene.get_node("Ground").refresh()
	now += 120
	scene._physics_process(0.2)
	check(s.day == 3 and s.harvest(HIGH) == 2, "Chốt khi còn mưa trước 22 giờ")
	check(s.buy(SEED,1) and s.sow(HIGH,SEED,now),"Vụ sát khung tưới")
	scene.cell = HIGH + Vector2i.DOWN
	scene.facing = Vector2i.UP
	scene.get_node("Ground").refresh()
	key(KEY_2)
	key(KEY_SPACE)
	check(scene._working(),"Đang vung bình")
	now += 120
	scene._physics_process(0.6)
	check(s.harvest(HIGH) == 1, "Chín trước khung chạm thì tưới muộn không tăng sản lượng")
