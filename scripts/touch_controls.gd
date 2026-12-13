extends Control

const FONT_UI := "res://fonts/NotoSansKR-subset.ttf"
const JOY_RADIUS := 68.0
const KNOB_RADIUS := 32.0
const JUMP_RADIUS := 54.0
const BASE_MARGIN := 110.0
const CAMERA_SENSITIVITY := 0.22

var player: Node3D
var view: Node3D
var hud: Control

var joystick_center := Vector2.ZERO
var joystick_knob := Vector2.ZERO
var jump_center := Vector2.ZERO
var joystick_touch := -1
var camera_touch := -1
var jump_touch := -1
var jump_held := false
var camera_last := Vector2.ZERO
var ui_scale := 1.0
var last_size := Vector2.ZERO

var jump_label: Label
var camera_hint: Label
var landscape_overlay: ColorRect
var landscape_label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func setup(p: Node3D, v: Node3D, h: Control) -> void:
	player = p
	view = v
	hud = h
	_build_ui()
	_update_layout()
	apply_mode()
	set_process(true)

func apply_mode() -> void:
	visible = should_show()
	if not visible:
		joystick_touch = -1
		camera_touch = -1
		jump_touch = -1
		jump_held = false
		joystick_knob = joystick_center
		if player and player.has_method("set_touch_move"):
			player.set_touch_move(Vector2.ZERO)
	queue_redraw()


func _build_ui() -> void:
	jump_label = Label.new()
	jump_label.text = "점프"
	jump_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	jump_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	jump_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var jump_settings := LabelSettings.new()
	jump_settings.font = load(FONT_UI)
	jump_settings.font_size = 20
	jump_settings.outline_size = 5
	jump_settings.outline_color = Color(0.05, 0.08, 0.15, 0.9)
	jump_label.label_settings = jump_settings
	add_child(jump_label)

	camera_hint = Label.new()
	camera_hint.text = "오른쪽 드래그: 카메라"
	camera_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	camera_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camera_hint.modulate = Color(0.8, 0.9, 1.0, 0.55)
	var hint_settings := LabelSettings.new()
	hint_settings.font = load(FONT_UI)
	hint_settings.font_size = 14
	camera_hint.label_settings = hint_settings
	add_child(camera_hint)

	landscape_overlay = ColorRect.new()
	landscape_overlay.color = Color(0.02, 0.03, 0.08, 0.92)
	landscape_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	landscape_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	landscape_overlay.visible = false
	add_child(landscape_overlay)

	landscape_label = Label.new()
	landscape_label.text = "가로로 돌려 주세요\nLANDSCAPE MODE"
	landscape_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	landscape_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	landscape_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	landscape_label.offset_left = -260
	landscape_label.offset_top = -70
	landscape_label.offset_right = 260
	landscape_label.offset_bottom = 70
	landscape_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var landscape_settings := LabelSettings.new()
	landscape_settings.font = load(FONT_UI)
	landscape_settings.font_size = 30
	landscape_settings.outline_size = 8
	landscape_settings.outline_color = Color(0, 0, 0, 0.9)
	landscape_label.label_settings = landscape_settings
	landscape_label.visible = false
	add_child(landscape_label)


func should_show() -> bool:
	match GameState.touch_mode:
		1:
			return true
		2:
			return false
		_:
			return DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")


func _update_layout() -> void:
	var vp := size
	if vp.x <= 1.0 or vp.y <= 1.0:
		vp = get_viewport_rect().size
	last_size = vp
	ui_scale = clamp(vp.y / 720.0, 0.8, 1.35)
	var margin := BASE_MARGIN * ui_scale
	joystick_center = Vector2(margin, vp.y - margin)
	joystick_knob = joystick_center
	jump_center = Vector2(vp.x - margin, vp.y - margin)

	if jump_label:
		jump_label.size = Vector2(90, 34) * ui_scale
		jump_label.position = jump_center - jump_label.size * 0.5
		jump_label.add_theme_font_size_override("font_size", int(20 * ui_scale))
		jump_label.label_settings.font_size = int(20 * ui_scale)
	if camera_hint:
		camera_hint.size = Vector2(300, 22) * ui_scale
		camera_hint.position = Vector2(vp.x * 0.5 - camera_hint.size.x * 0.5, vp.y - 26 * ui_scale)
		camera_hint.label_settings.font_size = int(14 * ui_scale)
	queue_redraw()


func _process(_delta: float) -> void:
	if last_size != size:
		_update_layout()
	if landscape_overlay:
		var portrait := visible and size.y > size.x * 1.05
		landscape_overlay.visible = portrait
		landscape_label.visible = portrait


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		if GameState.touch_mode == 2:
			return
		if not visible:
			# In auto mode any real screen touch indicates a touch device.
			visible = GameState.touch_mode == 0 or GameState.touch_mode == 1
		if not visible:
			return
	if not visible:
		return
	if get_tree().paused:
		return
	if hud and (hud.result_overlay.visible or hud.pause_overlay.visible):
		return

	if event is InputEventScreenTouch:
		if event.pressed:
			_handle_touch_pressed(event)
		else:
			_handle_touch_released(event)
	elif event is InputEventScreenDrag:
		_handle_touch_dragged(event)


func _local_position(event_position: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * event_position


func _handle_touch_pressed(event: InputEventScreenTouch) -> void:
	Playtest.set_input_mode("touch")
	var pos := _local_position(event.position)
	if joystick_touch == -1 and pos.distance_to(joystick_center) <= JOY_RADIUS * ui_scale * 1.7:
		joystick_touch = event.index
		_update_joystick(pos)
		get_viewport().set_input_as_handled()
		return
	if jump_touch == -1 and pos.distance_to(jump_center) <= JUMP_RADIUS * ui_scale * 1.5:
		jump_touch = event.index
		jump_held = true
		if player and player.has_method("queue_jump"):
			player.queue_jump()
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if camera_touch == -1 and pos.x > size.x * 0.45:
		camera_touch = event.index
		camera_last = pos
		get_viewport().set_input_as_handled()


func _handle_touch_released(event: InputEventScreenTouch) -> void:
	if event.index == joystick_touch:
		joystick_touch = -1
		joystick_knob = joystick_center
		if player and player.has_method("set_touch_move"):
			player.set_touch_move(Vector2.ZERO)
		queue_redraw()
		get_viewport().set_input_as_handled()
	elif event.index == jump_touch:
		jump_touch = -1
		jump_held = false
		queue_redraw()
		get_viewport().set_input_as_handled()
	elif event.index == camera_touch:
		camera_touch = -1
		get_viewport().set_input_as_handled()


func _handle_touch_dragged(event: InputEventScreenDrag) -> void:
	var pos := _local_position(event.position)
	if event.index == joystick_touch:
		_update_joystick(pos)
		get_viewport().set_input_as_handled()
	elif event.index == camera_touch:
		var delta := pos - camera_last
		camera_last = pos
		if view and view.has_method("add_touch_camera"):
			view.add_touch_camera(delta)
		get_viewport().set_input_as_handled()


func _update_joystick(pos: Vector2) -> void:
	var offset := (pos - joystick_center).limit_length(JOY_RADIUS * ui_scale)
	joystick_knob = joystick_center + offset
	if player and player.has_method("set_touch_move"):
		player.set_touch_move(offset / (JOY_RADIUS * ui_scale))
	queue_redraw()


func _draw() -> void:
	if not visible:
		return
	var base := Color(0.7, 0.85, 1.0, 0.16)
	var ring := Color(0.65, 0.8, 1.0, 0.5)
	var knob := Color(0.8, 0.9, 1.0, 0.45)
	var gold := Color(1.0, 0.78, 0.25, 0.22)
	var gold_ring := Color(1.0, 0.82, 0.35, 0.7)

	draw_circle(joystick_center, JOY_RADIUS * ui_scale, base)
	draw_arc(joystick_center, JOY_RADIUS * ui_scale, 0.0, TAU, 48, ring, 3.0)
	draw_circle(joystick_knob, KNOB_RADIUS * ui_scale, knob)

	draw_circle(jump_center, JUMP_RADIUS * ui_scale, gold)
	draw_arc(jump_center, JUMP_RADIUS * ui_scale, 0.0, TAU, 40, gold_ring, 3.0)
	if jump_held:
		draw_circle(jump_center, JUMP_RADIUS * ui_scale * 0.82, Color(1.0, 0.9, 0.55, 0.22))
