extends SceneTree
## P0-14. Đo thời gian thực trên GPU. Không đặt ngưỡng FPS phụ thuộc máy trong test luật.
const FARM := preload("res://farm.tscn")
const UTC := 1800000000
const SAMPLE_US := 3_000_000
var scene: Node
var failed := 0
var focus_events := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, reason: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", reason)

func _press(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event, true)

func _run() -> void:
	var temp := DirAccess.create_temp("chill-profile")
	if temp == null or DisplayServer.get_name() == "headless":
		printerr("Cần cửa sổ đồ họa và thư mục tạm.")
		quit(2)
		return
	scene = FARM.instantiate()
	scene.session.continuous = false
	scene.save_dir = temp.get_current_dir()
	scene.utc_now = func() -> int: return UTC
	scene.session.random_int = func(_low: int, high: int) -> int: return high
	root.add_child(scene)
	process_frame.connect(_simulate_focus)
	print("WINDOW ", root.size)
	await _sample("calm")
	_check(scene.session.day == 1 and scene.session.active_seconds > 2.0, "Ngày êm đang chạy")
	scene._physics_process(720.0)
	await _sample("rain")
	_check(scene.session.day == 2 and scene.session.active_seconds > 2.0, "Ngày mưa đang chạy")
	scene.session.choose_gate(&"hold")
	scene.cell = Vector2i(19,13)
	scene.facing = Vector2i.LEFT
	scene.get_node("Farmer").position = scene.cell * 16
	scene.get_node("Ground").refresh()
	_press(KEY_3)
	_press(KEY_SPACE)
	await _sample("fishing")
	_check(scene.session.line != null and scene.session.line.elapsed > 2.0, "Phao đang chạy")
	_press(KEY_ESCAPE)
	_press(KEY_TAB)
	var pause_time: float = scene.session.active_seconds
	await _sample("bag")
	_check(scene.panel == "Túi đồ" and scene.session.active_seconds == pause_time, "Mở túi dừng lịch")
	_press(KEY_TAB)
	await _sample("spaced", 20, 12)
	await _sample("save", 120)
	_check(scene.save_message == "" and scene.session.gate == &"hold", "Lưu vườn mưa thành công")
	# Đối chiếu cùng thao tác khi giờ hiển thị thay đổi và khi giữ nguyên giờ.
	var minute: int = scene.session.minute_of_day
	await _repeat(false, "bag_live")
	_check(scene.session.minute_of_day > minute, "Có cập nhật giờ giữa các lần mở túi")
	scene.set_physics_process(false)
	await _repeat(false, "bag_fixed")
	# Khi đã tắt vật lý, cần một nhịp nhận lại tiêu điểm trước khi tua ngày.
	scene._physics_process(0.0)
	scene._physics_process(720.0)
	_press(KEY_ENTER)
	await _repeat(true, "trials_fixed")
	_press(KEY_ESCAPE)
	_check(scene.session.finished and not scene.in_trial and scene.session.coins == 40, "Kết quả chính giữ nguyên")
	process_frame.disconnect(_simulate_focus)
	print("SIMULATED_FOCUS ", focus_events)
	scene.free()
	print("PROFILE failed=", failed)
	quit(1 if failed else 0)

func _simulate_focus() -> void:
	# Chỉ gửi thông báo cho cảnh thử khi cửa sổ mất tiêu điểm, không đổi cửa sổ của người chơi.
	if not scene._focused:
		focus_events += 1
		scene.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)

func _sample(label: String, saves: int = 0, spacing: int = 1) -> void:
	# Bỏ qua lúc chuyển cảnh. Đếm khoảng cách giữa hai lần vẽ xong, kể cả chờ VSync.
	var warm := Time.get_ticks_usec()
	while Time.get_ticks_usec() - warm < 500_000:
		await RenderingServer.frame_post_draw
	var frames: Array[int] = []
	var writes: Array[int] = []
	var first := Time.get_ticks_usec()
	var last := first
	while (frames.size() < saves if saves > 0 else last - first < SAMPLE_US):
		if saves > 0:
			for i in range(1, spacing):
				await RenderingServer.frame_post_draw
			last = Time.get_ticks_usec()
			var start := Time.get_ticks_usec()
			var ok: bool = scene._save()
			writes.append(Time.get_ticks_usec() - start)
			if not ok:
				_check(false, "Ghi bản lưu")
				return
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		frames.append(now - last)
		last = now
	_report(label, frames)
	if saves > 0:
		_report(label + "_write", writes)

func _report(label: String, samples: Array[int]) -> void:
	samples.sort()
	var total := 0
	var slow := 0
	for us in samples:
		total += us
		if us > 16667:
			slow += 1
	var n := samples.size()
	print("TIMING ", label, " n=", n, " total_us=", total, " median_us=", samples[ceili(n*0.5)-1],
		" p95_us=", samples[ceili(n*0.95)-1], " max_us=", samples[-1], " over_16667=", slow,
		" draws=", int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))

func _repeat(trials: bool, label: String) -> void:
	# Mỗi chu kỳ đều vẽ cả lúc mở và đóng. Bỏ 20 lượt làm nóng.
	for i in range(-20, 200):
		if trials:
			_press(KEY_W if i % 2 == 0 else KEY_S)
			_press(KEY_ENTER)
			if not scene.in_trial or not scene.session.playable or scene.trial_row != absi(i % 2):
				_check(false, "Lượt %d, mẫu %d, bảng %s, %s" % [i, scene.trial_row, scene.panel, scene.save_message])
				return
			await RenderingServer.frame_post_draw
			_press(KEY_ESCAPE)
			_press(KEY_E)
			if scene.save_message != "":
				_press(KEY_ENTER)
			_check(scene.trial_menu and not scene.in_trial, "Lưu mẫu và về menu")
		else:
			_press(KEY_TAB)
			_check(scene.panel == "Túi đồ", "Mở túi")
			await RenderingServer.frame_post_draw
			_press(KEY_TAB)
			_check(scene.panel == "", "Đóng túi")
			# Ở 120 Hz, đóng túi đúng một khung có thể bỏ qua mọi bước vật lý 60 Hz.
			await physics_frame
		await RenderingServer.frame_post_draw
		if failed > 0:
			return
		if (i + 1) % 50 == 0:
			print("MEM ", label, " loops=", i + 1, " minute=", scene.session.minute_of_day, " nodes=", get_node_count(),
				" objects=", int(Performance.get_monitor(Performance.OBJECT_COUNT)),
				" orphans=", int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
				" bytes=", int(Performance.get_monitor(Performance.MEMORY_STATIC)))
