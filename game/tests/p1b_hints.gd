extends SceneTree
## P1b-02 · Đọc trực tiếp nhãn trong cảnh, không đụng vườn người chơi.
const FARM := preload("res://farm.tscn")
const Garden := preload("res://garden.gd")
const Calendar := preload("res://calendar.gd")
var failed := 0
var farm: Node
var hud: Control

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ",why)

func _run() -> void:
	var temp := DirAccess.create_temp("chill-hints")
	farm = FARM.instantiate()
	farm.save_dir = temp.get_current_dir()
	root.add_child(farm)
	farm.set_physics_process(false)
	farm._start_game(true)
	hud = farm.get_node("Screen/Overlay/HUD")
	_calendar()
	_fishing()
	farm.free()
	print("HINTS failed=",failed)
	quit(int(failed != 0))

func _calendar() -> void:
	var day: Label = hud.get_node("Clock/Day")
	var s = farm.session
	for weather: String in [Calendar.RAIN,Calendar.DROUGHT]:
		for value in range(1,101):
			s.garden.calendar.configure(value)
			if s.weather_on(29) == weather:
				break
		s.day = 28
		farm._end_day()
		check(s.day == 29 and s.weather == weather,"Ngày đầu tháng có " + weather)
		check(day.text.contains("Ngày 1") and day.text.contains("Tháng 2"),"Tháng 2 khi " + weather)
		var tip := "cống" if s.raining else "Tưới bờ cao"
		check(hud.get_node("Notice").visible and hud.get_node("Notice/Text").text.contains(tip),"Giữ lời nhắc " + tip)
	for date in [1,28,29,56,2772,2800,28000]:
		s.day = date
		farm.notice = ""
		farm._refresh()
		check(day.text.contains(s.season) and day.text.ends_with(str(s.month)),"Nhận ra mùa và tháng ngày %d" % date)
		var width := day.get_theme_font("font").get_string_size(day.text,HORIZONTAL_ALIGNMENT_LEFT,-1,day.get_theme_font_size("font_size")).x
		check(width <= day.size.x and day.position.x + width < hud.get_node("Clock/Time").position.x,"Ngày không chạm giờ %d, rộng %d" % [date,width])

func _stand(cell: Vector2i, facing: Vector2i) -> String:
	farm.cell = cell
	farm.facing = facing
	farm.session.quick.slots = farm.session.Quick.TOOLS.duplicate()
	farm.select_tool(0)
	farm.select_tool(3)
	return hud.get_node("Hints/Action").text + " " + hud.get_node("Hints/Detail").text

func _cast(zone: String, label: String, point := Vector2.ZERO) -> void:
	var s = farm.session
	if point == Vector2.ZERO:
		farm.command(&"use_tool")
	else:
		farm._mouse_cast(point)
	check(s.line != null and s.line.zone == zone,"Đúng vùng " + zone)
	if s.line == null:
		return
	var info: Label = hud.get_node("Hints/Detail")
	var cancel := hud.get_node("Pause") as Button
	check(info.text.contains(label) and cancel.visible and cancel.text == "Hủy câu","Đang thả ở " + label)
	if s.line.guided:
		check(info.text.contains("hỗ trợ"),"Hỗ trợ lượt đầu")
	if s.line.field:
		check(info.text.contains("Còn 2 lượt"),"Thưởng ruộng")
	check(info.global_position.x + info.get_minimum_size().x < hud.get_node("Hints/Bar").global_position.x,"Không chạm thanh công cụ")
	s.line.advance(s.line.wait_seconds)
	farm._refresh()
	check(hud.get_node("Hints/Action").text.contains("Giật") and info.text.contains(label),"Cá cắn ở " + label)
	check(hud.get_node("FishPin").visible and not farm.get_node("Screen/Overlay").covers(s.line.water),"Ghim và phao đều rõ")
	farm.command(&"back")

func _fishing() -> void:
	# Lần thả đầu được lưu ngay. Tạo ngày 2 thật để không mang lịch chăm tháng trước.
	farm._start_game(true)
	farm._end_day()
	var s = farm.session
	s.fish_book.record(&"perch",1,360,Calendar.CLEAR,"pier")
	s.fish_book.record(&"crucian",1,370,Calendar.CLEAR,"pier")
	check(s.fish_book.toggle(&"crucian"),"Ghim diếc")
	var pier := Vector2i(10,18)
	var tip := _stand(pier,Vector2i.UP)
	check(tip.contains("Cầu tre") and not tip.contains("Space"),"Trên cầu quay lưng với điểm Space")
	tip = _stand(pier,Vector2i.DOWN)
	check(tip.contains("Cầu tre") and tip.contains("Thả câu") and not tip.contains("Space"),"Quay về điểm câu trên cầu")
	_cast("pier","Cầu tre")
	tip = _stand(Vector2i(31,10),Vector2i.RIGHT)
	check(tip.contains("Bờ hồ") and tip.contains("mặt nước") and not tip.contains("Space"),"Câu hồ bằng chuột")
	_cast("lake","Bờ hồ",Vector2(560,168))
	check(_stand(Vector2i(12,10),Vector2i.DOWN).contains("Ngoài tầm"),"Đứng xa nước")
	check(_stand(Garden.BANK,Vector2i.LEFT).contains("Giữ"),"Chưa chọn cống")
	check(s.choose_gate(&"hold"),"Giữ nước")
	tip = _stand(Garden.BANK,Vector2i.LEFT)
	check(tip.contains("Ruộng ngập") and tip.contains("ô ngập") and not tip.contains("Space"),"Bờ câu có luống trong tầm")
	_cast("field","Ruộng ngập")
	for p in s.garden.plots.keys():
		if s.field_in_range(p):
			s.garden.plots.erase(p)
	check(_stand(Garden.BANK,Vector2i.LEFT).contains("Ngoài tầm"),"Hết luống gần")
	farm.select_tool(0)
	check(not hud.get_node("Hints/Action").text.contains("Ngoài tầm"),"Đổi dụng cụ bỏ hướng dẫn cần")
