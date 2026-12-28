extends Panel
## Bảng Bến Cũ giữ lựa chọn tạm. Chỉ phiên chơi được chuyển hàng.
const Session := preload("res://farm_session.gd")
const Fund := Session.StallFund
signal transfer_requested(item: StringName, amount: int, withdraw: bool, return_all: bool)

var _session: Session
var _row := 0
var _quantity := 1
var _withdraw := false
var _swapping := false
var _accept := false
var _receipt := ""

func bind(farm: Node) -> void:
	$Design.bind(farm)
	$Preview.pressed.connect(farm.command.bind(&"interact"))
	for i in Fund.GOODS.size():
		get_node("Row%d" % i).pressed.connect(_select.bind(i))
	$Mode.pressed.connect(toggle_mode)
	$Minus.pressed.connect(farm.command.bind(&"walk_left"))
	$Plus.pressed.connect(farm.command.bind(&"walk_right"))
	$Submit.pressed.connect(farm.command.bind(&"confirm"))
	$Swap/Cancel.pressed.connect(farm.command.bind(&"back"))
	$Swap/Accept.pressed.connect(_accept_switch)

func open(s: Session) -> void:
	_session = s
	_swapping = false
	_withdraw = false
	if s.fund.repaired():
		$Design.open(s)
		return
	$Design.hide()
	_select(0 if s.fund.accepts(&"carrot") else 2)

func _select(index: int) -> void:
	if _swapping:
		return
	_row = index
	_quantity = 1
	_receipt = ""
	refresh()

func toggle_mode() -> void:
	if _swapping or $Design.visible or $Mode.disabled:
		return
	_withdraw = not _withdraw
	_select(_row)

func _limit() -> int:
	var item: StringName = Fund.GOODS[_row]
	if _withdraw:
		return _session.fund.held.get(item,0)
	return mini(_session.fund.missing(item),_session.items.get(item,0))

## Trả true khi quay về sạp.
func handle(event: InputEvent) -> bool:
	if $Design.visible:
		return $Design.handle(event)
	var back := event.is_action_pressed("back")
	var confirm := event.is_action_pressed("confirm")
	var up := event.is_action_pressed("walk_up")
	var down := event.is_action_pressed("walk_down")
	var left := event.is_action_pressed("walk_left")
	var right := event.is_action_pressed("walk_right")
	if _swapping:
		if back or (confirm and not _accept):
			_swapping = false
		elif confirm:
			_accept_switch()
		elif up or left or down or right:
			_accept = down or right
	elif back:
		return true
	elif event.is_action_pressed("interact") and _session.fund.complete():
		$Design.open(_session)
	elif up or down:
		_select(posmod(_row + (-1 if up else 1),Fund.GOODS.size()))
	elif (left or right) and _session.fund.accepts(Fund.GOODS[_row]):
		_quantity = clampi(_quantity + (1 if right else -1),1,maxi(1,_limit()))
		_receipt = ""
	elif confirm and _receipt == "":
		var item: StringName = Fund.GOODS[_row]
		if not _session.fund.accepts(item):
			_swapping = true
			_accept = false
		elif _quantity <= _limit():
			transfer_requested.emit(item,_quantity,_withdraw,false)
	return false

func _accept_switch() -> void:
	if _swapping:
		transfer_requested.emit(Fund.GOODS[_row],0,false,true)

func report(ok: bool, returned: bool) -> void:
	_swapping = false
	var item: StringName = Fund.GOODS[_row]
	if not ok:
		_receipt = "Không thể chuyển hàng. Kiểm tra số lượng và chỗ trong túi."
	elif returned:
		_withdraw = false
		_receipt = "Đã trả hết vào túi. Chọn món để góp theo hướng mới."
	else:
		_receipt = "Đã %s %d %s. Chọn món để tiếp tục." % ["rút" if _withdraw else "góp",_quantity,Session.Catalog.NAMES[item].to_lower()]
	_quantity = 1

func refresh() -> void:
	if $Design.visible:
		return
	var fund := _session.fund
	$Preview.visible = fund.complete() and not _swapping
	$Keys.text = "W/S   Món     A/D   Số lượng     R   Góp / Rút" if $Preview.visible else "W/S   Chọn món      A/D   Số lượng      R   Góp / Rút      B   Mua bán"
	$Keys.size.x = 286 if $Preview.visible else 464
	var item: StringName = Fund.GOODS[_row]
	var other := not fund.accepts(item)
	$Progress.text = "Góp sửa quầy   ·   Rau hoặc cá"
	if not fund.held.is_empty():
		$Progress.text = "%s   ·   %s" % [Fund.group(fund.held.keys()[0]),"Đã đủ nguyên liệu" if fund.complete() else "Đang góp"]
	for i in Fund.GOODS.size():
		var key: StringName = Fund.GOODS[i]
		var row: Button = get_node("Row%d" % i)
		row.set_pressed_no_signal(i == _row)
		var stock: int = _session.items.get(key,0)
		row.get_node("Stock").text = str(stock) if stock < 1000000 else "999k+"
		row.get_node("Held").text = "%d / %d" % [fund.held.get(key,0),Fund.NEED[key]]
		row.get_node("Missing").text = str(fund.missing(key))
		row.get_node("Price").text = "%d xu" % _session.sell_price(key)
	$Swap.visible = _swapping
	if _swapping:
		$Swap/Ask.text = "Trả hết đồ đã góp vào túi để chuyển sang %s?" % Fund.group(item).to_lower()
		$Swap/Cancel.text = "Hủy   Esc" if _accept else "Hủy   Enter"
		$Swap/Accept.text = "Rút hết và đổi   Enter" if _accept else "Rút hết và đổi   →"
	var limit := _limit()
	$Mode.text = "R   Sang góp" if _withdraw else "R   Sang rút"
	$Mode.disabled = other
	$Minus.disabled = other or _quantity <= 1
	$Plus.disabled = other or _quantity >= limit
	$Quantity.text = "–" if other or limit == 0 else str(_quantity)
	$Submit.disabled = _receipt != "" or (not other and limit == 0)
	$Submit.text = "%s %d %s   Enter" % ["Rút" if _withdraw else "Góp",_quantity,Session.Catalog.NAMES[item].to_lower()]
	$Hint.text = "Nếu bán %d món hôm nay, bạn nhận %d xu. Góp không nhận xu." % [_quantity,_session.sell_price(item)*_quantity]
	if other:
		$Submit.text = "Đổi sang %s   Enter" % Fund.group(item).to_lower()
		$Hint.text = "Đổi hướng sẽ trả toàn bộ đồ đã góp. Không tự góp món mới."
	elif _receipt != "":
		$Submit.text = "Chọn món tiếp theo"
		$Hint.text = _receipt
	elif limit == 0:
		$Submit.text = "Chưa góp món này" if _withdraw else ("Đã đủ món này" if fund.missing(item) == 0 else "Hết hàng trong túi")
		$Hint.text = "Có thể rút lại trước khi sửa quầy. Chọn hướng khác để trả hết."
	elif _withdraw:
		$Hint.text = "Nhận lại đúng vật phẩm đã góp. Không thay đổi số xu."
