extends Node2D
## Một bước chiếm 1/4 giây. Khi đang bước không có đích tương tác.
const Garden := preload("res://garden.gd")
const FarmSession := preload("res://farm_session.gd")
const DIRECTIONS := {
	&"walk_up": Vector2i.UP, &"walk_right": Vector2i.RIGHT,
	&"walk_down": Vector2i.DOWN, &"walk_left": Vector2i.LEFT
}
const STEP := 0.25

var _rng := RandomNumberGenerator.new()
var session := FarmSession.new(int(Time.get_unix_time_from_system()), _rng.randi_range)
var board: Garden:
	get:
		return session.garden
var cell := Garden.HOME + Vector2i.DOWN
var facing := Vector2i.UP
var tool := 0
var panel := ""
var _held: Array[Vector2i] = []
var _remaining := 0.0
var _leg := 0

func _ready() -> void:
	$Farmer.position = cell * 16
	_refresh()

func target() -> String:
	if _remaining > 0 or panel != "":
		return ""
	return board.targets.get(cell + facing, "")

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_held.clear()

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or event.is_echo():
		return
	if not event.is_pressed():
		for action: StringName in DIRECTIONS:
			if event.is_action_released(action):
				_held.erase(DIRECTIONS[action])
		return
	get_viewport().set_input_as_handled()
	if panel != "":
		if event.is_action_pressed("back") or event.is_action_pressed("confirm") or event.is_action_pressed("interact") or (panel == "Túi đồ" and event.is_action_pressed("bag")):
			panel = ""
			_refresh()
		return
	for action: StringName in DIRECTIONS:
		if event.is_action_pressed(action):
			var dir: Vector2i = DIRECTIONS[action]
			_held.erase(dir)
			_held.push_back(dir)
			if _remaining <= 0:
				_step(dir)
			return
	if event.is_action_pressed("back"):
		panel = "Tạm dừng"
	elif event.is_action_pressed("bag"):
		panel = "Túi đồ"
	elif event.is_action_pressed("hoe"):
		tool = 0
	elif event.is_action_pressed("water"):
		tool = 1
	elif event.is_action_pressed("rod"):
		tool = 2
	elif event.is_action_pressed("interact") or event.is_action_pressed("use_tool"):
		if target() != "":
			panel = target()
	if panel != "":
		_held.clear()
	_refresh()

func _physics_process(delta: float) -> void:
	if panel != "" or _remaining <= 0:
		return
	_remaining = maxf(0, _remaining - delta)
	var progress := 1.0 - _remaining / STEP
	$Farmer.position = (Vector2(cell) * 16.0 - Vector2(facing) * (1.0 - progress) * 16.0).round()
	if _remaining < 0.00001:
		_remaining = 0.0
		if not _held.is_empty():
			_step(_held.back())
		else:
			_refresh()
	else:
		$Farmer.pose(facing, 4 + (_leg + int(progress * 2.0)) % 4)

func _step(dir: Vector2i) -> void:
	facing = dir
	if board.can_walk(cell + dir):
		cell += dir
		_remaining = STEP
		_leg = (_leg + 2) % 4
	_refresh()

func _refresh() -> void:
	$Farmer.pose(facing, 0 if _remaining <= 0 else 4 + _leg)
	$Overlay.queue_redraw()
