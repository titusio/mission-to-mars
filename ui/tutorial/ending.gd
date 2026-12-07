extends CanvasLayer

@export var trigger_animation: StringName = &"landing"
@export var delay: float = 2.0
@export var fade_time: float = 0.8
@export var content: Control


func _ready() -> void:
	content.modulate.a = 0.0
	visible = false


func on_animation_finished(anim_name: StringName) -> void:
	if anim_name != trigger_animation:
		return
	await get_tree().create_timer(delay).timeout
	show_ending()


func show_ending() -> void:
	visible = true
	var tween: Tween = create_tween()
	tween.tween_property(content, "modulate:a", 1.0, fade_time)
