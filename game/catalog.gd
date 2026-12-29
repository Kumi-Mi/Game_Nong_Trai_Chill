extends RefCounted
## Dữ liệu dùng chung cho luống, giao dịch và giao diện.
const TOMATO_SECONDS := 120
const ORCHARD := [&"apple_tree", &"apple"]
const EXTRA := [&"rice",&"melon",&"grape",&"rice_seed",&"melon_seed",&"grape_seed",&"catfish",&"silver_carp"]
const NAMES := {
	&"rice":"Lúa", &"melon":"Dưa hấu", &"grape":"Nho", &"catfish":"Cá trê", &"silver_carp":"Cá mè",
	&"rice_seed":"Hạt lúa", &"melon_seed":"Hạt dưa hấu", &"grape_seed":"Hạt nho",
	&"apple_tree": "Cây táo", &"apple": "Táo",
	&"forest_seed": "Hạt rừng",
	&"carp": "Cá chép", &"snakehead": "Cá lóc",
	&"tomato": "Cà chua", &"tomato_seed": "Hạt cà chua",
	&"carrot": "Cà rốt", &"cabbage": "Bắp cải", &"corn": "Ngô", &"pumpkin": "Bí đỏ",
	&"perch": "Cá rô", &"crucian": "Cá diếc", &"carrot_seed": "Hạt cà rốt",
	&"cabbage_seed": "Hạt bắp cải", &"corn_seed": "Hạt ngô", &"pumpkin_seed": "Hạt bí đỏ"
}
const STAGES := {&"rice": 2, &"melon": 3, &"grape": 3, &"tomato": 1, &"carrot": 1, &"cabbage": 2, &"corn": 2, &"pumpkin": 3}
const SEASON := {&"rice": "Xuân", &"melon": "Hạ", &"grape": "Thu", &"tomato": "Hạ", &"carrot": "Xuân", &"cabbage": "Đông", &"corn": "Hạ", &"pumpkin": "Thu"}
const UNITS := {&"rice": "bó", &"melon": "quả", &"grape": "chùm", &"tomato": "quả", &"carrot": "củ", &"cabbage": "bắp", &"corn": "bắp", &"pumpkin": "quả"}
const SPRITE_Y := {&"rice": 0, &"melon": 16, &"grape": 32, &"tomato": 16, &"carrot": 0, &"cabbage": 96, &"corn": 32, &"pumpkin": 64}
const BUY := {&"rice_seed": 12, &"melon_seed": 25, &"grape_seed": 32, &"apple_tree": 30, &"forest_seed": 5, &"tomato_seed": 3, &"carrot_seed": 8, &"cabbage_seed": 14, &"corn_seed": 16, &"pumpkin_seed": 24}
const SEEDS := {&"rice_seed": &"rice", &"melon_seed": &"melon", &"grape_seed": &"grape", &"tomato_seed": &"tomato", &"carrot_seed": &"carrot", &"cabbage_seed": &"cabbage", &"corn_seed": &"corn", &"pumpkin_seed": &"pumpkin"}
const SELL := {&"rice": 9, &"melon": 21, &"grape": 13, &"catfish": 8, &"silver_carp": 8, &"apple": 3, &"carp": 8, &"snakehead": 8, &"tomato": 2, &"carrot": 6, &"cabbage": 11, &"perch": 8, &"crucian": 8, &"corn": 12, &"pumpkin": 22}
const INITIAL_GOODS := [&"corn", &"pumpkin", &"corn_seed", &"pumpkin_seed", &"tomato", &"tomato_seed", &"carp", &"snakehead"]

const NEW_GOODS := INITIAL_GOODS + EXTRA

static func plants(crop: StringName) -> Texture2D:
	return preload("res://art/harvest.svg") if crop in EXTRA else preload("res://art/plants.png")

static func base_yield(crop: StringName, season: String) -> int:
	return 2 + int(SEASON[crop] == season)
