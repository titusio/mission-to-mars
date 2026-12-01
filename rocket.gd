extends CelestrialBody
class_name Rocket

@export var orbiting: RigidBody3D
@export var orbitPath: Path3D
@onready var model: Node3D = $Model


func _ready() -> void:
	if orbiting != null:
		# calling deferred because on ready the universe
		# variable on the base class is only set on ready
		# as well. deferred prevents a race condition
		orbit.call_deferred()


func orbit() -> void:
	if orbiting == null:
		push_error("need a body to orbit arround")
		return

	var orbit_velocity: Vector3 = create_orbit(orbiting)
	current_velocity = orbit_velocity

	var orbit_time = get_orbit_duration()
	var points: PackedVector3Array = simulate_duration(orbit_time, orbit_velocity, global_position)

	var curve: Curve3D = Curve3D.new()

	if orbitPath != null:
		for p in points:
			curve.add_point(p)
		orbitPath.curve = curve
	else:
		push_error("Curve not set for vector")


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


func get_orbit_duration() -> float:
	var speed: float = current_velocity.length()
	if is_zero_approx(speed):
		push_error("Cannot caclulate orbit duration with a zero speed!")
		return 0.0

	var radius: float = (orbiting.global_position - self.global_position).length()

	var circumference: float = 2.0 * PI * radius
	var duration = circumference / speed
	return duration


func simulate(
	velocity: Vector3,
	current_position: Vector3,
	steps: int = 80000,
) -> PackedVector3Array:
	var positions: PackedVector3Array = []

	var simulation_start = Time.get_ticks_msec()

	var pos: Vector3 = current_position

	print("start simulation")

	# simulate
	for i in range(steps):
		velocity = update_velocity(universe.simulation_time_step, velocity, pos)
		pos = pos + velocity * universe.simulation_time_step
		positions.append(pos)

	var simulation_end = Time.get_ticks_msec()
	print("simulation took ", simulation_end - simulation_start, " milliseconds")

	return positions


func simulate_duration(
	duration: float,
	velocity: Vector3,
	current_position: Vector3,
) -> PackedVector3Array:
	var stepsf: float = duration / universe.simulation_time_step
	return simulate(velocity, current_position, ceili(stepsf))
