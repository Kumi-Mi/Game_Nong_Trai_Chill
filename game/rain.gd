extends Node2D
## Cùng nhịp với giờ chơi. Chỉ vẽ lại lớp mưa, không dùng nguồn ngẫu nhiên của phiên.
const MIST := Color("34558136")
const DROP := Color("d2f5ff93")
const GLINT := Color("e8ffffcd")
var _drops: Array[Vector2i] = []
var _frame := 0

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2409
	for i in 156:
		_drops.append(Vector2i(rng.randi_range(0,639), rng.randi_range(0,359)))

func advance(seconds: float) -> void:
	var frame := floori(seconds * 20.0)
	if frame != _frame:
		_frame = frame
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,640,360), MIST)
	for i in _drops.size():
		var start := _drops[i]
		var distance := _frame * (7 + i % 4)
		var x := posmod(start.x - (distance >> 2), 640)
		var y := (start.y + distance) % 360
		var length := 2 + i % 3
		draw_rect(Rect2(x+1,y-length,1,length), DROP)
		draw_rect(Rect2(x,y,1,length), GLINT if i % 3 == 0 else DROP)
		# Vòng gợn ngắn ở mặt mương phía đông.
		if start.x > 535:
			var age := (_frame + i) % 18
			if age < 6:
				var r := 1 + (age >> 1)
				draw_rect(Rect2(start.x-r,start.y,2*r,1), GLINT if age < 3 else DROP)
				draw_rect(Rect2(start.x-r-1,start.y-1,1,1), DROP)
				draw_rect(Rect2(start.x+r,start.y-1,1,1), DROP)
