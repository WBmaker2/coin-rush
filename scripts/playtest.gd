extends Node

const LOG_PATH := "user://playtest_log.json"
const MAX_ATTEMPTS := 200

var attempts: Array = []
var current: Dictionary = {}
var current_start_msec := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_log()


func begin(level_id: String) -> void:
	current = {
		"level_id": level_id,
		"input_mode": "keyboard",
		"ghost_enabled": GameState.ghost_enabled,
		"started_at": Time.get_datetime_string_from_system(),
		"elapsed": 0.0,
		"falls": 0,
		"hazards": 0,
		"checkpoints": 0,
		"key_time": 0.0,
		"coins": 0,
		"result": "in_progress",
		"stars": 0,
	}
	current_start_msec = Time.get_ticks_msec()


func set_input_mode(mode: String) -> void:
	if not current.is_empty():
		current["input_mode"] = mode


func record_fall(reason: String) -> void:
	if current.is_empty():
		return
	current["falls"] = int(current.get("falls", 0)) + 1
	if reason == "hazard":
		current["hazards"] = int(current.get("hazards", 0)) + 1


func record_checkpoint() -> void:
	if current.is_empty():
		return
	current["checkpoints"] = int(current.get("checkpoints", 0)) + 1


func record_key(elapsed: float) -> void:
	if current.is_empty():
		return
	current["key_time"] = elapsed


func finish(result: String, elapsed: float, coins: int, stars: int, best_time: float) -> void:
	if current.is_empty():
		return
	current["result"] = result
	current["elapsed"] = elapsed
	current["coins"] = coins
	current["stars"] = stars
	current["best_time"] = best_time
	current["finished_at"] = Time.get_datetime_string_from_system()
	current["duration_ms"] = Time.get_ticks_msec() - current_start_msec
	attempts.append(current.duplicate(true))
	current = {}
	if attempts.size() > MAX_ATTEMPTS:
		attempts = attempts.slice(attempts.size() - MAX_ATTEMPTS)
	_save_log()


func export_json() -> String:
	var payload := {
		"version": 1,
		"game": "Coin Rush",
		"exported_at": Time.get_datetime_string_from_system(),
		"attempts": attempts,
	}
	return JSON.stringify(payload, "  ")


func export_web() -> void:
	var json_text := export_json()
	var js_string := JSON.stringify(json_text)
	var code := """(function(){
		var text = %s;
		var blob = new Blob([text], {type: 'application/json'});
		var url = URL.createObjectURL(blob);
		var a = document.createElement('a');
		a.href = url;
		a.download = 'coin-rush-playtest.json';
		document.body.appendChild(a);
		a.click();
		a.remove();
		setTimeout(function(){ URL.revokeObjectURL(url); }, 2000);
	})();""" % js_string
	JavaScriptBridge.eval(code)


func export_desktop() -> String:
	var path := "user://playtest_export.json"
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_string(export_json())
		file.close()
	DisplayServer.clipboard_set(export_json())
	return ProjectSettings.globalize_path(path)


func _save_log() -> void:
	var file := FileAccess.open(LOG_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(export_json())
	file.close()


func _load_log() -> void:
	if not FileAccess.file_exists(LOG_PATH):
		return
	var file := FileAccess.open(LOG_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary and parsed.get("attempts") is Array:
		attempts = parsed["attempts"]
