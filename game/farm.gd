extends Node2D
## Một bước chiếm 1/4 giây. Khi đang bước không có đích tương tác.
const Garden := preload("res://garden.gd")
const FarmSession := preload("res://farm_session.gd")
const DIRECTIONS := {
	&"walk_up": Vector2i.UP, &"walk_right": Vector2i.RIGHT,
	&"walk_down": Vector2i.DOWN, &"walk_left": Vector2i.LEFT
}
const STEP := 0.25
const GOODS := [&"carrot", &"cabbage", &"perch", &"crucian", &"carrot_seed", &"cabbage_seed"]
const NAMES := {
	&"carrot": "Cà rốt", &"cabbage": "Bắp cải", &"perch": "Cá rô", &"crucian": "Cá diếc",
	&"carrot_seed": "Hạt cà rốt", &"cabbage_seed": "Hạt bắp cải"
}

var _rng := RandomNumberGenerator.new()
var session := FarmSession.new(int(Time.get_unix_time_from_system()), _rng.randi_range)
var board: Garden:
	get:
		return session.garden
var cell := Garden.HOME + Vector2i.DOWN
var facing := Vector2i.UP
var tool := 0
var panel := ""
var market_row := -1
var quantity := 1
var notice := ""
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
		if market_row >= 0:
			_market_input(event)
			_refresh()
		elif event.is_action_pressed("back") or event.is_action_pressed("confirm") or event.is_action_pressed("interact") or (panel == "Túi đồ" and event.is_action_pressed("bag")):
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
			if event.is_action_pressed("interact"):
				_interact(cell + facing)
	if panel != "":
		_held.clear()
		notice = ""
	_refresh()

func _interact(p: Vector2i) -> void:
	if p == Garden.MARKET:
		market_row = 0
		quantity = 1
	elif board.plots.has(p):
		var crop := board.plots[p].crop
		var amount := session.harvest(p)
		if amount > 0:
			panel = ""
			notice = "Đã thu   ·   %s  ×  %d" % [NAMES[crop], amount]
			$Ground.queue_redraw()

func _market_input(event: InputEventKey) -> void:
	if event.is_action_pressed("back"):
		panel = ""
		market_row = -1
	elif event.is_action_pressed("walk_up") or event.is_action_pressed("walk_down"):
		var step := -1 if event.is_action_pressed("walk_up") else 1
		market_row = posmod(market_row + step, GOODS.size())
		quantity = 1
	elif event.is_action_pressed("walk_left"):
		quantity = maxi(1, quantity - 1)
	elif event.is_action_pressed("walk_right"):
		quantity += 1
	elif event.is_action_pressed("confirm"):
		var item: StringName = GOODS[market_row]
		var buying := FarmSession.BUY.has(item)
		var success := session.buy(item, quantity) if buying else session.sell(item, quantity)
		if success:
			notice = "%s   ·   %s  ×  %d   ·   Còn %d xu" % [
				"Đã mua" if buying else "Đã bán", NAMES[item], quantity, session.coins]
			panel = ""
			market_row = -1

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
	notice = ""
	facing = dir
	if board.can_walk(cell + dir):
		cell += dir
		_remaining = STEP
		_leg = (_leg + 2) % 4
	_refresh()

func _refresh() -> void:
	$Farmer.pose(facing, 0 if _remaining <= 0 else 4 + _leg)
	$Overlay.queue_redraw()
