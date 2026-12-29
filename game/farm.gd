extends Node2D
## Một bước chiếm 1/4 giây. Khi đang bước không có đích tương tác.
const Garden := preload("res://garden.gd")
const FarmSession := preload("res://farm_session.gd")
const SaveStore := preload("res://save_store.gd")
const SaveData := preload("res://save_data.gd")
const DIRECTIONS := {
	&"walk_up": Vector2i.UP, &"walk_right": Vector2i.RIGHT,
	&"walk_down": Vector2i.DOWN, &"walk_left": Vector2i.LEFT
}
const STEP := 0.25
const TOOL_ACTIONS := [&"hoe", &"water", &"rod", &"rake", &"axe"]
const UPGRADE := "Bình tưới 3 ô"
const CONTRIBUTIONS := "Bến Cũ"
const THANKS := "Dì Mận cảm ơn bạn đã sửa quầy!"
const TRIAL_IDS := ["trial-empty", "trial-full"]
const TRIAL_NAMES := ["Bãi trống", "Bãi đầy"]
const SEED_CHOICES := [&"carrot_seed", &"cabbage_seed", &"corn_seed", &"pumpkin_seed", &"tomato_seed",&"rice_seed",&"melon_seed",&"grape_seed"]
const Kitchen := preload("res://kitchen.gd")
@onready var kitchen: Kitchen = $Screen/Overlay/Dialogs/Kitchen
const CONFIRM_WORK := {"Lấp luống?": &"fill", "Trồng cây rừng?": &"plant_tree", "Nhổ cây non?": &"uproot"}
const P0_GOODS := [&"carrot", &"cabbage", &"perch", &"crucian", &"carrot_seed", &"cabbage_seed"]
const GOODS := P0_GOODS + FarmSession.Catalog.INITIAL_GOODS + [&"forest_seed"] + FarmSession.Catalog.ORCHARD + FarmSession.Catalog.EXTRA
const BAG_ITEMS := P0_GOODS + FarmSession.FOREST_ITEMS + FarmSession.Catalog.INITIAL_GOODS + FarmSession.Catalog.ORCHARD + FarmSession.Catalog.EXTRA
const SHOP_ORDER := [0, 1, 6, 7, 10, 2, 3, 12, 13, 4, 5, 8, 9, 11, 14]
const FishBook := FarmSession.FishBook
const NAMES := FarmSession.Catalog.NAMES

var _rng := RandomNumberGenerator.new()
var book_row := 0
var _book_from_bag := false
var utc_now: Callable = Time.get_unix_time_from_system
var session := FarmSession.new(int(utc_now.call()), _rng.randi_range, true)
var board: Garden:
	get:
		return session.garden
var cell := Garden.HOME + Vector2i.DOWN
var facing := Vector2i.UP
var tool := -1
var selected := ""
var tree_seed := &"forest_seed"
var _meal_id := -1
var _replace_meal := false
var _seed: StringName = &""
var panel := ""
var market_row := -1
var seed_row := -1
var quantity := 1
var notice := ""
var save_dir := "user://farm-p1b"
var save_message := ""
var save_submit := ""
var save_cancel := ""
var sleep_selected := false
var hold_selected := false
var work_selected := false
var _grass_time := -1
var crop_time := -1
var _exit_warning := false
var _to_menu := false
var _rest_pending := false
var _rest_notice := ""
var _store: SaveStore
var _home_store: SaveStore
var in_trial: bool:
	get:
		return _home_store != null
var trial_menu := false
var trial_row := 0
var restart_trial := false
var _pending: Dictionary = {}
var _closing := false
var _save_elapsed := 0.0
var _focused := true
var _suspended := false
var _resuming := false
var _held: Array[Vector2i] = []
var _turn_keys: Array[Vector2i] = []
var _overview := false
var _remaining := 0.0
var _turn_after_step := Vector2i.ZERO
@onready var _rain: Node2D = $Screen/Rain

func _ready() -> void:
	$Ground.daylight_changed.connect(_update_player_light)
	$Ground.bind(session)
	$Interior/Stove.visible = session.continuous
	kitchen.bind(self)
	kitchen.eating.connect(_start_eating)
	kitchen.finished.connect(_cook)
	kitchen.selling.connect(_sell_meal)
	$Screen/Overlay/Dialogs/Bag/Meals.pressed.connect(_open_meals)
	$Screen/Overlay.bind(self)
	$Screen/Overlay/Dialogs/Contributions.transfer_requested.connect(_transfer_fund)
	$Screen/Overlay/Dialogs/Contributions/Design.requested.connect(_save_stall)
	_store = SaveStore.new(ProjectSettings.globalize_path(save_dir), SaveData.P1A if session.continuous else SaveData.WORLD, board.land)
	get_tree().auto_accept_quit = false
	get_window().close_requested.connect(_close_requested)
	if session.continuous:
		$Screen/Overlay.hide()
		if $Ground.map_error != "":
			$Screen/StartMenu.open(&"blocked", $Ground.map_error)
			return
		$Screen/StartMenu.start_requested.connect(_start_game)
		$Screen/StartMenu.open(_store.mode, _save_summary())
		return
	_load_store()

func _save_summary() -> String:
	match _store.mode:
		&"ready":
			var day := int(_store.data.day)
			return "%s  ·  Ngày %d, tháng %d  ·  %d xu" % [
				FarmSession.Calendar.season(day), FarmSession.Calendar.day_of_month(day),
				FarmSession.Calendar.month(day), _store.data.coins]
		&"recover":
			return "Tiếp tục để xem bản dự phòng."
		&"damaged":
			return "Tiếp tục để xử lý bản lưu bị hỏng."
		&"blocked":
			if _store.map_error != "":
				return _store.map_error
			return "Không thể đọc bản lưu."
	return "Mùa Xuân  ·  Ngày 1  ·  40 xu"

func _start_game(fresh: bool) -> void:
	selected = ""
	tool = -1
	if fresh:
		# Menu chưa nạp vườn cũ. Chỉ vào sân sau khi đã ghi vườn mới.
		var now := int(utc_now.call())
		var first := FarmSession.new(now, _rng.randi_range, true)
		first.garden.use_land(board.land)
		if not _store.commit(_store.snapshot(first, cell, facing, now)):
			$Screen/StartMenu.show_error()
			return
	$Screen/StartMenu.hide()
	$Screen/Overlay.show()
	if fresh:
		_restore()
		_refresh()
	else:
		_load_store()

func _load_store() -> void:
	var cancel := "Về menu" if in_trial else "Thoát"
	match _store.mode:
		&"ready":
			_restore()
			_resume_garden()
		&"recover":
			var time := Time.get_datetime_string_from_unix_time(int(_store.data.utc), true)
			_prompt("Khôi phục vườn?", "Bản hiện tại bị thiếu hoặc hỏng. Bản trước lưu lúc %s UTC." % time, "Khôi phục", cancel)
		&"damaged":
			_prompt("Không còn bản lưu hợp lệ", "Tạo vườn mới sẽ giữ riêng các tệp hỏng.", "Tạo vườn mới", cancel)
		&"blocked":
			_prompt("Không thể mở bản lưu", "Không đọc được tệp hoặc phiên bản không phù hợp. Tệp được giữ nguyên.", "", cancel)
		&"empty":
			if in_trial:
				_new_trial()
	$Farmer.position = cell * 16
	if save_message == "" and not session.playable and not session.finished:
		_end_day()
	_refresh()

func _new_trial() -> void:
	var now := int(utc_now.call())
	var fresh := FarmSession.rainy_trial(trial_row == 1, now, _rng.randi_range)
	var next := _store.snapshot(fresh, Garden.HOME + Vector2i.DOWN, Vector2i.UP, now)
	if not _store.commit(next, true):
		_prompt("Chưa tạo được vườn thử", "Kiểm tra quyền ghi và cửa sổ game khác.", "Thử lại", "Về menu")
		return
	restart_trial = false
	save_message = ""
	panel = ""
	_restore()
	notice = "Mưa lớn   ·   Chọn nước ở cống phía đông"

func _return_to_menu() -> void:
	_to_menu = false
	_store = _home_store
	_home_store = null
	restart_trial = false
	trial_menu = true
	save_message = ""
	_save_elapsed = 0.0
	_held.clear()
	_restore()

func _results_input(event: InputEvent) -> void:
	if trial_menu:
		if event.is_action_pressed("back"):
			trial_menu = false
		elif event.is_action_pressed("walk_down"):
			trial_row = 1
		elif event.is_action_pressed("walk_up"):
			trial_row = 0
		elif event.is_action_pressed("confirm"):
			trial_menu = false
			_home_store = _store
			var id: String = TRIAL_IDS[trial_row]
			_store = SaveStore.new(ProjectSettings.globalize_path(save_dir.path_join(id)), id)
			tool = -1
			panel = ""
			_load_store()
	elif event.is_action_pressed("back"):
		if restart_trial:
			restart_trial = false
		elif in_trial:
			_return_to_menu()
		else:
			get_tree().quit()
	elif event.is_action_pressed("confirm"):
		if not in_trial:
			trial_menu = true
		elif restart_trial:
			_new_trial()
		else:
			restart_trial = true

func _show_room(inside: bool) -> void:
	$Interior.visible = inside
	$Ground.visible = not inside
	_update_player_light()
	_held.clear()
	_remaining = 0.0
	cell = $Interior.entrance() if inside else Garden.HOME + Vector2i.DOWN
	facing = Vector2i.UP if inside else Vector2i.DOWN
	$Farmer.position = cell * 16
	panel = ""
	notice = ""

func _restore() -> void:
	_show_room(false)
	_stop_motion()
	_store.restore(session)
	cell = SaveData.point(_store.data.cell)
	facing = SaveData.point(_store.data.facing)
	_remaining = 0.0
	$Farmer.position = cell * 16
	$Ground.refresh()

func _resume_garden() -> void:
	var now := int(utc_now.call())
	if not session.playable or now <= session.last_utc:
		return
	var before := _snapshot()
	var seconds := session.apply_rest(now)
	_rest_notice = ""
	if before.gate == "" and session.gate == &"drain":
		_rest_notice = "Tự xả vì cây bãi thấp chín khi bạn nghỉ"
	elif seconds >= 60:
		_rest_notice = "Vườn đã nghỉ   ·   %d giờ %02d phút" % [floori(seconds / 3600.0), floori(seconds / 60.0) % 60]
	_rest_pending = true
	if _save(before):
		_rest_pending = false
		notice = _rest_notice
		$Ground.refresh()

func _prompt(title: String, message: String, submit: String, cancel: String) -> void:
	if _working():
		_stop_motion()
	panel = title
	save_message = message
	save_submit = submit
	save_cancel = cancel
	market_row = -1
	seed_row = -1
	_held.clear()
	notice = ""
	_refresh()

func _snapshot(utc: int = 0) -> Dictionary:
	if $Interior.visible:
		return _store.snapshot(session, Garden.HOME + Vector2i.DOWN, Vector2i.UP, utc)
	return _store.snapshot(session, cell, facing, utc)

func _save(before: Dictionary = {}, now := -1) -> bool:
	# Mốc nghỉ đã được dùng để tính tiến độ. Không đọc giờ lần hai khi ghi.
	_pending = _snapshot(session.last_utc if _rest_pending else (now if now >= 0 else int(utc_now.call())))
	if session.continuous:
		session.quick.reconcile(before if not before.is_empty() else _pending,_pending)
		_pending.quick = session.quick.slots.duplicate()
	if _store.commit(_pending):
		session.last_utc = int(_pending.utc)
		_pending = {}
		_save_elapsed = 0.0
		return true
	if not before.is_empty():
		SaveData.apply(before, session)
	_prompt("Chưa lưu được", "Kiểm tra quyền ghi, dung lượng và các cửa sổ game khác.",
		"Thử lại", "Thoát không lưu" if _closing or _rest_pending or not session.playable else "Hủy thay đổi")
	return false

func _save_input(event: InputEvent) -> void:
	if in_trial and _pending.is_empty() and not _exit_warning:
		if event.is_action_pressed("back"):
			_return_to_menu()
			return
		if event.is_action_pressed("confirm") and (_store.mode in [&"empty", &"damaged"] or restart_trial):
			_new_trial()
			return
	if _exit_warning:
		if event.is_action_pressed("back") or event.is_action_pressed("confirm"):
			_exit_warning = false
			save_message = ""
			panel = ""
			if event.is_action_pressed("confirm"):
				_leave_garden()
			else:
				_to_menu = false
		return
	if event.is_action_pressed("back"):
		if _closing or _rest_pending or _pending.is_empty() or not session.playable:
			get_tree().quit()
			return
		_pending = {}
		_to_menu = false
		_save_elapsed = 0.0
	elif event.is_action_pressed("confirm") and _store.mode != &"blocked":
		var recovering := _store.mode == &"recover"
		var next := _pending
		if next.is_empty():
			next = _store.data if recovering else _snapshot(int(utc_now.call()))
		if not _store.commit(next, true):
			save_message = "Vẫn chưa lưu được. Kiểm tra quyền ghi và dung lượng rồi thử lại."
			return
		var repaired := not recovering and not session.fund.repaired() and next.has("stall")
		_pending = {}
		_restore()
		_save_elapsed = 0.0
		notice = _rest_notice if _rest_pending else "Đã lưu vườn"
		if repaired:
			notice = THANKS
		_rest_pending = false
		if recovering:
			save_message = ""
			panel = ""
			_resume_garden()
			return
		if _closing:
			get_tree().quit()
		elif _to_menu:
			_return_to_menu()
	else:
		return
	save_message = ""
	panel = ""

func _close_requested() -> void:
	if $Screen/StartMenu.visible:
		get_tree().quit()
		return
	if _exit_warning:
		return
	if session.finished:
		get_tree().quit()
		return
	if save_message != "":
		if _pending.is_empty() or _closing:
			get_tree().quit()
		else:
			_closing = true
			_to_menu = false
			save_cancel = "Thoát không lưu"
			_refresh()
		return
	_request_leave(false)

func _request_leave(to_menu: bool) -> void:
	_to_menu = to_menu
	var threshold := session.drain_after(int(utc_now.call()))
	if threshold > 0:
		_exit_warning = true
		var duration := "%d giờ %02d phút %02d giây" % [floori(threshold / 3600.0), floori(threshold / 60.0) % 60, threshold % 60]
		var action := "Lưu và về menu" if to_menu else "Lưu và thoát"
		_prompt("Cây ở bãi thấp sắp chín", "Nghỉ thêm ít nhất %s, cống sẽ tự xả khi mở lại." % duration,
			action, "Trở lại chọn nước")
		return
	_leave_garden()

func _leave_garden() -> void:
	if _to_menu:
		if _save():
			_return_to_menu()
		return
	_closing = true
	if session.line != null:
		session.line.cancel()
		session.finish_cast()
		if not session.playable:
			_end_day()
			if save_message == "":
				get_tree().quit()
			return
	if _save():
		get_tree().quit()

func target() -> String:
	if _remaining > 0 or panel != "" or session.line != null or _working():
		return ""
	if $Interior.visible:
		return $Interior.target(cell + facing)
	if session.continuous and cell + facing == Vector2i($Ground/Shop/Chef.position / 16):
		return Kitchen.CHEF
	if session.continuous and session.trader.active() and Garden.DOCK.has_point(cell + facing):
		return FarmSession.Trader.TITLE
	return board.targets.get(cell + facing, "")

func rake_hint() -> String:
	return session.rake_reason(cell + facing, int(utc_now.call()))

func aiming_outside() -> bool:
	return _remaining <= 0 and not _working() and not $Interior.visible

func at_field_bank() -> bool:
	return session.continuous and tool == 2 and cell == Garden.BANK

func _use_rake(p: Vector2i) -> void:
	notice = ""
	if rake_hint() != "":
		return
	if board.plots.has(p):
		panel = "Lấp luống?"
		work_selected = false
	else:
		_start_work(&"rake")

func _confirm_work_input(event: InputEvent) -> void:
	if event.is_action_pressed("walk_down"):
		work_selected = true
	elif event.is_action_pressed("walk_up"):
		work_selected = false
	elif event.is_action_pressed("confirm") and work_selected:
		_start_work(CONFIRM_WORK[panel])
	elif event.is_action_pressed("back") or event.is_action_pressed("confirm"):
		panel = ""

func switch_tree() -> void:
	if panel != "Trồng cây rừng?" or save_message != "":
		return
	tree_seed = &"apple_tree" if tree_seed == &"forest_seed" else &"forest_seed"
	work_selected = false
	_refresh()

func _tree_input(p: Vector2i) -> void:
	work_selected = false
	if board.trees.has(p):
		if board.trees[p].fruit > 0:
			_start_work(&"harvest", &"apple")
		elif board.trees[p].is_apple():
			panel = "Nhổ cây non?"
		elif board.trees[p].mature():
			notice = "Dùng rìu để chặt cây"
		else:
			panel = "Nhổ cây non?"
		return
	tree_seed = session.default_tree()
	notice = session.tree_site(p, tree_seed)
	if notice == "":
		if not board.keeps_access(cell,p):
			notice = "Cây sẽ chắn lối   ·   Chọn ô khác"
		else:
			panel = "Trồng cây rừng?"

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			_focused = false
			_held.clear()
			_turn_keys.clear()
		NOTIFICATION_APPLICATION_FOCUS_IN:
			_resuming = _resuming or not _focused
			_focused = true
		NOTIFICATION_APPLICATION_PAUSED:
			_suspended = true
			_held.clear()
			_turn_keys.clear()
		NOTIFICATION_APPLICATION_RESUMED:
			_suspended = false
			_resuming = true

func _input(event: InputEvent) -> void:
	if $Screen/StartMenu.visible:
		if event is InputEventKey:
			get_viewport().set_input_as_handled()
			$Screen/StartMenu.handle_key(event)
		return
	if _suspended or not _focused or _working():
		return
	if event is InputEventMouseButton and event.pressed:
		_pointer(event)
		return
	if not event is InputEventKey or event.is_echo():
		return
	if not event.is_pressed():
		for action: StringName in DIRECTIONS:
			if event.is_action_released(action):
				_held.erase(DIRECTIONS[action])
				_turn_keys.erase(DIRECTIONS[action])
		return
	get_viewport().set_input_as_handled()
	if event.keycode == KEY_M:
		toggle_map()
		return
	if event.keycode == KEY_F:
		toggle_book()
		return
	if event.keycode == KEY_B and panel == "Sổ cá":
		request_weed()
		return
	if event.keycode == KEY_B and market_row >= 0:
		toggle_contributions()
		return
	if event.keycode == KEY_R and panel == CONTRIBUTIONS:
		$Screen/Overlay/Dialogs/Contributions.toggle_mode()
		return
	if panel == "Túi đồ":
		if event.keycode in [KEY_Q, KEY_R]:
			$Screen/Overlay/Dialogs/Bag.change_group(-1 if event.keycode == KEY_Q else 1)
			return
		for action: StringName in DIRECTIONS:
			if event.is_action_pressed(action):
				$Screen/Overlay/Dialogs/Bag.move_cursor(DIRECTIONS[action])
				return
	if (panel == "" or (session.continuous and panel == "Túi đồ")) and session.line == null and not session.finished:
		if event.keycode in [KEY_0, KEY_KP_0]:
			select_tool(0)
			return
		if event.keycode in [KEY_6, KEY_KP_6] and session.continuous:
			select_tool(6)
			return
		for i in TOOL_ACTIONS.size():
			if event.is_action_pressed(TOOL_ACTIONS[i]):
				select_tool(i + 1)
				return
	_dispatch(event)

## Nút giao diện dùng cùng hành động với bàn phím, kể cả xác nhận và hoàn tác.
func command(action: StringName) -> void:
	if _suspended or not _focused or _working() or $Screen/StartMenu.visible:
		return
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	_dispatch(event)

func select_tool(slot: int) -> void:
	if _suspended or not _focused or _working() or session.line != null or session.finished:
		return
	if panel not in ["", "Túi đồ",Kitchen.BAG] or slot < 0 or slot > (6 if session.continuous else 3):
		return
	if $Farmer.action == &"reel":
		_stop_motion()
	panel = ""
	notice = ""
	if session.continuous:
		var key: String = session.quick.slots[slot-1] if slot else ""
		selected = "" if key == selected else key
		tool = FarmSession.Quick.TOOLS.find(selected)
	else:
		tool = slot - 1
	_refresh()

func assign_slot(key: String, index := -1) -> void:
	if not session.continuous or _working() or session.line or panel not in ["","Túi đồ",Kitchen.BAG] or save_message != "":
		return
	var before := _snapshot()
	if key != "" and key not in FarmSession.Quick.TOOLS and not FarmSession.Quick.stock(before).get(key,0):
		return
	if session.quick.assign(key,index):
		_save(before)
		_refresh()

func _pointer(event: InputEventMouseButton) -> void:
	if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		if panel != "" and $Screen/Overlay.scroll_list(event.position, event.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			get_viewport().set_input_as_handled()
		return
	var right := event.button_index == MOUSE_BUTTON_RIGHT
	if not right and event.button_index != MOUSE_BUTTON_LEFT:
		return
	if session.finished or save_message != "":
		return
	if right and session.continuous and $Screen/Overlay.clear_at(event.position):
		get_viewport().set_input_as_handled()
		return
	if panel != "":
		if right:
			get_viewport().set_input_as_handled()
			command(&"back")
		return
	var point := event.position
	if $Screen/Overlay.covers(point) or _remaining > 0:
		return
	get_viewport().set_input_as_handled()
	if session.line != null:
		command(&"back" if right else &"use_tool")
		return
	point = get_viewport().canvas_transform.affine_inverse() * point
	if tool == 2 and not right and not $Interior.visible:
		_mouse_cast(point)
		return
	var dir := Vector2i((point / 16.0).floor()) - cell
	# Nắp nồi và đầu bếp nhô lên ô phía trên. Vẫn kiểm tra tầm với ở chân.
	if session.continuous and $Interior.visible:
		var stove: Rect2 = $Interior/Stove.get_rect()
		if stove.grow_side(SIDE_TOP, 12).has_point(point):
			dir = Vector2i((point / 16.0).floor().x, stove.position.y / 16) - cell
	elif session.continuous and (right or tool < 0):
		var merchant: Sprite2D = $Ground/Pier/Trader/Merchant
		if merchant.is_visible_in_tree() and merchant.get_rect().has_point(merchant.to_local(point)):
			dir = Vector2i(27,18) - cell
		var cook: Sprite2D = $Ground/Shop/Chef/Cook
		if cook.get_rect().grow_side(SIDE_LEFT,-6).grow_side(SIDE_RIGHT,-6).has_point(cook.to_local(point)):
			dir = Vector2i($Ground/Shop/Chef.position / 16) - cell
	if not Garden.adjacent(dir):
		notice = "Đến gần ô cần dùng"
		_refresh()
		return
	_held.clear()
	notice = ""
	facing = dir
	$Farmer.pose(facing, false, tool)
	var plot := board.plots.get(cell + dir) as Garden.Plot
	var cover: bool = plot != null and plot.needs_cover(session.day)
	if tool == 5 and not $Interior.visible:
		if right == board.has_fence(cell+dir):
			command(&"use_tool")
		else:
			_refresh()
		return
	if not right and selected != "" and tool < 0:
		command(&"use_tool")
		return
	var interact: bool = right or $Interior.visible or (tool < 0 and not cover)
	command(&"interact" if interact else &"use_tool")

func toggle_book() -> void:
	if not session.continuous or session.finished or save_message != "" or _suspended or not _focused or _working() or $Screen/StartMenu.visible:
		return
	if panel == "Sổ cá":
		panel = "Túi đồ" if _book_from_bag else ""
	elif panel in ["", "Túi đồ"]:
		_held.clear()
		_book_from_bag = panel == "Túi đồ"
		book_row = maxi(0, FishBook.SPECIES.find(session.fish_book.pinned))
		panel = "Sổ cá"
	else:
		return
	_refresh()

func weed_hint() -> String:
	if not aiming_outside() or $Farmer.action == &"reel":
		return "Đứng yên ngoài sân và hướng về một luống thấp trống."
	return session.weed_reason(cell + facing,FishBook.SPECIES[book_row])

func request_weed() -> void:
	if panel != "Sổ cá" or weed_hint() != "" or _suspended or not _focused:
		return
	work_selected = false
	panel = "Thả bèo?"
	_refresh()

func accept_weed() -> void:
	if panel != "Thả bèo?" or weed_hint() != "" or _suspended or not _focused:
		return
	var before := _snapshot()
	var fish: StringName = FishBook.SPECIES[book_row]
	if session.place_weed(cell + facing,fish) and _save(before):
		panel = ""
		var when := FishBook.hours(book_row) if fish in FishBook.TIMED else "Hôm nay"
		notice = "%s · Cầu tre · %s" % [NAMES[fish],when]
		$Ground.refresh()
	_refresh()

func _book_input(event: InputEvent) -> void:
	if event.is_action_pressed("back") or event.is_action_pressed("bag") or event.is_action_pressed("interact"):
		toggle_book()
		return
	if event.is_action_pressed("confirm") and session.line == null:
		var before := _snapshot()
		if session.fish_book.toggle(FishBook.SPECIES[book_row]):
			_save(before)
	elif event.is_action_pressed("walk_up") or event.is_action_pressed("walk_down"):
		var step := -1 if event.is_action_pressed("walk_up") else 1
		book_row = posmod(book_row + step, FishBook.SPECIES.size())
	_refresh()

func _dispatch(event: InputEvent) -> void:
	if save_message == "" and $Ground.next_ripe:
		_tick_crops()
		if save_message != "":
			return
	if session.finished and save_message == "":
		_results_input(event)
		_refresh()
		return
	if panel != "":
		if save_message != "":
			_save_input(event)
			_refresh()
		elif in_trial and panel == "Tạm dừng" and event.is_action_pressed("interact"):
			_request_leave(true)
			_refresh()
		elif panel == "Sổ cá":
			_book_input(event)
		elif panel == "Thả bèo?":
			if event.is_action_pressed("walk_right") or event.is_action_pressed("walk_down"):
				work_selected = true
			elif event.is_action_pressed("walk_left") or event.is_action_pressed("walk_up"):
				work_selected = false
			elif event.is_action_pressed("confirm") and work_selected:
				accept_weed()
				return
			elif event.is_action_pressed("back") or event.is_action_pressed("confirm"):
				panel = "Sổ cá"
			_refresh()
		elif panel == FarmSession.Trader.TITLE:
			if event.is_action_pressed("back"):
				panel = ""
				_refresh()
		elif panel in [Kitchen.STOVE, Kitchen.CHEF, Kitchen.BAG]:
			if kitchen.replacing and event.is_action_pressed("back"):
				kitchen.cancel_replace()
			elif event.is_action_pressed("back") and not kitchen.running:
				panel = "Túi đồ" if panel == Kitchen.BAG else ""
			elif event.is_action_pressed("confirm"):
				kitchen.act()
			_refresh()
		elif panel == "Giường":
			_home_input(event)
			_refresh()
		elif CONFIRM_WORK.has(panel):
			_confirm_work_input(event)
			_refresh()
		elif panel == board.targets[Garden.GATE]:
			_gate_input(event)
			_refresh()
		elif seed_row >= 0:
			_seed_input(event)
			_refresh()
		elif market_row >= 0:
			_market_input(event)
			_refresh()
		elif event.is_action_pressed("back") or event.is_action_pressed("confirm") or event.is_action_pressed("interact") or (panel == "Túi đồ" and event.is_action_pressed("bag")):
			panel = ""
			_refresh()
		return
	if session.line != null:
		_fishing_input(event)
		_refresh()
		return
	if $Farmer.action == &"reel":
		_stop_motion()
	for action: StringName in DIRECTIONS:
		if event.is_action_pressed(action):
			var dir: Vector2i = DIRECTIONS[action]
			if session.continuous and not $Interior.visible and event is InputEventKey and (event.shift_pressed or Input.is_key_pressed(KEY_SHIFT)):
				_held.clear()
				_turn_keys.erase(dir)
				_turn_keys.append(dir)
				dir = _direction(_turn_keys)
				if _remaining > 0:
					_turn_after_step = dir
				else:
					notice = ""
					facing = dir
					_refresh()
				return
			_turn_keys.clear()
			_held.erase(dir)
			_held.push_back(dir)
			dir = _direction(_held)
			if _remaining <= 0:
				_step(dir)
			elif _remaining >= STEP - 0.06 and facing.length_squared() == 1 and dir.length_squared() == 2 and _can_step(cell - facing, dir):
				# Hai phím xuống lệch nhau vài khung hình vẫn tạo một bước chéo.
				cell -= facing
				_step(dir)
			return
	if event.is_action_pressed("back"):
		panel = "Tạm dừng"
	elif event.is_action_pressed("bag"):
		panel = "Túi đồ"
	elif event.is_action_pressed("interact") or event.is_action_pressed("use_tool"):
		if event.is_action_pressed("use_tool") and tool < 0 and selected != "" and _remaining <= 0:
			_use_item(cell+facing)
		elif $Interior.visible:
			if event.is_action_pressed("interact"):
				if target() == "Ra sân":
					_show_room(false)
				elif target() == Kitchen.STOVE:
					panel = Kitchen.STOVE
					kitchen.open(panel, session)
				elif target() == "Giường":
					panel = "Giường"
					sleep_selected = false
		elif _remaining <= 0 and event.is_action_pressed("use_tool") and tool == 5:
			notice = session.fence_reason(cell + facing)
			if notice == "":
				_start_work(&"uproot" if board.has_fence(cell + facing) else &"plant_tree")
		elif _remaining <= 0 and event.is_action_pressed("use_tool") and tool == 4:
			var tree := board.trees.get(cell + facing) as Garden.ForestTree
			if tree and tree.is_apple():
				notice = "Dùng tay không để hái hoặc bứng táo"
			elif tree and tree.mature():
				_start_work(&"chop")
			else:
				notice = "Cây non chưa cho gỗ" if tree else "Nhắm vào thân hoặc gốc cây"
		elif _remaining <= 0 and tool < 0 and event.is_action_pressed("interact") and target() == "" and (board.trees.has(cell + facing) or session.items.has(&"forest_seed") or session.items.has(&"apple_tree")):
			_tree_input(cell + facing)
		elif event.is_action_pressed("use_tool") and tool == 1 and session.wide_can and _remaining <= 0:
			if not session.water_targets(cell + facing, facing).is_empty():
				_start_work(&"water")
			else:
				notice = "Trời rét   ·   Phủ rơm bằng tay" if session.weather == FarmSession.Calendar.COLD else "Hàng này không có cây cần tưới"
		elif event.is_action_pressed("use_tool") and tool == 3 and _remaining <= 0:
			_use_rake(cell + facing)
		elif event.is_action_pressed("use_tool") and at_field_bank() and _remaining <= 0:
			if session.cast_line(cell, facing):
				_begin_cast()
			else:
				notice = "Không có ô ngập trong tầm   ·   Ra hồ để câu"
		elif event.is_action_pressed("use_tool") and tool < 0:
			var plot := board.plots.get(cell + facing) as Garden.Plot
			if target() != "" and plot and plot.needs_cover(session.day):
				_start_work(&"cover")
			elif plot and plot.covered:
				notice = "Ô này đã phủ rơm"
			else:
				notice = "Chọn dụng cụ trước"
		elif target() == board.targets[Garden.HOME]:
			if event.is_action_pressed("interact"):
				_show_room(true)
		elif target() != "":
			var p := cell + facing
			if event.is_action_pressed("use_tool") and p == Garden.GATE:
				notice = "Xem cống điều tiết"
			elif event.is_action_pressed("use_tool") and tool == 2:
				if session.cast_line(cell, facing):
					_begin_cast()
				else:
					notice = "Hãy tới cầu tre hoặc bờ câu ruộng ngập"
			elif session.weed.occupies(p):
				notice = "Bèo giữ luống đến sáng mai"
			elif event.is_action_pressed("use_tool") and board.plots.has(p) and tool in [0,1] and board.plots[p].locked_yield == 0:
				var plot := board.plots[p]
				if tool == 0 and plot.tilled:
					notice = "Luống đã xới" if plot.crop == &"" else "Ô này đã có cây"
				elif tool == 1 and plot.needs_cover(session.day):
					notice = "Trời rét   ·   Phủ rơm bằng tay"
				elif tool == 1 and not plot.needs_water(session.day, session.gate):
					notice = "Cần gieo hạt trước" if plot.crop == &"" else "Hôm nay không cần tưới thêm"
				else:
					_start_work(&"hoe" if tool == 0 else &"water")
			else:
				panel = target()
				sleep_selected = false
				hold_selected = false
				if panel in [Kitchen.CHEF,FarmSession.Trader.TITLE] or event.is_action_pressed("interact"):
					_interact(p)
	if panel != "":
		_held.clear()
		notice = ""
	_refresh()

func _mouse_cast(point: Vector2) -> void:
	if $Interior.visible or panel != "" or tool != 2 or _remaining > 0 or session.finished:
		return
	if session.line != null:
		session.line.hook()
		_resolve_cast()
	else:
		var origin := Vector2(cell * 16) + Vector2(8,8)
		var landing := origin + (point - origin).limit_length(FarmSession.CAST_RANGE * 16)
		var lake: bool = $Ground.lake_at(point) and $Ground.lake_at(landing)
		if (lake or cell == Garden.BANK) and session.cast_at(cell, point):
			_begin_cast(point)
		else:
			notice = "Chọn ô ngập trong 6 ô hoặc ra hồ" if cell == Garden.BANK else "Đứng sát hồ và chọn mặt nước trống"
	_refresh()

func _begin_cast(point := Vector2.ZERO) -> void:
	_held.clear()
	notice = ""
	# Chốt lần thả hợp lệ đầu tiên trước hoạt ảnh, kể cả nếu người chơi hủy ngay.
	if session.continuous and not _store.data.get("cast_today",false):
		if not _save():
			# Chưa có cá hay giao dịch. Không tính lượt bị lỗi kể cả khi người chơi thử ghi lại.
			session.line = null
			session.weed.cast_today = false
			_pending.cast_today = false
			save_message = "Chưa thả cần. Thử lưu lại rồi thả lần nữa."
			return
	if session.line.field and session.continuous:
		point = session.line.water
	if point != Vector2.ZERO:
		var aim := point - (Vector2(cell * 16) + Vector2(8,8))
		facing = Vector2i(signi(int(aim.x)),0) if absf(aim.x) >= absf(aim.y) else Vector2i(0,signi(int(aim.y)))
	$Farmer.pose(facing, false, tool)
	$Farmer.perform(&"cast")
	$Angling.begin(session.line, $Farmer.rod_tip())

func _fishing_input(event: InputEvent) -> void:
	if event.is_action_pressed("bag"):
		panel = "Túi đồ"
		return
	if event.is_action_pressed("back"):
		session.line.cancel()
	elif event.is_action_pressed("use_tool"):
		# Chỉ cạnh nhấn mới. Không tự giật khi giữ từ lúc thả hoặc khi bàn phím lặp.
		session.line.hook()
	_resolve_cast()

func _resolve_cast() -> void:
	if session.line.result == &"":
		return
	var caught := session.line.result == &"caught"
	var before := _snapshot() if caught else {}
	var result := session.finish_cast()
	match result:
		&"early": notice = "Giật sớm quá!   ·   Đợi phao chìm"
		&"miss": notice = "Hụt cá! Giật khi kim vào vùng xanh."
		&"late": notice = "Cá đã tuột mất   ·   Giật sớm hơn nhé"
		&"cancel": notice = "Đã thu cần"
		&"full": notice = "Túi không còn chỗ cho loại cá này"
		&"wallet_full": notice = "Ví đầy   ·   Chưa nhận cá và tiền thưởng"
		_:
			if session.bonus_fish > before.bonus_fish:
				notice = "%s × 1   ·   Thưởng +%d xu   ·   Ví %d xu" % [
					NAMES[result], FarmSession.FIELD_BONUS, session.coins]
			else:
				notice = "Đã câu được   ·   %s  ×  1" % NAMES[result]
			if session.continuous and not before.fish_first.has(result):
				var bonus := "  +%d xu" % FarmSession.FIELD_BONUS if session.bonus_fish > before.bonus_fish else ""
				notice = "Loài mới   ·   %s%s" % [NAMES[result],bonus]
			if session.continuous:
				var grade := int(session.fish_book.stats[result].grade)
				if grade:
					var prefix := "" if before.fish_first.has(result) else "Mới · "
					var reward := " · +%d xu" % FarmSession.FIELD_BONUS if session.bonus_fish > before.bonus_fish else ""
					notice = prefix + NAMES[result] + " · " + FarmSession.FishingCast.GRADES[grade] + reward
	if not session.playable:
		# Bản lưu không có trạng thái 22 giờ dở dang. Ghi cá và đổi ngày cùng lúc.
		_end_day(before, notice)
	elif caught and not _save(before):
		_stop_motion()
		return
	if session.playable and $Angling.visible:
		$Farmer.perform(&"reel")
		$Angling.retrieve(result)

func _gate_input(event: InputEvent) -> void:
	if event.is_action_pressed("back") or event.is_action_pressed("interact"):
		panel = ""
	elif event.is_action_pressed("walk_down"):
		hold_selected = true
	elif event.is_action_pressed("walk_up"):
		hold_selected = false
	elif event.is_action_pressed("confirm"):
		panel = ""
		if not session.raining or session.gate != &"":
			return
		var before := _snapshot()
		if session.choose_gate(&"hold" if hold_selected else &"drain") and _save(before):
			var count := board.lowland_count()
			notice = "Đã giữ nước   ·   %d ô ngập" % count if hold_selected else "Đã xả nước   ·   %d ô bãi thấp đủ ẩm" % count
			$Ground.refresh()

func _home_input(event: InputEvent) -> void:
	if event.is_action_pressed("walk_down"):
		sleep_selected = true
	elif event.is_action_pressed("walk_up"):
		sleep_selected = false
	elif event.is_action_pressed("confirm") and sleep_selected:
		_end_day()
	elif event.is_action_pressed("back") or event.is_action_pressed("interact") or event.is_action_pressed("confirm"):
		panel = ""

func _end_day(before: Dictionary = {}, message: String = "") -> void:
	_stop_motion()
	if before.is_empty():
		before = _snapshot()
	if not session.end_day(session.day):
		return
	_remaining = 0.0
	_held.clear()
	sleep_selected = false
	var old_cell := cell
	var old_face := facing
	cell = Garden.HOME + Vector2i.DOWN
	facing = Vector2i.UP
	if _save(before):
		_show_room(false)
		facing = Vector2i.UP
		notice = message
		if notice == "" and session.silt and before.gate == "hold" and not before.silt:
			notice = "Có phù sa   ·   Gieo ở bãi thấp để thêm 1 sản phẩm"
		if notice == "":
			match session.weather:
				FarmSession.Calendar.RAIN:
					notice = "Mưa lớn   ·   Chọn nước ở cống phía đông" if board.lowland_count() else "Mưa lớn   ·   Cào bãi thấp để mở cống"
				FarmSession.Calendar.DROUGHT: notice = "Hạn   ·   Tưới bờ cao, bãi thấp đã đủ ẩm"
				FarmSession.Calendar.COLD: notice = "Rét   ·   Phủ rơm bằng tay khi cần"
				_: notice = "Tháng %d   ·   %s   ·   Ngày %d" % [session.month, session.season, session.day_of_month]
		$Ground.refresh()
	else:
		cell = old_cell
		facing = old_face
	$Farmer.position = cell * 16
	_refresh()

func show_soil() -> void:
	if seed_row < 0 or not session.continuous or save_message != "":
		return
	seed_row = -1
	panel = board.targets[cell + facing]
	_refresh()

func buy_offer(key: String, amount: int) -> void:
	if panel != FarmSession.Trader.TITLE or _suspended or not _focused or save_message != "":
		return
	var before := _snapshot()
	if session.buy_offer(key,amount):
		_save(before)
	_refresh()

func use_soil_button() -> void:
	var p := cell + facing
	if panel == "" or panel != board.targets.get(p) or _suspended or not _focused or save_message != "":
		return
	var before := _snapshot()
	if session.can_fertilize(p):
		if session.fertilize(p) and _save(before):
			panel = ""
			notice = "Đã bón phân   ·   Chăm đủ để nhận thêm 1"
	elif session.improve_soil(p) and _save(before):
		panel = ""
		notice = "Đã cải tạo đất lên cấp 1"
		$Ground.refresh()
	_refresh()

func _interact(p: Vector2i) -> void:
	if panel == FarmSession.Trader.TITLE:
		$Screen/Overlay/Dialogs/TraderShop.open(session)
	elif panel == Kitchen.CHEF:
		kitchen.open(panel, session)
	elif p == Garden.MARKET:
		market_row = 0
		quantity = 1
	elif board.plots.has(p) and board.plots[p].can_sow(session.day, session.gate):
		panel = "Chọn hạt giống"
		seed_row = 0
	elif board.plots.has(p) and board.plots[p].locked_yield > 0:
		_start_work(&"harvest", board.plots[p].crop)

func _working() -> bool:
	return $Farmer.action in [&"eat", &"hoe", &"water", &"sow", &"harvest", &"cover", &"rake", &"fill", &"chop", &"plant_tree", &"uproot"]

func _stop_motion() -> void:
	_meal_id = -1
	$Farmer.stop_action()
	$Angling.hide()
	_seed = &""

func _start_work(name: StringName, crop: StringName = &"") -> void:
	_held.clear()
	notice = ""
	panel = ""
	if name == &"water":
		$Farmer.aim_drops(cell + facing, session.water_targets(cell + facing, facing))
	$Farmer.perform(name, crop)

func _contact(name: StringName) -> void:
	var p := cell + facing
	if name in [&"hoe", &"water", &"cover"]:
		_work_soil(p)
	else:
		var before := _snapshot()
		if name == &"eat":
			if session.eat_meal(_meal_id, _replace_meal) and _save(before):
				notice = "Canh rau củ   ·   Đi nhanh hơn 20%" if _meal_id < 3 else "Cá kho   ·   Dễ giật cá lớn và hiếm"
			_meal_id = -1
		elif tool == 5 and name in [&"plant_tree", &"uproot"]:
			if not session.toggle_fence(p, cell):
				notice = "Cần giữ lối đi quanh vườn"
			elif _save(before):
				notice = "Đã dựng rào   ·   −2 gỗ" if board.fences.has(p) else "Đã tháo rào"
				if session.items.get(&"wood",0) > before.items.get(&"wood",0):
					notice += "   ·   +2 gỗ"
				$Ground.refresh()
		elif name == &"chop":
			var result := session.chop(p)
			if result != "" and _save(before):
				notice = result
				$Ground.refresh()
				$Ground.strike(p)
		elif name == &"plant_tree" and session.plant_tree(p,cell,tree_seed) and _save(before):
			notice = "Đã trồng táo   ·   Ra quả mùa Hạ và Thu" if board.trees[p].is_apple() else "Đã trồng cây   ·   3 đêm hoặc 12 giờ nghỉ"
			$Ground.refresh()
		elif name == &"uproot":
			var apple := board.trees[p].is_apple()
			if session.uproot(p) and _save(before):
				notice = "Đã bứng táo   ·   Giữ nguyên tuổi cây" if apple else "Đã nhổ cây non   ·   Nhận lại 1 hạt rừng"
				$Ground.refresh()
		elif name in [&"rake", &"fill"]:
			var fill := name == &"fill"
			if session.reshape(p, fill, int(utc_now.call())) and _save(before):
				notice = "Đã lấp luống" if fill else "Luống mới   ·   Dùng cuốc để xới đất"
				$Ground.refresh()
		elif name == &"harvest":
			var crop := &"apple" if board.trees.has(p) else board.plots[p].crop
			var amount := session.pick_apples(p) if crop == &"apple" else session.harvest(p)
			if amount > 0 and _save(before):
				notice = "Đã thu   ·   %s  ×  %d" % [NAMES[crop], amount]
				$Ground.refresh()
		elif name == &"sow" and session.sow(p, _seed, int(utc_now.call())) and _save(before):
			notice = "Đã gieo   ·   %s" % NAMES[FarmSession.SEEDS[_seed]]
			if board.plots[p].silt:
				notice += "   ·   Phù sa +1"
			$Ground.refresh()
		_seed = &""
	if save_message != "":
		_stop_motion()
	_refresh()

func _work_soil(p: Vector2i) -> void:
	var before := _snapshot()
	if tool < 0:
		if not session.cover(p):
			return
		notice = "Đã phủ rơm   ·   Đủ chăm vụ cà chua" if board.plots[p].ripe_at else "Đã phủ rơm   ·   Giữ ấm đến sáng mai"
	elif tool == 0:
		var plot := board.plots[p]
		if not session.till(p):
			notice = "Luống đã xới" if plot.crop == &"" else "Ô này đã có cây"
			return
		notice = "Đã xới đất   ·   Chọn hạt để gieo" if plot.can_sow(session.day, session.gate) else "Đã xới   ·   Chỉ gieo được khi xả nước"
	else:
		var cells := session.water_targets(p, facing)
		if cells.is_empty():
			return
		for target_cell in cells:
			session.water(target_cell)
		notice = "Đã tưới   ·   %d ô" % cells.size() if session.wide_can else "Đã tưới   ·   %s" % NAMES[board.plots[p].crop]
	if _save(before):
		$Ground.refresh()

func _seed_input(event: InputEvent) -> void:
	if event.is_action_pressed("back"):
		panel = ""
		seed_row = -1
	elif event.is_action_pressed("walk_up") or event.is_action_pressed("walk_down"):
		var step := -1 if event.is_action_pressed("walk_up") else 1
		seed_row = posmod(seed_row + step, SEED_CHOICES.size() if session.continuous else 2)
	elif event.is_action_pressed("confirm"):
		var seed: StringName = SEED_CHOICES[seed_row]
		if session.items.get(seed, 0) > 0:
			_seed = seed
			seed_row = -1
			_start_work(&"sow", FarmSession.SEEDS[seed])

func toggle_contributions() -> void:
	if not session.continuous or market_row < 0 or _suspended or not _focused or save_message != "":
		return
	if panel == CONTRIBUTIONS:
		panel = board.targets[Garden.MARKET]
	elif panel == board.targets[Garden.MARKET]:
		panel = CONTRIBUTIONS
		$Screen/Overlay/Dialogs/Contributions.open(session)
	_refresh()

func _transfer_fund(item: StringName, amount: int, withdraw: bool, return_all: bool) -> void:
	if panel != CONTRIBUTIONS or save_message != "" or _suspended or not _focused:
		return
	var before := _snapshot()
	var ok := session.refund_all() if return_all else session.contribute(item, amount, withdraw)
	if ok and not _save(before):
		return
	$Screen/Overlay/Dialogs/Contributions.report(ok, return_all)
	_refresh()

func _save_stall(repair: bool, color: String, icon: String) -> void:
	if panel != CONTRIBUTIONS or save_message != "" or _suspended or not _focused:
		return
	var before := _snapshot()
	var ok := session.repair_stall(color) if repair else session.decorate_stall(color, icon)
	if not ok or not _save(before):
		return
	$Ground.refresh()
	panel = ""
	market_row = -1
	notice = THANKS if repair else "Đã cập nhật quầy Bến Cũ"

func _market_input(event: InputEvent) -> void:
	if panel == CONTRIBUTIONS:
		if $Screen/Overlay/Dialogs/Contributions.handle(event):
			panel = board.targets[Garden.MARKET]
	elif panel == UPGRADE:
		if event.is_action_pressed("walk_down"):
			work_selected = session.harvested.size() >= FarmSession.CAN_CROPS and session.coins >= FarmSession.CAN_PRICE
		elif event.is_action_pressed("walk_up"):
			work_selected = false
		elif event.is_action_pressed("confirm") and work_selected:
			var before := _snapshot()
			if session.buy_can() and _save(before):
				notice = "Đã nâng bình 3 ô   ·   Còn %d xu" % session.coins
				panel = ""
				market_row = -1
		elif event.is_action_pressed("back") or event.is_action_pressed("confirm"):
			panel = board.targets[Garden.MARKET]
	elif event.is_action_pressed("water") and session.continuous and not session.wide_can:
		work_selected = false
		panel = UPGRADE
	elif event.is_action_pressed("back"):
		panel = ""
		market_row = -1
	elif event.is_action_pressed("walk_up") or event.is_action_pressed("walk_down"):
		var step := -1 if event.is_action_pressed("walk_up") else 1
		if market_row >= SHOP_ORDER.size():
			market_row = SHOP_ORDER.size() + posmod(market_row - SHOP_ORDER.size() + step, GOODS.size() - SHOP_ORDER.size())
		elif session.continuous:
			market_row = SHOP_ORDER[posmod(SHOP_ORDER.find(market_row) + step, SHOP_ORDER.size())]
		else:
			market_row = posmod(market_row + step, P0_GOODS.size())
		quantity = 1
	elif event.is_action_pressed("walk_left"):
		quantity = maxi(1, quantity - 1)
	elif event.is_action_pressed("walk_right"):
		quantity += 1
	elif event.is_action_pressed("confirm"):
		var item: StringName = GOODS[market_row]
		var buying := FarmSession.BUY.has(item)
		var before := _snapshot()
		var success := session.buy(item, quantity) if buying else session.sell(item, quantity)
		if success and _save(before):
			notice = "%s   ·   %s  ×  %d   ·   Còn %d xu" % [
				"Đã mua" if buying else "Đã bán", NAMES[item], quantity, session.coins]
			panel = ""
			market_row = -1

## Một nhịp chung cho cả vườn, kể cả khi menu dừng lịch ngày.
func _tick_crops() -> void:
	if not $Ground.next_ripe or (save_message != "" and not _exit_warning) or not session.playable:
		return
	var now := maxi(session.last_utc,int(utc_now.call()))
	if now == crop_time and now < $Ground.next_ripe:
		return
	crop_time = now
	if now >= $Ground.next_ripe:
		var before := _snapshot()
		var warning := _exit_warning
		_exit_warning = false
		if warning:
			panel = ""
			save_message = ""
		if session.ripen_due(now) and _save(before,now):
			$Ground.refresh()
			if before.gate == "" and session.gate == &"drain":
				notice = "Tự xả   ·   Cà chua bãi thấp đã chín"
			_refresh()
			if warning:
				_exit_warning = true
				_prompt("Cà chua đã chín", "Vườn đã được lưu. Bạn vẫn muốn rời vườn?", "Rời vườn", "Chơi tiếp")
	elif $Ground.drain_at or (panel == "" and board.plots.has(cell + facing) and board.plots[cell + facing].ripe_at):
		$Screen/Overlay.refresh()
	$Ground.update_clocks(now)

func _use_item(p: Vector2i) -> void:
	if selected.begins_with("meal"):
		panel = Kitchen.BAG
		kitchen.open(panel,session)
		kitchen._choose(int(selected.trim_prefix("meal")))
		kitchen._eat(false)
	elif $Interior.visible:
		notice = "Dùng ngoài sân"
	elif selected in ["forest_seed","apple_tree"]:
		tree_seed = StringName(selected)
		notice = session.tree_site(p, tree_seed)
		if notice == "":
			_start_work(&"plant_tree")
	elif selected in FarmSession.SEEDS:
		if board.plots.has(p) and board.plots[p].can_sow(session.day,session.gate):
			_seed = StringName(selected)
			_start_work(&"sow",FarmSession.SEEDS[_seed])
		else:
			notice = "Chọn đất đã cuốc, không ngập"
	elif selected == "compost":
		var before := _snapshot()
		if session.fertilize(p):
			if _save(before):
				notice = "Đã bón phân"
		else:
			notice = "Chọn rau mùa chưa chín, chưa bón"
	else:
		notice = "Dùng chuột phải để tương tác"

func _open_meals() -> void:
	if panel == "Túi đồ" and session.continuous and save_message == "":
		panel = Kitchen.BAG
		kitchen.open(panel, session)
		_refresh()

func _start_eating(id: int, replace: bool) -> void:
	if panel != Kitchen.BAG or save_message != "" or not _focused or _suspended:
		return
	if _working() or _remaining > 0 or session.line != null or not session.meals.has(str(id)):
		return
	_meal_id = id
	_replace_meal = replace
	$Farmer/Bowl.region_rect.position.x = 64 + 32 * FarmSession.Recipes.recipe(id)
	_start_work(&"eat")
	_refresh()

func _cook(recipe: int, heat: float) -> void:
	if panel != Kitchen.STOVE or save_message != "" or not $Interior.visible:
		return
	var before := _snapshot()
	if session.cook(recipe, heat) and _save(before):
		notice = "%s   ·   %s" % [FarmSession.Recipes.NAMES[recipe], FarmSession.Recipes.GRADES[FarmSession.Recipes.grade(heat)]]
		panel = ""
	_refresh()

func _sell_meal(id: int, amount: int) -> void:
	if panel != Kitchen.CHEF or save_message != "" or $Interior.visible:
		return
	var before := _snapshot()
	if session.sell_meal(id, amount) and _save(before):
		notice = "Đã bán %d phần   ·   +%d xu" % [amount, session.coins - int(before.coins)]
		panel = ""
	_refresh()

func _physics_process(delta: float) -> void:
	if $Screen/StartMenu.visible:
		if _focused and not _suspended:
			$Ground.advance(delta)
		return
	_tick_crops()
	if not board.regrowing.is_empty():
		var now := int(utc_now.call())
		if now != _grass_time:
			_grass_time = now
			board.expire_grass(now)
			$Ground.sync_grass(now)
			if tool == 3:
				$Screen/Overlay.refresh()
	if _suspended or not _focused or session.finished:
		return
	if _resuming:
		_resuming = false
		# Bỏ bước thời gian tăng đột ngột khi hệ điều hành vừa trả quyền chạy.
		if delta > 0.25:
			return
	if panel != "":
		if panel == Kitchen.STOVE:
			kitchen.advance(delta)
		return
	var minute := session.minute_of_day
	var previous := session.soup_seconds
	var stew := session.stew_seconds
	var at_end := session.advance_time(delta)
	if ceili(previous) != ceili(session.soup_seconds) or ceili(stew) != ceili(session.stew_seconds):
		$Screen/Overlay.update_effects()
	# _remaining tính bằng thời gian đi thường. Chỉ tăng quãng đường trong phần còn hiệu lực.
	var travel := delta + minf(delta, previous) * FarmSession.Recipes.SPEED_BONUS
	if at_end and session.line == null:
		_end_day()
		return
	if not $Interior.visible:
		$Ground.advance(delta)
	var busy := _working()
	var hit: StringName = $Farmer.advance_action(delta)
	$Farmer.advance(travel if _remaining > 0 else delta)
	if hit != &"":
		_contact(hit)
		if save_message != "":
			return
	if busy and not _working():
		_refresh()
	if session.line == null and $Angling.visible:
		if $Farmer.action == &"reel":
			$Angling.pull($Farmer.rod_tip(), $Farmer.elapsed / $Farmer.actions.current_animation_length)
		else:
			$Angling.hide()
	if _rain.visible:
		_rain.advance(session.active_seconds)
	if minute != session.minute_of_day:
		$Screen/Overlay.refresh()
	_save_elapsed += delta
	if session.line != null:
		var frame := floori(session.line.elapsed * 30.0)
		session.line.advance(delta)
		$Angling.update_cast(session.line, $Farmer.rod_tip())
		if session.line.result != &"":
			_resolve_cast()
			_refresh()
		elif frame != floori(session.line.elapsed * 30.0):
			$Screen/Overlay.refresh()
		return
	if _save_elapsed >= 60.0 and not _working() and not _save():
		return
	if _remaining <= 0:
		return
	var spare := maxf(0.0, travel - _remaining)
	_remaining = maxf(0, _remaining - travel)
	var progress := 1.0 - _remaining / (STEP * Vector2(facing).length())
	$Farmer.position = (Vector2(cell) * 16.0 - Vector2(facing) * (1.0 - progress) * 16.0).round()
	$Ground.reveal_player($Farmer.position)
	if _remaining < 0.00001:
		_remaining = 0.0
		if not _held.is_empty():
			_step(_direction(_held))
			if previous > 0 and spare < _remaining:
				_remaining -= spare
		else:
			if _turn_after_step != Vector2i.ZERO:
				facing = _turn_after_step
				_turn_after_step = Vector2i.ZERO
			_refresh()

func _direction(keys: Array[Vector2i]) -> Vector2i:
	var dir := Vector2i.ZERO
	for key in keys:
		if key.x:
			dir.x = key.x
		else:
			dir.y = key.y
	return dir

func _walkable(p: Vector2i) -> bool:
	return $Interior.can_walk(p) if $Interior.visible else board.can_walk(p)

func _can_step(origin: Vector2i, dir: Vector2i) -> bool:
	if not Garden.adjacent(dir) or not _walkable(origin + dir):
		return false
	if not $Interior.visible and board.land and not board.land.can_cross(origin, origin + dir):
		return false
	return not (dir.x and dir.y) or (_walkable(origin + Vector2i(dir.x,0)) and _walkable(origin + Vector2i(0,dir.y)))

func _step(dir: Vector2i) -> void:
	_turn_after_step = Vector2i.ZERO
	notice = ""
	facing = dir
	if _can_step(cell, dir):
		cell += dir
		_remaining = STEP * Vector2(dir).length()
	_refresh()

func toggle_map() -> void:
	if not session.continuous or $Interior.visible or panel != "" or _working() or session.line != null:
		return
	_overview = not _overview
	_refresh()

func _update_player_light() -> void:
	$Farmer.modulate = Color.WHITE if $Interior.visible else $Ground.modulate
	var shift := 0.0 if $Interior.visible else lerpf(1.5, -1.5, session.active_seconds / FarmSession.DAY_SECONDS)
	$Farmer/Shadow.position.x = 1.0 + shift

func _refresh() -> void:
	if selected != "" and selected not in session.quick.slots:
		selected = ""
		tool = -1
	$Ground.reveal_player($Farmer.position)
	var camera: Camera2D = $Farmer/Camera
	camera.enabled = session.continuous and not _overview and not $Interior.visible and not $Screen/StartMenu.visible
	if camera.enabled:
		camera.force_update_scroll()
	else:
		get_viewport().canvas_transform = Transform2D.IDENTITY
	_rain.visible = session.raining and not session.finished and not $Interior.visible
	if session.finished and save_message == "":
		panel = "Sáng ngày 3"
		notice = ""
	$Farmer.pose(facing, _remaining > 0, tool)
	$Screen/Overlay.refresh()
