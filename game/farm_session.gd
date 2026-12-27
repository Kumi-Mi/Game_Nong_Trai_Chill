extends RefCounted
## Dữ liệu của một lượt chơi. Bên gọi cấp mốc UTC và nguồn số ngẫu nhiên.
const Garden := preload("res://garden.gd")
const TOOLS := ["Cuốc", "Bình tưới", "Cần tre"]

var garden := Garden.new()
var coins := 40
var items: Dictionary[StringName, int] = {&"carrot_seed": 2}
var day := 1
var minute_of_day := 6 * 60
var season := "Xuân"
var weather := "Trời êm"
var gate := &""
var bonus_fish := 0
var offline_seconds_used := 0
var last_utc: int
var random_int: Callable

func _init(start_utc: int, roll: Callable) -> void:
	last_utc = start_utc
	random_int = roll
