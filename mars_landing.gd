extends Node3D

## Invoked when the rocket is very near mars
signal mars_area_reached()
## Invoked when a mars orbit is found
signal mars_landing_found(result: Rocket.SimulationResult)

@export var rocket: Rocket
@export var distance: float = 10
@export var mars: RigidBody3D
@export var orbit_template: Orbit
@export var success_color: Color

var _result: Rocket.SimulationResult
var _result_scale: float
var _checking: bool

var _thread: Thread = Thread.new()

## Whether or not we found a valid orbit
var _success = false


func on_orbit_detected(simulation_result: Rocket.SimulationResult) -> void:
	global_position = simulation_result.target_position
	_checking = true
	_result = simulation_result


func _process(_delta: float) -> void:
	if !_checking: return
	var dist: float = (rocket.global_position - global_position).length()
	if dist < distance:
		rocket.simulation_enabled = false
		mars_area_reached.emit()
		_checking = false


func _exit_tree() -> void:
	_thread.wait_to_finish()


func create_landing(velocity_scale: float) -> void:
	if _thread.is_started():
		_thread.wait_to_finish()

	_thread.start(_create_orbit_async.bind(velocity_scale, rocket.global_position))


func _create_orbit_async(velocity_scale: float, rocket_position: Vector3) -> void:
	var curve: Curve3D = _get_curve(velocity_scale, rocket_position)
	_setup_orbit.call_deferred(curve)


func _get_curve(velocity_scale: float, rocket_position: Vector3) -> Curve3D:
	var new_velocity: Vector3 = rocket.current_velocity * velocity_scale
	var result: Rocket.SimulationResult = rocket.simulate(
		new_velocity,
		rocket_position,
		[mars],
		50000,
		3.0,
	)

	var curve: Curve3D = Curve3D.new()

	for p: Vector3 in result.points:
		curve.add_point(p)

	if result.targetReached:
		print("could land here")
		_result_scale = velocity_scale
		_success = true
		mars_landing_found.emit.call_deferred(result)

	return curve


func _setup_orbit(curve: Curve3D) -> void:
	var clone: Orbit = orbit_template.duplicate()
	clone.curve = curve
	clone.enabled = true
	add_sibling(clone)
	if _success:
		clone.set_color(success_color)


func land() -> void:
	_checking = false
	rocket.other_bodies = [mars]
	rocket.current_velocity = rocket.current_velocity * _result_scale
	rocket.simulation_enabled = true
