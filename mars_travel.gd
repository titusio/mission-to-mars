extends Node3D

signal rocket_launched()

@export var bodies: Array[RigidBody3D]
@export var rocket: Rocket
@export var necessary_distance: float = 1.0

var _result: Rocket.SimulationResult
# track whether we should start our
# simulation
var _should_start: bool


func _ready() -> void:
	# set global position to the rockets.
	# this way we can later check if the rocket is at it's starting
	# position and can therefore start the real simulation
	global_position = rocket.global_position


func _process(_delta: float) -> void:
	if !_should_start:
		return

	var distance: float = (rocket.global_position - self.global_position).length()
	if distance < necessary_distance:
		_launch_rocket()
		_should_start = false


## Invoked when the simulation detected mars orbit
func on_orbit_detected(simulation_result: Rocket.SimulationResult) -> void:
	_result = simulation_result


## Invoked when the rocket should start
func on_orbit_start() -> void:
	_should_start = true


func _launch_rocket() -> void:
	rocket.other_bodies = bodies
	rocket.global_position = self.global_position
	rocket.current_velocity = rocket.initial_velocity.normalized() * _result.initial_velocity
	rocket_launched.emit()
