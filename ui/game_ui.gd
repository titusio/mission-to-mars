extends Control

signal velocity_set(velocity: float)

@export_subgroup("UI Nodes")
@export var mars_launch_button: Button
@export var velocity_slider: Slider


func _ready() -> void:
	velocity_slider.value_changed.connect(
		func(x):
			velocity_set.emit(x);
	)


func orbit_created() -> void:
	print("here")
	mars_launch_button.disabled = false
