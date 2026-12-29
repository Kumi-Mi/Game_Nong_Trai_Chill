extends RefCounted
## Luật câu và dấu mốc của một vườn. Thứ tự trùng với bốn dòng trong sổ.
const Calendar := preload("res://calendar.gd")
const SPECIES := [&"perch", &"crucian", &"carp", &"snakehead"]
const SEASONS := ["Xuân", "Đông", "Thu", "Hạ"]
const START := [960,600,960,360]
const END := [1200,960,1200,600]
const WATER := ["Ruộng ngập","Trời rét","Mưa lớn","Cầu tre khi hạn"]
const ZONES := {"pier":"Cầu tre", "lake":"Bờ hồ", "field":"Ruộng ngập"}
const UNLOCK := 2

const Cast := preload("res://fishing_cast.gd")
var stats := {}
var first := {}
var pinned := &""

func weights(day: int, minute: int, weather: String, zone: String) -> Array[int]:
	var water := [zone == "field",weather == Calendar.COLD,weather == Calendar.RAIN,zone == "pier" and weather == Calendar.DROUGHT]
	var values: Array[int] = []
	var season := Calendar.season(day)
	for i in SPECIES.size():
		var score := 1 + 2 * int(season == SEASONS[i]) + 2 * int(_in_window(i,minute)) + 2 * int(water[i])
		values.append(0 if zone == "field" and SPECIES[i] == &"snakehead" else score)
	return values

func draw(day: int, minute: int, weather: String, zone: String, roll: Callable) -> StringName:
	var values := weights(day,minute,weather,zone)
	var total := 0
	for weight in values:
		total += weight
	var ticket: int = roll.call(0,total-1)
	for i in values.size():
		ticket -= values[i]
		if ticket < 0:
			return SPECIES[i]
	return &""

func record(fish: StringName, day: int, minute: int, weather: String, zone: String) -> void:
	if not first.has(fish):
		first[String(fish)] = {"day":day, "minute":minute, "weather":weather, "zone":zone}

func record_cast(cast: Cast, day: int, weather: String) -> void:
	record(cast.fish,day,cast.minute,weather,cast.zone)
	var row: Dictionary = stats.get(cast.fish,{"large":0,"rare":0})
	row.large = int(row.large) + int(bool(cast.grade & Cast.LARGE))
	row.rare = int(row.rare) + int(bool(cast.grade & Cast.RARE))
	row.grade = cast.grade
	row.zone = cast.zone
	row.day = day
	row.minute = cast.minute
	stats[String(cast.fish)] = row

func toggle(fish: StringName) -> bool:
	if first.size() < UNLOCK or not first.has(fish):
		return false
	pinned = &"" if pinned == fish else fish
	return true

func _in_window(i: int, minute: int) -> bool:
	return START[i] <= minute and minute < END[i]

func window(fish: StringName, minute: int, compact := false) -> String:
	var i := SPECIES.find(fish)
	if _in_window(i,minute):
		return ("Đến " if compact else "Đang thuận giờ đến ") + clock(END[i])
	if minute >= END[i]:
		return ("Mai " if compact else "Ngày mai ") + hours(i)
	return ("" if compact else "Hôm nay ") + hours(i)

static func hours(i: int) -> String:
	return clock(START[i]) + "–" + clock(END[i])

static func clock(minute: int) -> String:
	return "%02d:%02d" % [floori(minute/60.0),minute%60]
