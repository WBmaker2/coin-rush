extends StaticBody3D

@export var open_offset := Vector3(0, 4, 0)

var opened := false

@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var label: Label3D = get_node_or_null("Label")

func _ready() -> void:
	add_to_group("doors")

func open_door() -> void:
	if opened:
		return
	opened = true
	if label:
		label.text = "OPEN"
		label.modulate = Color(0.4, 1.0, 0.5)

	var tween := create_tween()
	tween.tween_property(self, "position", position + open_offset, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(_finish_open)

func _finish_open() -> void:
	visible = false
	collision_shape.set_deferred("disabled", true)
