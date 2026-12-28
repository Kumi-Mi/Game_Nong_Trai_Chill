extends Control
## Bảng chỉ gửi lựa chọn. Cảnh vườn sở hữu phiên và kho lưu.
signal start_requested(fresh: bool)

var _can_continue := false
var _can_start := false
var _confirming := false
var _summary := ""
@onready var resume: Button = $Card/Continue
@onready var fresh: Button = $Card/New
@onready var _main_keys: String = $Card/Keys.text

func _ready() -> void:
	resume.pressed.connect(_choose.bind(resume))
	fresh.pressed.connect(_choose.bind(fresh))

func open(mode: StringName, summary: String) -> void:
	_can_continue = mode in [&"ready", &"recover", &"damaged"]
	_can_start = mode in [&"empty", &"ready"]
	_summary = summary
	show()
	_main()

func _main() -> void:
	_confirming = false
	$Card/Title.text = "Nông Trại Chill"
	$Card/Detail.text = _summary
	$Card/Keys.text = _main_keys
	resume.text = "Tiếp tục"
	fresh.text = "Chơi mới"
	resume.disabled = not _can_continue
	fresh.disabled = not _can_start
	if _can_continue:
		resume.grab_focus()
	elif _can_start:
		fresh.grab_focus()

func _choose(button: Button) -> void:
	if button.disabled:
		return
	if _confirming:
		if button == resume:
			start_requested.emit(true)
		else:
			_main()
	elif button == resume:
		start_requested.emit(false)
	elif _can_continue:
		_confirm_reset()
	else:
		start_requested.emit(true)

func _confirm_reset() -> void:
	_confirming = true
	$Card/Title.text = "Chơi lại từ đầu?"
	$Card/Detail.text = "Vườn thử P1b hiện tại sẽ được thay thế."
	$Card/Keys.text = "W/S   Chọn      Enter   Đồng ý      Esc   Hủy"
	resume.text = "Xác nhận chơi mới"
	fresh.text = "Hủy"
	fresh.grab_focus()

func show_error() -> void:
	_main()
	$Card/Detail.text = "Chưa ghi được vườn. Hãy thử lại."

func handle_key(event: InputEventKey) -> void:
	if not event.pressed or event.echo:
		return
	if event.is_action_pressed("back"):
		if _confirming:
			_main()
		else:
			get_tree().quit()
	elif event.is_action_pressed("walk_up") or event.is_action_pressed("walk_down"):
		if not resume.disabled and not fresh.disabled:
			if resume.has_focus():
				fresh.grab_focus()
			else:
				resume.grab_focus()
	elif event.is_action_pressed("confirm") or event.is_action_pressed("use_tool"):
		if resume.has_focus():
			_choose(resume)
		elif fresh.has_focus():
			_choose(fresh)
