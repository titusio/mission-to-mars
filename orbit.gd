extends Path3D
class_name Orbit

## Enables the path progress
var enabled: bool = false

@export var speed: float = 10

@onready var trail: PathFollow3D = $PathFollow3D


func _process(delta: float) -> void:
	if enabled:
		trail.progress += speed * delta
