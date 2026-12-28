extends Panel
## Giữ mẫu thử ở đây cho tới khi chủ vườn xác nhận.
signal requested(repair: bool, color: String, icon: String)

const Session := preload("res://farm_session.gd")
var _fund: Session.StallFund
var _icons: Array[String] = []
var _index := 0
var _color := ""
var _accept := false

func bind(farm: Node) -> void:
	$Back.pressed.connect(farm.command.bind(&"back"))
	$Apply.pressed.connect(farm.command.bind(&"confirm"))
	$Confirm/Cancel.pressed.connect(farm.command.bind(&"back"))
	$Confirm/Accept.pressed.connect(_approve.bind(farm))
	$Leaf.pressed.connect(_pick.bind("leaf"))
	$Water.pressed.connect(_pick.bind("water"))
	$Prev.pressed.connect(_step.bind(-1))
	$Next.pressed.connect(_step.bind(1))
	$Clear.pressed.connect(_clear)

func open(s: Session) -> void:
	_fund = s.fund
	_icons.assign([""])
	if _fund.repaired():
		_icons.append_array(s.harvested)
		for fish in Session.FishBook.SPECIES:
			if s.fish_book.first.has(fish):
				_icons.append(String(fish))
	_index = _icons.find(_fund.icon)
	$Confirm.hide()
	_pick(_fund.color if _fund.repaired() else "leaf")
	show()

func _pick(color: String) -> void:
	if not $Confirm.visible:
		_color = color
		_refresh()

func _step(delta: int) -> void:
	if not $Confirm.visible and _fund.repaired():
		_index = posmod(_index + delta, _icons.size())
		_refresh()

func _clear() -> void:
	_index = 0
	_refresh()

func _approve(farm: Node) -> void:
	if $Confirm.visible:
		_accept = true
		farm.command(&"confirm")

func handle(event: InputEvent) -> bool:
	var back := event.is_action_pressed("back")
	var confirm := event.is_action_pressed("confirm")
	var left := event.is_action_pressed("walk_left")
	var right := event.is_action_pressed("walk_right")
	if $Confirm.visible:
		if back or (confirm and not _accept):
			$Confirm.hide()
		elif confirm:
			requested.emit(true, _color, "")
		elif left or right:
			_accept = right
			_refresh()
	elif back:
		hide()
		return _fund.repaired()
	elif left or right:
		_pick("leaf" if left else "water")
	elif event.is_action_pressed("walk_up") or event.is_action_pressed("walk_down"):
		_step(-1 if event.is_action_pressed("walk_up") else 1)
	elif confirm and not $Apply.disabled:
		if _fund.repaired():
			requested.emit(false, _color, _icons[_index])
		else:
			_accept = false
			$Confirm.show()
			_refresh()
	return false

func _refresh() -> void:
	var done := _fund.repaired()
	var icon := _icons[_index]
	$Sample/Trim.present(_color, icon)
	$Title.text = "Bến Cũ   ·   Trưng bày" if done else "Bến Cũ   ·   Sửa quầy"
	$Caption.text = "Xem trước   ·   " + ("Xanh lá" if _color == "leaf" else "Xanh nước")
	$Leaf.text = "✓ Xanh lá" if _color == "leaf" else "Xanh lá"
	$Water.text = "✓ Xanh nước" if _color == "water" else "Xanh nước"
	$Item.text = Session.Catalog.NAMES[icon] if icon != "" else "Để trống"
	$Prev.disabled = _icons.size() <= 1
	$Next.disabled = $Prev.disabled
	$Clear.disabled = icon == ""
	$Tip.text = "Thu rau hoặc câu cá để mở hình." if done else "Sửa xong sẽ mở một chỗ\ntrưng bày trên quầy."
	if _icons.size() > 1:
		$Tip.text = "Chỉ dùng hình, bạn vẫn có thể\nbán hết hàng trong túi."
	$Apply.text = "Lưu thay đổi   Enter" if done else "Sửa quầy   Enter"
	$Apply.disabled = done and _color == _fund.color and icon == _fund.icon
	if done:
		$Info.text = "Đổi màu hoặc chọn hình từ những cây đã thu và cá đã bắt."
	else:
		var goods := "6 cà rốt và 2 bắp cải" if _fund.accepts(&"carrot") else "4 cá rô và 2 cá diếc"
		$Info.text = "Dùng %s đã góp. Không tốn thêm xu." % goods
		$Confirm/Ask.text = "Dùng %s để sửa quầy? Không thể rút lại." % goods
		$Confirm/Cancel.set_pressed_no_signal(not _accept)
		$Confirm/Accept.set_pressed_no_signal(_accept)
