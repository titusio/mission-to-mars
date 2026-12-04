extends CelestrialBody
class_name Rocket

@export var orbiting: RigidBody3D
@export var orbitPath: Path3D

@export_subgroup("Target")
@export var target: RigidBody3D
@export var target_distance: float

@onready var model: Node3D = $Model

## The position of the target we are trying to reach.
## This value is there because we need to access the
## targets position on a thread.
var _target_position: Vector3


class SimulationResult:
	var points: PackedVector3Array
	var targetReached: bool
	var target_position: Vector3
	var initial_velocity: Vector3


func _ready() -> void:
	_target_position = target.global_position
	if orbiting != null:
		# calling deferred because on ready the universe
		# variable on the base class is only set on ready
		# as well. deferred prevents a race condition
		orbit.call_deferred()


## Creates an obrbit around the object set in the inspector
func orbit() -> void:
	if orbiting == null:
		push_error("need a body to orbit arround")
		return

	var orbit_velocity: Vector3 = create_orbit(orbiting)
	current_velocity = orbit_velocity

	var orbit_time = get_orbit_duration()

	var points: PackedVector3Array = simulate(
		orbit_velocity,
		global_position,
		other_bodies,
		get_simulation_steps(orbit_time),
	).points

	var curve: Curve3D = Curve3D.new()

	if orbitPath != null:
		for p in points:
			curve.add_point(p)
		orbitPath.curve = curve
	else:
		push_error("Curve not set for vector")


## Calculates the necessary velocity to orbit around
## the relative_body
func create_orbit(relative_body: RigidBody3D) -> Vector3:
	if relative_body == self:
		push_error("Cannot create orbit around self")
		return Vector3.ZERO

	var distance: float = (relative_body.global_position - self.global_position).length()
	var velocity: float = universe.gravitational_constant * relative_body.mass
	velocity = sqrt(velocity / distance)

	if initial_velocity.is_zero_approx():
		push_warning("Cannot use a velocity of zero. The speed will mulitply the direciton.")
		return Vector3.ZERO

	return initial_velocity.normalized() * velocity


func _process(_delta: float) -> void:
	if current_velocity.length_squared() < 0.0001:
		return

	var direction = current_velocity.normalized()
	model.look_at(model.global_position + direction, Vector3.UP)
	model.rotate_object_local(Vector3.LEFT, deg_to_rad(90))


## Calculates how long and orbit would take
## given the current velocity
func get_orbit_duration() -> float:
	var speed: float = current_velocity.length()
	if is_zero_approx(speed):
		push_error("Cannot caclulate orbit duration with a zero speed!")
		return 0.0

	var radius: float = (orbiting.global_position - self.global_position).length()

	var circumference: float = 2.0 * PI * radius
	var duration = circumference / speed
	return duration


## Runs a physics simulation
func simulate(
	velocity: Vector3,
	current_position: Vector3,
	bodies: Array[RigidBody3D],
	steps: int = 80000,
	t_distance: float = -1,
) -> SimulationResult:
	var positions: PackedVector3Array = []
	var initial_velocioty: Vector3 = velocity

	var pos: Vector3 = current_position
	var target_reached: bool = false

	var distance_check: float = target_distance if is_equal_approx(t_distance, -1) else t_distance
	print("check distance ", distance_check)

	# simulate
	for i in range(steps):
		velocity = update_velocity(universe.simulation_time_step, velocity, pos, bodies)
		pos = pos + velocity * universe.simulation_time_step
		positions.append(pos)

		if target == null:
			continue

		# calculate if we would reach our target with on the current trajectory
		var dist: float = (pos - _target_position).length()
		if dist <= distance_check:
			print("we would reach mars on this way!")
			print(dist)
			target_reached = true
			break

	var result: SimulationResult = SimulationResult.new()
	result.points = positions
	result.targetReached = target_reached
	result.target_position = positions[positions.size() - 1] # last position
	result.initial_velocity = initial_velocioty
	return result


## Calculates how many simulation steps a duration would take
func get_simulation_steps(duration: float) -> int:
	return ceili(duration / universe.simulation_time_step)
