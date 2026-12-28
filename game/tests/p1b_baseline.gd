extends SceneTree
## Vườn đối chứng P1b-01. Chỉ xuất hồ sơ khi chỉ định một thư mục mới.
const FARM := preload("res://farm.tscn")
const Session := preload("res://farm_session.gd")
const Store := preload("res://save_store.gd")
const Data := preload("res://save_data.gd")
const Garden := preload("res://garden.gd")
const UTC := 1700000000
const SEED := 1212
const PROFILES := ["fresh","spent","angler","no_low"]
const LOW := Vector2i(16,13)
var failed := 0
var land: Garden.Land

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ",why)

func _run() -> void:
	var temp := DirAccess.create_temp("chill-control")
	var farm := FARM.instantiate()
	farm.save_dir = temp.get_current_dir()
	root.add_child(farm)
	land = farm.board.land
	farm.free()
	var samples := _build()
	check(samples == _build(),"Cùng lịch và thao tác phải cho cùng hồ sơ")
	for id: String in PROFILES:
		check(samples.has(id),"Thiếu mẫu " + id)
		if samples.has(id):
			_verify(id,samples[id])
	if failed == 0:
		_weekend(samples.spent)
		_pier_weekend(samples.angler)
	if failed == 0:
		_export(samples)
	print("BASELINE failed=",failed)
	quit(int(failed != 0))

func _verify(id: String, snapshot: Dictionary) -> void:
	var temp := DirAccess.create_temp("chill-" + id)
	var path := temp.get_current_dir()
	var store := Store.new(path,Data.P1A,land)
	if not store.commit(snapshot):
		check(false,"Không ghi được " + id)
		return
	var farm := FARM.instantiate()
	farm.save_dir = path
	farm.utc_now = func() -> int: return UTC
	root.add_child(farm)
	farm._start_game(false)
	var s: Session = farm.session
	check(farm.save_message == "" and s.minute_of_day == 360 and s.garden.calendar.weather_seed == SEED,"Mở " + id)
	check(s.garden.keeps_access(farm.cell) and s.garden.regrowing.is_empty(),"Lối đi và cỏ " + id)
	check(s.gate == &"" and s.line == null and not s.silt and s.offline_seconds_used == 0,"Trạng thái đầu " + id)
	var crops := 0
	for plot in s.garden.plots.values():
		crops += int(plot.crop != &"")
	check(crops == (3 if id == "fresh" else 0),"Cây trên luống " + id)
	check(s.garden.plots.size() == (12 if id == "no_low" else 24),"Số luống " + id)
	match id:
		"fresh":
			check(s.day == 1 and s.coins == 40 and s.items == {&"carrot_seed":2},"Quà ban đầu")
			check(s.garden.plots[Vector2i(16,8)].locked_yield == 3 and s.garden.lowland_count() == 12,"Vườn ban đầu")
		"spent":
			check(s.day == 3 and s.items.is_empty() and s.coins == 146 and not s.wide_can,"Hết quà sau hai đêm")
		"angler":
			check(s.day == 7 and s.weather == "Trời êm" and s.coins == 58 and s.wide_can,"Bình và lịch đối chứng")
			check(s.items == {&"perch":4,&"crucian":1,&"carrot_seed":1},"Thiếu một diếc, có hạt để gieo")
			check(s.fish_book.first.size() == 2 and s.fish_book.pinned == &"" and s.fish_book.toggle(&"crucian"),"Tự bắt hai loài, ghim được diếc")
			check(s.field_in_range(LOW) and s.garden.plots[LOW].can_sow(s.day,s.gate),"Luống thấp có thể gieo")
		"no_low":
			check(s.day == 5 and s.raining and s.garden.lowland_count() == 0 and s.coins == 146 and s.items.is_empty(),"Mưa khi hết bãi thấp")
			check(not s.choose_gate(&"hold") and not s.choose_gate(&"drain"),"Chưa mở lại bãi thì cống khóa")
			check(s.reshape(LOW,false,UTC) and s.choose_gate(&"hold") and s.nearest_field() == LOW,"Mở lại được bãi trước khi Giữ")
	check(FileAccess.get_file_as_string(path.path_join("farm.json")) == JSON.stringify(snapshot),"Không thay mẫu " + id)
	print(id," day=",s.day," weather=",s.weather," coins=",s.coins," items=",s.items)
	farm.free()

## Nghỉ cuối tuần trên một nhánh riêng. Không thay đổi mốc đối chứng.
func _weekend(snapshot: Dictionary) -> void:
	var s := Session.new(UTC,func(lo: int,_hi: int) -> int: return lo,true)
	s.garden.use_land(land)
	Data.apply(snapshot,s)
	var tree := Vector2i(15,8)
	for i in 4:
		s.chop(Vector2i(26,6))
	check(s.plant_tree(tree,tree+Vector2i.DOWN),"Trồng lại rừng")
	check(s.reshape(Vector2i(18,8),true,UTC),"Lấp ô trước khi nghỉ")
	var high := Vector2i(16,8)
	check(s.buy(&"pumpkin_seed",1) and s.sow(high,&"pumpkin_seed",UTC) and s.water(high),"Gieo bí")
	check(s.buy(&"tomato_seed",1) and s.sow(LOW,&"tomato_seed",UTC) and s.water(LOW),"Gieo cà chua")
	var temp := DirAccess.create_temp("chill-weekend")
	var path := temp.get_current_dir()
	check(Store.new(path,Data.P1A,land).commit(_snapshot(s)),"Ghi trước kỳ nghỉ")
	for i in 2:
		var farm := FARM.instantiate()
		farm.save_dir = path
		farm.utc_now = func() -> int: return UTC + 48*3600
		root.add_child(farm)
		farm._start_game(false)
		var after: Session = farm.session
		check(farm.save_message == "" and after.day == 3 and after.minute_of_day == 360,"Không nhảy lịch")
		check(after.offline_seconds_used == 28800 and after.garden.plots[high].progress == 2,"Bí chỉ lớn hai bước")
		check(after.garden.regrowing.is_empty() and after.garden.trees[tree].mature(),"Cỏ và rừng đủ tuổi")
		if i == 0:
			check(after.harvest(LOW) == 2 and after.sell(&"tomato",2) and farm._save(),"Thu và bán sau kỳ nghỉ")
		check(after.coins == 123 and after.items.get(&"tomato",0) == 0 and after.harvest(LOW) == 0,"Không nhân đôi khi mở lại")
		farm.free()

## P1b-06 · Nghỉ khi đã góp một phần và còn một lượt bèo. Qua tháng vẫn chỉ có một quầy.
func _pier_weekend(snapshot: Dictionary) -> void:
	var temp := DirAccess.create_temp("chill-pier-weekend")
	var path := temp.get_current_dir()
	var s := Session.new(UTC,func(lo: int,_hi: int) -> int: return lo,true)
	s.garden.use_land(land)
	Data.apply(snapshot,s)
	check(s.place_weed(LOW,&"crucian") and s.contribute(&"perch",4) and s.contribute(&"crucian",1),"Góp trước kỳ nghỉ")
	check(Store.new(path,Data.P1A,land).commit(_snapshot(s)),"Ghi giỏ và bèo")
	for i in 2:
		var farm := FARM.instantiate()
		farm.save_dir = path
		farm.utc_now = func() -> int: return UTC + 48*3600
		root.add_child(farm)
		farm._start_game(false)
		s = farm.session
		check(farm.save_message == "" and s.wide_can and s.coins == 58,"Mở lại giữ bình và tiền")
		if i == 0:
			check(s.day == 7 and s.weed.active() and s.weed.cell == LOW,"Nghỉ 48 giờ giữ lịch và bèo")
			check(s.fund.held == {&"perch":4,&"crucian":1} and s.items == {&"carrot_seed":1},"Giỏ tách khỏi túi")
			check(s.cast_line(Vector2i(10,18),Vector2i.DOWN),"Thả ở cầu sau kỳ nghỉ")
			if s.line:
				s.line.advance(s.line.target_time)
				s.line.hook()
				check(s.finish_cast() == &"crucian" and s.weed.used,"Nhận diếc đúng một lần")
			check(s.contribute(&"crucian",1) and s.repair_stall("leaf") and s.decorate_stall("water","crucian"),"Góp đủ, sửa và trưng cá")
			for day in range(7,29):
				check(s.end_day(day),"Qua ngày %d" % day)
			check(not s.advance_time(600) and farm._save(),"Mô phỏng 10 phút ở tháng hai")
		else:
			check(s.day == 29 and s.active_seconds == 600 and s.weed.fish == &"","Tháng hai đã hết bèo")
			check(s.fund.color == "water" and s.fund.icon == "crucian" and s.fund.held.is_empty(),"Giữ quầy và hình")
			check(not s.refund_all() and not s.repair_stall("leaf") and s.items == {&"carrot_seed":1},"Không hoàn hoặc dùng lại cá")
		farm.free()

func _build() -> Dictionary:
	var s := Session.new(UTC,func(lo: int,_hi: int) -> int: return lo,true)
	s.garden.calendar.configure(SEED)
	s.garden.use_land(land)
	var samples := {"fresh": _snapshot(s)}
	var p := Vector2i(16,8)
	check(s.harvest(p) == 3 and s.sell(&"carrot",3),"Bán cà rốt chín")
	check(s.till(p+Vector2i.RIGHT),"Xới thêm một ô")
	for cell: Vector2i in [p,p+Vector2i.RIGHT]:
		check(s.sow(cell,&"carrot_seed",UTC) and s.water(cell),"Dùng hạt tặng")
	check(s.end_day(1) and s.choose_gate(&"drain"),"Xả ngày 2")
	check(s.harvest(p) + s.harvest(p+Vector2i.RIGHT) == 6 and s.sell(&"carrot",6),"Bán vụ cà rốt")
	check(s.end_day(2) and s.harvest(LOW) + s.harvest(LOW+Vector2i.RIGHT) == 4 and s.sell(&"cabbage",4),"Bán hết bắp cải")
	samples.spent = _snapshot(s)
	for cell in s.garden.plots.keys():
		if s.garden.plots[cell].lowland:
			check(s.reshape(cell,true,UTC-120),"Lấp luống %s" % cell)
	s.garden.expire_grass(UTC)
	for date in [3,4]:
		check(s.end_day(date),"Chờ mưa ngày 5")
	samples.no_low = _snapshot(s)

	Data.apply(samples.spent,s)
	check(s.buy_can() and s.buy(&"carrot_seed",1),"Mua bình và hạt cạnh tranh với bèo")
	for ticket in [0,0,0,0,3]:
		s.random_int = func(lo: int,_hi: int) -> int: return 2 if lo == 2 else ticket
		if not s.cast_line(Vector2i(10,18),Vector2i.DOWN):
			check(false,"Câu ở cầu tre")
			break
		s.advance_time(2)
		s.line.advance(s.line.target_time)
		s.line.hook()
		check(s.finish_cast() == (&"perch" if ticket == 0 else &"crucian"),"Ghi lần bắt ở cầu")
	for date in range(3,7):
		check(s.end_day(date),"Đến ngày 7 trước lần thả đầu")
	samples.angler = _snapshot(s)
	return samples

func _snapshot(s: Session) -> Dictionary:
	return Data.capture(s,Garden.HOME+Vector2i.DOWN,Vector2i.UP,UTC,1)

func _export(samples: Dictionary) -> void:
	var args := OS.get_cmdline_user_args()
	if not args.has("--samples"):
		return
	if args.size() != 2 or args[0] != "--samples" or not args[1].is_absolute_path():
		check(false,"Cần --samples và đường dẫn tuyệt đối tới thư mục mới")
		return
	if DirAccess.dir_exists_absolute(args[1]) or DirAccess.make_dir_absolute(args[1]) != OK:
		check(false,"Không ghi đè thư mục đã có hoặc không thể tạo thư mục")
		return
	for id: String in PROFILES:
		var file := FileAccess.open(args[1].path_join(id + ".json"),FileAccess.WRITE)
		check(file != null and file.store_string(JSON.stringify(samples[id])),"Xuất " + id)
		if file:
			file.close()
