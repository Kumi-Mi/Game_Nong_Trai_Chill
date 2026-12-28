extends "res://tests/contributions.gd"
## P1b-05 · Chốt vật liệu và trưng một hình theo lịch sử của vườn.
const DESIGN := PAGE + "Design/"
const TRIM := "Ground/Shop/Trim"

func _run() -> void:
	open_farm()
	check(scene.session.has_method("repair_stall"), "Thiếu luật sửa quầy")
	check(scene._snapshot().version == Data.P1A_VERSION, "Lưu quầy đúng phiên bản")
	check(scene.has_node(TRIM) and scene.has_node("Screen/Overlay/" + PAGE + "Design"), "Thiếu bạt hoặc bảng sửa")
	if scene.session.has_method("repair_stall"):
		_stall_rules()
		_stall_save()
	if not failed:
		_preview()
		_blocked()
		_display()
		_recover_stall()
	scene.free()
	print("REPAIR failed=", failed)
	quit(int(failed != 0))

func _fill(s: Session, fish: bool) -> void:
	for item in Session.StallFund.GOODS:
		if (item in Session.FishBook.SPECIES) == fish:
			var amount: int = Session.StallFund.NEED[item]
			s.items[item] = amount
			check(s.contribute(item, amount), "Góp đủ " + String(item))

func _stall_rules() -> void:
	for fish in [false, true]:
		var s := Session.new(0, func(lo: int, _hi: int) -> int: return lo, true)
		check(not s.repair_stall("leaf") and not s.decorate_stall("leaf", ""), "Không sửa thiếu đồ")
		_fill(s, fish)
		check(not s.repair_stall("red") and s.fund.complete(), "Từ chối màu lạ")
		var stock := s.items.duplicate()
		check(s.repair_stall("leaf") and s.fund.held.is_empty(), "Chốt một lần")
		s.items[&"carrot"] = 1
		check(not s.contribute(&"carrot", 1) and not s.refund_all() and not s.repair_stall("water"), "Không góp hoặc sửa lần hai")
		check(not s.decorate_stall("water", "carrot") and s.fund.color == "leaf", "Có hàng chưa chắc đã tự thu")
		s.items.erase(&"carrot")
		s.harvested.append("carrot")
		check(s.decorate_stall("water", "carrot") and s.items == stock and s.coins == 40, "Trưng không tiêu đồ")
		check(not s.decorate_stall("water", "carrot") and not s.decorate_stall("leaf", "perch"), "Không ghi lặp hoặc trưng cá lạ")
		check(s.decorate_stall("water", "") and s.fund.icon == "", "Bỏ hình")

func _stall_save() -> void:
	var s = scene.session
	s.harvested.append("corn")
	s.fish_book.record(&"perch", s.day, s.minute_of_day, s.weather, "lake")
	_fill(s, false)
	var old: Dictionary = scene._snapshot()
	old.version = 15
	var land = scene.board.land
	check(Data.valid(old, Data.P1A, land), "Đọc giỏ v15")
	s.repair_stall("leaf")
	s.decorate_stall("water", "perch")
	var saved: Dictionary = scene._snapshot()
	check(Data.valid(saved, Data.P1A, land) and not saved.has("contributions"), "Save quầy đã sửa")
	for bad in [null, [], {}, {"color":"red","icon":""}, {"color":"leaf","icon":1}, {"color":"leaf","icon":"carp"}, {"color":"water","icon":"cabbage"}]:
		check(not Data.valid(saved.merged({"stall":bad}, true), Data.P1A, land), "Chặn quầy sai %s" % str(bad))
	for extra in [{"contributions":{"carrot":1}}, {"version":15}]:
		check(not Data.valid(saved.merged(extra, true), Data.P1A, land), "Không có cả giỏ và quầy")
	Data.apply(old, s)
	check(s.fund.complete() and s.fund.color == "" and s.fund.icon == "", "Nạp lại v15 xóa trang trí")
	check(scene._save(), "Lưu giỏ đủ")

func _preview() -> void:
	_shop()
	key(KEY_B)
	tap(PAGE + "Preview")
	var point: Vector2 = scene.get_node("Screen/Overlay/" + DESIGN + "Apply").get_global_rect().get_center()
	click(point)
	click(point)
	check(scene.session.fund.complete(), "Nhấp đúp Sửa quầy không được tự tiêu hàng")
	if not scene.session.fund.complete():
		return
	check(scene.get_node("Screen/Overlay/" + DESIGN + "Confirm/Cancel").button_pressed, "Tô sáng lựa chọn Hủy mặc định")
	var design := scene.get_node("Screen/Overlay/" + PAGE + "Design")
	check(design.get_node("Confirm").position.y >= design.get_node("Backdrop").get_rect().end.y, "Bảng xác nhận không cắt hình xem trước")
	check(not design.get_node("Confirm/Accept").get_global_rect().intersects(design.get_node("Apply").get_global_rect()), "Hai nút không chồng lên nhau")
	click(point, MOUSE_BUTTON_RIGHT)
	key(KEY_D)
	key(KEY_ENTER)
	key(KEY_ENTER)
	check(scene.session.fund.complete() and not scene.get_node(TRIM).visible, "Mặc định hủy và không đổi quầy thật")
	key(KEY_ESCAPE)
	check(scene.get_node("Screen/Overlay/" + PAGE + "Preview").is_visible_in_tree(), "Trở lại giỏ")
	key(KEY_E)
	key(KEY_D)
	key(KEY_ENTER)
	key(KEY_D)
	open_farm()
	check(scene.session.fund.complete() and not scene.get_node(TRIM).visible, "Thoát trước khi chốt")

func _blocked() -> void:
	_shop()
	key(KEY_B)
	key(KEY_E)
	key(KEY_D)
	key(KEY_ENTER)
	key(KEY_D)
	var blocker := temp.get_current_dir().path_join("previous.json.tmp")
	check(DirAccess.make_dir_absolute(blocker) == OK, "Chặn ghi")
	key(KEY_ENTER)
	check(scene.save_message != "" and scene.session.fund.complete() and not scene.get_node(TRIM).visible, "Lỗi ghi giữ giỏ và bạt cũ")
	DirAccess.remove_absolute(blocker)
	tap("Dialogs/Save/Submit")
	var serial: int = scene._store.data.serial
	key(KEY_ENTER)
	check(scene.notice == scene.THANKS and scene._store.data.serial == serial, "Thử lại có cảm ơn, không chốt lặp")
	check(scene.session.fund.color == "water" and scene.get_node(TRIM).visible, "Bạt xanh nước sau thử lại")
	open_farm()
	check(scene.notice != scene.THANKS and scene.session.fund.held.is_empty(), "Không phát lại lời cảm ơn")

func _display() -> void:
	_shop()
	key(KEY_B)
	tap(DESIGN + "Leaf")
	tap(DESIGN + "Next")
	tap(DESIGN + "Apply")
	var s = scene.session
	check(s.fund.icon == "corn" and s.fund.color == "leaf" and not s.items.has(&"corn"), "Trưng ngô khi túi trống")
	key(KEY_E)
	key(KEY_B)
	key(KEY_S)
	key(KEY_ENTER)
	check(s.fund.icon == "perch" and scene.get_node(TRIM + "/Icon").is_visible_in_tree(), "Đổi sang cá")
	for i in 7:
		scene._end_day()
	open_farm()
	check(scene.session.day == 8 and scene.session.fund.icon == "perch" and scene.session.fund.color == "leaf", "Qua mùa và mở lại")
	_shop()
	key(KEY_B)
	tap(DESIGN + "Clear")
	tap(DESIGN + "Apply")
	open_farm()
	check(scene.session.fund.icon == "" and not scene.get_node(TRIM + "/Icon").visible, "Bỏ hình, giữ màu")

func _recover_stall() -> void:
	_shop()
	key(KEY_B)
	tap(DESIGN + "Next")
	tap(DESIGN + "Apply")
	var broken := FileAccess.open(temp.get_current_dir().path_join("farm.json"), FileAccess.WRITE)
	broken.store_string("{")
	broken.close()
	open_farm()
	check(scene.save_message != "", "Hỏi phục hồi")
	tap("Dialogs/Save/Submit")
	check(scene.session.fund.repaired() and scene.session.fund.held.is_empty() and scene.session.fund.icon == "", "Khôi phục bạt từ bản dự phòng, không hoàn vật liệu")
	check(scene.notice != scene.THANKS, "Phục hồi không cảm ơn lần nữa")
	var s = scene.session
	s.items[&"corn"] = 1
	var value: int = s.coins + s.sell_price(&"corn")
	_shop()
	key(KEY_S)
	key(KEY_S)
	key(KEY_ENTER)
	check(s.coins == value and not s.items.has(&"corn"), "Vẫn bán được sau sửa")
	_shop()
	key(KEY_B)
	key(KEY_S)
	key(KEY_ENTER)
	open_farm()
	check(scene.session.fund.icon == "corn" and scene.session.coins == value, "Bán hết ngô vẫn trưng hình được")
