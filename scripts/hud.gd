extends Control

signal next_level_requested

const FONT_ARCADE := "res://fonts/lilita_one_regular.ttf"
const FONT_UI := "res://fonts/NotoSansKR-subset.ttf"
const TITLE_SCENE := "res://scenes/title.tscn"

var coins_total := 14
var level_id := "level_1"
var level_name := ""
var requires_key := false
var key_collected := false
var last_collected := 0

var time_label: Label
var best_label: Label
var level_label: Label
var objective_label: Label
var goal_arrow: Label
var hint_label: Label
var achievement_label: Label
var achievement_serial := 0
var goal_target: Node3D
var player_target: Node3D
var camera_target: Camera3D
var navigation_target: Node3D

var result_overlay: ColorRect
var result_title: Label
var result_subtitle: Label
var restart_button: Button
var next_button: Button
var title_button: Button

var pause_overlay: ColorRect
var pause_continue: Button
var pause_restart: Button
var pause_title: Button
var pause_sound: Button
var pause_settings_button: Button

var pause_settings_overlay: ColorRect
var pause_settings_box: VBoxContainer
var pause_settings_status: Label
var pause_ghost_button: Button
var pause_touch_button: Button
var pause_fullscreen_button: Button
var master_slider: HSlider
var music_slider: HSlider
var sfx_slider: HSlider
var sensitivity_slider: HSlider

var hint_serial := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	set_coin_total(coins_total)
	update_time(180.0)
	update_best(0.0)

func _build_ui() -> void:
	level_label = _make_label("LV. 1  햇살 하늘정원", 24, FONT_UI)
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	level_label.offset_left = -320
	level_label.offset_top = 42
	level_label.offset_right = 320
	level_label.offset_bottom = 76
	add_child(level_label)

	time_label = _make_label("TIME  3:00", 44, FONT_ARCADE)
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	time_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	time_label.offset_left = -360
	time_label.offset_top = 48
	time_label.offset_right = -40
	time_label.offset_bottom = 110
	add_child(time_label)

	best_label = _make_label("BEST  --:--", 24, FONT_ARCADE)
	best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	best_label.modulate = Color(0.85, 0.9, 1.0)
	best_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	best_label.offset_left = -360
	best_label.offset_top = 112
	best_label.offset_right = -40
	best_label.offset_bottom = 150
	add_child(best_label)

	objective_label = _make_label("목표: 코인 14개 → 깃발", 18, FONT_UI)
	objective_label.modulate = Color(1.0, 0.88, 0.45)
	objective_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	objective_label.offset_left = 57
	objective_label.offset_top = 128
	objective_label.offset_right = 420
	objective_label.offset_bottom = 158
	add_child(objective_label)

	goal_arrow = _make_label("▲", 42, FONT_ARCADE)
	goal_arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	goal_arrow.modulate = Color(1.0, 0.85, 0.25)
	goal_arrow.set_anchors_preset(Control.PRESET_CENTER_TOP)
	goal_arrow.offset_left = -32
	goal_arrow.offset_top = 78
	goal_arrow.offset_right = 32
	goal_arrow.offset_bottom = 138
	goal_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(goal_arrow)

	hint_label = _make_label("", 28, FONT_UI)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint_label.offset_left = -380
	hint_label.offset_top = -100
	hint_label.offset_right = 380
	hint_label.offset_bottom = -50
	hint_label.visible = false
	add_child(hint_label)

	achievement_label = _make_label("", 22, FONT_UI)
	achievement_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	achievement_label.modulate = Color(1.0, 0.85, 0.3)
	achievement_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	achievement_label.offset_left = -420
	achievement_label.offset_top = -166
	achievement_label.offset_right = 420
	achievement_label.offset_bottom = -122
	achievement_label.visible = false
	add_child(achievement_label)

	result_overlay = _make_overlay(Color(0.02, 0.03, 0.06, 0.78))
	add_child(result_overlay)
	var result_box := _make_box(result_overlay, -240, 240)
	result_title = _make_label("CLEAR!", 64, FONT_ARCADE)
	result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_box.add_child(result_title)
	result_subtitle = _make_label("", 26, FONT_UI)
	result_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_box.add_child(result_subtitle)
	restart_button = _make_button("다시 시작 (R)", 24)
	restart_button.pressed.connect(_on_restart_pressed)
	result_box.add_child(restart_button)
	next_button = _make_button("다음 레벨", 24)
	next_button.pressed.connect(func(): next_level_requested.emit())
	result_box.add_child(next_button)
	title_button = _make_button("타이틀로", 24)
	title_button.pressed.connect(_go_to_title)
	result_box.add_child(title_button)

	pause_overlay = _make_overlay(Color(0.02, 0.03, 0.06, 0.82))
	add_child(pause_overlay)
	var pause_box := _make_box(pause_overlay, -200, 200)
	var pause_heading := _make_label("일시정지", 48, FONT_UI)
	pause_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_box.add_child(pause_heading)
	pause_continue = _make_button("계속하기", 24)
	pause_continue.pressed.connect(_on_pause_continue)
	pause_box.add_child(pause_continue)
	pause_restart = _make_button("다시 시작", 24)
	pause_restart.pressed.connect(_on_pause_restart)
	pause_box.add_child(pause_restart)
	pause_settings_button = _make_button("설정", 24)
	pause_settings_button.pressed.connect(_on_pause_settings)
	pause_box.add_child(pause_settings_button)
	pause_title = _make_button("타이틀로", 24)
	pause_title.pressed.connect(_go_to_title)
	pause_box.add_child(pause_title)
	pause_sound = _make_button("사운드: 켜짐", 24)
	pause_sound.pressed.connect(_on_sound_pressed)
	pause_box.add_child(pause_sound)

	_build_pause_settings()
	_update_sound_button()
	Achievements.unlocked.connect(_on_achievement_unlocked)

func _build_pause_settings() -> void:
	pause_settings_overlay = _make_overlay(Color(0.02, 0.03, 0.06, 0.92))
	add_child(pause_settings_overlay)
	pause_settings_box = _make_box(pause_settings_overlay, -300, 300)
	var heading := _make_label("설정", 42, FONT_UI)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_settings_box.add_child(heading)

	var master_row := _make_volume_row("마스터", GameState.master_volume, "Master")
	master_slider = master_row.get_child(1)
	pause_settings_box.add_child(master_row)
	var music_row := _make_volume_row("음악", GameState.music_volume, "Music")
	music_slider = music_row.get_child(1)
	pause_settings_box.add_child(music_row)
	var sfx_row := _make_volume_row("효과음", GameState.sfx_volume, "SFX")
	sfx_slider = sfx_row.get_child(1)
	pause_settings_box.add_child(sfx_row)

	var sensitivity_row := HBoxContainer.new()
	sensitivity_row.add_theme_constant_override("separation", 12)
	var sensitivity_label := _make_label("카메라 감도", 18, FONT_UI)
	sensitivity_label.custom_minimum_size = Vector2(140, 0)
	sensitivity_row.add_child(sensitivity_label)
	sensitivity_slider = HSlider.new()
	sensitivity_slider.min_value = 50
	sensitivity_slider.max_value = 200
	sensitivity_slider.step = 10
	sensitivity_slider.value = GameState.camera_sensitivity * 100.0
	sensitivity_slider.custom_minimum_size = Vector2(360, 24)
	sensitivity_slider.value_changed.connect(func(v: float): GameState.set_camera_sensitivity(v / 100.0))
	sensitivity_row.add_child(sensitivity_slider)
	pause_settings_box.add_child(sensitivity_row)

	pause_ghost_button = _make_button("고스트: 켜짐", 20)
	pause_ghost_button.pressed.connect(_on_pause_ghost)
	pause_settings_box.add_child(pause_ghost_button)
	pause_touch_button = _make_button("터치 조작: 자동", 20)
	pause_touch_button.pressed.connect(_on_pause_touch)
	pause_settings_box.add_child(pause_touch_button)
	pause_fullscreen_button = _make_button("전체화면: 꺼짐", 20)
	pause_fullscreen_button.pressed.connect(_on_pause_fullscreen)
	pause_settings_box.add_child(pause_fullscreen_button)

	pause_settings_status = _make_label("", 13, FONT_UI)
	pause_settings_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_settings_status.modulate = Color(1, 1, 1, 0.7)
	pause_settings_box.add_child(pause_settings_status)

	var close := _make_button("닫기", 20)
	close.pressed.connect(_on_pause_settings_close)
	pause_settings_box.add_child(close)

func _make_volume_row(text: String, value: float, bus: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var label := _make_label(text, 18, FONT_UI)
	label.custom_minimum_size = Vector2(110, 0)
	row.add_child(label)
	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1
	slider.value = value * 100.0
	slider.custom_minimum_size = Vector2(360, 24)
	slider.value_changed.connect(func(v: float): GameState.set_volume(bus, v / 100.0))
	row.add_child(slider)
	return row

func _make_overlay(color: Color) -> ColorRect:
	var overlay := ColorRect.new()
	overlay.color = color
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	return overlay

func _make_box(parent: Control, top: float, bottom: float) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.offset_left = -360
	box.offset_top = top
	box.offset_right = 360
	box.offset_bottom = bottom
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	parent.add_child(box)
	return box

func _make_label(text: String, font_size: int, font_path: String) -> Label:
	var label := Label.new()
	label.text = text
	var settings := LabelSettings.new()
	settings.font = load(font_path)
	settings.font_size = font_size
	settings.outline_size = max(4, int(font_size / 6.0))
	settings.outline_color = Color(0, 0, 0, 0.9)
	settings.shadow_color = Color(0, 0, 0, 0.45)
	settings.shadow_offset = Vector2(2, 2)
	label.label_settings = settings
	return label

func _make_button(text: String, font_size: int) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(300, 48)
	button.add_theme_font_override("font", load(FONT_UI))
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color(1, 1, 1))
	button.add_theme_color_override("font_hover_color", Color(1, 0.95, 0.7))
	button.add_theme_color_override("font_pressed_color", Color(1, 0.9, 0.5))

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.09, 0.13, 0.24, 0.96)
	normal.border_width_left = 2
	normal.border_width_right = 2
	normal.border_width_top = 2
	normal.border_width_bottom = 2
	normal.border_color = Color(0.95, 0.72, 0.22, 0.9)
	normal.corner_radius_top_left = 10
	normal.corner_radius_top_right = 10
	normal.corner_radius_bottom_left = 10
	normal.corner_radius_bottom_right = 10
	normal.content_margin_left = 18
	normal.content_margin_right = 18
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8

	var hover: StyleBoxFlat = normal.duplicate()
	hover.bg_color = Color(0.18, 0.24, 0.4, 0.98)
	var pressed: StyleBoxFlat = normal.duplicate()
	pressed.bg_color = Color(0.28, 0.34, 0.52, 1.0)
	var focus: StyleBoxFlat = normal.duplicate()
	focus.border_color = Color(1, 1, 0.65, 1.0)

	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", focus)
	return button

func configure_level(id: String, display_name: String) -> void:
	level_id = id
	level_name = display_name
	if level_label:
		var number := id.trim_prefix("level_")
		level_label.text = "LV. %s  %s" % [number, display_name]

func set_coin_total(total: int) -> void:
	coins_total = total
	$Coins.text = "0 / %d" % coins_total
	_update_objective(0)

func configure_key(required: bool) -> void:
	requires_key = required
	key_collected = false
	_update_objective(last_collected)

func set_key_collected() -> void:
	key_collected = true
	_update_objective(last_collected)

func _on_coin_collected(coins: int) -> void:
	var shown: int = min(coins, coins_total)
	last_collected = shown
	$Coins.text = "%d / %d" % [shown, coins_total]
	_update_objective(shown)
	$Coins.pivot_offset = $Coins.size / 2.0
	$Coins.scale = Vector2(1.25, 1.25)
	var tween := create_tween()
	tween.tween_property($Coins, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _update_objective(collected: int) -> void:
	if not objective_label:
		return
	if requires_key and not key_collected:
		objective_label.text = "목표: 열쇠를 찾아 문을 열기"
		return
	var left: int = max(0, coins_total - collected)
	if left == 0:
		objective_label.text = "목표: 깃발로!"
	else:
		objective_label.text = "목표: 코인 %d개 → 깃발" % left

func set_navigation_targets(goal: Node3D, player: Node3D, camera: Camera3D) -> void:
	goal_target = goal
	player_target = player
	camera_target = camera

func set_navigation_target(target: Node3D) -> void:
	navigation_target = target

func _process(_delta: float) -> void:
	if not goal_arrow or not goal_target or not player_target or not camera_target:
		return
	if result_overlay.visible or pause_overlay.visible or pause_settings_overlay.visible:
		goal_arrow.visible = false
		return

	var target := navigation_target if navigation_target else goal_target
	var to := target.global_position - player_target.global_position
	if to.length() < 3.0:
		goal_arrow.visible = false
		return

	goal_arrow.visible = true
	goal_arrow.pivot_offset = goal_arrow.size / 2.0
	var right := camera_target.global_transform.basis.x
	var forward := -camera_target.global_transform.basis.z
	var x := to.dot(right)
	var z := to.dot(forward)
	goal_arrow.rotation = atan2(x, z)

func update_time(seconds: float) -> void:
	if not time_label:
		return
	var total: int = max(0, int(ceil(seconds)))
	var minutes: int = int(total / 60.0)
	var secs: int = total % 60
	time_label.text = "TIME  %d:%02d" % [minutes, secs]
	time_label.modulate = Color(1.0, 0.35, 0.3) if total <= 30 else Color.WHITE

func update_best(seconds: float) -> void:
	if not best_label:
		return
	best_label.text = "BEST  %s" % GameState.format_time(seconds)

func show_hint(text: String, duration := 2.5) -> void:
	if not hint_label:
		return
	hint_serial += 1
	var serial := hint_serial
	hint_label.text = text
	hint_label.visible = true
	await get_tree().create_timer(duration).timeout
	if serial == hint_serial:
		hint_label.visible = false

func show_result(title: String, subtitle: String, show_next := false) -> void:
	if not result_overlay:
		return
	if get_tree().paused:
		get_tree().paused = false
	pause_overlay.visible = false
	pause_settings_overlay.visible = false
	result_title.text = title
	result_subtitle.text = subtitle
	next_button.visible = show_next
	result_overlay.visible = true
	goal_arrow.visible = false
	restart_button.grab_focus()

func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _go_to_title() -> void:
	get_tree().paused = false
	pause_settings_overlay.visible = false
	get_tree().change_scene_to_file(TITLE_SCENE)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if result_overlay.visible:
			return
		if pause_settings_overlay.visible:
			_on_pause_settings_close()
			get_viewport().set_input_as_handled()
			return
		_toggle_pause()
		get_viewport().set_input_as_handled()

func _toggle_pause() -> void:
	if pause_settings_overlay.visible:
		_on_pause_settings_close()
		return
	var paused := not get_tree().paused
	get_tree().paused = paused
	pause_overlay.visible = paused
	if paused:
		_update_sound_button()
		pause_continue.grab_focus()

func _on_pause_settings() -> void:
	pause_overlay.visible = false
	pause_settings_overlay.visible = true
	_refresh_pause_settings()
	pause_settings_box.queue_sort()

func _on_pause_settings_close() -> void:
	pause_settings_overlay.visible = false
	pause_overlay.visible = true
	pause_continue.grab_focus()

func _refresh_pause_settings() -> void:
	master_slider.set_value_no_signal(GameState.master_volume * 100.0)
	music_slider.set_value_no_signal(GameState.music_volume * 100.0)
	sfx_slider.set_value_no_signal(GameState.sfx_volume * 100.0)
	sensitivity_slider.set_value_no_signal(GameState.camera_sensitivity * 100.0)
	pause_ghost_button.text = "고스트: 켜짐" if GameState.ghost_enabled else "고스트: 꺼짐"
	pause_touch_button.text = _touch_mode_text()
	pause_fullscreen_button.text = "전체화면: 켜짐" if GameState.is_fullscreen() else "전체화면: 꺼짐"

func _touch_mode_text() -> String:
	match GameState.touch_mode:
		1:
			return "터치 조작: 켜짐"
		2:
			return "터치 조작: 꺼짐"
		_:
			return "터치 조작: 자동"

func _on_pause_ghost() -> void:
	GameState.ghost_enabled = not GameState.ghost_enabled
	GameState.save_data()
	_refresh_pause_settings()
	pause_settings_status.text = "고스트 설정을 저장했습니다."

func _on_pause_touch() -> void:
	GameState.touch_mode = (GameState.touch_mode + 1) % 3
	GameState.save_data()
	_refresh_pause_settings()
	var scene := get_tree().current_scene
	if scene and scene.get("touch_controls") != null:
		scene.touch_controls.apply_mode()
	pause_settings_status.text = "터치 조작: %s" % _touch_mode_text().trim_prefix("터치 조작: ")

func _on_pause_fullscreen() -> void:
	GameState.toggle_fullscreen()
	await get_tree().create_timer(0.45).timeout
	_refresh_pause_settings()

func _on_pause_continue() -> void:
	get_tree().paused = false
	pause_overlay.visible = false
	pause_settings_overlay.visible = false

func _on_pause_restart() -> void:
	get_tree().paused = false
	pause_settings_overlay.visible = false
	get_tree().reload_current_scene()

func _on_achievement_unlocked(_id: String, title: String) -> void:
	if not achievement_label:
		return
	achievement_serial += 1
	var serial := achievement_serial
	achievement_label.text = "업적 달성!  %s" % title
	achievement_label.visible = true
	Audio.play("res://sounds/coin.ogg")
	await get_tree().create_timer(3.2).timeout
	if serial == achievement_serial:
		achievement_label.visible = false

func _on_sound_pressed() -> void:
	GameState.set_sound_enabled(not GameState.sound_enabled)
	_update_sound_button()

func _update_sound_button() -> void:
	if pause_sound:
		pause_sound.text = "사운드: 켜짐" if GameState.sound_enabled else "사운드: 꺼짐"
