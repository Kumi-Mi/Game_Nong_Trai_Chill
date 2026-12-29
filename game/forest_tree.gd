extends Node2D
## Hình cây trong Godot, không chứa thưởng hay tiến độ trồng.
const TreeState := preload("res://garden.gd").ForestTree
var _apples: Node2D
@onready var motion: AnimationPlayer = $Motion

func refresh(tree: TreeState) -> void:
	$Crown.region_rect.position.x = 32 if int(position.x / 16 + position.y / 8) % 3 == 0 else 0
	if tree.is_apple():
		$Crown.region_rect.position.x = 0
	if tree.fruit > 0 and not _apples:
		_apples = preload("res://apples.tscn").instantiate()
		$Crown.add_child(_apples)
	if _apples:
		_apples.visible = tree.fruit > 0
		for i in _apples.get_child_count():
			_apples.get_child(i).visible = i < tree.fruit
	var stump := tree.hits == TreeState.STUMP
	$Stump.visible = stump
	$Sprout.visible = tree.age < TreeState.DAY
	if stump and motion.current_animation == &"fall":
		return
	$Crown.visible = not stump and not $Sprout.visible
	if not $Crown.visible:
		motion.stop()
		return
	var size := 1.0 if tree.mature() else (0.75 if tree.age >= TreeState.DAY * 2 else 0.5)
	$Crown.scale = Vector2.ONE * size
	if not motion.is_playing():
		_start_sway()

func _start_sway() -> void:
	# Gió lan dọc hàng cây. Tính theo ô để bước 16 px không trùng chu kỳ.
	var delay := (position / 16.0).dot(Vector2(0.31, 0.17))
	motion.play(&"sway", 0.18)
	motion.seek(fposmod(-delay, motion.current_animation_length), true)

func strike() -> void:
	motion.play(&"fall" if $Stump.visible else &"hit")
	$Crown.visible = true
	motion.advance(0.0)

func advance(delta: float) -> void:
	if not $Crown.visible:
		return
	motion.advance(delta)
	if not motion.is_playing():
		if $Stump.visible:
			$Crown.hide()
		else:
			_start_sway()
