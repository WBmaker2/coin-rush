extends Control

const FONT_ARCADE := "res://fonts/lilita_one_regular.ttf"
const FONT_UI := "res://fonts/NotoSansKR-subset.ttf"

var best_label: Label
var sound_button: Button
var start_button: Button
var level_panel: ColorRect
var help_panel: ColorRect
var settings_panel: ColorRect
var fullscreen_button: Button
var touch_button: Button
var ghost_button: Button
var playtest_button: Button
var settings_status: Label
var keys_panel: ColorRect
var keys_grid: GridContainer
var key_buttons: Dictionary = {}
var key_status: Label
var achievements_panel: ColorRect
var achievements_summary: Label
var achievements_list: VBoxContainer
var leaderboard_panel: ColorRect
var leaderboard_summary: Label
var leaderboard_list: VBoxContainer
var awaiting_action := ""
const KEY_ACTIONS := [
	["move_left", "왼쪽"],
	["move_right", "오른쪽"],
	["move_forward", "앞으로"],
	["move_back", "뒤로"],
	["jump", "점프"],
	["camera_left", "카메라 왼쪽"],
	["camera_right", "카메라 오른쪽"],
	["camera_up", "카메라 위"],
	["camera_down", "카메라 아래"],
	["zoom_in", "줌 인"],
	["zoom_out", "줌 아웃"],
]
var level_buttons: Array[Button] = []

func _ready() -> void:
	_build_ui()
	_update_texts()
	_build_keys_panel()
	_build_achievements_panel()
	_build_leaderboard_panel()
	start_button.grab_focus()

func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = Color(0.05, 0.08, 0.16)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var sky := TextureRect.new()
	sky.texture = load("res://sprites/skybox.png")
	sky.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sky.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	sky.modulate = Color(0.4, 0.45, 0.65, 0.6)
	sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(sky)

	var tint := ColorRect.new()
	tint.color = Color(0.02, 0.03, 0.08, 0.55)
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(tint)

	var content := VBoxContainer.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.offset_left = 36
	content.offset_top = 14
	content.offset_right = -36
	content.offset_bottom = -14
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 6)
	add_child(content)

	var title := _make_label("COIN RUSH", 60, FONT_ARCADE)
	title.custom_minimum_size = Vector2(0, 78)
	title.modulate = Color(1.0, 0.84, 0.25)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(title)

	var subtitle := _make_label("3분 안에 코인을 모아 깃발에 도착하라!", 20, FONT_UI)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(subtitle)

	var button_box := VBoxContainer.new()
	button_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button_box.alignment = BoxContainer.ALIGNMENT_CENTER
	button_box.add_theme_constant_override("separation", 6)
	content.add_child(button_box)

	start_button = _make_button("시작하기", true, 20, Vector2(360, 44))
	start_button.pressed.connect(_on_start)
	button_box.add_child(start_button)

	var level_button := _make_button("레벨 선택", false, 20, Vector2(360, 44))
	level_button.pressed.connect(_on_level_select)
	button_box.add_child(level_button)

	var achievements_button := _make_button("업적", false, 20, Vector2(360, 44))
	achievements_button.pressed.connect(_on_achievements)
	button_box.add_child(achievements_button)

	var help_button := _make_button("조작법", false, 20, Vector2(360, 44))
	help_button.pressed.connect(_on_help)
	button_box.add_child(help_button)

	var settings_button := _make_button("설정", false, 20, Vector2(360, 44))
	settings_button.pressed.connect(_on_settings)
	button_box.add_child(settings_button)

	sound_button = _make_button("사운드: 켜짐", false, 20, Vector2(360, 44))
	sound_button.pressed.connect(_on_sound)
	button_box.add_child(sound_button)

	if OS.get_name() != "Web":
		var quit_button := _make_button("종료", false, 20, Vector2(360, 44))
		quit_button.pressed.connect(_on_quit)
		button_box.add_child(quit_button)

	var best_title := _make_label("최고 기록", 18, FONT_UI)
	best_title.modulate = Color(1.0, 0.85, 0.3)
	best_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(best_title)

	best_label = _make_label("", 18, FONT_UI)
	best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(best_label)

	var controls := _make_label("WASD 이동 · Space 점프/더블 점프 · 방향키 카메라 · R 재시작 · Esc 일시정지", 14, FONT_UI)
	controls.modulate = Color(0.8, 0.88, 1.0)
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(controls)

	var credit := _make_label("Kenney assets · Noto Sans KR", 12, FONT_UI)
	credit.modulate = Color(0.6, 0.68, 0.8)
	credit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(credit)

	level_panel = ColorRect.new()
	level_panel.color = Color(0.01, 0.02, 0.05, 0.82)
	level_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	level_panel.visible = false
	add_child(level_panel)

	var level_box := VBoxContainer.new()
	level_box.set_anchors_preset(Control.PRESET_CENTER)
	level_box.offset_left = -300
	level_box.offset_top = -240
	level_box.offset_right = 300
	level_box.offset_bottom = 240
	level_box.alignment = BoxContainer.ALIGNMENT_CENTER
	level_box.add_theme_constant_override("separation", 10)
	level_panel.add_child(level_box)

	var level_title := _make_label("레벨 선택", 40, FONT_UI)
	level_title.custom_minimum_size = Vector2(0, 52)
	level_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_box.add_child(level_title)

	var levels: Array = GameState.get_levels()
	for i in range(levels.size()):
		var button := _make_button("", false, 22, Vector2(560, 52))
		button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		button.pressed.connect(_start_level.bind(i))
		level_box.add_child(button)
		level_buttons.append(button)

	var leaderboard_button := _make_button("리더보드", false, 20, Vector2(360, 44))
	leaderboard_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	leaderboard_button.pressed.connect(_on_leaderboard)
	level_box.add_child(leaderboard_button)

	var close_button := _make_button("닫기", false, 20, Vector2(360, 44))
	close_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_button.pressed.connect(_close_level_select)
	level_box.add_child(close_button)

	help_panel = ColorRect.new()
	help_panel.color = Color(0.01, 0.02, 0.05, 0.86)
	help_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	help_panel.visible = false
	add_child(help_panel)

	var help_box := VBoxContainer.new()
	help_box.set_anchors_preset(Control.PRESET_CENTER)
	help_box.offset_left = -360
	help_box.offset_top = -250
	help_box.offset_right = 360
	help_box.offset_bottom = 250
	help_box.alignment = BoxContainer.ALIGNMENT_CENTER
	help_box.add_theme_constant_override("separation", 8)
	help_panel.add_child(help_box)

	var help_title := _make_label("조작법", 40, FONT_UI)
	help_title.custom_minimum_size = Vector2(0, 52)
	help_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help_box.add_child(help_title)

	var help_lines := [
		"이동: WASD / 왼쪽 스틱",
		"점프: Space / 게임패드 점프 버튼",
		"더블 점프: 공중에서 Space 한 번 더",
		"카메라: 방향키 (좌우·상하) / 오른쪽 스틱",
		"일시정지: Esc",
		"체크포인트: 밟으면 리스폰 위치 저장",
		"목표: 코인 14개를 모은 뒤 깃발로",
	]
	for line in help_lines:
		var help_line := _make_label(line, 18, FONT_UI)
		help_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		help_box.add_child(help_line)

	var help_close := _make_button("닫기", false, 20, Vector2(360, 44))
	help_close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	help_close.pressed.connect(_close_help)
	help_box.add_child(help_close)

	settings_panel = ColorRect.new()
	settings_panel.color = Color(0.01, 0.02, 0.05, 0.88)
	settings_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	settings_panel.visible = false
	add_child(settings_panel)

	var settings_box := VBoxContainer.new()
	settings_box.set_anchors_preset(Control.PRESET_CENTER)
	settings_box.offset_left = -360
	settings_box.offset_top = -300
	settings_box.offset_right = 360
	settings_box.offset_bottom = 300
	settings_box.alignment = BoxContainer.ALIGNMENT_CENTER
	settings_box.add_theme_constant_override("separation", 10)
	settings_panel.add_child(settings_box)

	var settings_title := _make_label("설정", 40, FONT_UI)
	settings_title.custom_minimum_size = Vector2(0, 52)
	settings_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	settings_box.add_child(settings_title)

	settings_box.add_child(_make_volume_row("마스터", GameState.master_volume, "Master"))
	settings_box.add_child(_make_volume_row("음악", GameState.music_volume, "Music"))
	settings_box.add_child(_make_volume_row("효과음", GameState.sfx_volume, "SFX"))

	fullscreen_button = _make_button("전체화면: 꺼짐", false, 20, Vector2(360, 40))
	fullscreen_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fullscreen_button.pressed.connect(_on_fullscreen)
	settings_box.add_child(fullscreen_button)
	_update_fullscreen_button()

	if OS.get_name() == "Web":
		var fullscreen_hint := _make_label("브라우저가 전체화면을 차단하면 주소창의 전체화면 버튼을 사용하세요.", 13, FONT_UI)
		fullscreen_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fullscreen_hint.modulate = Color(1, 1, 1, 0.55)
		settings_box.add_child(fullscreen_hint)

	touch_button = _make_button("터치 조작: 자동", false, 20, Vector2(360, 40))
	touch_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	touch_button.pressed.connect(_on_touch_mode)
	settings_box.add_child(touch_button)
	_update_touch_button()

	ghost_button = _make_button("고스트: 켜짐", false, 20, Vector2(360, 40))
	ghost_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ghost_button.pressed.connect(_on_ghost)
	settings_box.add_child(ghost_button)
	_update_ghost_button()

	playtest_button = _make_button("플레이 테스트 로그 내보내기", false, 17, Vector2(360, 40))
	playtest_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	playtest_button.pressed.connect(_on_export_playtest)
	settings_box.add_child(playtest_button)

	settings_status = _make_label("", 13, FONT_UI)
	settings_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	settings_status.modulate = Color(1, 1, 1, 0.7)
	settings_box.add_child(settings_status)

	var keys_button := _make_button("키 설정", false, 20, Vector2(360, 40))
	keys_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	keys_button.pressed.connect(_on_key_settings)
	settings_box.add_child(keys_button)

	var settings_close := _make_button("닫기", false, 20, Vector2(360, 40))
	settings_close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	settings_close.pressed.connect(_close_settings)
	settings_box.add_child(settings_close)

func _build_keys_panel() -> void:
	keys_panel = ColorRect.new()
	keys_panel.color = Color(0.01, 0.02, 0.05, 0.97)
	keys_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	keys_panel.visible = false
	add_child(keys_panel)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.offset_left = -360
	box.offset_top = -300
	box.offset_right = 360
	box.offset_bottom = 300
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	keys_panel.add_child(box)

	var title := _make_label("키 설정", 40, FONT_UI)
	title.custom_minimum_size = Vector2(0, 52)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	keys_grid = GridContainer.new()
	keys_grid.columns = 2
	keys_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	keys_grid.custom_minimum_size = Vector2(700, 0)
	keys_grid.add_theme_constant_override("h_separation", 18)
	keys_grid.add_theme_constant_override("v_separation", 6)
	box.add_child(keys_grid)

	for entry in KEY_ACTIONS:
		var action: String = entry[0]
		var row := HBoxContainer.new()
		row.custom_minimum_size = Vector2(330, 0)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 8)
		var label := _make_label(entry[1], 16, FONT_UI)
		label.custom_minimum_size = Vector2(104, 0)
		row.add_child(label)
		var button := _make_button("", false, 15, Vector2(145, 32))
		button.pressed.connect(_on_key_button.bind(action))
		row.add_child(button)
		keys_grid.add_child(row)
		key_buttons[action] = button

	key_status = _make_label("키를 누르면 즉시 저장됩니다. Esc로 취소.", 14, FONT_UI)
	key_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(key_status)

	var reset := _make_button("기본값으로", false, 18, Vector2(300, 38))
	reset.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	reset.pressed.connect(_on_reset_keys)
	box.add_child(reset)

	var close := _make_button("닫기", false, 18, Vector2(300, 38))
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(_close_keys)
	box.add_child(close)

	_update_key_buttons()

func _build_achievements_panel() -> void:
	achievements_panel = ColorRect.new()
	achievements_panel.color = Color(0.01, 0.02, 0.05, 0.97)
	achievements_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	achievements_panel.visible = false
	add_child(achievements_panel)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.offset_left = -360
	box.offset_top = -300
	box.offset_right = 360
	box.offset_bottom = 300
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	achievements_panel.add_child(box)

	var title := _make_label("업적", 40, FONT_UI)
	title.custom_minimum_size = Vector2(0, 52)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	achievements_summary = _make_label("", 15, FONT_UI)
	achievements_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	achievements_summary.modulate = Color(1.0, 0.85, 0.3)
	box.add_child(achievements_summary)

	achievements_list = VBoxContainer.new()
	achievements_list.add_theme_constant_override("separation", 4)
	box.add_child(achievements_list)

	var close := _make_button("닫기", false, 20, Vector2(300, 40))
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(_close_achievements)
	box.add_child(close)

func _update_achievements_panel() -> void:
	for child in achievements_list.get_children():
		child.queue_free()
	var definitions: Array = Achievements.get_definitions()
	var done := 0
	for definition in definitions:
		var unlocked := Achievements.is_unlocked(definition["id"])
		if unlocked:
			done += 1
		var line := _make_label(
			("%s  %s — %s" % ["✓" if unlocked else "·", definition["title"], definition["desc"]]),
			16, FONT_UI)
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		line.modulate = Color(1.0, 0.85, 0.3) if unlocked else Color(0.65, 0.72, 0.85)
		achievements_list.add_child(line)
	achievements_summary.text = "달성 %d / %d" % [done, definitions.size()]

func _on_achievements() -> void:
	level_panel.visible = false
	help_panel.visible = false
	settings_panel.visible = false
	achievements_panel.visible = true
	_update_achievements_panel()
	achievements_panel.get_child(0).queue_sort()

func _close_achievements() -> void:
	achievements_panel.visible = false
	start_button.grab_focus()

func _build_leaderboard_panel() -> void:
	leaderboard_panel = ColorRect.new()
	leaderboard_panel.color = Color(0.01, 0.02, 0.05, 0.97)
	leaderboard_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	leaderboard_panel.visible = false
	add_child(leaderboard_panel)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.offset_left = -360
	box.offset_top = -300
	box.offset_right = 360
	box.offset_bottom = 300
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	leaderboard_panel.add_child(box)

	var title := _make_label("리더보드", 40, FONT_UI)
	title.custom_minimum_size = Vector2(0, 52)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	leaderboard_summary = _make_label("", 14, FONT_UI)
	leaderboard_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	leaderboard_summary.modulate = Color(0.75, 0.84, 1.0)
	box.add_child(leaderboard_summary)

	leaderboard_list = VBoxContainer.new()
	leaderboard_list.add_theme_constant_override("separation", 2)
	box.add_child(leaderboard_list)

	var close := _make_button("닫기", false, 20, Vector2(300, 40))
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(_close_leaderboard)
	box.add_child(close)

func _update_leaderboard_panel() -> void:
	for child in leaderboard_list.get_children():
		child.queue_free()
	for level in GameState.get_levels():
		var id: String = level["id"]
		var header := _make_label("— %s —" % level["name"], 15, FONT_UI)
		header.modulate = Color(1.0, 0.85, 0.3)
		leaderboard_list.add_child(header)
		var entries: Array = GameState.get_leaderboard(id)
		if entries.is_empty():
			var empty := _make_label("기록 없음", 14, FONT_UI)
			empty.modulate = Color(0.6, 0.68, 0.8)
			leaderboard_list.add_child(empty)
		else:
			for i in range(min(2, entries.size())):
				var entry: Dictionary = entries[i]
				var line := _make_label(
					"%d.  %s   %s   %s" % [i + 1, GameState.format_time(float(entry.get("time", 0.0))), GameState.format_stars(int(entry.get("stars", 0))), entry.get("date", "")],
					14, FONT_UI)
				leaderboard_list.add_child(line)
	var online := "로컬 기록만 표시" if GameState.get_leaderboard_url().is_empty() else "온라인 서버 설정됨"
	leaderboard_summary.text = "상위 2개 기록 · %s" % online

func _on_leaderboard() -> void:
	level_panel.visible = false
	leaderboard_panel.visible = true
	_update_leaderboard_panel()
	leaderboard_panel.get_child(0).queue_sort()

func _close_leaderboard() -> void:
	leaderboard_panel.visible = false
	_on_level_select()

func _make_volume_row(label_text: String, value: float, bus: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)

	var label := _make_label(label_text, 18, FONT_UI)
	label.custom_minimum_size = Vector2(90, 0)
	row.add_child(label)

	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1
	slider.value = value * 100.0
	slider.custom_minimum_size = Vector2(360, 24)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(func(v: float): GameState.set_volume(bus, v / 100.0))
	row.add_child(slider)
	return row

func _make_label(text: String, font_size: int, font_path: String) -> Label:
	var label := Label.new()
	label.text = text
	var settings := LabelSettings.new()
	settings.font = load(font_path)
	settings.font_size = font_size
	settings.outline_size = max(4, int(font_size / 6.0))
	settings.outline_color = Color(0, 0, 0, 0.9)
	settings.shadow_color = Color(0, 0, 0, 0.5)
	settings.shadow_offset = Vector2(2, 2)
	label.label_settings = settings
	return label

func _make_button(text: String, primary: bool, font_size: int, button_size: Vector2) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = button_size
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
	normal.border_color = Color(0.95, 0.72, 0.22, 0.95) if primary else Color(0.35, 0.6, 0.95, 0.9)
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

func _update_texts() -> void:
	if sound_button:
		sound_button.text = "사운드: 켜짐" if GameState.sound_enabled else "사운드: 꺼짐"

	var lines: Array[String] = []
	var levels: Array = GameState.get_levels()
	for i in range(levels.size()):
		var level: Dictionary = levels[i]
		var id: String = level["id"]
		var name: String = level["name"]
		var time: String = GameState.format_time(GameState.get_best_time(id))
		var stars: String = GameState.format_stars(GameState.get_best_stars(id))
		var unlocked: bool = GameState.is_level_unlocked(id)
		var status := "" if unlocked else "  잠김"
		lines.append("%d. %s — %s  %s%s" % [i + 1, name, time, stars, status])
		if i < level_buttons.size():
			level_buttons[i].text = "%d. %s   %s   %s%s" % [i + 1, name, time, stars, status]
			level_buttons[i].disabled = not unlocked

	if best_label:
		best_label.text = "\n".join(lines)

func _on_start() -> void:
	_start_level(0)

func _on_level_select() -> void:
	help_panel.visible = false
	settings_panel.visible = false
	level_panel.visible = true
	level_panel.get_child(0).queue_sort()
	for button in level_buttons:
		if not button.disabled:
			button.grab_focus()
			break

func _close_level_select() -> void:
	level_panel.visible = false
	start_button.grab_focus()

func _on_help() -> void:
	level_panel.visible = false
	settings_panel.visible = false
	help_panel.visible = true
	help_panel.get_child(0).queue_sort()

func _close_help() -> void:
	help_panel.visible = false
	start_button.grab_focus()

func _on_settings() -> void:
	level_panel.visible = false
	help_panel.visible = false
	settings_panel.visible = true
	settings_panel.get_child(0).queue_sort()
	_update_fullscreen_button()

func _on_key_settings() -> void:
	settings_panel.visible = false
	keys_panel.visible = true
	awaiting_action = ""
	_update_key_buttons()
	key_status.text = "키를 누르면 즉시 저장됩니다. Esc로 취소."
	keys_panel.get_child(0).queue_sort()

func _close_keys() -> void:
	keys_panel.visible = false
	settings_panel.visible = true
	awaiting_action = ""
	settings_panel.get_child(0).queue_sort()

func _on_key_button(action: String) -> void:
	awaiting_action = action
	key_status.text = "%s 키를 누르세요..." % action
	_update_key_buttons()

func _on_reset_keys() -> void:
	GameState.reset_keybinds()
	awaiting_action = ""
	_update_key_buttons()
	key_status.text = "기본 키로 초기화했습니다."

func _update_key_buttons() -> void:
	for action in key_buttons:
		key_buttons[action].text = "(키 입력...)" if action == awaiting_action else GameState.get_key_label(action)

func _close_settings() -> void:
	settings_panel.visible = false
	start_button.grab_focus()

func _on_fullscreen() -> void:
	GameState.toggle_fullscreen()
	await get_tree().create_timer(0.45).timeout
	_update_fullscreen_button()

func _on_touch_mode() -> void:
	GameState.touch_mode = (GameState.touch_mode + 1) % 3
	GameState.save_data()
	_update_touch_button()

func _update_touch_button() -> void:
	if not touch_button:
		return
	match GameState.touch_mode:
		1:
			touch_button.text = "터치 조작: 켜짐"
		2:
			touch_button.text = "터치 조작: 꺼짐"
		_:
			touch_button.text = "터치 조작: 자동"

func _on_ghost() -> void:
	GameState.ghost_enabled = not GameState.ghost_enabled
	GameState.save_data()
	_update_ghost_button()

func _update_ghost_button() -> void:
	if not ghost_button:
		return
	ghost_button.text = "고스트: 켜짐" if GameState.ghost_enabled else "고스트: 꺼짐"

func _on_export_playtest() -> void:
	if Playtest.attempts.is_empty():
		settings_status.text = "아직 저장된 플레이 기록이 없습니다."
		return
	if OS.get_name() == "Web":
		Playtest.export_web()
		settings_status.text = "플레이 로그 JSON을 내려받았습니다."
	else:
		var path := Playtest.export_desktop()
		settings_status.text = "저장됨: %s" % path

func _update_fullscreen_button() -> void:
	if not fullscreen_button:
		return
	fullscreen_button.text = "전체화면: 켜짐" if GameState.is_fullscreen() else "전체화면: 꺼짐"

func _start_level(index: int) -> void:
	var level: Dictionary = GameState.get_level_by_index(index)
	if level.is_empty():
		return
	var id: String = level["id"]
	var path: String = level["path"]
	if not GameState.is_level_unlocked(id):
		return
	GameState.current_level_id = id
	get_tree().change_scene_to_file(path)

func _on_sound() -> void:
	GameState.set_sound_enabled(not GameState.sound_enabled)
	_update_texts()

func _on_quit() -> void:
	get_tree().quit()

func _unhandled_input(event: InputEvent) -> void:
	if keys_panel and keys_panel.visible:
		if awaiting_action != "" and event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == KEY_ESCAPE:
				awaiting_action = ""
				key_status.text = "키 변경을 취소했습니다."
			else:
				var code: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
				GameState.set_keybind(awaiting_action, code)
				awaiting_action = ""
				key_status.text = "키를 저장했습니다."
			_update_key_buttons()
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("ui_cancel"):
			_close_keys()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel"):
		if leaderboard_panel.visible:
			_close_leaderboard()
			get_viewport().set_input_as_handled()
			return
		if achievements_panel.visible:
			_close_achievements()
			get_viewport().set_input_as_handled()
			return
		if level_panel.visible:
			_close_level_select()
			get_viewport().set_input_as_handled()
		elif help_panel.visible:
			_close_help()
			get_viewport().set_input_as_handled()
		elif settings_panel.visible:
			_close_settings()
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept") and not level_panel.visible and not help_panel.visible and not settings_panel.visible and not achievements_panel.visible and not leaderboard_panel.visible:
		_on_start()
		get_viewport().set_input_as_handled()
