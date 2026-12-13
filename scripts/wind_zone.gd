extends Area3D

@export var wind_direction := Vector3(0, 0, 1)
@export var strength := 2.2
@export var label_text := "WIND"

var streaks: Array[MeshInstance3D] = []

func _ready() -> void:
	add_to_group("wind_zones")
	var label := get_node_or_null("Label")
	if label:
		label.text = label_text
	_build_streaks()

func _build_streaks() -> void:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0.62, 0.95, 1.0, 0.55)
	material.emission_enabled = true
	material.emission = Color(0.35, 0.85, 1.0)
	material.emission_energy_multiplier = 0.5
	for i in 7:
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.06, 0.06, 1.5)
		var streak := MeshInstance3D.new()
		streak.mesh = mesh
		streak.material_override = material
		streak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		streak.position = Vector3(randf_range(-2.4, 2.4), randf_range(-1.7, 1.7), randf_range(-2.8, 2.8))
		add_child(streak)
		streaks.append(streak)

func _process(delta: float) -> void:
	for streak in streaks:
		streak.position.z += delta * 3.5
		if streak.position.z > 3.0:
			streak.position.z = -3.0

func _physics_process(_delta: float) -> void:
	var direction := (global_transform.basis * wind_direction).normalized()
	for body in get_overlapping_bodies():
		if body.is_in_group("player") and body.has_method("apply_wind"):
			body.apply_wind(direction * strength)
