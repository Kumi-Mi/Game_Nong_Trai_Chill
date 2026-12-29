extends RefCounted
const Session := preload("res://farm_session.gd")
const TOOLS := Session.Quick.TOOLS
var farm: Node
var bag: Control
var bars: Array
var sources := {}

func _init(controller: Node, inventory: Control, hud: Control) -> void:
	farm = controller
	bag = inventory
	bars = [hud,bag.get_node("Tools"),farm.kitchen.get_node("Shortcuts")]
	for i in Session.Recipes.COUNT:
		_source(farm.kitchen.get_node("Row%d" % i),"meal%d" % i)
	for i in TOOLS.size():
		var button: Button = bag.get_node("Palette/Slot%d" % (i+1))
		button.get_node("Key").hide()
		button.toggle_mode = false
		_source(button,TOOLS[i])
	for i in farm.BAG_ITEMS.size():
		_source(bag.get_node("Row%d/Pick" % i),farm.BAG_ITEMS[i])
	var compost: Label = bag.get_node("ItemsLabel")
	compost.mouse_filter = Control.MOUSE_FILTER_STOP
	_source(compost,"compost")
	for strip: Control in bars:
		for slot: Button in strip.get_children():
			if slot.get_index():
				if strip == bars[2]:
					slot.pressed.connect(farm.select_tool.bind(slot.get_index()))
				slot.set_drag_forwarding(Callable(),_can_drop,_drop.bind(slot.get_index()-1))

func _source(control: Control, key: String) -> void:
	sources[key] = control
	control.gui_input.connect(_choose.bind(key))
	control.set_drag_forwarding(_drag.bind(control,key),Callable(),Callable())

func _available(key: String) -> bool:
	if not farm.session.continuous:
		return false
	if key.begins_with("meal"):
		return farm.panel == farm.Kitchen.BAG and farm.session.meals.has(key.trim_prefix("meal"))
	if key == "compost":
		return bag._group == 3 and farm.session.trader.compost > 0
	return key in TOOLS or farm.session.items.has(key)

func _choose(event: InputEvent,key: String) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and event.double_click and _available(key):
		farm.assign_slot(key)

func _drag(_at: Vector2, control: Control, key: String) -> Variant:
	if not _available(key):
		return null
	var preview := Control.new()
	preview.add_child(_icon(key,Vector2(-8,-8)))
	control.set_drag_preview(preview)
	return key

func _can_drop(_at: Vector2, data: Variant) -> bool:
	return data is String and sources.has(data) and _available(data)

func _drop(_at: Vector2,key: String,index: int) -> void:
	farm.assign_slot(key,index)

func clear_at(point: Vector2) -> bool:
	for i in bars.size():
		var strip: Control = bars[i]
		if strip.is_visible_in_tree() and farm.panel == ["","Túi đồ",farm.Kitchen.BAG][i]:
			for slot: Button in strip.get_children():
				if slot.visible and slot.get_global_rect().has_point(point):
					farm.assign_slot("",slot.get_index()-1)
					return true
	return false

func title(key: String) -> String:
	if key.begins_with("meal"):
		var id := int(key.trim_prefix("meal"))
		return Session.Recipes.NAMES[Session.Recipes.recipe(id)] + " · " + Session.Recipes.GRADES[id%3]
	if key == "compost":
		return "Phân hữu cơ"
	return sources[key].tooltip_text if key != "" else ""

func _icon(key: String, at: Vector2) -> Sprite2D:
	var sprite: Sprite2D
	if key.begins_with("meal"):
		sprite = farm.get_node("Farmer/Bowl").duplicate()
		sprite.region_rect.position.x = 64 + 32 * Session.Recipes.recipe(int(key.trim_prefix("meal")))
		sprite.scale = Vector2.ONE * 0.5
	else:
		var source: Node = sources["forest_seed" if key == "compost" else key]
		sprite = source.get_node("Icon" if key in TOOLS else "../Icon").duplicate()
		sprite.scale = Vector2.ONE
		sprite.modulate = Color("8ada9e") if key == "compost" else Color.WHITE
	sprite.centered = false
	sprite.position = at
	sprite.name = "HeldItem"
	sprite.show()
	return sprite

func _display(parent: Node,key: String,at: Vector2,ratio := 1.0) -> void:
	if parent.get_meta(&"shown","") == key:
		return
	parent.set_meta(&"shown",key)
	var old := parent.get_node_or_null("HeldItem")
	if old:
		old.free()
	if key != "":
		var icon := _icon(key,at)
		icon.scale *= ratio
		parent.add_child(icon)

func refresh(header: Panel) -> void:
	bars[2].visible = farm.panel == farm.Kitchen.BAG
	for strip: Control in bars:
		for slot: Button in strip.get_children():
			var i := slot.get_index()
			slot.visible = i > 0
			if not i:
				continue
			var key: String = farm.session.quick.slots[i-1]
			slot.get_node("Icon").hide()
			slot.tooltip_text = title(key)
			slot.set_pressed_no_signal(key != "" and farm.selected == key)
			_display(slot,key,Vector2(10,6))
	var in_hand: String = farm.selected if farm.tool < 0 else ""
	_display(header,in_hand,Vector2(5,2))
	_display(farm.get_node("Farmer/Grip/Swing"),in_hand,Vector2(-4,-6),0.6)
	if in_hand != "":
		header.get_node("Hand").hide()
		header.get_node("Name").text = title(in_hand).split(" · ")[0].left(11)
	farm.get_node("Farmer")._equip()
