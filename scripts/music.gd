extends Node

var player: AudioStreamPlayer

func _ready() -> void:
	player = AudioStreamPlayer.new()
	player.stream = load("res://sounds/music_loop.wav")
	player.bus = "Music"
	player.volume_db = -6.0
	player.finished.connect(_on_finished)
	add_child(player)
	if player.stream:
		player.play()

func _on_finished() -> void:
	if player.stream:
		player.play()
