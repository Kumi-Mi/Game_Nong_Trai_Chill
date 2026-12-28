extends Node2D
## Hình cây trong Godot, không chứa thưởng hay tiến độ trồng.
const TreeState := preload("res://garden.gd").ForestTree
@onready var motion: AnimationPlayer = $Motion

func refresh(tree: TreeState) -> void:
	$Crown.region_rect.position.x = 32 if int(position.x / 16 + position.y / 8) % 3 == 0 else 0
	var stump := tree.hits == TreeState.STUMP
	$Stump.visible = stump
	$Sprout.visible = tree.age < TreeState.DAY
	$Crown.visible = not stump and not $Sprout.visible
	if not $Crown.visible:
		motion.stop()
		return
	var size := 1.0 if tree.mature() else (0.75 if tree.age >= TreeState.DAY * 2 else 0.5)
	$Crown.scale = Vector2.ONE * size
	if motion.current_animation != &"sway":
		motion.play(&"sway")
		motion.advance(fmod(position.x + position.y * 0.3, 4.0))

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
			motion.play(&"sway")
