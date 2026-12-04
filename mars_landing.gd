extends Node3D

## Invoked when the rocket is very near mars
signal mars_area_reached()

@export var rocket: Rocket
@export var distance: float = 10

var _result: Rocket.SimulationResult
var _checking: bool

func on_orbit_detected(simulation_result: Rocket.SimulationResult) -> void:
	global_position = simulation_result.target_position
	_checking = true
	_result = simulation_result


func _process(_delta: float) -> void:
	var dist: float = (rocket.global_position - global_position).length()
	if dist < distance:
		rocket.simulation_enabled = false
		mars_area_reached.emit()
