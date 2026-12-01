class_name Universe
extends Node3D

@export var gravitational_constant: float = 1.0
@export var enabled: bool = true
@export var simulation_time_step: float = 0.001


func _ready() -> void:
	for child in get_children():
		if child is CelestrialBody:
			child.universe = self
