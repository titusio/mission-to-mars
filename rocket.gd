extends CelestrialBody
class_name Rocket

@export var orbiting: CelestrialBody

@onready var model: Node3D = $Model

func _ready() -> void:
	if orbiting != null:
		# calling deferred because on ready the universe
		# variable on the base class is only set on ready
		# as well. deferred prevents a race condition
		orbit.call_deferred()
	
	# Godot 4 does not call the base method atomatically
	# anymore.
	super._ready()

func orbit() -> void:
	if orbiting != null:
		# don't trigger a simulation just yet
		# we'll calulate the necessary steps and then create the
		# orbit projection
		create_orbit(orbiting, false)
		# create_orbit(orbiting)

	var orbit_time = get_orbit_duration()
	universe.simulate_duration(orbit_time)

func create_orbit(relative_body: CelestrialBody, trigger_simulation: bool = true) -> void:
	if relative_body == self:
		push_error("Cannot create orbit around self")
		return

	var distance: float = (relative_body.global_position - self.global_position).length()
	var velocity: float = universe.gravitational_constant * relative_body.mass
	velocity = sqrt(velocity / distance)

	if current_velocity.is_zero_approx():
		push_warning("Cannot use a velocity of zero. The speed will mulitply the direciton.")
		return

	current_velocity = current_velocity.normalized() * velocity

	if trigger_simulation: universe.simulate()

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
