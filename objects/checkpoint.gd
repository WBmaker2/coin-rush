extends Area3D

signal checkpoint_reached(checkpoint: Area3D)

@export var checkpoint_name := "Checkpoint"

var active := false

@onready var glow: OmniLight3D = get_node_or_null("Glow") as OmniLight3D
@onready var label: Label3D = get_node_or_null("Label") as Label3D

func _ready() -> void:
	add_to_group("checkpoints")
	body_entered.connect(_on_body_entered)
	_apply_visual()

func _on_body_entered(body: Node3D) -> void:
	if active:
		return
	if not body.is_in_group("player"):
		return

	active = true
	_apply_visual()
	checkpoint_reached.emit(self)

func get_respawn_position() -> Vector3:
	return global_position + Vector3(0, 1.2, 0)

func set_active(value: bool) -> void:
	active = value
	_apply_visual()

func _apply_visual() -> void:
	if glow:
		glow.light_color = Color(0.3, 1.0, 0.45) if active else Color(0.3, 0.8, 1.0)
		glow.light_energy = 2.0 if active else 0.8
	if label:
		label.text = "CHECK!" if active else "CHECK"
		label.modulate = Color(0.4, 1.0, 0.5) if active else Color(0.7, 0.9, 1.0)
