extends Area3D

@export var wind_direction := Vector3(0, 0, 1)
@export var strength := 2.2
@export var label_text := "WIND"

func _ready() -> void:
	add_to_group("wind_zones")
	var label := get_node_or_null("Label")
	if label:
		label.text = label_text

func _physics_process(_delta: float) -> void:
	var direction := (global_transform.basis * wind_direction).normalized()
	for body in get_overlapping_bodies():
		if body.is_in_group("player") and body.has_method("apply_wind"):
			body.apply_wind(direction * strength)
