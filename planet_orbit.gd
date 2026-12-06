extends Node3D

@export var sun: Node3D
@export var orbit: Orbit

func _ready() -> void:
	var dist: float = (global_position - sun.global_position).length()

	var num_steps: int = 360

	var curve: Curve3D = Curve3D.new()

	for step: int in range(num_steps):
		var angle: float = step as float / num_steps as float
		angle *= PI * 2
		var pos = Vector3(cos(angle), global_position.y, sin(angle)) * dist
		curve.add_point(pos)

	orbit.curve = curve
	orbit.enabled = true
