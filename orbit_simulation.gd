extends Node3D

signal mars_orbit_found(result: Rocket.SimulationResult)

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
	var result: Rocket.SimulationResult = rocket.simulate(
		rocket.initial_velocity.normalized() * velocity,
		self.global_position,
		simulation_bodies,
		400000,
	)

	var curve: Curve3D = Curve3D.new()

	for p: Vector3 in result.points:
		curve.add_point(p)

	if result.targetReached:
		mars_orbit_found.emit(result)

	return curve
