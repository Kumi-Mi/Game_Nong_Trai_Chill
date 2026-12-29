extends SceneTree
## Nghiệm thu P1a trên vườn riêng. Thêm -- --profile khi chạy có cửa sổ để đo khung.
const FARM := preload("res://farm.tscn")
const Session := preload("res://farm_session.gd")
const LOW := Vector2i(16,13)
const HIGH := Vector2i(16,8)
const SEED := 1212
var temp: DirAccess
var farm: Node
var s: Session
var now := 1900000000
var failed := 0
var expected_delta := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, reason: String) -> void:
	if not ok:
		failed += 1
		if failed <= 10:
			printerr("FAIL ",reason)

func _key(code: Key) -> void:
	for down in [true,false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event,true)

func _open(fresh := false) -> void:
	if farm:
		farm.free()
	if fresh:
		temp = DirAccess.create_temp("chill-month")
	farm = FARM.instantiate()
	farm.save_dir = temp.get_current_dir()
	farm.utc_now = func() -> int: return now
	root.add_child(farm)
	farm.set_physics_process(false)
	_key(KEY_ENTER)
	s = farm.session
	if fresh:
		s.garden.calendar.configure(SEED)

func _run() -> void:
	var drain := _month(&"drain")
	var hold := _month(&"hold")
	print("GATES drain=",drain," hold=",hold," delta=",hold-drain)
	check(hold-drain == expected_delta,"Chênh lệch hai cống theo cùng giá bán")
	await _dense()
	farm.free()
	print("MONTH failed=",failed)
	quit(int(failed != 0))

func _month(gate: StringName) -> int:
	_open(true)
	check(s.harvest(HIGH) == 3 and s.sell(&"carrot",3) and s.coins == 58,"Bán cà rốt đầu vườn")
	farm._physics_process(720.0)
	var hold := gate == &"hold"
	check(s.day == 2 and s.choose_gate(gate),"Chọn cống ngày 2")
	var spot := Vector2i(19,13) if hold else Vector2i(10,18)
	for ticket in [0,6]:
		s.random_int = func(lo: int, _hi: int) -> int: return 2 if lo == 2 else ticket
		check(s.cast_line(spot,Vector2i.DOWN),"Thả câu")
		s.line.advance(s.line.target_time)
		s.line.hook()
		var fish := s.finish_cast()
		check(fish == (&"perch" if ticket == 0 else &"carp") and s.sell(fish,1),"Bán rô và chép")
	check(s.fish_book.toggle(&"carp") and farm._save(),"Ghi ghim và cống")
	_open()
	check(s.gate == gate and not s.choose_gate(&"drain") and s.coins == (84 if hold else 74),"Mở lại đúng cống và xu")
	check(s.bonus_fish == (2 if hold else 0) and s.fish_book.pinned == &"carp","Giữ số thưởng và ghim")
	farm._physics_process(720.0)
	var heads := s.harvest(LOW) + s.harvest(LOW + Vector2i.RIGHT)
	var price := s.sell_price(&"cabbage")
	check(heads == (2 if hold else 4) and s.sell(&"cabbage",heads),"Bán bắp ngày 3")
	check(s.buy(&"pumpkin_seed",1) and s.sow(LOW,&"pumpkin_seed"),"Dùng cùng một hạt bí")
	check(s.garden.plots[LOW].silt == hold and not s.silt,"Phù sa đúng một vụ")
	for day in range(3,6):
		if s.raining:
			s.choose_gate(&"drain")
		s.water(LOW)
		farm._physics_process(720.0)
	var squash := s.harvest(LOW)
	check(squash == (3 if hold else 2) and s.sell(&"pumpkin",squash),"Bán bí ngày 6")
	var balance := s.coins
	expected_delta = 10 - 2 * price + s.sell_price(&"pumpkin")
	print(gate," cabbage=",heads," x ",price," pumpkin=",squash," x ",s.sell_price(&"pumpkin")," wallet=",balance)
	# Kiểm tra theo giá đúng ngày, không dùng giá tháng sau.
	check(balance == 74 + int(hold)*10 + heads*price - 24 + squash*s.sell_price(&"pumpkin"),"Sổ thu chi")
	for day in range(6,29):
		check(s.day == day and s.playable and farm.save_message == "","Chơi ngày %d" % day)
		if day == 28:
			check(s.buy(&"corn_seed",1) and s.sow(HIGH,&"corn_seed") and s.water(HIGH),"Gieo ngô cuối tháng")
		var forecast := s.weather_on(day+1)
		farm._physics_process(720.0)
		if day % 7 == 0:
			_open()
			check(s.weather == forecast and s.day == day+1 and s.garden.keeps_access(farm.cell),"Qua mùa và tiếp tục ngày %d" % (day+1))
	check(s.month == 2 and s.day_of_month == 1 and s.season == "Xuân","Ngày 29")
	now += 14400
	_open()
	check(s.day == 29 and s.offline_seconds_used == 14400 and s.garden.plots[HIGH].locked_yield == 2,"Nghỉ đủ 4 giờ qua mùa")
	_open()
	check(s.harvest(HIGH) == 2 and s.harvest(HIGH) == 0 and s.coins == balance-16,"Không nhân đôi vụ qua tháng")
	check(s.fish_book.pinned == &"carp" and farm._save(),"Lưu sau khi thu")
	_recover()
	return balance

func _recover() -> void:
	var path := temp.get_current_dir().path_join("farm.json")
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string("{")
	file.close()
	_open()
	check(farm.save_message != "" and FileAccess.get_file_as_string(path) == "{","Chờ người chơi xác nhận")
	farm.command(&"confirm")
	check(farm.save_message == "" and s.day == 29 and s.fish_book.pinned == &"carp","Phục hồi bản trước khi thu")
	check(s.harvest(HIGH) == 2 and s.items[&"corn"] == 2,"Không cộng dồn dữ liệu hỏng")

func _dense() -> void:
	_open(true)
	for y in 22:
		for x in 40:
			s.reshape(Vector2i(x,y),false,now)
	var total := s.garden.plots.size()
	s.items[&"tomato_seed"] = total - 3
	for p in s.garden.plots:
		if s.garden.plots[p].crop == &"":
			check(s.till(p) and s.sow(p,&"tomato_seed",now) and s.water(p),"Phủ cà chua %s" % p)
	check(total > 24 and not s.items.has(&"tomato_seed") and farm._save(),"Ghi vườn phủ kín")
	var bytes := FileAccess.get_file_as_bytes(temp.get_current_dir().path_join("farm.json")).size()
	check(bytes > 0 and bytes < 1048576,"Giới hạn tệp")
	var start := Time.get_ticks_usec()
	_open()
	print("DENSE plots=",total," bytes=",bytes," open_ms=",(Time.get_ticks_usec()-start)/1000.0)
	check(s.garden.plots.size() == total and s.garden.keeps_access(farm.cell),"Mở vườn đầy đủ lối")
	for x in range(9,22):
		_key(KEY_D)
		farm._physics_process(0.25)
		check(farm.cell == Vector2i(x,8) and farm.get_node("Farmer").position == Vector2(x*16,128),"Đi xuyên luống %d" % x)
	await _sample("growing")
	if "--profile" in OS.get_cmdline_user_args():
		for n in 6:
			_open()
			for i in 10:
				_key(KEY_TAB)
				_key(KEY_TAB)
			await process_frame
			print("RELOAD ",n," nodes=",Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
				" objects=",Performance.get_monitor(Performance.OBJECT_COUNT)," bytes=",Performance.get_monitor(Performance.MEMORY_STATIC))
		var writes: Array[float] = []
		for i in 20:
			var tick := Time.get_ticks_usec()
			check(farm._save(),"Ghi khi đầy")
			writes.append((Time.get_ticks_usec()-tick)/1000.0)
		writes.sort()
		print("SAVE ms p50=",writes[9]," p95=",writes[18]," max=",writes.back())
	now += 120
	_open()
	var ripe := 0
	for plot in s.garden.plots.values():
		if plot.crop == &"tomato" and plot.locked_yield == 2:
			ripe += 1
	check(ripe == total-3 and s.day == 1,"Đồng loạt chín ngoại tuyến")
	farm._physics_process(720.0)
	check(s.raining and s.choose_gate(&"hold") and farm._save(),"Vườn đầy khi mưa")
	_open()
	check(s.gate == &"hold" and s.garden.keeps_access(farm.cell),"Đi lại khi ngập")
	await _sample("rain")
	farm.command(&"bag")
	check(farm.panel == "Túi đồ","Mở túi khi mưa")
	await _sample("bag")
	farm.command(&"bag")
	farm.cell = Vector2i(10,18)
	farm.facing = Vector2i.DOWN
	farm.get_node("Farmer").position = farm.cell * 16
	farm.session.quick.slots = farm.session.Quick.TOOLS.duplicate()
	farm.select_tool(3)
	_key(KEY_SPACE)
	check(s.line != null,"Thả câu khi vườn đầy")
	await _sample("cast")
	s.line = null
	_backup()

func _backup() -> void:
	var current := temp.get_current_dir().path_join("farm.json")
	var prior := temp.get_current_dir().path_join("previous.json")
	var before := FileAccess.get_file_as_string(current)
	var previous := FileAccess.get_file_as_string(prior)
	check(DirAccess.make_dir_recursive_absolute(prior + ".tmp") == OK,"Chặn tệp dự phòng")
	check(not farm._save(),"Dừng khi không ghi được dự phòng")
	check(FileAccess.get_file_as_string(current) == before and FileAccess.get_file_as_string(prior) == previous,"Ghi lỗi giữ nguyên cả hai tệp")
	check(DirAccess.remove_absolute(prior + ".tmp") == OK,"Gỡ chặn dự phòng")
	farm.command(&"confirm")
	check(farm.save_message == "" and FileAccess.get_file_as_string(prior) == before,"Ghi lại đúng nội dung đã kiểm tra")
	_open()
	check(s.day == 2 and s.gate == &"hold","Vẫn mở được sau khi thử lại")

func _sample(label: String) -> void:
	if not "--profile" in OS.get_cmdline_user_args():
		return
	farm.set_physics_process(true)
	for i in 30:
		await process_frame
	var frames: Array[float] = []
	var last := Time.get_ticks_usec()
	for i in 180:
		await process_frame
		var current := Time.get_ticks_usec()
		frames.append((current-last)/1000.0)
		last = current
	farm.set_physics_process(false)
	frames.sort()
	print("FRAME ",label," ms p50=",frames[89]," p95=",frames[170]," max=",frames.back())
