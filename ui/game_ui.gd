extends Control

signal velocity_set(velocity: float)
signal mars_launch()
## Indicates the game moved to the
## stage where we want to start the simulation
signal start_velocity_part()

@export_subgroup("UI Nodes")
@export var look_at_mars: Button
@export var trigger_velocity: Button
@export var mars_launch_button: Button
@export var velocity_slider: Slider
@export var velocity_nodes: Array[Control]


func _ready() -> void:
	trigger_velocity.pressed.connect(on_velocity_tigger)
	mars_launch_button.pressed.connect(trigger_launch)
	mars_launch_button.visible = false
	_set_velocity_nodes(false)
	look_at_mars.pressed.connect(_start_velocity_part)


func _start_velocity_part() -> void:
	start_velocity_part.emit()
	_set_velocity_nodes(true)
	look_at_mars.visible = false


func trigger_launch() -> void:
	mars_launch.emit()
	mars_launch_button.visible = false


func on_velocity_tigger() -> void:
	velocity_set.emit(velocity_slider.value)


func orbit_created() -> void:
	mars_launch_button.visible = true
	mars_launch_button.disabled = false
	_set_velocity_nodes(false)

func _set_velocity_nodes(v: bool)-> void:
	for n: Control in velocity_nodes:
		n.visible = v
