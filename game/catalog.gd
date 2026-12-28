extends RefCounted
## Dữ liệu dùng chung cho luống, giao dịch và giao diện.
const NAMES := {
	&"carrot": "Cà rốt", &"cabbage": "Bắp cải", &"corn": "Ngô", &"pumpkin": "Bí đỏ",
	&"perch": "Cá rô", &"crucian": "Cá diếc", &"carrot_seed": "Hạt cà rốt",
	&"cabbage_seed": "Hạt bắp cải", &"corn_seed": "Hạt ngô", &"pumpkin_seed": "Hạt bí đỏ"
}
const STAGES := {&"carrot": 1, &"cabbage": 2, &"corn": 2, &"pumpkin": 3}
const SEASON := {&"carrot": "Xuân", &"cabbage": "Đông", &"corn": "Hạ", &"pumpkin": "Thu"}
const UNITS := {&"carrot": "củ", &"cabbage": "bắp", &"corn": "bắp", &"pumpkin": "quả"}
const SPRITE_Y := {&"carrot": 0, &"cabbage": 96, &"corn": 32, &"pumpkin": 64}
const BUY := {&"carrot_seed": 8, &"cabbage_seed": 14, &"corn_seed": 16, &"pumpkin_seed": 24}
const SEEDS := {&"carrot_seed": &"carrot", &"cabbage_seed": &"cabbage", &"corn_seed": &"corn", &"pumpkin_seed": &"pumpkin"}
const SELL := {&"carrot": 6, &"cabbage": 11, &"perch": 8, &"crucian": 8, &"corn": 12, &"pumpkin": 22}
const NEW_GOODS := [&"corn", &"pumpkin", &"corn_seed", &"pumpkin_seed"]

static func base_yield(crop: StringName, season: String) -> int:
	return 2 + int(SEASON[crop] == season)
