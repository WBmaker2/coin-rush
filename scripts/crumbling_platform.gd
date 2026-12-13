extends Node3D

@export var warning_time := 0.7
@export var respawn_time := 3.0

var start_position: Vector3
var start_scale: Vector3
var static_body: StaticBody3D
var trigger_area: Area3D
var body_layer := 1
var body_mask := 1
var warning := false
var fallen := false
var timer := 0.0
var shake_time := 0.0
var label: Label3D

func _ready() -> void:
	add_to_group("crumbling_platforms")
	start_position = position
	start_scale = scale
	trigger_area = get_node_or_null("Area3D")
	label = get_node_or_null("Label")
	for child in get_children():
		if child is StaticBody3D:
			static_body = child
			break
	if static_body:
		body_layer = static_body.collision_layer
		body_mask = static_body.collision_mask
	if trigger_area:
		trigger_area.body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if warning:
		timer -= delta
		shake_time += delta
		position = start_position + Vector3(sin(shake_time * 55.0) * 0.04, 0, cos(shake_time * 47.0) * 0.04)
		if label:
			label.modulate = Color(1, 0.5, 0.2, 0.7 + 0.3 * sin(shake_time * 30.0))
		if timer <= 0.0:
			_collapse()
	elif fallen:
		timer -= delta
		if timer <= 0.0:
			reset_platform()

func _on_body_entered(body: Node3D) -> void:
	if warning or fallen or not body.is_in_group("player"):
		return
	warning = true
	timer = warning_time
	shake_time = 0.0
	Audio.play("res://sounds/fall.ogg")

func _collapse() -> void:
	warning = false
	fallen = true
	timer = respawn_time
	position = start_position
	visible = false
	if label:
		label.visible = false
	if static_body:
		static_body.collision_layer = 0
		static_body.collision_mask = 0
	if trigger_area:
		trigger_area.set_deferred("monitoring", false)

func reset_platform() -> void:
	warning = false
	fallen = false
	visible = true
	position = start_position
	scale = start_scale
	if label:
		label.visible = true
		label.modulate = Color(1, 0.75, 0.3, 1)
	if static_body:
		static_body.collision_layer = body_layer
		static_body.collision_mask = body_mask
	if trigger_area:
		trigger_area.set_deferred("monitoring", true)
