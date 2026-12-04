extends Control

signal velocity_set(velocity: float)
signal mars_launch()

@export_subgroup("UI Nodes")
@export var trigger_velocity: Button
@export var mars_launch_button: Button
@export var velocity_slider: Slider
@export var velocity_nodes: Array[Control]


func _ready() -> void:
	trigger_velocity.pressed.connect(on_velocity_tigger)

	mars_launch_button.pressed.connect(trigger_launch)

	mars_launch_button.visible = false


func trigger_launch() -> void:
	mars_launch.emit()
	mars_launch_button.visible = false


func on_velocity_tigger() -> void:
	velocity_set.emit(velocity_slider.value)


func orbit_created() -> void:
	mars_launch_button.visible = true
	mars_launch_button.disabled = false
	for n: Control in velocity_nodes:
		n.visible = false
