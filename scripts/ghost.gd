extends Node

const SAMPLE_RATE := 10.0
const MAGIC := "CRG1"
const MAX_SAMPLES := 60000

var recording: Array[Vector4] = []
var recording_level := ""
var active := false
var elapsed := 0.0
var accumulator := 0.0
var player: Node3D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE


func start_recording(level_id: String, target: Node3D) -> void:
	if not GameState.ghost_enabled:
		return
	recording_level = level_id
	recording.clear()
	elapsed = 0.0
	accumulator = 0.0
	player = target
	active = true


func _physics_process(delta: float) -> void:
	if not active:
		return
	if not is_instance_valid(player) or not player.is_inside_tree():
		active = false
		player = null
		return
	elapsed += delta
	accumulator += delta
	if accumulator >= 1.0 / SAMPLE_RATE:
		accumulator = 0.0
		var pos := player.global_position
		recording.append(Vector4(pos.x, pos.y, pos.z, player.rotation.y))


func stop_recording(save_best: bool, total_time: float) -> void:
	active = false
	if save_best and recording.size() > 2:
		_save(total_time)
	recording.clear()
	player = null


func _path_for(level_id: String) -> String:
	return "user://ghost_%s.dat" % level_id


func has_ghost(level_id: String) -> bool:
	return FileAccess.file_exists(_path_for(level_id))


func load_ghost(level_id: String) -> Dictionary:
	var path := _path_for(level_id)
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var magic := file.get_buffer(4).get_string_from_ascii()
	if magic != MAGIC:
		return {}
	var rate := file.get_float()
	var total := file.get_float()
	var count := file.get_32()
	if rate <= 0.0 or count <= 0 or count > MAX_SAMPLES:
		return {}
	var samples: Array[Vector4] = []
	for i in count:
		samples.append(Vector4(file.get_float(), file.get_float(), file.get_float(), file.get_float()))
	return {"rate": rate, "total": total, "samples": samples}


func get_pose(ghost: Dictionary, time: float) -> Dictionary:
	var samples: Array = ghost.get("samples", [])
	if samples.is_empty():
		return {}
	var rate: float = float(ghost.get("rate", SAMPLE_RATE))
	var raw := time * rate
	var index := int(raw)
	if index >= samples.size() - 1:
		var last: Vector4 = samples[samples.size() - 1]
		return {
			"position": Vector3(last.x, last.y, last.z),
			"yaw": last.w,
			"finished": true,
		}
	var t := raw - float(index)
	var a: Vector4 = samples[index]
	var b: Vector4 = samples[index + 1]
	var pos := Vector3(a.x, a.y, a.z).lerp(Vector3(b.x, b.y, b.z), t)
	return {
		"position": pos,
		"yaw": lerp_angle(a.w, b.w, t),
		"finished": false,
	}


func _save(total_time: float) -> void:
	var file := FileAccess.open(_path_for(recording_level), FileAccess.WRITE)
	if file == null:
		return
	file.store_string(MAGIC)
	file.store_float(SAMPLE_RATE)
	file.store_float(total_time)
	file.store_32(recording.size())
	for sample in recording:
		file.store_float(sample.x)
		file.store_float(sample.y)
		file.store_float(sample.z)
		file.store_float(sample.w)
	file.close()
