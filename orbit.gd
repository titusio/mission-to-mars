extends Path3D
class_name Orbit

## Enables the path progress
var enabled: bool = false

@export var speed: float = 10

@onready var trail: PathFollow3D = $PathFollow3D


func _process(delta: float) -> void:
	if enabled:
		trail.progress += speed * delta


func set_color(color: Color) -> void:
	$PathFollow3D/Node3D/Trail3D.color = color
	$PathFollow3D/Node3D/Trail3D.color_gradient = null

