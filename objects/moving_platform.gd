extends AnimatableBody3D

@export var travel := Vector3(0, 0, 4)
@export var speed := 1.0

var start_position: Vector3
var phase := 0.0

func _ready() -> void:
	add_to_group("moving_platforms")
	start_position = position

func _physics_process(delta: float) -> void:
	phase += delta * speed
	position = start_position + travel * (0.5 - 0.5 * cos(phase))
