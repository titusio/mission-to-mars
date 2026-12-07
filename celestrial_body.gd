class_name CelestrialBody
extends RigidBody3D

var universe: Universe

## List of Celestrial Bodies this planet
@export var other_bodies: Array[RigidBody3D] = []

var current_velocity: Vector3 = Vector3.ZERO

@export var initial_velocity: Vector3

var simulation_enabled: bool = true


func _physics_process(delta: float) -> void:
	if !simulation_enabled:
		return

	delta *= 2

	current_velocity = update_velocity(delta, current_velocity, self.global_position, other_bodies)
	update_position(delta)


func set_velocity(velocity: Vector3) -> void:
	current_velocity = velocity


func update_velocity(
	timeStep: float,
	c_velocity: Vector3,
	g_position: Vector3,
	bodies: Array[RigidBody3D],
) -> Vector3:
	for b in bodies:
		if b == self:
			continue

		var sqr_dst: float = (universe.body_positions[b] - g_position).length_squared()
		var force_dir: Vector3 = (universe.body_positions[b] - g_position).normalized()
		var force: Vector3 = (force_dir * universe.gravitational_constant * self.mass * b.mass) / sqr_dst
		var acceleration: Vector3 = force / mass

		c_velocity += acceleration * timeStep

	return c_velocity


func update_position(delta: float):
	global_position += current_velocity * delta
