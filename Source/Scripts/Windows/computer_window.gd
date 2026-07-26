extends Panel
class_name ComputerWindow

signal window_closed(window: ComputerWindow)
signal window_minimized_toggled(window: ComputerWindow, is_minimized: bool)

@export var window_title: String = "New Window"
var resize_threshold: float = 8.0

@export var minimize_duration: float = 0.25
@export var transition_duration: float = 0.15

var _active_tween: Tween
var _restored_position: Vector2 = Vector2.ZERO

var icon_pos: Vector2 = Vector2(-1.0, -1.0)
var start: Vector2 = Vector2.ZERO
var initialPosition: Vector2 = Vector2.ZERO
var isMoving: bool = false
var isResizing: bool = false
var resizeX: bool = false
var resizeY: bool = false
var initialSize: Vector2 = Vector2.ZERO

var resizingLeft: bool = false
var resizingTop: bool = false

var is_minimized: bool = false
var is_closing: bool = false
var grab_threshold: float = 32.0
const BUTTON_AREA_SIZE: float = 80.0

@onready var title_bar: Control = $VBoxContainer/TitleBar
@onready var content_area: Control = $VBoxContainer/ContentArea
@onready var min_btn: Button = $VBoxContainer/TitleBar/MinimizeButton
@onready var close_btn: Button = $VBoxContainer/TitleBar/CloseButton
@onready var window_title_label: Label = $VBoxContainer/TitleBar/WindowTitleLabel

func _ready() -> void:
	if title_bar:
		grab_threshold = title_bar.custom_minimum_size.y
	
	custom_minimum_size = Vector2(max(custom_minimum_size.x, 100.0), max(custom_minimum_size.y, grab_threshold))
	
	if min_btn:
		min_btn.pressed.connect(_on_minimize_pressed)
	if close_btn:
		close_btn.pressed.connect(_on_close_pressed)

	if Taskbar.taskbar_node != null:
		Taskbar.taskbar_node.register_window(self, window_title, icon_pos)
	window_title_label.text = "   " + window_title

	modulate.a = 0.0
	scale = Vector2(0.9, 0.9)
	call_deferred("_play_open_transition")

func _play_open_transition() -> void:
	pivot_offset = size / 2.0
	
	var tween: Tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 1.0, transition_duration)
	tween.tween_property(self, "scale", Vector2.ONE, transition_duration)

func _on_close_pressed() -> void:
	if is_closing:
		return
		
	is_closing = true
	close_btn.disabled = true
	min_btn.disabled = true
	
	if _active_tween and _active_tween.is_running():
		_active_tween.kill()
		
	pivot_offset = size / 2.0
	
	var tween: Tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "modulate:a", 0.0, transition_duration)
	tween.tween_property(self, "scale", Vector2(0.8, 0.8), transition_duration)
	
	tween.chain().tween_callback(_finish_close)

func _finish_close() -> void:
	window_closed.emit(self)
	queue_free()

func _on_minimize_pressed() -> void:
	toggle_minimize()

func toggle_minimize() -> void:
	if is_closing:
		return
		
	if _active_tween and _active_tween.is_running():
		_active_tween.kill()

	is_minimized = !is_minimized
	pivot_offset = Vector2.ZERO
	var viewport_size: Vector2 = get_viewport_rect().size
	var bottom_left_pos: Vector2 = Vector2(0.0, viewport_size.y)
	_active_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC)
	
	if is_minimized:
		_restored_position = position
		
		_active_tween.set_ease(Tween.EASE_IN)
		_active_tween.tween_property(self, "position", bottom_left_pos, minimize_duration)
		_active_tween.tween_property(self, "scale", Vector2.ZERO, minimize_duration)
		_active_tween.tween_property(self, "modulate:a", 0.0, minimize_duration)
		
		_active_tween.chain().tween_callback(hide)
	else:
		show()
		_active_tween.set_ease(Tween.EASE_OUT)
		_active_tween.tween_property(self, "position", _restored_position, minimize_duration)
		_active_tween.tween_property(self, "scale", Vector2.ONE, minimize_duration)
		_active_tween.tween_property(self, "modulate:a", 1.0, minimize_duration)
		
	window_minimized_toggled.emit(self, is_minimized)

func _gui_input(event: InputEvent) -> void:
	if is_minimized or is_closing or (_active_tween and _active_tween.is_running()):
		return
		
	if event is InputEventMouseMotion:
		var mouse_event: InputEventMouseMotion = event as InputEventMouseMotion
		if isMoving or isResizing:
			return
			
		var localMousePos: Vector2 = mouse_event.position
		var rect_size: Vector2 = get_size()
		
		if localMousePos.x > rect_size.x - BUTTON_AREA_SIZE and localMousePos.y < grab_threshold:
			mouse_default_cursor_shape = Control.CURSOR_ARROW
			return
			
		var on_left: bool = localMousePos.x < resize_threshold
		var on_right: bool = abs(localMousePos.x - rect_size.x) < resize_threshold
		var on_top: bool = localMousePos.y < resize_threshold
		var on_bottom: bool = abs(localMousePos.y - rect_size.y) < resize_threshold
		
		if (on_left and on_top) or (on_right and on_bottom and not is_minimized):
			mouse_default_cursor_shape = Control.CURSOR_FDIAGSIZE
		elif (on_right and on_top) or (on_left and on_bottom and not is_minimized):
			mouse_default_cursor_shape = Control.CURSOR_BDIAGSIZE
		elif on_left or on_right:
			mouse_default_cursor_shape = Control.CURSOR_HSIZE
		elif on_top or (on_bottom and not is_minimized):
			mouse_default_cursor_shape = Control.CURSOR_VSIZE
		elif localMousePos.y < grab_threshold:
			mouse_default_cursor_shape = Control.CURSOR_MOVE
		else:
			mouse_default_cursor_shape = Control.CURSOR_ARROW

func _is_topmost_under_mouse(mouse_pos: Vector2) -> bool:
	var parent: Node = get_parent()
	if not parent:
		return false
		
	for i in range(parent.get_child_count() - 1, -1, -1):
		var child: Node = parent.get_child(i)
		if child is ComputerWindow and child.get_global_rect().has_point(mouse_pos):
			return child == self
			
	return false

func _input(event: InputEvent) -> void:
	if is_minimized or is_closing or (_active_tween and _active_tween.is_running()):
		return
		
	if event is InputEventMouse:
		var mouse_event: InputEventMouse = event as InputEventMouse
		if Input.is_action_just_pressed("LeftMouseDown"):
			if get_global_rect().has_point(mouse_event.position):
				
				if not _is_topmost_under_mouse(mouse_event.position):
					return
					
				var localMousePos: Vector2 = mouse_event.position - get_global_position()
				
				if localMousePos.x > get_size().x - BUTTON_AREA_SIZE and localMousePos.y < grab_threshold:
					return
				
				move_to_front()
				
				var rect: Rect2 = get_global_rect()
				
				var on_left: bool = localMousePos.x < resize_threshold
				var on_right: bool = abs(localMousePos.x - rect.size.x) < resize_threshold
				var on_top: bool = localMousePos.y < resize_threshold and not is_minimized
				var on_bottom: bool = abs(localMousePos.y - rect.size.y) < resize_threshold and not is_minimized
				
				if on_left or on_right or on_top or on_bottom:
					get_viewport().set_input_as_handled()
					
					if on_right:
						start.x = mouse_event.position.x
						initialSize.x = get_size().x
						resizeX = true
						isResizing = true
					if on_bottom:
						start.y = mouse_event.position.y
						initialSize.y = get_size().y
						resizeY = true
						isResizing = true
					if on_left:
						start.x = mouse_event.position.x
						initialPosition.x = get_global_position().x
						initialSize.x = get_size().x
						resizeX = true
						isResizing = true
						resizingLeft = true
					if on_top:
						start.y = mouse_event.position.y
						initialPosition.y = get_global_position().y
						initialSize.y = get_size().y
						resizeY = true
						isResizing = true
						resizingTop = true
				
				elif localMousePos.y < grab_threshold:
					get_viewport().set_input_as_handled()
					
					start = mouse_event.position
					initialPosition = get_global_position()
					isMoving = true
			
		if Input.is_action_pressed("LeftMouseDown"):
			if isMoving:
				var viewport_size: Vector2 = get_viewport_rect().size
				var new_pos: Vector2 = initialPosition + (mouse_event.position - start)
				
				new_pos.x = clampf(new_pos.x, 0.0, viewport_size.x - get_size().x)
				new_pos.y = clampf(new_pos.y, 0.0, viewport_size.y - get_size().y)
				
				set_position(new_pos)
			if isResizing:
				var newWidth: float = get_size().x
				var newHeight: float = get_size().y
				var current_pos: Vector2 = get_position()
				var viewport_size: Vector2 = get_viewport_rect().size
				
				var min_size: Vector2 = get_combined_minimum_size()
				min_size.x = maxf(min_size.x, 100.0)
				min_size.y = maxf(min_size.y, grab_threshold)
				
				if resizeX:
					if resizingLeft:
						newWidth = initialSize.x + (start.x - mouse_event.position.x)
						newWidth = clampf(newWidth, min_size.x, initialSize.x + initialPosition.x)
						current_pos.x = initialPosition.x - (newWidth - initialSize.x)
					else:
						newWidth = initialSize.x - (start.x - mouse_event.position.x)
						newWidth = clampf(newWidth, min_size.x, viewport_size.x - current_pos.x)
						
				if resizeY:
					if resizingTop:
						newHeight = initialSize.y + (start.y - mouse_event.position.y)
						newHeight = clampf(newHeight, min_size.y, initialSize.y + initialPosition.y)
						current_pos.y = initialPosition.y - (newHeight - initialSize.y)
					else:
						newHeight = initialSize.y - (start.y - mouse_event.position.y)
						newHeight = clampf(newHeight, min_size.y, viewport_size.y - current_pos.y)
						
				set_position(current_pos)
				set_size(Vector2(newWidth, newHeight))
	if Input.is_action_just_released("LeftMouseDown"):
		isMoving = false
		isResizing = false
		resizeX = false
		resizeY = false
		resizingLeft = false
		resizingTop = false
