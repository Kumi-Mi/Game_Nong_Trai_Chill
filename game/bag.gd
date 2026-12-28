extends Panel
## Chỉ đọc túi của phiên. Không dùng hay mua vật phẩm khi đổi ô xem.
const FarmSession := preload("res://farm_session.gd")
const Garden := preload("res://garden.gd")
const COLUMNS := 4
var _item := 4
var _items: Array
var _session: FarmSession

func bind(items: Array) -> void:
	_items = items
	for i in items.size():
		get_node("Row%d/Pick" % i).pressed.connect(_inspect.bind(i))

func move_cursor(dir: Vector2i) -> void:
	var col := posmod(_item + dir.x, COLUMNS)
	var row := _item - _item % COLUMNS + dir.y * COLUMNS
	_inspect(posmod(row + col, _items.size()))

func _inspect(index: int) -> void:
	_item = index
	refresh(_session)

func refresh(s: FarmSession) -> void:
	_session = s
	get_node("Right").text = "%d xu" % s.coins
	for i: int in _items.size():
		var row := get_node("Row%d" % i)
		var stock: int = s.items.get(_items[i], 0)
		var count: Label = row.get_node("Count")
		count.text = "× %d" % stock if stock < 10000 else "9999+"
		count.add_theme_color_override("font_color", Color("203d34") if stock else Color("806f59"))
		row.get_node("Icon").modulate.a = 1.0 if stock else 0.48
		row.get_node("Pick").set_pressed_no_signal(i == _item)
		get_node("Detail/Art%d" % i).visible = i == _item
	var key: StringName = _items[_item]
	var detail := get_node("Detail")
	detail.get_node("Title").text = get_node("Row%d/Pick" % _item).tooltip_text
	detail.get_node("Amount").text = "Trong túi   × %d" % s.items.get(key, 0)
	var about := "Mang đến sạp Dì Mận để bán."
	var trade := "Chưa giao dịch ở sạp"
	if FarmSession.SELL.has(key):
		trade = "Bán tại sạp   ·   %d xu" % FarmSession.SELL[key]
		if key in Garden.STAGES:
			about = "Rau đã thu hoạch. " + ("Bắp cải chịu được rét." if key == &"cabbage" else "Cà rốt cần phủ rơm khi rét.")
	elif FarmSession.BUY.has(key):
		trade = "Mua tại sạp   ·   %d xu" % FarmSession.BUY[key]
		about = "Xới đất bằng cuốc rồi chọn hạt trên luống. Cây lớn sau %d bước." % Garden.STAGES[FarmSession.SEEDS[key]]
	elif key == &"forest_seed":
		about = "Chọn tay không rồi bấm vào ô cỏ trống bên cạnh để trồng cây rừng."
	elif key == &"wood":
		about = "Nhận khi hạ cây rừng trưởng thành. Hiện có thể cất gỗ trong túi."
	detail.get_node("About").text = about
	detail.get_node("Trade").text = trade
