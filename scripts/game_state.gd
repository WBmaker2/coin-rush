extends Node

const SAVE_PATH := "user://coin_rush_save.cfg"

const DEFAULT_BINDS := {
	"move_left": KEY_A,
	"move_right": KEY_D,
	"move_forward": KEY_W,
	"move_back": KEY_S,
	"jump": KEY_SPACE,
	"camera_left": KEY_LEFT,
	"camera_right": KEY_RIGHT,
	"camera_up": KEY_UP,
	"camera_down": KEY_DOWN,
	"zoom_in": KEY_PAGEUP,
	"zoom_out": KEY_PAGEDOWN,
}

const LEVELS := [
	{
		"id": "level_1",
		"name": "햇살 하늘정원",
		"path": "res://scenes/main.tscn",
		"time_limit": 180.0,
		"star_times": [90.0, 150.0, 999.0],
	},
	{
		"id": "level_2",
		"name": "노을 폐허",
		"path": "res://scenes/level_2.tscn",
		"time_limit": 240.0,
		"star_times": [130.0, 200.0, 999.0],
	},
	{
		"id": "level_3",
		"name": "별빛 성채",
		"path": "res://scenes/level_3.tscn",
		"time_limit": 300.0,
		"star_times": [190.0, 280.0, 999.0],
	},
	{
		"id": "level_4",
		"name": "바람의 고원",
		"path": "res://scenes/level_4.tscn",
		"time_limit": 300.0,
		"star_times": [170.0, 260.0, 999.0],
	},
	{
		"id": "level_5",
		"name": "무너지는 성벽",
		"path": "res://scenes/level_5.tscn",
		"time_limit": 300.0,
		"star_times": [180.0, 270.0, 999.0],
	},
]

var best_times: Dictionary = {}
var best_stars: Dictionary = {}
var unlocked_levels: Dictionary = {}
var sound_enabled := true
var master_volume := 0.8
var music_volume := 0.8
var sfx_volume := 0.9
var touch_mode := 0  # 0 = auto, 1 = always on, 2 = off
var ghost_enabled := true
var camera_sensitivity := 1.0
var keybinds: Dictionary = {}
var achievements: Dictionary = {}
var leaderboard: Dictionary = {}
var tutorial_seen := false
var current_level_id := "level_1"

func _ready() -> void:
	load_data()
	apply_sound()

func load_data() -> void:
	best_times.clear()
	best_stars.clear()
	unlocked_levels.clear()

	for level in LEVELS:
		var id: String = level["id"]
		best_times[id] = 0.0
		best_stars[id] = 0
		unlocked_levels[id] = id == "level_1"

	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		sound_enabled = bool(config.get_value("settings", "sound_enabled", true))
		master_volume = clamp(float(config.get_value("settings", "master_volume", 0.8)), 0.0, 1.0)
		music_volume = clamp(float(config.get_value("settings", "music_volume", 0.8)), 0.0, 1.0)
		sfx_volume = clamp(float(config.get_value("settings", "sfx_volume", 0.9)), 0.0, 1.0)
		touch_mode = int(config.get_value("settings", "touch_mode", 0))
		ghost_enabled = bool(config.get_value("settings", "ghost_enabled", true))
		camera_sensitivity = clamp(float(config.get_value("settings", "camera_sensitivity", 1.0)), 0.5, 2.0)
		if config.has_section("achievements"):
			for key in config.get_section_keys("achievements"):
				achievements[key] = bool(config.get_value("achievements", key, false))
		for level in LEVELS:
			var leaderboard_id: String = level["id"]
			var entries = config.get_value("leaderboard", leaderboard_id, [])
			leaderboard[leaderboard_id] = entries if entries is Array else []
		tutorial_seen = bool(config.get_value("settings", "tutorial_seen", false))
		for action in DEFAULT_BINDS:
			keybinds[action] = int(config.get_value("keybinds", action, DEFAULT_BINDS[action]))
		for level in LEVELS:
			var id: String = level["id"]
			best_times[id] = float(config.get_value("best_times", id, 0.0))
			best_stars[id] = int(config.get_value("best_stars", id, 0))
			unlocked_levels[id] = bool(config.get_value("progress", id + "_unlocked", id == "level_1"))

	# Older saves predate unlock tracking. If a level has a best time or stars,
	# treat it as cleared so existing players are not locked out of later levels.
	for i in range(LEVELS.size()):
		var id: String = LEVELS[i]["id"]
		var completed: bool = float(best_times.get(id, 0.0)) > 0.0 or int(best_stars.get(id, 0)) > 0
		if completed:
			unlocked_levels[id] = true
			if i + 1 < LEVELS.size():
				unlocked_levels[LEVELS[i + 1]["id"]] = true
	unlocked_levels["level_1"] = true
	for action in DEFAULT_BINDS:
		if not keybinds.has(action):
			keybinds[action] = DEFAULT_BINDS[action]
	apply_keybinds()

func save_data() -> void:
	var config := ConfigFile.new()
	config.set_value("settings", "sound_enabled", sound_enabled)
	config.set_value("settings", "master_volume", master_volume)
	config.set_value("settings", "music_volume", music_volume)
	config.set_value("settings", "sfx_volume", sfx_volume)
	config.set_value("settings", "touch_mode", touch_mode)
	config.set_value("settings", "ghost_enabled", ghost_enabled)
	config.set_value("settings", "camera_sensitivity", camera_sensitivity)
	config.set_value("settings", "tutorial_seen", tutorial_seen)
	for action in keybinds:
		config.set_value("keybinds", action, int(keybinds[action]))
	for id in achievements:
		config.set_value("achievements", id, achievements[id])
	for id in leaderboard:
		config.set_value("leaderboard", id, leaderboard[id])
	for id in best_times:
		config.set_value("best_times", id, best_times[id])
	for id in best_stars:
		config.set_value("best_stars", id, best_stars[id])
	for id in unlocked_levels:
		config.set_value("progress", id + "_unlocked", unlocked_levels[id])
	config.save(SAVE_PATH)

func is_level_unlocked(level_id: String) -> bool:
	return bool(unlocked_levels.get(level_id, false))

func get_best_time(level_id: String) -> float:
	return float(best_times.get(level_id, 0.0))

func get_best_stars(level_id: String) -> int:
	return int(best_stars.get(level_id, 0))

func add_leaderboard_entry(level_id: String, seconds: float, stars: int) -> void:
	var entries: Array = leaderboard.get(level_id, [])
	if not entries is Array:
		entries = []
	entries.append({
		"time": seconds,
		"stars": stars,
		"date": Time.get_date_string_from_system(),
	})
	entries.sort_custom(func(a, b): return float(a.get("time", 9999.0)) < float(b.get("time", 9999.0)))
	if entries.size() > 5:
		entries = entries.slice(0, 5)
	leaderboard[level_id] = entries
	save_data()

func get_leaderboard(level_id: String) -> Array:
	return leaderboard.get(level_id, [])

func get_leaderboard_url() -> String:
	return str(ProjectSettings.get_setting("leaderboard/url", ""))

func calculate_stars(level_id: String, seconds: float) -> int:
	for level in LEVELS:
		if level["id"] != level_id:
			continue
		var times: Array = level["star_times"]
		if seconds <= float(times[0]):
			return 3
		if seconds <= float(times[1]):
			return 2
		return 1
	return 1

func complete_level(level_id: String, seconds: float) -> Dictionary:
	var stars := calculate_stars(level_id, seconds)
	var previous_time := get_best_time(level_id)
	var previous_stars := get_best_stars(level_id)
	var is_record := previous_time <= 0.0 or seconds < previous_time

	if is_record:
		best_times[level_id] = seconds
	if stars > previous_stars:
		best_stars[level_id] = stars

	var level_index := get_level_index(level_id)
	if level_index >= 0 and level_index + 1 < LEVELS.size():
		var next_id: String = LEVELS[level_index + 1]["id"]
		unlocked_levels[next_id] = true

	save_data()
	return {
		"stars": stars,
		"best_time": get_best_time(level_id),
		"best_stars": get_best_stars(level_id),
		"is_record": is_record,
	}

func set_sound_enabled(enabled: bool) -> void:
	sound_enabled = enabled
	apply_sound()
	save_data()

func apply_sound() -> void:
	var master_bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(master_bus, not sound_enabled)
	AudioServer.set_bus_volume_db(master_bus, linear_to_db(max(master_volume, 0.001)))

	var music_bus := AudioServer.get_bus_index("Music")
	if music_bus >= 0:
		AudioServer.set_bus_volume_db(music_bus, linear_to_db(max(music_volume, 0.001)))

	var sfx_bus := AudioServer.get_bus_index("SFX")
	if sfx_bus >= 0:
		AudioServer.set_bus_volume_db(sfx_bus, linear_to_db(max(sfx_volume, 0.001)))

func apply_keybinds() -> void:
	for action in DEFAULT_BINDS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for event in InputMap.action_get_events(action):
			if event is InputEventKey:
				InputMap.action_erase_event(action, event)
		var key_event := InputEventKey.new()
		key_event.physical_keycode = int(keybinds.get(action, DEFAULT_BINDS[action]))
		InputMap.action_add_event(action, key_event)

func set_keybind(action: String, physical_keycode: int) -> void:
	if not DEFAULT_BINDS.has(action) or physical_keycode == 0:
		return
	keybinds[action] = physical_keycode
	apply_keybinds()
	save_data()

func reset_keybinds() -> void:
	keybinds = DEFAULT_BINDS.duplicate()
	apply_keybinds()
	save_data()

func get_key_label(action: String) -> String:
	return OS.get_keycode_string(int(keybinds.get(action, DEFAULT_BINDS.get(action, 0))))

func set_camera_sensitivity(value: float) -> void:
	camera_sensitivity = clamp(value, 0.5, 2.0)
	save_data()

func set_volume(bus_name: String, value: float) -> void:
	var volume: float = clamp(value, 0.0, 1.0)
	match bus_name:
		"Master":
			master_volume = volume
		"Music":
			music_volume = volume
		"SFX":
			sfx_volume = volume
	apply_sound()
	save_data()

func is_fullscreen() -> bool:
	if OS.get_name() == "Web":
		return bool(JavaScriptBridge.eval("document.fullscreenElement != null"))
	var mode := DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN

func toggle_fullscreen() -> bool:
	if OS.get_name() == "Web":
		if is_fullscreen():
			JavaScriptBridge.eval("if (document.exitFullscreen) document.exitFullscreen();")
		else:
			JavaScriptBridge.eval("if (document.documentElement.requestFullscreen) document.documentElement.requestFullscreen();")
		return not is_fullscreen()
	var next_mode := DisplayServer.WINDOW_MODE_WINDOWED if is_fullscreen() else DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(next_mode)
	return is_fullscreen()

func get_levels() -> Array:
	return LEVELS

func get_level_by_index(index: int) -> Dictionary:
	if index < 0 or index >= LEVELS.size():
		return {}
	return LEVELS[index]

func get_level_index(level_id: String) -> int:
	for i in range(LEVELS.size()):
		if LEVELS[i]["id"] == level_id:
			return i
	return -1

func get_level_name(level_id: String) -> String:
	for level in LEVELS:
		if level["id"] == level_id:
			return level["name"]
	return level_id

func format_time(seconds: float) -> String:
	if seconds <= 0.0:
		return "--:--"
	var total: int = max(0, int(ceil(seconds)))
	var minutes: int = int(total / 60.0)
	var secs: int = total % 60
	return "%d:%02d" % [minutes, secs]

func format_stars(stars: int) -> String:
	var count: int = clamp(stars, 0, 3)
	return "★".repeat(count) + "☆".repeat(3 - count)
