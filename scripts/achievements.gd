extends Node

signal unlocked(id: String, title: String)

const DEFINITIONS := [
	{"id": "first_clear", "title": "첫 클리어", "desc": "아무 레벨이나 클리어"},
	{"id": "no_hit", "title": "무결점", "desc": "한 레벨을 사망·위험 피격 없이 클리어"},
	{"id": "three_star", "title": "별 셋", "desc": "한 레벨에서 별 3개 획득"},
	{"id": "speed_2", "title": "폐허의 질주", "desc": "레벨 2를 1분 30초 안에 클리어"},
	{"id": "key_master", "title": "성채의 열쇠", "desc": "레벨 3 클리어"},
	{"id": "wind_rider", "title": "바람을 가르며", "desc": "레벨 4 클리어"},
	{"id": "ghost_beater", "title": "고스트 헌터", "desc": "최고 기록 고스트를 이기기"},
	{"id": "all_clear", "title": "모든 여정", "desc": "모든 레벨 클리어"},
	{"id": "all_stars", "title": "완벽한 별", "desc": "모든 레벨에서 별 3개 획득"},
]


func get_definitions() -> Array:
	return DEFINITIONS


func is_unlocked(id: String) -> bool:
	return bool(GameState.achievements.get(id, false))


func check_level_clear(level_id: String, elapsed: float, falls: int, hazards: int, ghost_beaten: bool) -> void:
	_unlock("first_clear")
	if falls == 0 and hazards == 0:
		_unlock("no_hit")
	if GameState.get_best_stars(level_id) >= 3:
		_unlock("three_star")
	if level_id == "level_2" and elapsed <= 90.0:
		_unlock("speed_2")
	if level_id == "level_3":
		_unlock("key_master")
	if level_id == "level_4":
		_unlock("wind_rider")
	if ghost_beaten:
		_unlock("ghost_beater")

	var all_cleared := true
	var all_stars := true
	for level in GameState.get_levels():
		var id: String = level["id"]
		if GameState.get_best_time(id) <= 0.0:
			all_cleared = false
		if GameState.get_best_stars(id) < 3:
			all_stars = false
	if all_cleared:
		_unlock("all_clear")
	if all_stars:
		_unlock("all_stars")


func _unlock(id: String) -> void:
	if GameState.achievements.get(id, false):
		return
	var title := id
	for definition in DEFINITIONS:
		if definition["id"] == id:
			title = definition["title"]
			break
	GameState.achievements[id] = true
	GameState.save_data()
	unlocked.emit(id, title)
