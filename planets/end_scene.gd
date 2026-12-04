extends RigidBody3D

@export var rocket: Rocket
@export var distance: float = 3
@export var end_scene: PackedScene

func _process(_delta: float) -> void:
	var dist = (rocket.global_position - global_position).length()
	if dist <= distance:
		get_tree().change_scene_to_packed(end_scene)
