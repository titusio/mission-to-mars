extends Node3D

signal mars_orbit_found(result: Rocket.SimulationResult)

@export var simulation_bodies: Array[RigidBody3D]
@export var rocket: Rocket
@export var orbit_template: Orbit
@export var success_color: Color

var _thread: Thread = Thread.new()

var _success: bool = false

func _exit_tree() -> void:
	_thread.wait_to_finish()


func set_velocity(velocity: float) -> void:
	if rocket == null:
		push_error("rocket not set!")
		return

	if _thread.is_started():
		_thread.wait_to_finish()
	_thread.start(_set_velocity_async.bind(global_position, velocity))


func _set_velocity_async(starting_position: Vector3, velocity: float) -> void:
	var curve: Curve3D = _get_curve(starting_position, velocity)
	_setup_orbit.call_deferred(curve)


func _setup_orbit(curve: Curve3D) -> void:
	var clone: Orbit = orbit_template.duplicate()
	clone.curve = curve
	clone.enabled = true
	if _success: clone.set_color(success_color)
	add_sibling(clone)


func _get_curve(starting_position: Vector3, velocity: float) -> Curve3D:
	var result: Rocket.SimulationResult = rocket.simulate(
		rocket.initial_velocity.normalized() * velocity,
		starting_position,
		simulation_bodies,
		100000,
	)

	var curve: Curve3D = Curve3D.new()

	for p: Vector3 in result.points:
		curve.add_point(p)

	if result.targetReached:
		_success = true
		mars_orbit_found.emit.call_deferred(result)

	return curve
