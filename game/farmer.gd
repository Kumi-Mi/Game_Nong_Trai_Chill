extends Node2D
## Dùng thời gian của phiên để chuyển khung, kể cả khi dừng giữa một bước.
const DIRECTIONS := {
	Vector2i.DOWN: "down", Vector2i.LEFT: "left", Vector2i.RIGHT: "right", Vector2i.UP: "up",
	Vector2i(-1,-1): "up_left", Vector2i(1,-1): "up_right",
	Vector2i(-1,1): "down_left", Vector2i(1,1): "down_right"
}
@onready var body: AnimatedSprite2D = $Body
@onready var hat_y: float = $Hat.position.y
@onready var scarf_y: float = $Scarf.position.y
@onready var hat_x: float = $Hat.position.x
@onready var scarf_x: float = $Scarf.position.x

@onready var actions: AnimationPlayer = $Actions
var action: StringName = &""
var elapsed := 0.0
var _held_tool := -1
var _direction := Vector2i.UP

func _ready() -> void:
	actions.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL

func pose(direction: Vector2i, walking: bool, tool: int) -> void:
	_direction = direction
	if tool != _held_tool:
		stop_action()
		_held_tool = tool
		if tool >= 0:
			perform(&"equip")
	_equip()
	if action == &"eat":
		direction = Vector2i.DOWN
	var next := StringName(("walk_" if walking else "idle_") + DIRECTIONS[direction])
	if body.animation != next:
		body.animation = next
		body.set_frame_and_progress(0, 0.0)
		_accessories()

func _equip() -> void:
	$Bowl.visible = action == &"eat"
	if $Bowl.visible:
		$Grip.hide()
		return
	var picking := action in [&"sow", &"harvest", &"cover", &"plant_tree", &"uproot"]
	var item := get_node_or_null("Grip/Swing/HeldItem") as Sprite2D
	if item:
		item.visible = not picking
	$Grip.visible = _held_tool >= 0 or picking or item != null
	$Grip/Swing/Hoe.visible = _held_tool == 0 and not picking
	$Grip/Swing/Water.visible = _held_tool == 1 and not picking
	$Grip/Swing/Rod.visible = _held_tool == 2 and not picking
	$Grip/Swing/Rake.visible = _held_tool == 3 and not picking
	$Grip/Swing/Axe.visible = _held_tool == 4 and not picking
	$Grip/Swing/Fence.visible = _held_tool == 5
	var left := _direction.x < 0
	$Grip.position = Vector2(2 if left else 13, 4 if _direction.y < 0 else 7)
	$Grip.scale.x = -1 if left else 1
	$Grip.rotation = 0.0
	if picking or action in [&"hoe", &"water", &"rake", &"fill", &"chop"]:
		$Grip.rotation = _direction.y * (-0.78 if left else 0.78 if _direction.x else 1.38)
		if _direction.y != 0 and not _direction.x:
			$Grip.position.x = 10
	$Impact.position = Vector2(8,8) + Vector2(_direction) * 16.0

func aim_drops(center: Vector2i, cells: Array[Vector2i]) -> void:
	var sides := preload("res://garden.gd").water_span(center, _direction)
	$Impact/Drops/Center.visible = center in cells
	$Impact/Drops/Minus.visible = sides[0] in cells
	$Impact/Drops/Plus.visible = sides[1] in cells
	$Impact/Drops/Minus.position = (sides[0] - center) * 16
	$Impact/Drops/Plus.position = (sides[1] - center) * 16

func perform(name: StringName, crop: StringName = &"") -> void:
	stop_action()
	action = name
	var apple := crop == &"apple"
	$Impact/Produce.texture = preload("res://art/apple.svg") if apple else preload("res://catalog.gd").plants(crop)
	$Impact/Produce.region_rect.position = Vector2.ZERO if apple else Vector2(48, preload("res://catalog.gd").SPRITE_Y.get(crop, 0))
	$Impact/Sprout.region_rect.position.y = $Impact/Produce.region_rect.position.y
	_equip()
	actions.play(name)
	actions.seek(0.0, true)

func stop_action() -> void:
	if action == &"":
		return
	actions.play(&"RESET")
	actions.advance(0.0)
	actions.stop()
	_lean(0.0)
	_scatter(0.0)
	elapsed = 0.0
	action = &""
	_equip()

## Trả tên động tác đúng một lần khi vượt mốc contact của clip.
func advance_action(delta: float) -> StringName:
	if action == &"":
		return &""
	var clip := actions.get_animation(action)
	var hit: StringName = &""
	var before := elapsed
	elapsed += delta
	if clip.has_marker(&"contact"):
		var at := clip.get_marker_time(&"contact")
		if before < at and elapsed >= at:
			hit = action
	actions.advance(delta)
	if clip.has_marker(&"contact"):
		# Dùng nhịp cúi người trên timeline để lấy đà rồi dồn trọng tâm.
		_lean(body.position.y + 8.0)
		var contact := clip.get_marker_time(&"contact")
		if elapsed >= contact:
			_scatter(clampf((elapsed - contact) / (clip.length - contact), 0.0, 1.0))
	if elapsed >= clip.length:
		stop_action()
	return hit

func _lean(amount: float) -> void:
	var reach := _direction.x * amount
	body.skew = reach / 24.0
	body.position.x = reach
	$Hat.position.x = hat_x + reach
	$Scarf.position.x = scarf_x + reach * 0.4
	$Hat.rotation = reach * 0.025

func _scatter(progress: float) -> void:
	var spread := 1.0 - (1.0 - progress) ** 2
	var fade := 1.0 - smoothstep(0.58, 1.0, progress)
	if action == &"water":
		for drops in $Impact/Drops.get_children():
			drops.scale = Vector2(0.55 + spread * 0.65, 1.0 - spread * 0.38) if progress > 0 else Vector2.ONE
		$Impact/Drops.modulate.a = fade
	elif action in [&"hoe", &"rake", &"fill", &"chop"]:
		var wood := action == &"chop"
		$Impact/Soil.scale = Vector2(0.4 + spread, 0.6 if wood else 1.0) if progress > 0 else Vector2.ONE
		$Impact/Soil.modulate.a = fade
		$Impact/Soil.rotation = _direction.x * spread * 0.55 if wood else 0.0

func rod_tip() -> Vector2:
	return $Grip/Swing/Rod/Tip.global_position

func advance(delta: float) -> void:
	var frames := body.sprite_frames
	var clip := body.animation
	var count := frames.get_frame_count(clip)
	if count == 0:
		return
	var frame := body.frame
	var duration := frames.get_frame_duration(clip, frame)
	var elapsed := body.frame_progress * duration + delta * frames.get_animation_speed(clip)
	while elapsed >= duration:
		elapsed -= duration
		frame = (frame + 1) % count
		duration = frames.get_frame_duration(clip, frame)
	body.set_frame_and_progress(frame, elapsed / duration)
	_accessories()

func _accessories() -> void:
	var bob := -int(body.frame % 2 == 1) if body.animation.begins_with("walk_") else int(body.frame >= 2)
	if action != &"":
		bob = roundi($Body.position.y + 8)
	$Hat.position.y = hat_y + bob
	$Scarf.position.y = scarf_y + bob
	if action == &"":
		$Grip.position.y = (4 if _direction.y < 0 else 7) + bob
