extends Control

signal velocity_set(velocity: float)
signal landing_speed_set(diff: float)
signal mars_launch()
## Indicates the game moved to the
## stage where we want to start the simulation
signal start_velocity_part()

signal land()

@export_subgroup("UI Nodes")
@export var look_at_mars: Button
@export var trigger_velocity: Button
@export var mars_launch_button: Button
@export var velocity_slider: Slider
@export var landing_slider: Slider
@export var landing_trigger: Button
@export var velocity_nodes: Array[Control]
@export var landing_nodes: Array[Control]
@export var land_button: Button

func _ready() -> void:
	land_button.visible = false
	land_button.pressed.connect(func (): land.emit())

	trigger_velocity.pressed.connect(on_velocity_tigger)
	landing_trigger.pressed.connect(on_landing_trigger)
	mars_launch_button.pressed.connect(trigger_launch)
	mars_launch_button.visible = false
	_set_velocity_nodes(false)
	_set_landing_nodes(false)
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


## Triggered to try out a landing velocity delta
func on_landing_trigger() -> void:
	landing_speed_set.emit(landing_slider.value)

func orbit_created() -> void:
	mars_launch_button.visible = true
	mars_launch_button.disabled = false
	_set_velocity_nodes(false)


func on_mars_reached() -> void:
	_set_landing_nodes(true)


## Called when the landing phase found a velocity
func on_landing_velocity_found() -> void:
	print("ui: found lancing v")
	_set_landing_nodes(false)
	land_button.visible = true


func _set_velocity_nodes(v: bool) -> void:
	for n: Control in velocity_nodes:
		n.visible = v


func _set_landing_nodes(v: bool) -> void:
	print("Set landing nodes: ", v)
	for n: Control in landing_nodes:
			n.visible = v
