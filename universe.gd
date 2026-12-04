class_name Universe
extends Node3D

@export var gravitational_constant: float = 1.0
@export var enabled: bool = true
@export var simulation_time_step: float = 0.001

## Stores all rigid body positions of the scene
## this should only be used for static instances!
## Positions are never updated and this solution is very
## Hacky due to limited time on my end.
var body_positions: Dictionary[RigidBody3D, Vector3]


func _ready() -> void:
	for child in get_children():
		if child is CelestrialBody:
			child.universe = self

		if child is RigidBody3D:
			body_positions[child as RigidBody3D] = child.global_position
