extends SceneTree
## Kiểm tra cả dữ liệu trên đĩa trước _ready và liên kết lúc chạy.
const FARM := preload("res://farm.tscn")
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if not ok:
		printerr("FAIL ", message)
		failed += 1

func _run() -> void:
	var scene := FARM.instantiate()
	for path in ["Ground", "Farmer", "Screen/Overlay"]:
		check(scene.get_node(path).scene_file_path != "", "Cần scene con " + path)
	for path in ["Ground/Terrain", "Ground/Paths", "Ground/Water"]:
		var layer := scene.get_node_or_null(path) as TileMapLayer
		check(layer != null and layer.tile_set != null and not layer.get_used_cells().is_empty(), "Cần lớp đã tô " + path)
	for path in ["Ground/Forest", "Ground/Flowers", "Ground/Pond"]:
		var group := scene.get_node_or_null(path)
		check(group != null and group.get_child_count() > 1, "Chọn được từng vật trong " + path)
	check(scene.has_node("Screen/Rain"), "Có lớp mưa ngay trong cây scene")
	check(scene.get_node_or_null("Ground/Ambience") is AnimationPlayer, "Chỉnh chuyển động cảnh bằng timeline")
	check(scene.get_node_or_null("Screen/Overlay/HUD/Clock/Time") is Label, "Chỉnh giờ bằng Label")
	for page in ["Bag", "Shop", "Home", "Gate", "Seeds", "Results", "Trials", "Message", "Save"]:
		check(scene.get_node_or_null("Screen/Overlay/Dialogs/" + page) is Panel, "Chỉnh panel " + page)
	var terrain: TileMapLayer = scene.get_node_or_null("Ground/Terrain")
	if terrain:
		check(terrain.tile_set.resource_path == "res://art/farm_tiles.tres", "Dùng chung TileSet ngoài scene")
	var body := scene.get_node_or_null("Farmer/Body") as AnimatedSprite2D
	check(body != null, "Nhân vật có SpriteFrames")
	if failed == 0:
		var fish: Sprite2D = scene.get_node("Ground/Fish").get_child(0)
		var pixels := fish.texture.get_image().get_region(Rect2i(fish.region_rect))
		check(pixels.get_used_rect().has_area(), "Bóng cá phải có điểm ảnh trong vùng sprite")
		scene.get_node("Screen/Overlay/Dialogs/Shop").show()
		for dir in ["up", "down", "left", "right", "up_left", "up_right", "down_left", "down_right"]:
			for mode in ["idle_", "walk_"]:
				check(body.sprite_frames.has_animation(mode + dir) and body.sprite_frames.get_frame_count(mode + dir) >= 4, "Đủ khung " + mode + dir)
		var temp := DirAccess.create_temp("chill-editor")
		scene.session.continuous = false
		scene.save_dir = temp.get_current_dir()
		var paths: TileMapLayer = scene.get_node("Ground/Paths")
		paths.erase_cell(Vector2i(12,11))
		var tree: Node2D = scene.get_node("Ground/Forest").get_child(0)
		check(not tree.has_meta("_edit_group_"), "Không phủ biểu tượng nhóm lên từng cây trong editor")
		tree.position += Vector2(16,0)
		var edited := tree.position
		root.add_child(scene)
		check(not scene.get_node("Screen/Overlay/Dialogs/Shop").visible, "Tắt bảng đang xem thử khi vào game")
		scene.set_physics_process(false)
		scene._physics_process(0.8)
		check(body.animation == &"idle_up" and body.frame != 0, "Đứng yên vẫn cử động")
		var clock: Label = scene.get_node("Screen/Overlay/HUD/Clock/Time")
		await process_frame
		await process_frame
		check(clock.text == "06:01", "Đồng hồ nhận phút thực của phiên")
		scene._step(Vector2i.RIGHT)
		scene._physics_process(0.15)
		check(body.animation == &"walk_right" and body.frame != 0, "Đổi hoạt ảnh đi phải")
		var frame := body.frame
		var pos: Vector2 = scene.get_node("Farmer").position
		var timeline: AnimationPlayer = scene.get_node("Ground/Ambience")
		var t := timeline.current_animation_position
		check(t > 0.0, "Chuyển động môi trường đang chạy")
		scene.panel = "Túi đồ"
		scene._refresh()
		check(scene.get_node("Screen/Overlay/Dialogs/Bag").is_visible_in_tree(), "Đúng panel túi")
		scene._physics_process(0.5)
		check(body.frame == frame and scene.get_node("Farmer").position == pos and timeline.current_animation_position == t, "Túi dừng mọi hoạt ảnh")
		scene.panel = ""
		scene._physics_process(0.1)
		check(scene.cell == Vector2i(9,8) and body.animation == &"idle_right", "Bước vẫn mất đúng 0,25 giây")
		scene._physics_process(720.0)
		check(scene.get_node("Ground/Plots/Plot_16_13/Crop").region_rect.position == Vector2(32,96), "Bắp cải 1/2 sau đổi ngày")
		check(paths.get_cell_source_id(Vector2i(12,11)) == -1 and tree.position == edited, "Không dựng lại đè sửa đổi khi đổi ngày")
	scene.free()
	print("EDITOR failed=", failed)
	quit(1 if failed else 0)
