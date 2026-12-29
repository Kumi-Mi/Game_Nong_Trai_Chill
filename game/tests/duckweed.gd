extends SceneTree
## P1b-03 · Bèo trên một luống, một quyền ở cầu, không ghi vào vườn thật.
const FARM := preload("res://farm.tscn")
const Session := preload("res://farm_session.gd")
const Data := preload("res://save_data.gd")
const PLOT := Vector2i(18,13)
const PIER := Vector2i(10,18)
const LAKE := Vector2i(31,10)
const WATER := Vector2(560,168)
var now := 1900000000
var failed := 0
var scene: Node
var temp := DirAccess.create_temp("chill-weed")

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", message)

func open_farm() -> void:
	if scene:
		scene.free()
	scene = FARM.instantiate()
	check(scene.save_dir == "user://farm-p1b","Thư mục thử riêng")
	scene.utc_now = func() -> int: return now
	scene.save_dir = temp.get_current_dir()
	scene.session.random_int = func(low: int, _high: int) -> int: return low
	root.add_child(scene)
	scene.set_physics_process(false)
	key(KEY_ENTER)
	scene.session.quick.slots = scene.session.Quick.TOOLS.duplicate()

func key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event, true)

func click(p: Vector2, button := MOUSE_BUTTON_LEFT) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = button
		event.pressed = down
		event.position = p
		root.push_input(event, true)

func warp(p: Vector2i, face: Vector2i) -> void:
	scene.cell = p
	scene.facing = face
	scene.get_node("Farmer").position = p * 16
	scene._refresh()

func tap(path: String) -> void:
	var part := scene.get_node("Screen/Overlay/" + path) as Control
	check(part.is_visible_in_tree(), "Nút ẩn " + path)
	click(part.get_global_rect().get_center())

func _run() -> void:
	open_farm()
	check(scene.session.has_method("place_weed"),"Thiếu luật thả bèo")
	check(scene._snapshot().version == Data.P1A_VERSION,"Lưu lượt đầu và bèo với phiên bản hiện tại")
	if not failed:
		_rules()
		_storage()
	check(scene.has_node("Screen/Overlay/Dialogs/FishBook/Weed"),"Thiếu nút thả bèo")
	if not failed:
		_ui()
		_placement_failure()
		_first_cast()
		_midnight()
	scene.free()
	print("DUCKWEED failed=",failed)
	quit(int(failed != 0))

func _session():
	var s := Session.new(now,func(lo: int,_hi: int) -> int: return lo,true)
	s.garden.use_land(scene.board.land)
	s.fish_book.record(&"crucian",1,360,"Trời êm","lake")
	return s

func _rules() -> void:
	var s = _session()
	check(not s.place_weed(PLOT,&"perch"),"Loài lạ")
	for p in [Vector2i(16,13),Vector2i(18,8),Vector2i(15,12)]:
		check(not s.place_weed(p,&"crucian"),"Không đặt sai ô %s" % p)
	check(s.reshape(Vector2i(22,12),false,now) and s.place_weed(Vector2i(22,12),&"crucian"),"Luống mới cào")
	s = _session()
	s.end_day(1)
	check(not s.place_weed(PLOT,&"crucian"),"Mưa không được đặt")
	s.choose_gate(&"drain")
	check(not s.place_weed(PLOT,&"crucian"),"Xả vẫn mưa")
	s = _session()
	s.silt = true
	check(s.place_weed(PLOT,&"crucian") and not s.place_weed(PLOT,&"crucian"),"Một lần dù chưa mở ghim")
	check(not s.till(PLOT) and not s.reshape(PLOT,true,now) and s.garden.can_walk(PLOT),"Chặn cuốc, lấp, vẫn đi được")
	check(s.silt and s.harvested.is_empty() and not s.garden.plots[PLOT].tilled,"Giữ phù sa và trạng thái đất")
	check(s.cast_at(LAKE,WATER),"Câu hồ")
	s.line.result = &"caught"
	check(s.finish_cast() == &"perch" and s.weed.active(),"Hồ không dùng quyền")
	for result in [&"cancel",&"early",&"miss",&"late",&"full"]:
		check(s.cast_line(PIER,Vector2i.DOWN) and not s.line.guided,"Bèo cần tự giật")
		match result:
			&"cancel": s.line.cancel()
			&"early": s.line.hook()
			&"miss":
				s.line.advance(s.line.wait_seconds)
				s.line.hook()
			&"late": s.line.advance(10)
			&"full":
				s.items[&"crucian"] = Session.MAX_INT
				s.line.result = &"caught"
		check(s.finish_cast() == result and s.weed.active(),str(result))
	s.items.erase(&"crucian")
	check(s.cast_at(PIER,Vector2(220,310)) and not s.line.guided,"Chuột ở cầu")
	s.line.advance(s.line.target_time)
	s.line.hook()
	check(s.finish_cast() == &"crucian" and s.coins == 40 and not s.pier_taught,"Nhận đúng loài không thưởng")
	check(not s.weed.active() and not s.till(PLOT),"Dùng xong vẫn giữ đất")
	check(s.cast_line(PIER,Vector2i.DOWN) and s.line.guided,"Trả lượt hỗ trợ")
	s.line.advance(10)
	check(s.finish_cast() == &"perch","Lần sau câu thường")
	check(s.end_day(1) and not s.weed.cast_today and s.till(PLOT),"Qua ngày trả đất")
	s = _session()
	check(s.till(PLOT) and s.place_weed(PLOT,&"crucian") and not s.sow(PLOT,&"carrot_seed"),"Đất đã xới")
	check(s.end_day(1) and not s.weed.active() and s.garden.plots[PLOT].tilled,"Không dùng vẫn trả luống đã xới")
	for weather: String in ["Hạn","Rét"]:
		s = _session()
		while s.weather != weather and s.day < 29:
			s.end_day(s.day)
		check(s.weather == weather and s.place_weed(PLOT,&"crucian"),"Đặt ngày " + weather)
	s = _session()
	s.end_day(1)
	s.choose_gate(&"drain")
	s.end_day(2)
	for p in s.garden.plots.keys():
		if s.garden.plots[p].crop != &"":
			check(s.harvest(p) > 0,"Thu hết cây ban đầu")
		check(s.reshape(p,true,now),"Lấp luống trống")
	check(not s.place_weed(PLOT,&"crucian") and not s.reshape(PLOT,false,now+119),"Chờ cỏ mọc lại")
	s.garden.expire_grass(now+120)
	while s.raining:
		s.end_day(s.day)
	check(s.garden.plots.is_empty() and s.reshape(PLOT,false,now+120) and s.place_weed(PLOT,&"crucian"),"Không cần giữ luống gốc")

func _storage() -> void:
	var s = _session()
	var land = s.garden.land
	s.place_weed(PLOT,&"crucian")
	var d := Data.capture(s,PIER,Vector2i.DOWN,now,1)
	check(Data.valid(d,Data.P1A,land),"Đọc v14")
	check(not Data.valid(d.merged({"cast_today":1},true),Data.P1A,land),"Cờ đã thả phải là bool")
	for diff in [{"cell":[16,13]},{"cell":[18,8]},{"cell":[30,14]},{"day":2},{"fish":"perch"},{"used":true},{"used":1}]:
		var bad := d.duplicate(true)
		bad.duckweed.merge(diff,true)
		check(not Data.valid(bad,Data.P1A,land),"Từ chối bèo sai %s" % diff)
	d.erase("duckweed")
	d.erase("cast_today")
	check(not Data.valid(d,Data.P1A,land),"v14 cần cờ đã thả")
	d.version = 13
	check(Data.valid(d,Data.P1A,land),"Đọc v13")
	Data.apply(d,s)
	check(s.place_weed(PLOT,&"crucian"),"v13 không đoán lịch sử thả")

func _ui() -> void:
	var s = scene.session
	s.fish_book.record(&"crucian",1,360,"Trời êm","lake")
	warp(PLOT+Vector2i.UP,Vector2i.DOWN)
	key(KEY_F)
	key(KEY_S)
	key(KEY_B)
	check(scene.panel == "Thả bèo?","F rồi B mở xác nhận")
	key(KEY_ENTER)
	check(not s.weed.active() and scene.panel == "Sổ cá","Mặc định hủy")
	key(KEY_ESCAPE)
	key(KEY_TAB)
	tap("Dialogs/Bag/Group2")
	tap("Dialogs/Bag/Book")
	tap("Dialogs/FishBook/Row1")
	tap("Dialogs/FishBook/Weed")
	tap("Dialogs/Weed/Accept")
	check(s.weed.active() and scene.panel == "" and s.fish_book.pinned == &"","Chốt bằng chuột không đổi ghim")
	key(KEY_F)
	var book := scene.get_node("Screen/Overlay/Dialogs/FishBook")
	check(book.get_node("Weed").disabled and book.get_node("WeedTip").text.contains("Cá diếc"),"Sổ vẫn chỉ đúng loài nhắm khi xem loài khác")
	key(KEY_F)
	now += 48*3600
	open_farm()
	s = scene.session
	check(s.day == 1 and s.weed.active() and scene.get_node("Ground")._views[PLOT].get_node("Duckweed").visible,"Nghỉ 48 giờ")
	warp(PIER,Vector2i.DOWN)
	key(KEY_3)
	key(KEY_SPACE)
	scene._physics_process(s.line.target_time)
	var blocker := temp.get_current_dir().path_join("farm.json.tmp")
	DirAccess.make_dir_absolute(blocker)
	key(KEY_SPACE)
	check(scene.save_message != "" and s.weed.active() and not s.items.has(&"crucian"),"Lỗi ghi hoàn quyền")
	DirAccess.remove_absolute(blocker)
	key(KEY_ENTER)
	key(KEY_ENTER)
	open_farm()
	check(scene.session.weed.used and scene.session.items.get(&"crucian") == 1,"Thử lại không nhân đôi")

func _placement_failure() -> void:
	temp = DirAccess.create_temp("weed-confirm")
	open_farm()
	var s = scene.session
	s.fish_book.record(&"perch",1,360,"Trời êm","lake")
	warp(PLOT+Vector2i.UP,Vector2i.DOWN)
	check(s.till(PLOT),"Xới trước khi đặt")
	key(KEY_E)
	check(scene.seed_row == 0,"E vẫn gieo được")
	key(KEY_ESCAPE)
	key(KEY_F)
	key(KEY_B)
	key(KEY_D)
	var blocker := temp.get_current_dir().path_join("farm.json.tmp")
	DirAccess.make_dir_absolute(blocker)
	key(KEY_ENTER)
	check(scene.save_message != "" and not s.weed.active(),"Không chiếm đất khi lỗi ghi")
	DirAccess.remove_absolute(blocker)
	key(KEY_ENTER)
	check(s.weed.active() and scene.panel == "","Ghi lại thành công")
	key(KEY_E)
	check(scene.seed_row == -1 and scene.panel == "","E không mở hạt trên bèo")
	warp(PIER,Vector2i.DOWN)
	key(KEY_3)
	DirAccess.make_dir_absolute(blocker)
	key(KEY_SPACE)
	check(scene.save_message != "" and s.line == null and not s.weed.cast_today and s.weed.active(),"Ghi lượt đầu thất bại")
	DirAccess.remove_absolute(blocker)
	key(KEY_ENTER)
	check(not s.weed.cast_today and s.line == null,"Thử ghi không tự thả")
	key(KEY_SPACE)
	check(s.weed.cast_today and s.line != null and not s.line.guided,"Thả lại")
	open_farm()
	check(scene.session.line == null and scene.session.weed.active() and scene.session.weed.cast_today,"Đóng giữa lượt còn quyền")

func _first_cast() -> void:
	for mouse in [false,true]:
		temp = DirAccess.create_temp("weed-first")
		open_farm()
		warp(LAKE if mouse else PIER,Vector2i.DOWN)
		key(KEY_3)
		click(Vector2(310,140))
		check(not scene.session.weed.cast_today,"Bấm lên cạn")
		if mouse:
			click(WATER)
		else:
			key(KEY_SPACE)
		check(scene.session.line != null and scene._store.data.cast_today,"Ghi ngay khi thả")
		key(KEY_F)
		key(KEY_B)
		check(scene.panel == "Sổ cá" and scene.get_node("Screen/Overlay/Dialogs/FishBook/Weed").disabled,"Không đặt giữa lượt câu")
		key(KEY_F)
		click(WATER,MOUSE_BUTTON_RIGHT)
		check(scene.session.line == null,"Chuột phải hủy")
		var serial: int = scene._store.data.serial
		if mouse:
			click(WATER)
		else:
			key(KEY_SPACE)
		check(scene.session.line != null and scene._store.data.serial == serial,"Lượt tiếp theo không ghi thêm khi thả")
		click(WATER,MOUSE_BUTTON_RIGHT)
		open_farm()
		scene.session.fish_book.record(&"perch",1,360,"Trời êm","lake")
		check(not scene.session.place_weed(PLOT,&"perch"),"Hủy rồi mở lại không đặt được")

func _midnight() -> void:
	temp = DirAccess.create_temp("weed-night")
	open_farm()
	var s = scene.session
	s.fish_book.record(&"crucian",1,360,"Trời êm","lake")
	s.minute_of_day = 1319
	s.place_weed(PLOT,&"crucian")
	warp(PIER,Vector2i.DOWN)
	key(KEY_3)
	key(KEY_SPACE)
	scene._physics_process(s.line.target_time)
	key(KEY_SPACE)
	open_farm()
	s = scene.session
	check(s.day == 2 and not s.weed.cast_today and not s.weed.active() and s.items.get(&"crucian") == 1,"Nhận cá rồi sáng ngày 2")
