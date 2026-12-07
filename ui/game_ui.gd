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
@export var bubble: Control
@export var astronaut: Control

func _ready() -> void:
	land_button.visible = false
	land_button.pressed.connect(func (): land.emit())

	trigger_velocity.pressed.connect(on_velocity_tigger)
	landing_trigger.pressed.connect(on_landing_trigger)
	mars_launch_button.pressed.connect(trigger_launch)
	mars_launch_button.visible = false
	_set_velocity_nodes(false)
	_set_landing_nodes(false)
	look_at_mars.pressed.connect(enter_velocity_phase)
	_refresh_bubble()


func enter_velocity_phase() -> void:
	if !look_at_mars.visible:
		return # already in the velocity phase
	start_velocity_part.emit()
	_set_velocity_nodes(true)
	look_at_mars.visible = false
	_refresh_bubble()


func set_input_locked(locked: bool) -> void:
	visible = !locked


func trigger_launch() -> void:
	mars_launch.emit()
	mars_launch_button.visible = false
	_refresh_bubble()


func on_velocity_tigger() -> void:
	velocity_set.emit(velocity_slider.value)


## Triggered to try out a landing velocity delta
func on_landing_trigger() -> void:
	landing_speed_set.emit(landing_slider.value)

func orbit_created() -> void:
	mars_launch_button.visible = true
	mars_launch_button.disabled = false
	_set_velocity_nodes(false)
	_refresh_bubble()


func on_mars_reached() -> void:
	_set_landing_nodes(true)
	_refresh_bubble()


## Called when the landing phase found a velocity
func on_landing_velocity_found() -> void:
	print("ui: found lancing v")
	_set_landing_nodes(false)
	land_button.visible = true
	_refresh_bubble()


func _set_velocity_nodes(v: bool) -> void:
	for n: Control in velocity_nodes:
		n.visible = v


func _set_landing_nodes(v: bool) -> void:
	print("Set landing nodes: ", v)
	for n: Control in landing_nodes:
			n.visible = v


func _refresh_bubble() -> void:
	var has_content: bool = false
	for node: Node in bubble.find_children("*", "Control", true, false):
		if (node is BaseButton or node is Range) and (node as Control).visible:
			has_content = true
			break
	bubble.visible = has_content
	astronaut.visible = has_content
