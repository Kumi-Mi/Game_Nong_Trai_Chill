extends Panel
## Ba cách xem dùng cùng danh mục và cùng báo giá.
const Recipes := preload("res://recipes.gd")
const Session := preload("res://farm_session.gd")
const STOVE := "Bếp nhà"
const CHEF := "Quán cô Sen"
const BAG := "Món ăn"
signal eating(id: int, replace: bool)
signal finished(recipe: int, heat: float)
signal selling(id: int, amount: int)

var mode := ""
var selected := 0
var amount := 1
var replacing := false
var running := false
var assisted := false
var heat := 0.0
var session: Session
var controller: Node

func bind(farm: Node) -> void:
	controller = farm
	for i in Recipes.COUNT:
		get_node("Row%d" % i).pressed.connect(_choose.bind(i))
	$Minus.pressed.connect(_change.bind(-1))
	$Plus.pressed.connect(_change.bind(1))
	$Assist.pressed.connect(_assist)
	$Step.pressed.connect(_step)
	$Action.pressed.connect(act)
	$Cancel.pressed.connect(cancel_replace)
	$Replace.pressed.connect(_eat.bind(true))

func open(page: String, active: Session) -> void:
	mode = page
	replacing = false
	session = active
	running = false
	assisted = false
	heat = 0.0
	if page != STOVE:
		for id in Recipes.COUNT:
			if session.meals.has(str(id)):
				_choose(id)
				return
	_choose(0)

func _choose(i: int) -> void:
	if running:
		return
	selected = i
	amount = 1
	refresh()

func _change(step: int) -> void:
	amount = clampi(amount + step, 1, maxi(1, session.meals.get(str(selected), 0)))
	refresh()

func _assist() -> void:
	assisted = not assisted
	refresh()

func _step() -> void:
	if running and assisted:
		_advance_to(snappedf(heat + 0.1, 0.1))

func cancel_replace() -> void:
	replacing = false
	refresh()

func _eat(replace: bool) -> void:
	if mode != BAG or replacing != replace or selected >= Recipes.COUNT:
		return
	if not replace and session.effect_seconds(selected) > 0:
		replacing = true
		refresh()
		return
	eating.emit(selected, replace)

func act() -> void:
	if controller.panel != mode or not controller._focused or controller._suspended or controller.save_message != "":
		return
	if replacing:
		cancel_replace()
	elif mode == BAG:
		_eat(false)
	elif mode == CHEF:
		selling.emit(selected, amount)
	elif mode == STOVE and running:
		running = false
		finished.emit(selected, heat)
	elif mode == STOVE and session.can_cook(selected):
		running = true
		refresh()

func advance(delta: float) -> void:
	if running and not assisted:
		_advance_to(heat + delta / Recipes.SECONDS)

func _advance_to(value: float) -> void:
	heat = minf(1.0, value)
	$Meter/Needle.position.x = roundf(heat * ($Meter.size.x - 3))
	if heat >= 1.0:
		act()

func refresh() -> void:
	var stove := mode == STOVE
	var sale := mode == CHEF
	$Title.text = mode
	$Wallet.text = "%d xu" % session.coins
	$Close.visible = not running and not replacing
	$Close.text = "Về túi" if mode == BAG else "Đóng"
	$Heading.text = "CÔNG THỨC" if stove else "MÓN ĐÃ NẤU     ·     TRONG TÚI"
	for i in Recipes.COUNT:
		var row: Button = get_node("Row%d" % i)
		row.visible = not stove or i < Recipes.PAIRS.size()
		if not row.visible:
			continue
		row.disabled = running or replacing
		var title: String = Recipes.NAMES[i if stove else Recipes.recipe(i)]
		if not stove:
			title += "  ·  %s  ×%d" % [Recipes.GRADES[i%3], session.meals.get(str(i),0)]
		row.text = ("◆  " if selected == i else "") + title
		row.modulate = Color("ffcf83") if selected == i else Color.WHITE
	var recipe := selected if stove else Recipes.recipe(selected)
	$Dish.region_rect.position.x = 64 + recipe * 32
	$Name.text = Recipes.NAMES[recipe]
	$Assist.visible = stove and not running
	$Assist.text = "Hỗ trợ từng bước   ·   " + ("Bật" if assisted else "Tắt")
	$Step.visible = stove and running and assisted
	$Hint.visible = stove
	$Meter.visible = stove
	$Meter/Needle.visible = running
	$Legend.visible = stove
	$Minus.visible = sale
	$Plus.visible = sale
	$Quantity.visible = sale
	$Cancel.visible = replacing
	$Replace.visible = replacing
	$Action.visible = mode != BAG
	if stove:
		$Info.size.y = 46
		var raw := 0
		var lines := PackedStringArray()
		for key: StringName in Recipes.PAIRS[recipe]:
			raw += session.sell_price(key)
			lines.append("%s   %d / 1" % [Session.Catalog.NAMES[key],session.items.get(key,0)])
		$Info.text = "\n".join(lines)
		$Quote.text = "Bán thô %d xu   ·   Món %d–%d xu" % [raw,session.meal_price(recipe*3),session.meal_price(recipe*3+2)]
		$Hint.text = "Tắt bếp khi kim vào giữa" if running else ("Bấm tăng nhiệt rồi tắt bếp" if assisted else "Canh lửa 4 giây   ·   Tắt ở giữa")
		$Action.disabled = not session.can_cook(recipe)
		$Action.text = "Tắt bếp" if running else ("Thiếu nguyên liệu" if $Action.disabled else "Bắt đầu nấu")
		$Meter/Needle.position.x = roundf(heat * ($Meter.size.x - 3))
	else:
		var stock: int = session.meals.get(str(selected), 0)
		var price := session.meal_price(selected)
		$Info.size.y = 16 if sale else 40
		$Info.text = "%s   ·   %d xu/phần" % [Recipes.GRADES[selected%3],price]
		$Quantity.text = "%d phần" % amount
		$Minus.disabled = amount <= 1
		$Plus.disabled = amount >= stock
		$Action.disabled = stock < amount
		$Action.text = "Bán %d phần" % amount if stock else "Chưa có món"
		$Quote.text = "Nhận %d xu   ·   Ví mới %d xu" % [amount*price, session.coins+amount*price] if sale and stock else "Cô Sen mua cạnh sạp Dì Mận"
		if sale and not stock:
			$Quote.text = "Nấu tại bếp trong nhà"
		if mode == BAG:
			var duration := Recipes.duration(Recipes.EFFECT_SECONDS[selected%3])
			$Action.visible = stock > 0 and not replacing
			$Action.disabled = controller._remaining > 0 or session.line != null
			$Action.text = "Ăn một phần" if not $Action.disabled else "Đợi đứng yên"
			$Quote.text = ("Đi nhanh hơn 20%" if recipe == 0 else "Nới vùng xanh cá lớn, hiếm") + "  ·  " + duration
			if replacing:
				$Title.text = "Thay hiệu lực canh?" if recipe == 0 else "Thay hiệu lực cá kho?"
				$Quote.text = "Còn %s   →   Thay bằng %s" % [Recipes.duration(session.effect_seconds(selected)),duration]
