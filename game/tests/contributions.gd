extends SceneTree
## P1b-04 · Mỗi món chỉ ở túi hoặc trong giỏ góp.
const FARM := preload("res://farm.tscn")
const Data := preload("res://save_data.gd")
const Session := preload("res://farm_session.gd")
const SHOP := Vector2i(7,13)
const PAGE := "Dialogs/Contributions/"
var failed := 0
var scene: Node
var temp := DirAccess.create_temp("chill-stall")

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
	scene.utc_now = func() -> int: return 1900000000
	scene.save_dir = temp.get_current_dir()
	scene.session.random_int = func(low: int, _high: int) -> int: return low
	root.add_child(scene)
	scene.set_physics_process(false)
	key(KEY_ENTER)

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
	check(scene.session.has_method("contribute"),"Thiếu giao dịch góp")
	check(scene._snapshot().version == Data.P1A_VERSION,"Lưu giỏ theo định dạng hiện tại")
	if not failed:
		_rules()
		_storage()
	check(scene.has_node("Screen/Overlay/Dialogs/Shop/OldPier"),"Thiếu thẻ Bến Cũ")
	if not failed:
		_trade()
		_switch()
		_save_failure()
		_ready_to_repair()
	scene.free()
	print("CONTRIBUTIONS failed=",failed)
	quit(int(failed != 0))

func _rules() -> void:
	var s := Session.new(0,func(lo: int,_hi: int) -> int: return lo,true)
	s.items.assign({&"carrot":8,&"cabbage":2,&"perch":4,&"crucian":2})
	var initial := s.items.duplicate()
	for n in [-1,0,7,Session.MAX_INT]:
		check(not s.contribute(&"carrot",n),"Chặn lượng sai %d" % n)
	check(not s.contribute(&"wood",1) and not s.contribute(&"carrot",1,true),"Sai món hoặc rút quá")
	check(s.contribute(&"carrot",6) and not s.contribute(&"crucian",1),"Chỉ góp một đường")
	check(not s.contribute(&"carrot",1) and not s.contribute(&"cabbage",3),"Không góp thừa")
	check(s.contribute(&"cabbage",2) and s.fund.complete(),"Đủ rau")
	check(s.contribute(&"carrot",2,true) and not s.fund.complete(),"Đủ vẫn rút được")
	check(s.refund_all() and s.items == initial and s.fund.held.is_empty(),"Trả đủ rau")
	check(s.contribute(&"perch",4) and s.contribute(&"crucian",2) and s.fund.complete(),"Đủ cá")
	s.items[&"crucian"] = Data.SAFE_INT
	check(not s.refund_all() and not s.items.has(&"perch") and s.fund.complete(),"Không hoàn nửa giỏ")
	check(not s.contribute(&"crucian",1,true),"Không tràn sức chứa")
	s.items.erase(&"crucian")
	check(s.refund_all() and s.items == initial and not s.refund_all(),"Hoàn cá một lần")
	check(s.coins == 40 and s.fish_book.first.is_empty() and s.harvested.is_empty(),"Không mở dấu nghề")
	s.items[&"carrot"] = 1
	check(not s.contribute(&"carrot",2),"Không đủ trong túi")
	s.continuous = false
	check(not s.contribute(&"carrot",1),"Không góp trong P0")

func _storage() -> void:
	var s = scene.session
	s.items[&"carrot"] = 3
	var legacy: Dictionary = scene._snapshot()
	legacy.version = 14
	legacy.erase("contributions")
	var land = scene.board.land
	check(Data.valid(legacy,Data.P1A,land),"Đọc v14")
	check(s.contribute(&"carrot",2),"Giỏ dở")
	var d: Dictionary = scene._snapshot()
	check(Data.valid(d,Data.P1A,land),"Lưu giỏ dở")
	for bad in [null,[],{"carrot":0},{"carrot":-1},{"carrot":7},{"cabbage":1.5},{"perch":true},{"corn":2},{"carrot":2,"perch":1}]:
		check(not Data.valid(d.merged({"contributions":bad},true),Data.P1A,land),"Từ chối %s" % str(bad))
	check(not Data.valid(d.merged({"version":14},true),Data.P1A,land),"Không gán giỏ cho v14")
	Data.apply(legacy,s)
	check(s.fund.held.is_empty() and s.items[&"carrot"] == 3,"V14 mặc định giỏ trống")

func _shop() -> void:
	warp(SHOP,Vector2i.UP)
	key(KEY_E)
	check(scene.get_node("Screen/Overlay/Dialogs/Shop").visible,"Mặc định mua bán")

func _trade() -> void:
	var s = scene.session
	_shop()
	var serial: int = scene._store.data.serial
	key(KEY_B)
	var page := scene.get_node("Screen/Overlay/Dialogs/Contributions")
	check(page.get_global_rect().get_center() == Vector2(320,180),"Bảng Bến Cũ ở giữa màn hình")
	check(page.visible and page.get_node("Row0/Price").text.contains(str(s.sell_price(&"carrot"))),"Giá bán thật")
	key(KEY_D)
	check(scene._store.data.serial == serial and s.items[&"carrot"] == 3,"Chưa tự góp")
	key(KEY_ENTER)
	key(KEY_ENTER)
	tap(PAGE+"Submit")
	check(s.fund.held.get(&"carrot") == 2 and s.items.get(&"carrot") == 1 and scene._store.data.serial == serial+1,"Bấm lặp chỉ góp một lần")
	key(KEY_ESCAPE)
	key(KEY_ENTER)
	check(s.coins == 46 and not s.items.has(&"carrot"),"Chỉ bán một củ còn lại")
	open_farm()
	s = scene.session
	_shop()
	tap("Dialogs/Shop/OldPier")
	tap(PAGE+"Mode")
	tap(PAGE+"Plus")
	tap(PAGE+"Submit")
	check(s.items.get(&"carrot") == 2 and s.coins == 46 and s.fund.held.is_empty(),"Rút đúng 2 củ")
	click(Vector2(12,12),MOUSE_BUTTON_RIGHT)
	check(scene.get_node("Screen/Overlay/Dialogs/Shop").visible,"Chuột phải trở về sạp")
	key(KEY_ESCAPE)

func _switch() -> void:
	var s = scene.session
	s.items[&"crucian"] = 1
	_shop()
	key(KEY_B)
	tap(PAGE+"Row3")
	tap(PAGE+"Submit")
	check(s.fund.held.get(&"crucian") == 1 and not s.items.has(&"crucian"),"Góp diếc")
	tap(PAGE+"Row0")
	key(KEY_ENTER)
	key(KEY_ENTER)
	check(s.fund.held.has(&"crucian") and not s.items.has(&"crucian"),"Đổi đường mặc định hủy")
	key(KEY_ENTER)
	key(KEY_D)
	key(KEY_ENTER)
	check(s.items.get(&"crucian") == 1 and s.fund.held.is_empty(),"Đổi không tự góp rau")
	key(KEY_D)
	key(KEY_ENTER)
	open_farm()
	s = scene.session
	check(s.fund.held.get(&"carrot") == 2 and s.items.get(&"crucian") == 1 and s.coins == 46,"Mở lại sau đổi")
	scene._end_day()
	open_farm()
	check(scene.session.fund.held.get(&"carrot") == 2,"Qua đêm giữ giỏ")

func _save_failure() -> void:
	var s = scene.session
	_shop()
	key(KEY_B)
	key(KEY_R)
	var blocker := temp.get_current_dir().path_join("previous.json.tmp")
	check(DirAccess.make_dir_absolute(blocker) == OK,"Chặn ghi bản dự phòng")
	key(KEY_ENTER)
	check(scene.save_message != "" and s.fund.held.get(&"carrot") == 2 and not s.items.has(&"carrot"),"Lỗi ghi trả cả túi lẫn giỏ")
	DirAccess.remove_absolute(blocker)
	key(KEY_ENTER)
	key(KEY_ENTER)
	open_farm()
	check(scene.session.fund.held.get(&"carrot") == 1 and scene.session.items.get(&"carrot") == 1,"Thử lại chỉ rút một lần")
	var broken := FileAccess.open(temp.get_current_dir().path_join("farm.json"),FileAccess.WRITE)
	broken.store_string("{")
	broken.close()
	open_farm()
	check(scene.save_message != "","Hỏi trước khi phục hồi")
	key(KEY_ENTER)
	check(scene.session.fund.held.get(&"carrot") == 2 and not scene.session.items.has(&"carrot"),"Phục hồi cùng lúc cả hai nơi")

func _ready_to_repair() -> void:
	var s = scene.session
	s.items.assign({&"carrot":4,&"cabbage":2,&"perch":4,&"crucian":2})
	for first in [0,2]:
		_shop()
		key(KEY_B)
		for i in [first,first+1]:
			tap(PAGE+"Row%d" % i)
			for j in 6:
				key(KEY_D)
			tap(PAGE+"Submit")
		check(s.fund.complete(),"Đủ nguyên liệu, chưa chốt")
		open_farm()
		s = scene.session
		_shop()
		key(KEY_B)
		check(scene.get_node("Screen/Overlay/"+PAGE+"Progress").text.contains("Đã đủ"),"Giữ nguyên giỏ đủ khi mở lại")
		tap(PAGE+("Row2" if first == 0 else "Row0"))
		tap(PAGE+"Submit")
		tap(PAGE+"Swap/Accept")
		check(s.fund.held.is_empty() and s.items.get(&"carrot") == 6 and s.items.get(&"cabbage") == 2 and s.items.get(&"perch") == 4 and s.items.get(&"crucian") == 2,"Hoàn đúng giỏ đầy bằng chuột")
		key(KEY_ESCAPE)
		key(KEY_ESCAPE)
