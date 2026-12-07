class_name Tutorial
extends CanvasLayer

signal tutorial_visibility_changed(visible: bool)
signal try_out_requested()
signal sequence_finished(sequence_name: StringName)

const SEQ_INTRO: StringName = &"intro"
const SEQ_FORMULAS: StringName = &"formulas"
const SEQ_LANDING: StringName = &"landing"

@export var intro_pages: Array[Texture2D]
@export var formula_pages: Array[Texture2D]
@export var formulas_enabled: bool = false
@export var landing_pages: Array[Texture2D]
@export var landing_enabled: bool = true
@export var autostart: bool = true
@export var bubble_max_size: Vector2 = Vector2(520, 280)
@export var corner_bubble_max_size: Vector2 = Vector2(440, 280)
@export var formula_screen_margin: Vector2 = Vector2(24, 24)
@export var formula_astronaut_size: float = 90.0

@export_subgroup("UI Nodes")
@export var bubble: TextureRect
@export var astronaut: TextureRect
@export var back_button: Button
@export var next_button: Button
@export var page_label: Label

var _pages: Array[Texture2D] = []
var _index: int = 0
var _sequence: StringName = &""
var _formulas_shown: bool = false
var _landing_shown: bool = false
var _queued_sequence: StringName = &""
var _bubble_corner: Vector2
var _astronaut_rect: Rect2
var _tail_right_cache: Dictionary[Texture2D, bool] = {}


func _ready() -> void:
	visible = false
	_bubble_corner = Vector2(bubble.offset_left, bubble.offset_bottom)
	_astronaut_rect = Rect2(
		astronaut.offset_left, astronaut.offset_top,
		astronaut.offset_right - astronaut.offset_left,
		astronaut.offset_bottom - astronaut.offset_top,
	)
	back_button.pressed.connect(previous_page)
	next_button.pressed.connect(next_page)
	bubble.gui_input.connect(_on_bubble_input)
	if autostart:
		# deferred so every listener in the parent scene is connected
		show_sequence.call_deferred(SEQ_INTRO)


func _unhandled_input(event: InputEvent) -> void:
	if !visible:
		return
	if event.is_action_pressed("ui_right") or event.is_action_pressed("ui_accept"):
		next_page()
	elif event.is_action_pressed("ui_left"):
		previous_page()
	else:
		return
	get_viewport().set_input_as_handled()


func show_sequence(sequence_name: StringName) -> void:
	match sequence_name:
		SEQ_INTRO: _pages = intro_pages
		SEQ_FORMULAS: _pages = formula_pages
		SEQ_LANDING: _pages = landing_pages
		_:
			push_error("Unknown tutorial sequence: %s" % sequence_name)
			return

	if _pages.is_empty():
		return

	_sequence = sequence_name
	_index = 0
	visible = true
	_update_page()
	tutorial_visibility_changed.emit(true)


func next_page() -> void:
	if _index >= _pages.size() - 1:
		_close()
		return
	_index += 1
	_update_page()


func previous_page() -> void:
	if _index == 0:
		return
	_index -= 1
	_update_page()


func on_rocket_launched() -> void:
	if !formulas_enabled or _formulas_shown or visible:
		return
	_formulas_shown = true
	show_sequence(SEQ_FORMULAS)


func on_mars_area_reached() -> void:
	if !landing_enabled or _landing_shown:
		return
	_landing_shown = true
	if visible:
		_queued_sequence = SEQ_LANDING
	else:
		show_sequence(SEQ_LANDING)


func _close() -> void:
	var finished: StringName = _sequence
	visible = false
	_sequence = &""
	tutorial_visibility_changed.emit(false)
	sequence_finished.emit(finished)

	if finished == SEQ_INTRO:
		try_out_requested.emit()

	if _queued_sequence != &"":
		var next: StringName = _queued_sequence
		_queued_sequence = &""
		show_sequence(next)


func _update_page() -> void:
	var texture: Texture2D = _pages[_index]
	bubble.texture = texture
	_fit_bubble(texture.get_size())
	page_label.text = "Slide %d/%d" % [_index + 1, _pages.size()]
	back_button.disabled = _index == 0
	next_button.text = "Close" if _index == _pages.size() - 1 else ">"


func _on_bubble_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		next_page()


func _fit_bubble(texture_size: Vector2) -> void:
	var max_size: Vector2 = bubble_max_size if _sequence == SEQ_INTRO else corner_bubble_max_size
	var s: float = minf(max_size.x / texture_size.x, max_size.y / texture_size.y)
	var size: Vector2 = texture_size * s
	if _sequence != SEQ_INTRO:
		_place_top_right(size, _has_tail_on_right(bubble.texture))
	else:
		_place_bottom_left(size)


func _place_bottom_left(size: Vector2) -> void:
	_set_anchor_point(bubble, Vector2(0, 1))
	bubble.offset_left = _bubble_corner.x
	bubble.offset_right = _bubble_corner.x + size.x
	bubble.offset_bottom = _bubble_corner.y
	bubble.offset_top = _bubble_corner.y - size.y

	_set_anchor_point(astronaut, Vector2(0, 1))
	_set_offsets(astronaut, _astronaut_rect)
	astronaut.flip_h = false


func _place_top_right(size: Vector2, tail_right: bool) -> void:
	# the intro places the astronaut relative to the bubble's tail;
	# reuse that offset, shrunk to the smaller astronaut size
	var shrink: float = formula_astronaut_size / _astronaut_rect.size.x
	var astronaut_size: Vector2 = _astronaut_rect.size * shrink
	var astronaut_offset: Vector2 = (_astronaut_rect.position - _bubble_corner) * shrink

	# a right tail puts the astronaut past the bubble's right edge,
	# so move the bubble left until the astronaut fits on screen
	var right_edge: float = -formula_screen_margin.x
	if tail_right:
		# mirrored astronaut's right edge = tail.x - astronaut_offset.x
		right_edge -= maxf(0.0, -astronaut_offset.x)

	_set_anchor_point(bubble, Vector2(1, 0))
	bubble.offset_right = right_edge
	bubble.offset_left = right_edge - size.x
	bubble.offset_top = formula_screen_margin.y
	bubble.offset_bottom = bubble.offset_top + size.y

	var astronaut_pos: Vector2
	if tail_right:
		var tail: Vector2 = Vector2(bubble.offset_right, bubble.offset_bottom)
		astronaut_pos = Vector2(tail.x - astronaut_offset.x - astronaut_size.x, tail.y + astronaut_offset.y)
	else:
		var tail: Vector2 = Vector2(bubble.offset_left, bubble.offset_bottom)
		astronaut_pos = tail + astronaut_offset
	_set_anchor_point(astronaut, Vector2(1, 0))
	_set_offsets(astronaut, Rect2(astronaut_pos, astronaut_size))
	astronaut.flip_h = tail_right


func _has_tail_on_right(texture: Texture2D) -> bool:
	if _tail_right_cache.has(texture):
		return _tail_right_cache[texture]

	var result: bool = false
	var image: Image = texture.get_image()
	if image != null:
		if image.is_compressed():
			image.decompress()
		var w: int = image.get_width()
		for y in range(image.get_height() - 1, -1, -1):
			var sum: float = 0.0
			var count: int = 0
			for x in w:
				if image.get_pixel(x, y).a > 0.1:
					sum += x
					count += 1
			if count > 0:
				result = sum / count > w * 0.75
				break

	_tail_right_cache[texture] = result
	return result


func _set_anchor_point(control: Control, point: Vector2) -> void:
	control.anchor_left = point.x
	control.anchor_right = point.x
	control.anchor_top = point.y
	control.anchor_bottom = point.y


func _set_offsets(control: Control, rect: Rect2) -> void:
	control.offset_left = rect.position.x
	control.offset_top = rect.position.y
	control.offset_right = rect.end.x
	control.offset_bottom = rect.end.y
