extends RefCounted
## Dữ liệu của một lượt chơi. Bên gọi cấp mốc UTC và nguồn số ngẫu nhiên.
const Garden := preload("res://garden.gd")
const FishBook := preload("res://fish_book.gd")
const Duckweed := preload("res://duckweed.gd")
const StallFund := preload("res://stall_fund.gd")
const FishingCast := preload("res://fishing_cast.gd")
const TOOLS := ["Cuốc", "Bình tưới", "Cần tre"]
const FOREST_ITEMS := [&"wood", &"forest_seed"]
const Quick := preload("res://quick_bar.gd")
var quick := Quick.new()
const FENCE_COST := 2
const WOOD_YIELD := 3
const Catalog := preload("res://catalog.gd")
const BUY := Catalog.BUY
const SEEDS := Catalog.SEEDS
const SELL := Catalog.SELL
const FIELD_BONUS := 5
const FIELD_BONUS_LIMIT := 2
const SOIL_PRICE := 30
const CAN_PRICE := 80
const CAN_CROPS := 2
const CAST_RANGE := 6
const MAX_INT := 9223372036854775807
const SAVE_LIMIT := 9007199254740991
const START_MINUTE := 6 * 60
const DAY_SECONDS := 720
const REST_LIMIT := 8 * 3600
const US_PER_MINUTE := 750000
const Calendar := preload("res://calendar.gd")

const Recipes := preload("res://recipes.gd")
var stew_seconds := 0.0
var soup_seconds := 0.0
var meals: Dictionary[String, int] = {}
const Trader := preload("res://trader.gd")
var trader := Trader.new()
var garden := Garden.new()
var coins := 40
var apple_ages: Array[int] = [] # Chỉ lưu tuổi cây đã bứng, cây mua mới luôn bắt đầu từ 0.
var items: Dictionary[StringName, int] = {&"carrot_seed": 2}
var day := 1
var active_seconds := 0.0
var elapsed_us: int:
	get:
		return roundi(active_seconds * 1000000.0)
var minute_of_day: int:
	get:
		return minute_at(elapsed_us)
	set(value):
		active_seconds = (value - START_MINUTE) * US_PER_MINUTE / 1000000.0
var finished := false
var playable: bool:
	get:
		return not finished and elapsed_us < DAY_SECONDS * 1000000
var continuous: bool:
	set(value):
		continuous = value
		garden.walk_plots = value
var day_of_month: int:
	get:
		return Calendar.day_of_month(day)
var month: int:
	get:
		return Calendar.month(day)
var season: String:
	get:
		return Calendar.season(day)
var raining: bool:
	get:
		return weather == Calendar.RAIN
var weather: String:
	get:
		return weather_on(day)
var gate := &""
var drain_reason := &""
var bonus_fish := 0
var silt := false
var harvested: Array[String] = []
var wide_can := false
var fish_book := FishBook.new()
var weed := Duckweed.new()
var fund := StallFund.new()
var pier_taught := false
var line: FishingCast
var offline_seconds_used := 0
var last_utc: int
var random_int: Callable

func _init(start_utc: int, roll: Callable, long_game := false) -> void:
	continuous = long_game
	last_utc = start_utc
	random_int = roll
	if continuous:
		garden.calendar.configure(roll.call(1, Calendar.MAX_SEED))

func weather_on(date: int) -> String:
	return garden.calendar.weather_on(date)

static func rainy_trial(full: bool, now: int, roll: Callable) -> RefCounted:
	var sample := new(now, roll)
	for plot: Garden.Plot in sample.garden.plots.values():
		if plot.lowland:
			plot.tilled = full
			plot.crop = &"cabbage" if full else &""
			plot.watered = full
	sample.end_day(1)
	return sample

static func minute_at(microseconds: int) -> int:
	@warning_ignore("integer_division")
	return START_MINUTE + microseconds / US_PER_MINUTE

func advance_time(seconds: float) -> bool:
	if finished or not is_finite(seconds) or seconds < 0.0:
		return false
	# Làm tròn phần dư nhỏ hơn độ phân giải micro giây của save.
	if stew_seconds > 0:
		stew_seconds = 0.0 if stew_seconds - seconds < 0.0000005 else stew_seconds - seconds
	if soup_seconds > 0:
		soup_seconds = 0.0 if soup_seconds - seconds < 0.0000005 else soup_seconds - seconds
	active_seconds = minf(DAY_SECONDS, active_seconds + seconds)
	return not playable

## Đồng hồ thực dùng chung. Chỉ xét các vụ đang đếm, không tiêu hạn mức nghỉ.
func next_deadline(low_only := false) -> int:
	var first := 0
	for plot in garden.plots.values():
		if plot.ripe_at > 0 and (not low_only or plot.lowland):
			if first == 0 or plot.ripe_at < first:
				first = plot.ripe_at
	return first

func ripen_due(now: int, resting := false) -> bool:
	var changed := false
	for plot in garden.plots.values():
		if plot.ripe_at == 0 or plot.ripe_at > now:
			continue
		if plot.lowland and raining and gate == &"":
			choose_gate(&"drain")
			drain_reason = &"rest" if resting else &"timer"
		plot.finish_growth(day,gate)
		changed = true
	return changed

func drain_after(now := -1) -> int:
	if not playable or not raining or gate != &"":
		return 0
	var deadline := next_deadline(true)
	var earliest := maxi(1,deadline - (last_utc if now < 0 else now)) if deadline else 0
	for plot: Garden.Plot in garden.plots.values():
		if plot.lowland:
			var remaining := plot.seconds_to_ripe()
			if remaining > 0 and remaining <= REST_LIMIT - offline_seconds_used:
				earliest = remaining if earliest == 0 else mini(earliest, remaining)
	return earliest

func apply_rest(now: int) -> int:
	garden.expire_grass(maxi(now, last_utc))
	if not playable or now <= last_utc:
		return 0
	var seconds := mini(now - last_utc, REST_LIMIT - offline_seconds_used)
	for tree in garden.trees.values():
		tree.grow(now - last_utc)
	ripen_due(now, true)
	var threshold := drain_after()
	if threshold > 0 and seconds >= threshold:
		choose_gate(&"drain")
		drain_reason = &"rest"
	for plot: Garden.Plot in garden.plots.values():
		plot.grow_at_rest(seconds, day, gate)
	offline_seconds_used += seconds
	last_utc = now
	return seconds

func end_day(expected_day: int) -> bool:
	if finished or day != expected_day or line != null:
		return false
	for tree in garden.trees.values():
		tree.dawn(Calendar.season(day + 1))
	if raining and gate == &"":
		gate = &"drain"
		drain_reason = &"night"
	if continuous and gate == &"hold":
		silt = true
	for plot: Garden.Plot in garden.plots.values():
		plot.grow_for_day(day, gate)
		if plot.crop != &"" and plot.locked_yield == 0:
			plot.watered = weather_on(day + 1) == Calendar.RAIN and not plot.lowland
	if day == 2 and not continuous:
		finished = true
		active_seconds = DAY_SECONDS
	else:
		day += 1
		if continuous:
			trader.dawn(day,garden.calendar.weather_seed)
		weed = Duckweed.new()
		active_seconds = 0.0
		gate = &""
		drain_reason = &""
		bonus_fish = 0
		offline_seconds_used = 0
	return true

func gate_preview() -> Dictionary:
	var preview := {"drain": 0, "hold": 0, "loss": 0, "blocked": 0}
	for plot: Garden.Plot in garden.plots.values():
		if not plot.lowland:
			continue
		preview.blocked += 1
		if plot.crop == &"":
			continue
		var drain := plot.forecast(day, &"drain")
		var hold := plot.forecast(day, &"hold")
		preview.drain += drain
		preview.hold += hold
		preview.loss += (drain - hold) * sell_price(plot.crop)
	return preview

func choose_gate(choice: StringName) -> bool:
	if not playable or not raining or gate != &"" or choice not in [&"drain", &"hold"]:
		return false
	if garden.lowland_count() == 0:
		return false
	gate = choice
	if gate == &"drain":
		drain_reason = &"manual"
	for plot: Garden.Plot in garden.plots.values():
		if plot.lowland and plot.crop != &"" and plot.locked_yield == 0:
			if plot.ripe_at > 0 and plot.watered:
				plot.tended = true
			plot.watered = gate == &"drain"
	return true

func chop(p: Vector2i) -> String:
	var tree := garden.trees.get(p) as Garden.ForestTree
	if not playable or not tree or tree.is_apple() or not tree.mature():
		return ""
	if tree.hits == Garden.ForestTree.STUMP:
		garden.trees.erase(p)
		return "Đã dọn gốc   ·   Có thể cào đất"
	if tree.hits + 1 == Garden.ForestTree.STUMP:
		items[&"wood"] = items.get(&"wood",0) + WOOD_YIELD
		items[&"forest_seed"] = items.get(&"forest_seed",0) + 1
		tree.hits += 1
		return "Nhận 3 gỗ và 1 hạt rừng   ·   Chặt thêm để dọn gốc"
	tree.hits += 1
	return "Đã chặt   ·   %d/3 nhát" % tree.hits

func fence_reason(p: Vector2i) -> String:
	if not continuous or not playable or not garden.land or line != null:
		return "Chưa thể dựng rào"
	var wood: int = items.get(&"wood", 0)
	if garden.fences.has(p):
		return "Túi gỗ đầy" if wood > SAVE_LIMIT - FENCE_COST else ""
	if garden.has_fence(p):
		return ""
	if wood < FENCE_COST:
		return "Cần %d gỗ" % FENCE_COST
	if garden.land.restriction(p,garden.removed,true) != "" or garden.land.stairs.has(p) or garden.land.stairs.has(p + Vector2i.DOWN):
		return "Chừa lối đi và công trình"
	if garden.regrowing.has(p) or Garden.near_cell(p, garden.trees) or Garden.near_cell(p, garden.plots):
		return "Cách cây và luống một ô trống"
	return ""

func toggle_fence(p: Vector2i, player: Vector2i) -> bool:
	if not Garden.adjacent(p - player) or fence_reason(p) != "":
		return false
	if garden.fences.erase(p):
		items[&"wood"] = items.get(&"wood", 0) + FENCE_COST
		return true
	if garden.has_fence(p):
		garden.removed[p] = true
		return true
	garden.fences[p] = true
	# Kiểm tra cả lối tháo đoạn mới giống lúc mở lại vườn.
	if not garden.keeps_access(player):
		garden.fences.erase(p)
		return false
	items[&"wood"] -= FENCE_COST
	if items[&"wood"] == 0:
		items.erase(&"wood")
	return true

func default_tree() -> StringName:
	return &"apple_tree" if items.has(&"apple_tree") and not items.has(&"forest_seed") else &"forest_seed"

func tree_site(p: Vector2i, seed := &"forest_seed") -> String:
	if not continuous or not playable or not garden.land or line != null:
		return "Chưa thể trồng cây"
	if Garden.near_cell(p, garden.fences):
		return "Chừa một ô trống quanh rào"
	if garden.trees.has(p) or garden.plots.has(p) or garden.regrowing.has(p):
		return "Cần ô cỏ trống đã mọc đủ"
	if garden.land.restriction(p,garden.removed) != "":
		return "Chừa đường, bờ câu và khoảng trống quanh vật cản"
	if seed not in [&"forest_seed", &"apple_tree"] or items.get(seed,0) < 1:
		return "Chưa có hạt rừng"
	return ""

func plant_tree(p: Vector2i, player: Vector2i, seed := &"forest_seed") -> bool:
	if not Garden.adjacent(p - player) or tree_site(p, seed) != "" or not garden.keeps_access(player,p):
		return false
	var tree := Garden.ForestTree.new()
	if seed == &"apple_tree":
		tree.fruit = 0
		if not apple_ages.is_empty():
			tree.age = apple_ages.pop_back()
	garden.trees[p] = tree
	items[seed] -= 1
	if items[seed] == 0:
		items.erase(seed)
	return true

func pick_apples(p: Vector2i) -> int:
	var tree := garden.trees.get(p) as Garden.ForestTree
	if not playable or line != null or not tree or tree.fruit <= 0:
		return 0
	var count := tree.fruit
	if items.get(&"apple", 0) > SAVE_LIMIT - count:
		return 0
	items[&"apple"] = items.get(&"apple", 0) + count
	tree.fruit = 0
	return count

func uproot(p: Vector2i) -> bool:
	var tree := garden.trees.get(p) as Garden.ForestTree
	if not playable or line != null or not tree or tree.fruit > 0 or (tree.mature() and not tree.is_apple()):
		return false
	var seed := &"apple_tree" if tree.is_apple() else &"forest_seed"
	if items.get(seed, 0) >= SAVE_LIMIT:
		return false
	if tree.is_apple():
		apple_ages.append(tree.age)
	garden.trees.erase(p)
	items[seed] = items.get(seed,0) + 1
	return true

func buy_offer(key: String, amount: int) -> bool:
	if not continuous or not playable or line != null or amount <= 0 or amount > trader.stock.get(key,0):
		return false
	var total: int = Trader.PRICE[key] * amount
	if coins < total:
		return false
	if key == "compost":
		if trader.compost > SAVE_LIMIT - amount:
			return false
		trader.compost += amount
	else:
		var pack: Dictionary = Trader.PACK[key]
		for item: StringName in pack:
			if items.get(item,0) > SAVE_LIMIT - pack[item] * amount:
				return false
		for item: StringName in pack:
			items[item] = items.get(item,0) + pack[item] * amount
	trader.stock[key] -= amount
	coins -= total
	return true

func can_fertilize(p: Vector2i) -> bool:
	if not continuous or not playable or line != null or trader.compost < 1 or not garden.plots.has(p):
		return false
	var plot := garden.plots[p]
	return plot.crop not in [&"", &"tomato"] and not plot.fertilized and plot.locked_yield == 0 and plot.missed_days == 0 and plot.surface(day,gate) not in [&"pending",&"flooded"]

func fertilize(p: Vector2i) -> bool:
	if not can_fertilize(p):
		return false
	garden.plots[p].fertilized = true
	trader.compost -= 1
	return true

func can_improve(p: Vector2i) -> bool:
	return garden.plots.has(p) and not garden.improved.has(p) and rake_reason(p, last_utc) == "" and garden.plots[p].surface(day, gate) != &"pending"

func improve_soil(p: Vector2i) -> bool:
	if coins < SOIL_PRICE or not can_improve(p):
		return false
	coins -= SOIL_PRICE
	garden.improved[p] = true
	garden.plots[p].improved = true
	return true

func rake_reason(p: Vector2i, now: int) -> String:
	if Garden.near_cell(p, garden.fences):
		return "Chừa một ô trống quanh rào"
	if weed.occupies(p):
		return "Bèo giữ luống đến sáng mai"
	if not continuous or not garden.land or not playable or line != null:
		return "Chưa thể cào đất"
	if garden.trees.has(p):
		if garden.trees[p].is_apple():
			return "Hái hết quả và bứng táo trước"
		return "Dùng rìu dọn cây và gốc trước" if garden.trees[p].mature() else "Dùng tay không để nhổ cây non"
	if garden.plots.has(p):
		var plot := garden.plots[p]
		if plot.crop != &"":
			return "Thu hoạch cây trước khi lấp"
		if plot.surface(day, gate) == &"flooded":
			return "Nước đang ngập, chưa thể lấp"
	var seconds := int(garden.regrowing.get(p, 0)) - now
	if seconds > 0:
		return "Cỏ mọc lại sau %02d:%02d" % [floori(seconds / 60.0), seconds % 60]
	return garden.land.restriction(p,garden.removed)

func reshape(p: Vector2i, fill: bool, now: int) -> bool:
	if fill != garden.plots.has(p) or rake_reason(p, now) != "":
		return false
	if fill:
		garden.remove_plot(p)
		garden.regrowing[p] = now + Garden.GRASS_SECONDS
	else:
		garden.regrowing.erase(p)
		garden.add_plot(p)
	return true

func field_in_range(p: Vector2i) -> bool:
	return garden.plots.has(p) and garden.plots[p].lowland and Garden.BANK.distance_squared_to(p) <= CAST_RANGE * CAST_RANGE

func weed_reason(p: Vector2i, species: StringName = &"") -> String:
	if not continuous or not playable or line != null:
		return "Chưa thể thả bèo lúc này."
	var known := not fish_book.first.is_empty() if species == &"" else fish_book.first.has(species)
	var reason := weed.reason(raining,known)
	if reason != "":
		return reason
	if species in FishBook.TIMED and minute_of_day >= FishBook.END[FishBook.SPECIES.find(species)]:
		return "Đã hết giờ câu loài này. Hãy thả bèo ngày mai."
	if not field_in_range(p):
		return "Nhắm luống thấp trong %d ô từ bờ câu ruộng. Có thể cào thêm luống." % CAST_RANGE
	if garden.plots[p].crop != &"":
		return "Luống có cây. Hãy nhắm luống thấp trống."
	return ""

func place_weed(p: Vector2i, species: StringName) -> bool:
	if species not in FishBook.SPECIES or weed_reason(p,species) != "":
		return false
	weed.cell = p
	weed.fish = species
	return true

func nearest_field() -> Vector2i:
	var best := Garden.BANK
	var distance := CAST_RANGE * CAST_RANGE + 1
	for p in garden.plots:
		var d := Garden.BANK.distance_squared_to(p)
		if d < distance and field_in_range(p):
			best = p
			distance = d
	return best

func can_fish(cell: Vector2i, facing: Vector2i) -> bool:
	if not playable or line != null or not garden.can_walk(cell) or not Garden.adjacent(facing):
		return false
	if cell + facing == Garden.FISHING:
		return true
	return raining and gate == &"hold" and cell == Garden.BANK and (continuous or facing == Vector2i.LEFT) and nearest_field() != Garden.BANK

func targeting_weed() -> bool:
	return weed.active() and FishBook.available(weed.fish,minute_of_day,"pier")

func _start_line(field: bool, pier: bool) -> void:
	var guided := pier and not pier_taught and not targeting_weed()
	line = FishingCast.new(field,guided,random_int.call(2,5),minute_of_day,pier)
	if continuous:
		var species := weed.fish if pier and targeting_weed() else fish_book.draw(day,line.minute,weather,line.zone,random_int)
		line.prepare(species,random_int,stew_seconds > 0)
	weed.cast_today = true

func cast_line(cell: Vector2i, facing: Vector2i) -> bool:
	if not can_fish(cell, facing):
		return false
	var field := cell == Garden.BANK
	_start_line(field,not field)
	if field:
		line.water = Vector2(nearest_field() * 16) + Vector2(8,8) if continuous else Vector2(282,222)
	else:
		line.water = Vector2(134,312) if facing == Vector2i.LEFT else Vector2(221,312)
	return true

func cast_at(cell: Vector2i, point: Vector2) -> bool:
	if not playable or line != null or not garden.can_walk(cell):
		return false
	if continuous and cell == Garden.BANK:
		var p := Vector2i((point / 16.0).floor())
		if not field_in_range(p) or not cast_line(cell, Vector2i.LEFT):
			return false
		point = Vector2(p * 16) + Vector2(8,8)
	elif cell == Garden.BANK and Rect2(256,208,48,32).has_point(point):
		if not cast_line(cell, Vector2i.LEFT):
			return false
	elif Garden.lakeside(cell) and Garden.open_water(point):
		var origin := Vector2(cell * 16) + Vector2(8,8)
		var landing := origin + (point - origin).limit_length(CAST_RANGE * 16)
		if not Garden.open_water(landing):
			return false
		point = landing
		_start_line(false,Garden.PIER.has_point(cell))
	else:
		return false
	line.water = point
	return true

func finish_cast() -> StringName:
	if line == null or line.result == &"":
		return &""
	var completed := line
	line = null
	if completed.result != &"caught":
		return completed.result
	var fish := completed.fish
	var targeted := completed.zone == "pier" and weed.active() and completed.fish == weed.fish
	if not continuous:
		fish = &"perch" if random_int.call(0, 1) == 0 else &"crucian"
	var stock: int = items.get(fish, 0)
	if stock >= MAX_INT:
		return &"full"
	# Điểm thả được giữ suốt lượt, kể cả khi đồng hồ đã chạm 22 giờ.
	var rewarded := completed.field and bonus_fish < FIELD_BONUS_LIMIT
	if rewarded and coins > MAX_INT - FIELD_BONUS:
		return &"wallet_full"
	items[fish] = stock + 1
	if targeted:
		weed.used = true
	if continuous:
		fish_book.record_cast(completed,day,weather)
	if rewarded:
		bonus_fish += 1
		coins += FIELD_BONUS
	if completed.guided:
		pier_taught = true
	return fish

func till(cell: Vector2i) -> bool:
	if not playable or not garden.plots.has(cell) or weed.occupies(cell):
		return false
	var plot := garden.plots[cell]
	if plot.tilled or plot.crop != &"":
		return false
	plot.tilled = true
	return true

func sow(cell: Vector2i, seed: StringName, now := -1) -> bool:
	if not playable or not garden.plots.has(cell) or not SEEDS.has(seed) or (not continuous and seed in Catalog.NEW_GOODS) or items.get(seed, 0) <= 0:
		return false
	var plot := garden.plots[cell]
	if weed.occupies(cell) or not plot.can_sow(day, gate):
		return false
	plot.clear_crop()
	plot.crop = SEEDS[seed]
	plot.sown_season = season
	if plot.crop == &"tomato":
		plot.ripe_at = maxi(now,last_utc) + Catalog.TOMATO_SECONDS
	if silt and plot.lowland:
		plot.silt = true
		silt = false
	plot.watered = raining
	if items[seed] == 1:
		items.erase(seed)
	else:
		items[seed] -= 1
	return true

## Dùng chung một danh sách cho viền nhắm, hiệu ứng và thao tác ở khung chạm.
func water_targets(center: Vector2i, facing: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if not playable or not Garden.adjacent(facing):
		return cells
	var targets: Array[Vector2i] = [center]
	if wide_can:
		var sides := Garden.water_span(center, facing)
		targets = [sides[0], center, sides[1]]
	for p in targets:
		if garden.plots.has(p) and garden.plots[p].needs_water(day, gate):
			cells.append(p)
	return cells

func water(cell: Vector2i) -> bool:
	if not playable or not garden.plots.has(cell):
		return false
	var plot := garden.plots[cell]
	if not plot.needs_water(day, gate):
		return false
	plot.watered = true
	return true

func cover(cell: Vector2i) -> bool:
	if not playable or not garden.plots.has(cell):
		return false
	var plot := garden.plots[cell]
	if not plot.needs_cover(day):
		return false
	plot.covered = true
	return true

func harvest(cell: Vector2i) -> int:
	if not playable or not garden.plots.has(cell):
		return 0
	var plot := garden.plots[cell]
	var amount := plot.locked_yield
	if amount <= 0 or not Catalog.STAGES.has(plot.crop) or (not continuous and plot.crop in Catalog.NEW_GOODS):
		return 0
	var stock: int = items.get(plot.crop, 0)
	if stock > MAX_INT - amount:
		return 0
	items[plot.crop] = stock + amount
	if continuous and String(plot.crop) not in harvested:
		harvested.append(String(plot.crop))
	plot.after_harvest(raining)
	return amount

func buy_can() -> bool:
	if not continuous or not playable or wide_can or harvested.size() < CAN_CROPS or coins < CAN_PRICE:
		return false
	coins -= CAN_PRICE
	wide_can = true
	return true

func buy(seed: StringName, amount: int) -> bool:
	if not playable or amount <= 0 or not BUY.has(seed):
		return false
	if not continuous and (seed in [&"forest_seed", &"apple_tree"] or seed in Catalog.NEW_GOODS):
		return false
	var price: int = BUY[seed]
	var stock: int = items.get(seed, 0)
	if seed in [&"forest_seed", &"apple_tree"] and stock > SAVE_LIMIT - amount:
		return false
	# Kiểm tra trước phép nhân để tổng tiền không tràn số nguyên.
	@warning_ignore("integer_division")
	if amount > coins / price or stock > MAX_INT - amount:
		return false
	coins -= amount * price
	items[seed] = stock + amount
	return true

## Không tiêu lượt ngẫu nhiên câu cá khi xem bảng giá. Dùng ngày tuyệt đối.
func sell_price(item: StringName) -> int:
	if not continuous and (item in Catalog.NEW_GOODS or item == &"apple"):
		return 0
	var base: int = SELL.get(item, 0)
	if not continuous or day <= 2 or item == &"tomato" or not Catalog.STAGES.has(item):
		return base
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([garden.calendar.weather_seed, day, String(item)])
	return roundi(base * rng.randi_range(85, 115) / 100.0)

func contribute(item: StringName, amount: int, withdraw := false) -> bool:
	if not continuous or not playable or line != null or amount <= 0:
		return false
	var stock: int = items.get(item,0)
	if amount > (SAVE_LIMIT - stock if withdraw else stock):
		return false
	if not fund.adjust(item,amount,withdraw):
		return false
	if not withdraw and stock == amount:
		items.erase(item)
	else:
		items[item] = stock + (amount if withdraw else -amount)
	return true

func repair_stall(color: String) -> bool:
	if not continuous or not playable or line != null or fund.repaired() or not fund.complete() or color not in StallFund.COLORS:
		return false
	fund.held.clear()
	fund.color = color
	return true

func decorate_stall(color: String, icon: String) -> bool:
	if not continuous or not playable or line != null or not fund.repaired() or color not in StallFund.COLORS:
		return false
	if icon != "" and icon not in harvested and not fish_book.first.has(icon):
		return false
	if fund.color == color and fund.icon == icon:
		return false
	fund.color = color
	fund.icon = icon
	return true

func refund_all() -> bool:
	if not continuous or not playable or line != null or fund.held.is_empty():
		return false
	# Kiểm tra cả giỏ trước khi trả bất kỳ món nào.
	for item in fund.held:
		if items.get(item,0) > SAVE_LIMIT - fund.held[item]:
			return false
	for item in fund.held:
		items[item] = items.get(item,0) + fund.held[item]
	fund.held.clear()
	return true

func meal_price(id: int) -> int:
	if id < 0 or id >= Recipes.COUNT:
		return 0
	var pair: Array = Recipes.PAIRS[Recipes.recipe(id)]
	var raw := sell_price(pair[0]) + sell_price(pair[1])
	@warning_ignore("integer_division")
	return raw * Recipes.RATES[id % 3] / 100

func can_cook(recipe: int) -> bool:
	if not continuous or not playable or line != null or recipe < 0 or recipe >= Recipes.PAIRS.size():
		return false
	for item: StringName in Recipes.PAIRS[recipe]:
		if items.get(item, 0) < 1:
			return false
	return true

func cook(recipe: int, heat: float) -> bool:
	if not can_cook(recipe) or not is_finite(heat) or heat < 0 or heat > 1:
		return false
	var key := str(recipe * 3 + Recipes.grade(heat))
	if meals.get(key, 0) >= SAVE_LIMIT:
		return false
	for item: StringName in Recipes.PAIRS[recipe]:
		items[item] -= 1
		if items[item] == 0:
			items.erase(item)
	meals[key] = meals.get(key, 0) + 1
	return true

func effect_seconds(id: int) -> float:
	return soup_seconds if Recipes.recipe(id) == 0 else stew_seconds

func eat_meal(id: int, replace := false) -> bool:
	if not continuous or not playable or line != null or id < 0 or id >= Recipes.COUNT:
		return false
	var key := str(id)
	if meals.get(key, 0) <= 0 or (effect_seconds(id) > 0 and not replace):
		return false
	meals[key] -= 1
	if meals[key] == 0:
		meals.erase(key)
	var duration: int = Recipes.EFFECT_SECONDS[id%3]
	if Recipes.recipe(id) == 0:
		soup_seconds = duration
	else:
		stew_seconds = duration
	return true

func sell_meal(id: int, amount: int) -> bool:
	var price := meal_price(id)
	var key := str(id)
	if not continuous or not playable or line != null or price <= 0 or amount <= 0 or amount > meals.get(key, 0):
		return false
	@warning_ignore("integer_division")
	if amount > (SAVE_LIMIT - coins) / price:
		return false
	coins += price * amount
	meals[key] -= amount
	if meals[key] == 0:
		meals.erase(key)
	return true

func sell(item: StringName, amount: int) -> bool:
	var stock: int = items.get(item, 0)
	var price := sell_price(item)
	if not playable or amount <= 0 or amount > stock or price <= 0:
		return false
	@warning_ignore("integer_division")
	if amount > (MAX_INT - coins) / price:
		return false
	coins += amount * price
	if amount == stock:
		items.erase(item)
	else:
		items[item] = stock - amount
	return true
