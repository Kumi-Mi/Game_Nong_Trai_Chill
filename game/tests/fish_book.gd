extends SceneTree
## Lượt thử dùng thư mục riêng, điều khiển qua bàn phím và tọa độ viewport.
const FARM := preload("res://farm.tscn")
const PIER := Vector2i(10,18)
const BANK := Vector2i(19,13)
var failed := 0
var scene: Node
var temp := DirAccess.create_temp("chill-fish-book")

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
	scene.utc_now = func() -> int: return 1000
	scene.session.continuous = true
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

const Data := preload("res://save_data.gd")

func _run() -> void:
	open_farm()
	await process_frame
	check(scene.session.get("fish_book") != null,"Thiếu sổ cá")
	check(scene.has_node("Screen/Overlay/Dialogs/FishBook"),"Thiếu bảng sổ")
	check(scene.has_node("Screen/Overlay/HUD/FishPin"),"Thiếu ghim")
	if scene.session.get("fish_book") != null:
		_rules()
		_catches()
	if failed == 0:
		_view()
		_storage()
	scene.free()
	print("FISH_BOOK failed=",failed)
	quit(1 if failed else 0)

func _rules() -> void:
	var book: RefCounted = scene.session.fish_book
	check(book.weights(1,960,"Mưa lớn","field") == [7,1,5,0,0,0],"Xuân, ruộng, 16 giờ")
	check(book.weights(8,599,"Hạn","pier") == [1,1,1,7,0,0],"Hạ, hạn, cầu")
	check(book.weights(8,600,"Hạn","lake") == [1,3,1,3,0,3],"10 giờ ở hồ")
	check(book.weights(15,1199,"Mưa lớn","lake") == [3,1,7,1,5,0],"Thu, 19:59")
	check(book.weights(15,1200,"Mưa lớn","pier") == [1,1,5,1,5,0],"20 giờ hết khung")
	check(book.weights(28,959,"Rét","pier") == [1,7,1,1,0,0],"Đông và rét")
	check(book.weights(29,360,"Trời êm","pier") == [3,1,1,3,0,0],"Tháng mới")
	for day in range(1,29):
		for minute in [360,599,600,959,960,1199,1200,1319]:
			var weights: Array = book.weights(day,minute,"Trời êm","pier")
			check(weights.slice(0,4).min() >= 1,"Cầu đủ 4 loài")
			check(book.weights(day,minute,"Mưa lớn","field")[3] == 0,"Ruộng không có lóc")
	check(book.window(&"snakehead",359).contains("06:00"),"Trước khung")
	check(book.window(&"snakehead",360).contains("Đang"),"Đúng đầu khung")
	check(book.window(&"snakehead",600).contains("mai"),"Chuyển ngày mai")

func _session() -> RefCounted:
	return Data.Session.new(1000,func(_lo: int,hi: int) -> int: return hi,true)

func _catches() -> void:
	var s := _session()
	var book: RefCounted = s.fish_book
	s.pier_taught = true
	for result in [&"cancel",&"early",&"late"]:
		s.cast_line(PIER,Vector2i.DOWN)
		s.line.result = result
		check(s.finish_cast() == result and book.first.is_empty(),"Không ghi khi hụt")
	s.minute_of_day = 599
	check(s.cast_at(PIER,Vector2(215,310)),"Ném từ cầu")
	s.advance_time(2)
	s.line.advance(s.line.target_time)
	s.line.hook()
	check(s.finish_cast() == &"snakehead" and not book.toggle(&"snakehead"),"Bắt lóc chưa mở ghim")
	var record: Dictionary = book.first.get("snakehead",{})
	check(record.get("zone") == "pier" and record.get("minute") == 599,"Chốt khi thả")
	s.minute_of_day = 840 # Sau giờ mè, vé cuối vẫn là cá lóc.
	s.cast_at(Vector2i(31,10),Vector2(550,170))
	check(s.line != null and s.line.zone == "lake","Phân biệt mép hồ")
	s.line.result = &"caught"
	s.finish_cast()
	check(book.first.size() == 1 and book.first["snakehead"] == record,"Không ghi đè lần đầu")
	s.end_day(1)
	s.choose_gate(&"hold")
	for i in 3:
		s.cast_line(BANK,Vector2i.LEFT)
		s.line.result = &"caught"
		check(s.finish_cast() == &"carp","Chép ở ruộng")
	check(s.coins == 50 and s.bonus_fish == 2,"Ba cá ruộng, tối đa 10 xu")
	check(not book.toggle(&"perch") and book.toggle(&"carp"),"Chỉ ghim loài đã bắt")
	check(s.sell(&"carp",3) and s.sell(&"snakehead",2) and s.coins == 90 and book.first.size() == 2,"Bán hết vẫn nhớ")
	s = _session()
	s.items[&"snakehead"] = s.MAX_INT
	s.cast_line(PIER,Vector2i.DOWN)
	s.line.result = &"caught"
	check(s.finish_cast() == &"full" and s.fish_book.first.is_empty(),"Túi đầy không ghi sổ")
	s = _session()
	s.minute_of_day = 1319
	s.cast_line(PIER,Vector2i.DOWN)
	s.advance_time(2)
	s.line.result = &"caught"
	s.finish_cast()
	check(s.fish_book.first["catfish"].minute == 1319,"Cá kéo qua 22 giờ ghi giờ thả")
	for ticket in 8:
		s = _session()
		s.random_int = func(lo: int,_hi: int) -> int: return 2 if lo == 2 else ticket
		s.cast_line(PIER,Vector2i.DOWN)
		s.line.result = &"caught"
		check(s.finish_cast() == [&"perch",&"perch",&"perch",&"crucian",&"carp",&"snakehead",&"snakehead",&"snakehead"][ticket],"Khoảng trọng số %d" % ticket)

func _view() -> void:
	var s: RefCounted = scene.session
	var page := scene.get_node("Screen/Overlay/Dialogs/FishBook")
	key(KEY_F)
	check(page.visible and page.get_node("Row0/Name").text == "???" and page.get_node("Pin").disabled,"Sổ mới chỉ gợi ý")
	var t: float = s.active_seconds
	scene._physics_process(1)
	check(s.active_seconds == t,"Sổ dừng lịch")
	key(KEY_F)
	warp(PIER,Vector2i.DOWN)
	key(KEY_3)
	key(KEY_SPACE)
	scene._physics_process(s.line.target_time)
	key(KEY_SPACE)
	scene._physics_process(0.7)
	check(s.fish_book.first.has("perch"),"Câu thật ghi sổ")
	s.random_int = func(_lo: int,hi: int) -> int: return hi
	key(KEY_SPACE)
	scene._physics_process(s.line.target_time)
	key(KEY_SPACE)
	scene._physics_process(0.7)
	check(s.fish_book.first.has("snakehead"),"Lóc từ cầu")
	key(KEY_TAB)
	tap("Dialogs/Bag/Group2")
	tap("Dialogs/Bag/Book")
	tap("Dialogs/FishBook/Row3")
	tap("Dialogs/FishBook/Pin")
	check(s.fish_book.pinned == &"snakehead","Bấm ghim")
	key(KEY_ESCAPE)
	check(scene.panel == "Túi đồ","Quay về túi")
	key(KEY_TAB)
	open_farm()
	check(scene.session.fish_book.pinned == &"snakehead" and scene.get_node("Screen/Overlay/HUD/FishPin").visible,"Tải lại còn ghim")
	key(KEY_F)
	check(not scene.get_node("Screen/Overlay/HUD/FishPin").visible,"Ẩn ghim sau bảng đang mở")
	key(KEY_W)
	key(KEY_ENTER)
	check(scene.session.fish_book.pinned == &"snakehead","Không ghim loài chưa bắt bằng Enter")
	key(KEY_S)
	var path := temp.get_current_dir().path_join("farm.json.tmp")
	DirAccess.make_dir_recursive_absolute(path)
	key(KEY_ENTER)
	check(scene.save_message != "" and scene.session.fish_book.pinned == &"snakehead","Lỗi ghi phải trả lại ghim")
	DirAccess.remove_absolute(path)
	key(KEY_ENTER)
	check(scene.session.fish_book.pinned == &"","Enter bỏ ghim")
	key(KEY_ESCAPE)

func _storage() -> void:
	var d: Dictionary = scene._snapshot(1000)
	var land: RefCounted = scene.board.land
	check(d.version == Data.P1A_VERSION and Data.valid(d,Data.P1A,land),"Ghi sổ với phiên bản hiện tại")
	for change in [{"pinned_fish":"carp"},{"fish_first":[]},{"fish_first":{"perch":{}}},{"fish_first":{"snakehead":{"day":1,"minute":600,"zone":"field","weather":"Mưa lớn"}}}]:
		check(not Data.valid(d.merged(change,true),Data.P1A,land),"Chặn dữ liệu sai")
	d.version = 12
	d.erase("quick")
	d.erase("cast_today")
	d.erase("fish_first")
	d.erase("pinned_fish")
	check(not Data.valid(d,Data.P1A,land),"Cá mới không có trong v12")
	d.items.erase(&"snakehead")
	check(Data.valid(d,Data.P1A,land),"Đọc v12")
	Data.apply(d,scene.session)
	check(scene.session.fish_book.first.is_empty() and scene.session.items.get(&"perch",0) == 1,"Không suy đoán thành tích từ túi")
