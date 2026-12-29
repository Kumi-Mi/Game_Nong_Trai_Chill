extends RefCounted
## Bản chụp chỉ chứa giá trị JSON. Kiểm tra trọn bản trước khi áp dụng vào phiên.
const Session := preload("res://farm_session.gd")
const Calendar := preload("res://calendar.gd")
const Garden := preload("res://garden.gd")
const VERSION := 4
const WORLD := "home"
const P1A := "farm-p1a"
const P1A_VERSION := 26
# JSON của Godot đọc số thành float. Không làm tròn số nguyên lớn khi tải.
const SAFE_INT := Session.SAVE_LIMIT

static func capture(s: Session, cell: Vector2i, facing: Vector2i, utc: int, serial: int) -> Dictionary:
	# Bản P0 chỉ lưu bốn hướng, tương ứng với khung hình đang hiển thị.
	if not s.continuous and facing.length_squared() == 2:
		facing.y = 0
	var plots: Array[Dictionary] = []
	for p: Vector2i in s.garden.plots:
		var plot := s.garden.plots[p]
		plots.append({
			"cell": [p.x, p.y], "tilled": plot.tilled, "crop": String(plot.crop),
			"progress": plot.progress, "watered": plot.watered, "locked_yield": plot.locked_yield,
			"rest_seconds": plot.rest_seconds, "missed_days": plot.missed_days, "care_day": plot.care_day
		})
		if s.continuous:
			plots[-1].covered = plot.covered
			if plot.crop != &"":
				plots[-1].sown_season = plot.sown_season
			if plot.ripe_at > 0:
				plots[-1].ripe_at = plot.ripe_at
				plots[-1].tended = plot.tended
			if plot.second:
				plots[-1].second = true
			if plot.fertilized:
				plots[-1].fertilized = true
			if plot.silt:
				plots[-1].silt = true
	var snapshot := {
		"version": P1A_VERSION if s.continuous else VERSION, "world": P1A if s.continuous else WORLD,
		"serial": serial, "utc": maxi(utc, s.last_utc),
		"cell": [cell.x, cell.y], "facing": [facing.x, facing.y], "day": s.day,
		"elapsed_us": s.elapsed_us, "finished": s.finished,
		"minute": s.minute_of_day, "gate": String(s.gate), "bonus_fish": s.bonus_fish,
		"drain_reason": String(s.drain_reason),
		"pier_taught": s.pier_taught,
		"offline_seconds_used": s.offline_seconds_used, "coins": s.coins,
		"items": s.items.duplicate(), "plots": plots
	}
	if s.continuous:
		snapshot.layout_id = Garden.Land.ID
		snapshot.trader = s.trader.snapshot()
		snapshot.silt = s.silt
		snapshot.stew_us = roundi(s.stew_seconds * 1000000.0)
		snapshot.fish_stats = s.fish_book.stats.duplicate(true)
		snapshot.fish_first = s.fish_book.first.duplicate(true)
		snapshot.pinned_fish = String(s.fish_book.pinned)
		snapshot.cast_today = s.weed.cast_today
		if s.fund.repaired():
			snapshot.stall = {"color":s.fund.color, "icon":s.fund.icon}
		elif not s.fund.held.is_empty():
			snapshot.contributions = s.fund.held.duplicate()
		if s.weed.fish != &"":
			snapshot.duckweed = {"day":s.day,"cell":[s.weed.cell.x,s.weed.cell.y],"fish":String(s.weed.fish),"used":s.weed.used}
		snapshot.harvested = s.harvested.duplicate()
		snapshot.wide_can = s.wide_can
		snapshot.soup_us = roundi(s.soup_seconds * 1000000.0)
		snapshot.meals = s.meals.duplicate()
		snapshot.apple_ages = s.apple_ages.duplicate()
		snapshot.trees = []
		snapshot.improved = []
		for p in s.garden.improved:
			snapshot.improved.append({"cell": [p.x, p.y]})
		snapshot.quick = s.quick.slots.duplicate()
		snapshot.removed = []
		for p in s.garden.removed:
			snapshot.removed.append([p.x,p.y])
		snapshot.fences = []
		for p in s.garden.fences:
			snapshot.fences.append({"cell": [p.x, p.y]})
		for p in s.garden.trees:
			var tree := s.garden.trees[p]
			var entry := {"cell": [p.x,p.y], "age": tree.age, "hits": tree.hits}
			if tree.is_apple():
				entry.fruit = tree.fruit
			snapshot.trees.append(entry)
		snapshot.regrowing = []
		for p in s.garden.regrowing:
			snapshot.regrowing.append({"cell": [p.x, p.y], "until": s.garden.regrowing[p]})
		snapshot.weather_seed = s.garden.calendar.weather_seed
		snapshot.calm_until = s.garden.calendar.calm_until
	return snapshot

static func apply(data: Dictionary, s: Session) -> void:
	s.last_utc = int(data.utc)
	s.day = int(data.day)
	if data.world == P1A:
		if data.version == 5:
			# Bản cũ đang chơi dở giữ nguyên trời êm sau đêm 2 tới hết hôm nay.
			s.garden.calendar.configure(1 + int(data.utc) % Calendar.MAX_SEED, s.day)
		else:
			s.garden.calendar.configure(int(data.weather_seed), int(data.calm_until))
		s.trader.restore(data.get("trader",{}) if data.version >= 23 else {},s.day,s.garden.calendar.weather_seed)
	s.finished = data.get("finished", false)
	if data.version >= 3:
		s.active_seconds = int(data.elapsed_us) / 1000000.0
	else:
		s.minute_of_day = int(data.minute)
	s.gate = StringName(data.gate)
	s.drain_reason = StringName(data.get("drain_reason", "unknown" if s.gate == &"drain" else ""))
	s.bonus_fish = int(data.bonus_fish)
	s.pier_taught = data.get("pier_taught", false)
	s.line = null
	s.weed = Session.Duckweed.new()
	s.fund = Session.StallFund.new()
	if data.has("stall"):
		s.fund.color = data.stall.color
		s.fund.icon = data.stall.icon
	for item: String in data.get("contributions",{}):
		s.fund.held[StringName(item)] = int(data.contributions[item])
	if data.version >= 14:
		s.weed.cast_today = data.cast_today
		if data.has("duckweed"):
			s.weed.cell = point(data.duckweed.cell)
			s.weed.fish = StringName(data.duckweed.fish)
			s.weed.used = data.duckweed.used
	s.offline_seconds_used = int(data.offline_seconds_used)
	s.coins = int(data.coins)
	s.silt = data.get("silt", false)
	s.wide_can = data.get("wide_can", false)
	s.stew_seconds = float(data.stew_us) / 1000000.0 if data.version >= 24 else 0.0
	s.fish_book.stats = data.fish_stats.duplicate(true) if data.version >= 24 else {}
	s.fish_book.first = data.get("fish_first",{}).duplicate(true)
	s.fish_book.pinned = StringName(data.get("pinned_fish",""))
	s.harvested.assign(data.get("harvested", []))
	s.items.clear()
	for item: String in data.items:
		s.items[StringName(item)] = int(data.items[item])
	if data.world == P1A:
		s.soup_seconds = float(data.get("soup_us", 0)) / 1000000.0
		s.meals.clear()
		for key: String in data.get("meals", {}):
			s.meals[key] = int(data.meals[key])
		s.apple_ages.clear()
		for age: Variant in data.get("apple_ages", []):
			s.apple_ages.append(int(age))
		s.garden.improved.clear()
		for row: Dictionary in data.get("improved", []):
			s.garden.improved[point(row.cell)] = true
		s.quick.slots = data.get("quick",Session.Quick.EMPTY).duplicate()
		s.garden.removed.clear()
		for pair: Array in data.get("removed",[]):
			s.garden.removed[point(pair)] = true
		s.garden.fences.clear()
		for row: Dictionary in data.get("fences", []):
			s.garden.fences[point(row.cell)] = true
		if data.version < 9:
			s.garden.start_forest()
		else:
			s.garden.trees.clear()
			for row: Dictionary in data.trees:
				var tree := Garden.ForestTree.new(int(row.age), int(row.hits))
				tree.fruit = int(row.get("fruit", -1))
				s.garden.trees[point(row.cell)] = tree
		for p: Vector2i in s.garden.plots.keys():
			s.garden.remove_plot(p)
		s.garden.regrowing.clear()
		for row: Dictionary in data.get("regrowing", []):
			if row.until > data.utc:
				s.garden.regrowing[point(row.cell)] = int(row.until)
	for row: Dictionary in data.plots:
		if data.world == P1A:
			s.garden.add_plot(point(row.cell))
		var plot := s.garden.plots[point(row.cell)]
		plot.tilled = row.tilled
		plot.crop = StringName(row.crop)
		# Vụ cũ luôn dùng bảng Xuân, bất kể đang ở ngày nào khi tải.
		plot.sown_season = row.get("sown_season", "Xuân")
		plot.ripe_at = int(row.get("ripe_at",0))
		plot.tended = row.get("tended",false)
		plot.progress = int(row.progress)
		plot.watered = row.watered
		plot.covered = row.get("covered", false)
		plot.second = row.get("second",false)
		plot.fertilized = row.get("fertilized",false)
		plot.silt = row.get("silt", false)
		plot.locked_yield = int(row.locked_yield)
		# Bản 1 chưa có giờ lẻ và lịch chăm theo vụ.
		plot.rest_seconds = int(row.get("rest_seconds", 0))
		plot.missed_days = int(row.get("missed_days", 0))
		plot.care_day = int(row.get("care_day", 0))
	if data.world == P1A and data.version >= 9 and data.version < 17 and s.garden.land:
		# Chỉ những ô trước đây nằm ngoài ranh giới chơi mới nhận cây.
		for p in s.garden.land.edge_trees:
			if p != point(data.cell) and not s.garden.trees.has(p) and not s.garden.plots.has(p) and not s.garden.regrowing.has(p):
				s.garden.trees[p] = Garden.ForestTree.new(Garden.ForestTree.MATURE)

static func point(pair: Array) -> Vector2i:
	return Vector2i(int(pair[0]), int(pair[1]))

static func _integer(value: Variant, low: int, high: int) -> bool:
	return (value is int or (value is float and value == floor(value))) and value >= low and value <= high

static func is_pair(value: Variant) -> bool:
	return value is Array and value.size() == 2 and _integer(value[0], -1, 39) and _integer(value[1], -1, 22)

static func supports_version(value: Variant, world: String) -> bool:
	if world == P1A:
		return _integer(value, 5, P1A_VERSION)
	return _integer(value, 1, VERSION)

static func valid(d: Dictionary, world: String = WORLD, land: Garden.Land = null) -> bool:
	if not supports_version(d.get("version"), world) or d.get("world") != world:
		return false
	if not _integer(d.get("serial"), 1, SAFE_INT) or not _integer(d.get("utc"), 0, 253402300799):
		return false
	if not _integer(d.get("day"), 1, SAFE_INT if world == P1A else 2) or not _integer(d.get("minute"), 360, 1320):
		return false
	if world not in [WORLD, P1A] and d.day != 2:
		return false
	if not _integer(d.get("bonus_fish"), 0, 2) or not _integer(d.get("offline_seconds_used"), 0, 28800):
		return false
	var layout := Garden.new()
	if d.version >= 7:
		if d.get("layout_id") != Garden.Land.ID:
			return false
		layout.walk_plots = true
		layout.land = land
	elif d.has("layout_id"):
		return false
	if d.version >= 6:
		if not _integer(d.get("weather_seed"), 1, Calendar.MAX_SEED) or not _integer(d.get("calm_until"), 0, int(d.day)):
			return false
		layout.calendar.configure(int(d.weather_seed), int(d.calm_until))
	elif d.has("weather_seed") or d.has("calm_until"):
		return false
	var weather := layout.calendar.weather_on(int(d.day))
	if d.get("gate") not in ["", "drain", "hold"] or (weather != Calendar.RAIN and d.gate != "") or (d.gate != "hold" and d.bonus_fish != 0):
		return false
	if d.has("drain_reason"):
		if d.gate == "drain":
			if d.drain_reason == "timer" and d.version < 12:
				return false
			if d.drain_reason not in ["manual", "night", "rest", "unknown", "timer"]:
				return false
			if d.drain_reason == "night" and d.get("finished") != true:
				return false
		elif d.drain_reason != "":
			return false
	if d.version >= 4:
		if not d.get("pier_taught") is bool:
			return false
	elif d.has("pier_taught"):
		return false
	if d.version >= 3:
		if not d.get("finished") is bool or not _integer(d.get("elapsed_us"), 0, Session.DAY_SECONDS * 1000000):
			return false
		if Session.minute_at(int(d.elapsed_us)) != d.minute or d.finished != (d.minute == 1320):
			return false
		if d.finished and (world == P1A or d.day != 2 or d.gate == ""):
			return false
	elif d.has("elapsed_us") or d.has("finished"):
		return false
	if not _integer(d.get("coins"), 0, SAFE_INT) or not d.get("items") is Dictionary:
		return false
	if d.version >= 13:
		if not _valid_book(d,layout.calendar):
			return false
	elif d.has("fish_first") or d.has("pinned_fish"):
		return false
	if d.has("contributions"):
		if d.version < 15 or not d.contributions is Dictionary:
			return false
		var fund := Session.StallFund.new()
		for item: Variant in d.contributions:
			if not (item is String or item is StringName) or not _integer(d.contributions[item],1,SAFE_INT):
				return false
			if not fund.adjust(StringName(item),int(d.contributions[item]),false):
				return false
	if d.version >= 14:
		if not d.get("cast_today") is bool:
			return false
	elif d.has("duckweed") or not is_same(d.get("cast_today",false),false):
		return false
	if d.version >= 10:
		if not d.get("silt") is bool or not d.get("wide_can") is bool or not d.get("harvested") is Array:
			return false
		var types: Array[String] = []
		for crop: Variant in d.harvested:
			if not crop is String or not Garden.STAGES.has(crop) or crop in types:
				return false
			if not _known_in(crop, int(d.version)):
				return false
			types.append(crop)
		if d.wide_can and types.size() < Session.CAN_CROPS:
			return false
	elif d.has("silt") or d.has("wide_can") or d.has("harvested"):
		return false
	if d.has("stall"):
		if d.version < 16 or d.has("contributions") or not d.stall is Dictionary:
			return false
		if d.stall.get("color") not in Session.StallFund.COLORS or not d.stall.get("icon") is String:
			return false
		if d.stall.icon != "" and d.stall.icon not in d.harvested and not d.fish_first.has(d.stall.icon):
			return false
	for key: Variant in d.items:
		if not _known_in(key, int(d.version)):
			return false
		if key != "apple_tree" and not Session.SEEDS.has(key) and not Session.SELL.has(key) and not (d.version >= 9 and key in Session.FOREST_ITEMS):
			return false
		if not _integer(d.items[key], 1, SAFE_INT):
			return false
	if d.version >= 24:
		if not _integer(d.get("stew_us"),0,Session.Recipes.EFFECT_SECONDS.back()*1000000):
			return false
		if not _valid_stats(d,layout.calendar):
			return false
	if d.version >= 23:
		if not d.get("trader") is Dictionary:
			return false
		var visit: Dictionary = d.trader
		if not _integer(visit.get("compost"),0,SAFE_INT) or not _integer(visit.get("next_day"),int(d.day)+1,int(d.day)+3):
			return false
		if not visit.get("stock") is Dictionary or visit.stock.size() not in [0,2]:
			return false
		if d.day < 3 and (visit.next_day != 3 or not visit.stock.is_empty()):
			return false
		if d.day == 3 and visit.stock.is_empty():
			return false
		for key: Variant in visit.stock:
			if not Session.Trader.PRICE.has(key) or not _integer(visit.stock[key],0,Session.Trader.capacity(key)):
				return false
	if d.version >= 22:
		if not _integer(d.get("soup_us"), 0, Session.Recipes.EFFECT_SECONDS.back() * 1000000):
			return false
	elif d.get("soup_us", 0) != 0:
		return false
	if d.version >= 21:
		if not d.get("meals") is Dictionary:
			return false
		for key: Variant in d.meals:
			if not key is String or key != str(int(key)) or int(key) < 0 or int(key) >= Session.Recipes.COUNT:
				return false
			if not _integer(d.meals[key], 1, SAFE_INT):
				return false
	elif d.get("meals", {}) != {}:
		return false
	if d.version >= 20:
		if not d.get("apple_ages") is Array or d.apple_ages.size() > d.items.get("apple_tree", 0):
			return false
		for age: Variant in d.apple_ages:
			if not _integer(age, 0, Garden.ForestTree.MATURE):
				return false
	elif d.get("apple_ages", []) != []:
		return false
	if not is_pair(d.get("cell")) or not is_pair(d.get("facing")):
		return false
	if not Garden.adjacent(point(d.facing)) or (d.version < 17 and point(d.facing).length_squared() != 1):
		return false
	if d.version >= 26:
		if not Session.Quick.valid(d) or not d.get("removed") is Array:
			return false
		for pair: Variant in d.removed:
			if not is_pair(pair) or not Garden.FENCES.any(func(r: Rect2i) -> bool: return r.has_point(point(pair))) or layout.removed.has(point(pair)):
				return false
			layout.removed[point(pair)] = true
	elif d.get("removed",[]) != [] or d.get("quick",Session.Quick.EMPTY) != Session.Quick.EMPTY:
		return false
	if not layout.can_walk(point(d.cell)) or not d.get("plots") is Array:
		return false
	var seen: Dictionary[Vector2i, bool] = {}
	# Cấp đất tồn tại độc lập với luống, cây hoặc cỏ đang mọc lại.
	if d.version >= 19:
		if not d.get("improved") is Array:
			return false
		for row: Variant in d.improved:
			if not _claim(row, layout, layout.improved):
				return false
	elif d.get("improved", []) != []:
		return false
	if d.version >= 18:
		if not d.get("fences") is Array:
			return false
		for row: Variant in d.fences:
			if not _claim(row, layout, seen, true):
				return false
			var p := point(row.cell)
			if p == point(d.cell) or (land and (land.stairs.has(p) or land.stairs.has(p + Vector2i.DOWN))):
				return false
			layout.fences[p] = true
	elif d.get("fences", []) != []:
		return false
	if d.version >= 9:
		if not d.get("trees") is Array:
			return false
		for row: Variant in d.trees:
			if not _claim(row,layout,seen) or point(row.cell) == point(d.cell) or Garden.near_cell(point(row.cell), layout.fences):
				return false
			if not _integer(row.get("age"),0,Garden.ForestTree.MATURE):
				return false
			if row.has("fruit"):
				if d.version < 20 or row.get("hits") != 0 or not _integer(row.fruit, 0, Garden.ForestTree.CAPACITY):
					return false
				if int(row.fruit) % 2 != 0 or (row.fruit > 0 and row.age < Garden.ForestTree.MATURE):
					return false
			if not _integer(row.get("hits"),0, Garden.ForestTree.STUMP if row.age == Garden.ForestTree.MATURE else 0):
				return false
	elif d.has("trees"):
		return false
	elif land and world == P1A:
		for p in land.starting_trees:
			if p == point(d.cell):
				return false
			seen[p] = true
	if d.version >= 8:
		if not d.get("regrowing") is Array:
			return false
		for row: Variant in d.regrowing:
			if not _claim(row, layout, seen) or not _integer(row.get("until"), 1, int(d.utc) + Garden.GRASS_SECONDS):
				return false
	elif d.plots.size() != layout.plots.size() or d.has("regrowing"):
		return false
	for row: Variant in d.plots:
		if not _claim(row, layout, seen) or Garden.near_cell(point(row.cell), layout.fences):
			return false
		if d.version < 8 and not layout.plots.has(point(row.cell)):
			return false
		if row.has("silt"):
			var cell := point(row.cell)
			if d.version < 10 or not row.silt is bool or not row.silt:
				return false
			if not (land.is_low(cell) if land else cell.y >= 12):
				return false
		if not _valid_crop(row, int(d.version), int(d.day), int(d.utc), layout.improved.has(point(row.cell))):
			return false
		if d.version >= 6:
			if not row.get("covered") is bool or (weather == Calendar.COLD and row.watered):
				return false
			if row.covered and (weather != Calendar.COLD or row.crop in ["", "cabbage"] or row.locked_yield > 0):
				return false
		elif row.has("covered"):
			return false
	if d.has("duckweed"):
		return _valid_weed(d,land,weather)
	return true

static func _valid_weed(d: Dictionary, land: Garden.Land, weather: String) -> bool:
	var weed: Variant = d.duckweed
	if not weed is Dictionary or weather == Calendar.RAIN or not is_pair(weed.get("cell")):
		return false
	if not _integer(weed.get("day"),int(d.day),int(d.day)) or not weed.get("used") is bool:
		return false
	if (weed.used and not d.cast_today) or not weed.get("fish") is String or not d.fish_first.has(weed.fish):
		return false
	var p := point(weed.cell)
	if not (land.is_low(p) if land else p.y >= 12) or p.distance_squared_to(Garden.BANK) > Session.CAST_RANGE ** 2:
		return false
	for row: Dictionary in d.plots:
		if point(row.cell) == p:
			return row.crop == ""
	return false

static func _claim(row: Variant, layout: Garden, seen: Dictionary[Vector2i, bool], placing := false) -> bool:
	if not row is Dictionary or not is_pair(row.get("cell")):
		return false
	var p := point(row.cell)
	if seen.has(p):
		return false
	seen[p] = true
	if layout.land:
		return layout.land.restriction(p,layout.removed,placing) == ""
	return layout.plots.has(p)

static func _valid_stats(d: Dictionary, calendar: Calendar) -> bool:
	if not d.get("fish_stats") is Dictionary:
		return false
	for fish: Variant in d.fish_stats:
		var row: Variant = d.fish_stats[fish]
		if not d.fish_first.has(fish) or not row is Dictionary or not _integer(row.get("grade"),0,3):
			return false
		var grade := int(row.grade)
		if not _integer(row.get("large"),grade & 1,SAFE_INT) or not _integer(row.get("rare"),grade >> 1,SAFE_INT):
			return false
		var first: Dictionary = d.fish_first[fish]
		if not _integer(row.get("day"),int(first.day),int(d.day)) or not _integer(row.get("minute"),360,1319):
			return false
		if (row.day == first.day and row.minute < first.minute) or (row.day == d.day and row.minute > d.minute):
			return false
		if row.get("zone") not in Session.FishBook.ZONES:
			return false
		if not Session.FishBook.available(fish,int(row.minute),row.zone):
			return false
		if row.zone == "field" and calendar.weather_on(int(row.day)) != Calendar.RAIN:
			return false
	return true

static func _valid_book(d: Dictionary, calendar: Calendar) -> bool:
	if not d.get("fish_first") is Dictionary or not d.get("pinned_fish") is String:
		return false
	for fish: Variant in d.fish_first:
		var entry: Variant = d.fish_first[fish]
		if not fish is String or fish not in Session.FishBook.SPECIES or not entry is Dictionary:
			return false
		if not _integer(entry.get("day"),1,int(d.day)) or not _integer(entry.get("minute"),360,1319):
			return false
		if entry.day == d.day and entry.minute > d.minute:
			return false
		if entry.get("zone") not in Session.FishBook.ZONES or entry.get("weather") != calendar.weather_on(int(entry.day)):
			return false
		if not _known_in(fish,int(d.version)) or not Session.FishBook.available(fish,int(entry.minute),entry.zone):
			return false
		if entry.zone == "field" and entry.weather != Calendar.RAIN:
			return false
	return d.pinned_fish == "" or (d.fish_first.size() >= Session.FishBook.UNLOCK and d.fish_first.has(d.pinned_fish))

static func _known_in(item: Variant, version: int) -> bool:
	if item in Session.Catalog.EXTRA:
		return version >= 25
	if item in Session.Catalog.ORCHARD:
		return version >= 20
	if item in [&"carp",&"snakehead"]:
		return version >= 13
	if item in [&"tomato",&"tomato_seed"]:
		return version >= 12
	return version >= 11 or item not in Session.Catalog.NEW_GOODS

static func _valid_crop(row: Dictionary, version: int, day: int, utc: int, improved: bool) -> bool:
	if not row.get("tilled") is bool or not row.get("watered") is bool or not row.get("crop") is String:
		return false
	var stages: int = Garden.STAGES.get(row.crop, 0)
	if row.has("second"):
		if version < 25 or row.crop != "grape" or not is_same(row.second,true) or row.has("silt"):
			return false
		stages = 2
	if row.crop != "" and (stages == 0 or not _known_in(row.crop,version)):
		return false
	if version >= 11 and stages > 0:
		if row.get("sown_season") not in Calendar.SEASONS:
			return false
	elif row.has("sown_season"):
		return false
	var maximum := Garden.Catalog.base_yield(row.crop, row.get("sown_season","Xuân")) if stages else 0
	if row.has("fertilized"):
		if version < 23 or not row.fertilized is bool or not row.fertilized or row.crop in ["","tomato"]:
			return false
		if row.get("missed_days") == 0:
			maximum += 1
	if improved and stages > 0 and row.get("missed_days") == 0:
		maximum += 1
	if row.has("silt"):
		if row.crop == "":
			return false
		maximum += 1
	if not _integer(row.get("progress"), 0, stages) or not _integer(row.get("locked_yield"), 0, maximum):
		return false
	if row.crop == "tomato" and row.locked_yield == 0:
		if not _integer(row.get("ripe_at"), 1, utc + Session.Catalog.TOMATO_SECONDS) or not row.get("tended") is bool:
			return false
		if row.get("rest_seconds") != 0:
			return false
	elif row.has("ripe_at") or row.has("tended"):
		return false
	if version == 1:
		if row.has("care_day") or row.has("rest_seconds") or row.has("missed_days"):
			return false
	else:
		var growing: bool = row.crop != "" and row.locked_yield == 0
		if not _integer(row.get("rest_seconds"), 0, 14399 if growing else 0):
			return false
		if not _integer(row.get("care_day"), 0, day if row.progress > 0 else 0):
			return false
		if not _integer(row.get("missed_days"), 0, mini(2, mini(int(row.progress), int(row.care_day)))):
			return false
	if row.crop == "":
		return row.progress == 0 and row.locked_yield == 0 and not row.watered
	return row.tilled and (row.progress == stages) == (row.locked_yield > 0)
