extends Node2D
## Dây câu nối với đầu cần của nhân vật. Thời gian thuộc lượt chơi, không chạy riêng khi dừng.
const Cast := preload("res://fishing_cast.gd")
const Garden := preload("res://garden.gd")
var _start := Vector2.ZERO
var _approach := Vector2.ZERO

func begin(line: Cast, tip: Vector2) -> void:
	_start = tip
	var p := line.water
	if line.field:
		_approach = Vector2(6 if p.x < Garden.BANK.x * 16 else -6, 2)
	else:
		_approach = Vector2.ZERO
		for offset: Vector2 in [Vector2(39,7), Vector2(-40,-6), Vector2(19,-26), Vector2(-18,25)]:
			if Garden.open_water(p + offset) and Garden.open_water(p + offset * 0.5):
				_approach = offset
				break
	show()
	$Catch.hide()
	update_cast(line, tip)

func update_cast(line: Cast, tip: Vector2) -> void:
	var t := line.elapsed
	var remaining := line.wait_seconds - t
	var flight := clampf(t / 0.46, 0.0, 1.0)
	var point := _start.lerp(line.water, flight)
	point.y -= sin(PI * flight) * 22.0
	var nibble := 0.0
	$Shadow.visible = remaining <= 1.45
	$Alert.visible = line.biting
	$Alert.position = line.water + Vector2(0, -19.0 + roundf(1.5 * sin(t * 12.0)))
	if $Shadow.visible:
		# Ba nhịp chạm mồi trước cửa sổ giật. Chỉ cú cuối làm phao chìm hẳn.
		nibble = pow(maxf(0.0, sin(remaining * TAU * 3.0)), 3.0) if remaining < 1.0 else 0.0
		var distance := clampf((remaining - 0.85) / 0.60, 0.0, 1.0)
		var offset := _approach * distance + _approach.normalized() * (1.0 - distance) * (7.0 - 5.0 * nibble)
		$Shadow.position = line.water + offset
		$Shadow.flip_h = _approach.x < 0
		$Shadow.modulate.a = minf(1.0, (1.45 - remaining) * 4.0)
	if flight == 1.0:
		point.y += 7.0 if line.biting else (sin(t * 5.0) + nibble * 3.0)
	$Float/Water.visible = flight == 1.0 and not line.biting
	$Float/Water.scale.x = 1.0 + nibble * 0.45
	$Float/Water.position.x = -7.0 * $Float/Water.scale.x
	$Float.modulate.a = 0.32 if line.biting else 1.0
	# Gợn khi phao đáp, khi cá nhấp mồi và một vòng lớn khi cắn.
	var age := t - 0.46
	var duration := 0.48
	if line.biting:
		age = -remaining
		duration = 0.72
	elif remaining <= 1.0:
		age = fposmod(1.0 - remaining, 1.0 / 3.0)
		duration = 0.32
	$Ripple.visible = age >= 0 and age < duration
	if $Ripple.visible:
		var phase := age / duration
		$Ripple.position = line.water
		$Ripple.scale = Vector2.ONE * (0.5 + phase * (1.2 if line.biting else 0.55))
		$Ripple.modulate.a = 1.0 - phase
	_connect_line(tip, point)

func retrieve(result: StringName) -> void:
	_start = $Float.position
	$Alert.hide()
	$Shadow.hide()
	$Ripple.hide()
	$Float/Water.hide()
	$Float.modulate.a = 1.0
	var index := preload("res://fish_book.gd").SPECIES.find(result)
	$Catch.visible = index >= 0
	if index >= 0:
		$Catch.texture = preload("res://art/details.png") if index < 2 else preload("res://art/river_fish.svg")
		$Catch.region_rect.position.x = 216 + 16 * index if index < 2 else 16 * (index - 2)
	$Catch.position = _start

func pull(tip: Vector2, progress: float) -> void:
	var point := _start.lerp(tip, progress)
	point.y -= 17.0 * sin(PI * progress)
	$Catch.position = point + Vector2(0,4)
	$Catch.rotation = sin(progress * 19.0) * 0.38
	_connect_line(tip, point)

func _connect_line(tip: Vector2, point: Vector2) -> void:
	$Float.position = point.round()
	$Line.points = PackedVector2Array([tip, tip.lerp(point, 0.5) + Vector2(0,3), point + Vector2(0,-7)])
