extends Node2D
## Dùng thời gian của phiên để chuyển khung, kể cả khi dừng giữa một bước.
const DIRECTIONS := {Vector2i.DOWN: "down", Vector2i.LEFT: "left", Vector2i.RIGHT: "right", Vector2i.UP: "up"}
@onready var body: AnimatedSprite2D = $Body
@onready var hat_y: float = $Hat.position.y
@onready var scarf_y: float = $Scarf.position.y

func pose(direction: Vector2i, walking: bool) -> void:
	var next := StringName(("walk_" if walking else "idle_") + DIRECTIONS[direction])
	if body.animation != next:
		body.animation = next
		body.set_frame_and_progress(0, 0.0)
		_accessories()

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
	$Hat.position.y = hat_y + bob
	$Scarf.position.y = scarf_y + bob
