class_name CelestrialBody
extends RigidBody3D

var universe: Universe

## List of Celestrial Bodies this planet
@export var other_bodies: Array[RigidBody3D] = []

var current_velocity: Vector3 = Vector3.ZERO

@export var initial_velocity: Vector3


func _physics_process(delta: float) -> void:
	current_velocity = update_velocity(delta, current_velocity, self.global_position)
	update_position(delta)


func set_velocity(velocity: Vector3) -> void:
	current_velocity = velocity


func update_velocity(timeStep: float, c_velocity: Vector3, g_position: Vector3) -> Vector3:
	for other_planet in other_bodies:
		if other_planet == self:
			continue

		var sqr_dst: float = (other_planet.global_position - g_position).length_squared()
		var force_dir: Vector3 = (other_planet.global_position - g_position).normalized()
		var force: Vector3 = (
			force_dir * universe.gravitational_constant * self.mass * other_planet.mass
		) / sqr_dst
		var acceleration: Vector3 = force / mass


		c_velocity += acceleration * timeStep

	return c_velocity


func update_position(delta: float):
	global_position += current_velocity * delta
