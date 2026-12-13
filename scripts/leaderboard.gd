extends Node

var request: HTTPRequest
var pending_callback: Callable


func _ready() -> void:
	request = HTTPRequest.new()
	add_child(request)
	request.request_completed.connect(_on_request_completed)


func submit(level_id: String, seconds: float, stars: int, player_name := "YOU") -> void:
	var base_url := GameState.get_leaderboard_url().strip_edges().trim_suffix("/")
	if base_url.is_empty():
		return
	var body := JSON.stringify({
		"level_id": level_id,
		"time": seconds,
		"stars": stars,
		"name": player_name,
	})
	request.request(base_url + "/scores", ["Content-Type: application/json"], HTTPClient.METHOD_POST, body)


func fetch(level_id: String, callback: Callable) -> void:
	var base_url := GameState.get_leaderboard_url().strip_edges().trim_suffix("/")
	if base_url.is_empty():
		callback.call([])
		return
	pending_callback = callback
	var result := request.request(base_url + "/scores?level_id=" + level_id.uri_encode())
	if result != OK:
		callback.call([])
		pending_callback = Callable()


func _on_request_completed(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if not pending_callback.is_valid():
		return
	var callback := pending_callback
	pending_callback = Callable()
	if response_code < 200 or response_code >= 300:
		callback.call([])
		return
	var parsed = JSON.parse_string(body.get_string_from_utf8())
	if parsed is Array:
		callback.call(parsed)
	else:
		callback.call([])
