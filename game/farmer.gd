extends Node2D
const SHEET := preload("res://art/farmer.png")
const ROWS := {Vector2i.DOWN: 0, Vector2i.LEFT: 1, Vector2i.RIGHT: 2, Vector2i.UP: 3}
var _row := 0
var _frame := 0

func pose(direction: Vector2i, frame: int) -> void:
	var row: int = ROWS[direction]
	if _row == row and _frame == frame:
		return
	_row = row
	_frame = frame
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(1,13,14,3), Color("192c3b66"))
	draw_texture_rect_region(SHEET, Rect2(0,-8,16,24), Rect2(_frame*16,_row*24,16,24))
	# Nón lá và khăn quàng dùng chung cho cả bốn hướng.
	var y := -9 if _frame in [5, 7] else -10
	for i in 7:
		draw_rect(Rect2(7-i,y+i,2+i*2,1), Color("593331"))
		if i > 0:
			draw_rect(Rect2(8-i,y+i,i,1), Color("ffeb9d"))
			draw_rect(Rect2(8,y+i,i,1), Color("e5a753"))
	draw_rect(Rect2(-1,y+7,18,2), Color("61312d"))
	draw_rect(Rect2(0,y+7,16,1), Color("f7cb69"))
	draw_rect(Rect2(4,5,8,2), Color("b33935"))
	draw_rect(Rect2(4,5,5,1), Color("ff8761"))
	draw_rect(Rect2(5,7,6,4), Color("255c62"))
	draw_rect(Rect2(6,7,4,3), Color("398384"))
