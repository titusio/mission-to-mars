extends Control

signal velocity_set(velocity: float)
signal mars_launch()

@export_subgroup("UI Nodes")
@export var mars_launch_button: Button
@export var velocity_slider: Slider
@export var velocity_nodes: Array[Control]


func _ready() -> void:
	velocity_slider.value_changed.connect(
		func(x):
			velocity_set.emit(x),
	)

	mars_launch_button.pressed.connect(
		func():
			mars_launch.emit(),
	)

	mars_launch_button.visible = false


func orbit_created() -> void:
	mars_launch_button.visible = true
	mars_launch_button.disabled = false
	for n: Control in velocity_nodes:
		n.visible = false
