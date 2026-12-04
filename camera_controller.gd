extends Camera3D

@export var travel_camera: Camera3D
@export var mars_camera: Camera3D

@export var transition_time: float = 2.0


## Called via signal when the demo enters
## the velocity phase
func on_velocity_start() -> void:
	tween(travel_camera)


func on_near_mars() -> void:
	tween(mars_camera)


func tween(cam: Camera3D) -> void:
	var t: Tween = get_tree().create_tween()
	t.set_parallel()
	t.set_ease(Tween.EASE_IN_OUT)
	t.tween_property(self, "global_position", cam.global_position, transition_time)
	t.tween_property(self, "global_rotation", cam.global_rotation, transition_time)
