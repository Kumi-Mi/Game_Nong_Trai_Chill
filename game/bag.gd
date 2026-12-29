extends Panel
## Chỉ đọc túi của phiên. Không dùng hay mua vật phẩm khi đổi ô xem.
const FarmSession := preload("res://farm_session.gd")
const Garden := preload("res://garden.gd")
# Chỉ số ô trong BAG_ITEMS, tương ứng Row và Art trong hud.tscn.
const GROUPS := [[0,1,8,9,12,17,18,19,20], [4,5,10,11,13,7,21,22,23], [2,3,14,15,24,25], [6,16], []]
const P0_GROUPS := [[0,1], [4,5], [2,3]]
var _group := 1
var _cursor := [0,0,0,0,0]
var _items: Array
var _session: FarmSession

func bind(items: Array) -> void:
	_items = items
	$Page.pressed.connect(_turn_page)
	for i in GROUPS.size():
		get_node("Group%d" % i).pressed.connect(_show_group.bind(i))
	for i in items.size():
		get_node("Row%d/Pick" % i).pressed.connect(_inspect.bind(i))

func _groups() -> Array:
	return GROUPS if _session.continuous else P0_GROUPS

func _show_group(index: int) -> void:
	_group = index
	refresh(_session)

func change_group(step: int) -> void:
	_show_group(posmod(_group + step, _groups().size()))

func _page_size() -> int:
	return 4 if _group == 2 else 6

func _turn_page() -> void:
	var limit := _page_size()
	_cursor[_group] = 0 if _cursor[_group] >= limit else limit
	refresh(_session)

func move_cursor(dir: Vector2i) -> void:
	var rows: Array = _groups()[_group]
	if rows.is_empty():
		return
	_inspect(rows[posmod(_cursor[_group] + dir.x + dir.y, rows.size())])

func _inspect(index: int) -> void:
	_cursor[_group] = _groups()[_group].find(index)
	refresh(_session)

func refresh(s: FarmSession) -> void:
	_session = s
	var groups := _groups()
	_group = mini(_group, groups.size()-1)
	$ItemsLabel.text = "Phân hữu cơ × %d" % s.trader.compost if s.continuous and _group == 3 else "Vật phẩm"
	var rows: Array = groups[_group]
	_cursor[_group] = mini(_cursor[_group], rows.size()-1)
	var limit := _page_size()
	$Page.visible = rows.size() > limit
	var next: bool = _cursor[_group] >= limit
	$Page.text = "‹ Trang 2/2" if next else "Trang 1/2 ›"
	$Book.visible = s.continuous and _group == 2
	var item: int = -1 if rows.is_empty() else rows[_cursor[_group]]
	$Palette.visible = _group == 4
	$Palette/Slot0.hide()
	$ToolsLabel.text = "Thanh nhanh" if s.continuous else "Chọn công cụ"
	for i in GROUPS.size():
		var tab: Button = get_node("Group%d" % i)
		tab.visible = i < groups.size()
		tab.set_pressed_no_signal(i == _group)
	get_node("Right").text = "%d xu" % s.coins
	for i: int in _items.size():
		var row := get_node("Row%d" % i)
		row.visible = i in rows and (rows.find(i) >= limit) == next
		var stock: int = s.items.get(_items[i], 0)
		var count: Label = row.get_node("Count")
		count.text = "× %d" % stock if stock < 10000 else "9999+"
		count.add_theme_color_override("font_color", Color("203d34") if stock else Color("806f59"))
		row.get_node("Icon").modulate.a = 1.0 if stock else 0.48
		row.get_node("Pick").set_pressed_no_signal(i == item)
		get_node("Detail/Art%d" % i).visible = i == item
	if item == -1:
		$ItemsLabel.text = "Chọn công cụ"
		$Detail/Title.text = "Thanh nhanh"
		$Detail/Amount.text = "6 ô tùy chọn"
		$Detail/About.text = "Kéo món xuống một ô hoặc nhấp đúp để gán vào ô trống."
		$Detail/Trade.text = "Chuột phải vào ô để bỏ gán"
		return
	var key: StringName = _items[item]
	var detail := get_node("Detail")
	detail.get_node("Title").text = get_node("Row%d/Pick" % item).tooltip_text
	detail.get_node("Amount").text = "Trong túi   × %d" % s.items.get(key, 0)
	var about := "Mang đến sạp Dì Mận để bán."
	var trade := "Chưa giao dịch ở sạp"
	if FarmSession.SELL.has(key):
		trade = "Bán tại sạp   ·   %d xu" % s.sell_price(key)
		if key == &"tomato":
			about = "Cà chua bán cùng giá quanh năm. Gieo vào mùa Hạ được thêm 1 quả."
		elif key in Garden.STAGES:
			about = "Vụ chính mùa %s. Giá rau có thể đổi khi sang ngày mới." % FarmSession.Catalog.SEASON[key]
	elif key == &"apple_tree":
		trade = "Mua tại sạp   ·   %d xu" % FarmSession.BUY[key]
		about = "Trồng trên cỏ bằng tay. Hạ và Thu cho 2 quả/ngày, tối đa 6. Bứng giữ tuổi."
	elif key == &"forest_seed":
		about = "Gán hạt vào thanh nhanh rồi chọn ô cỏ bên cạnh để trồng rừng."
		trade = "Mua tại sạp   ·   %d xu" % FarmSession.BUY[key]
	elif FarmSession.BUY.has(key):
		trade = "Mua tại sạp   ·   %d xu" % FarmSession.BUY[key]
		var crop: StringName = FarmSession.SEEDS[key]
		about = "Gieo mùa %s được thêm 1. Chín sau %d lần lớn." % [FarmSession.Catalog.SEASON[crop], Garden.STAGES[crop]]
		if crop == &"tomato":
			about = "Chín sau 2 phút thực kể cả khi nghỉ. Chăm một lần. Gieo mùa Hạ thêm 1 quả."
		elif crop == &"grape":
			about = "Thuận mùa Thu. Lứa đầu 3 lần lớn, lứa sau thêm 2. Chăm lại sau khi hái."
		elif crop == &"rice":
			about += " Chịu ngập khi giữ nước."
		elif crop == &"corn":
			about += " Ngô chịu hạn."
		elif crop == &"cabbage":
			about += " Bắp cải chịu rét."
	elif key == &"wood":
		about = "Chọn hàng rào để dựng hoặc tháo. Mỗi đoạn dùng 2 gỗ, tháo hoàn đủ."
	detail.get_node("About").text = about
	detail.get_node("Trade").text = trade
