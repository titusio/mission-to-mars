extends Node3D

@export var simulation_bodies: Array[RigidBody3D]
@export var rocket: Rocket
@export var orbit_template: Orbit


func set_velocity(velocity: float) -> void:
	if rocket == null:
		push_error("rocket not set!")
		return

	var clone: Orbit = orbit_template.duplicate()
	clone.curve = _get_curve(velocity)
	clone.enabled = true
	add_sibling(clone)


func _get_curve(velocity: float) -> Curve3D:
	var points: PackedVector3Array = rocket.simulate(
		rocket.initial_velocity.normalized() * velocity,
		self.global_position,
		simulation_bodies,400000
	)

	print(self.global_position)

	print()
	print("Current rocket velocity: ", rocket.current_velocity.length())
	print("Set velocity: ", (rocket.initial_velocity.normalized() * velocity).length())

	var curve: Curve3D = Curve3D.new()

	for p: Vector3 in points:
		curve.add_point(p)

	return curve
