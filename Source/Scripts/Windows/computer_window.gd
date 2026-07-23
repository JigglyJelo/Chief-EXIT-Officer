extends Panel
class_name ComputerWindow

signal window_closed(window: ComputerWindow)
signal window_minimized_toggled(window: ComputerWindow, is_minimized: bool)

@export var window_title: String = "New Window"
var resize_threshold: float = 8.0

var icon_pos: Vector2 = Vector2(-1, -1)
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
var GrabThreshold: float = 32.0
const BUTTON_AREA_SIZE: float = 80

@onready var title_bar: Control = $VBoxContainer/TitleBar
@onready var content_area: Control = $VBoxContainer/ContentArea
@onready var min_btn: Button = $VBoxContainer/TitleBar/MinimizeButton
@onready var close_btn: Button = $VBoxContainer/TitleBar/CloseButton
@onready var window_title_label: Label = $VBoxContainer/TitleBar/WindowTitleLabel

func _ready() -> void:
	if title_bar:
		GrabThreshold = title_bar.custom_minimum_size.y
		
	custom_minimum_size = Vector2(100.0, GrabThreshold)
	
	if min_btn:
		min_btn.pressed.connect(_on_minimize_pressed)
	if close_btn:
		close_btn.pressed.connect(_on_close_pressed)

	# Automatically register using the static Taskbar variable
	if Taskbar.TaskbarNode != null:
		Taskbar.TaskbarNode.register_window(self, window_title, icon_pos)
	window_title_label.text = "   " + window_title

func _on_close_pressed() -> void:
	window_closed.emit(self)
	queue_free()

func _on_minimize_pressed() -> void:
	toggle_minimize()

func toggle_minimize() -> void:
	if is_minimized:
		show() 
		is_minimized = false
	else:
		hide() 
		is_minimized = true
		
	window_minimized_toggled.emit(self, is_minimized)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if isMoving or isResizing:
			return
			
		var localMousePos: Vector2 = event.position
		var rect_size: Vector2 = get_size()
		
		if localMousePos.x > rect_size.x - BUTTON_AREA_SIZE and localMousePos.y < GrabThreshold:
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
		elif localMousePos.y < GrabThreshold:
			mouse_default_cursor_shape = Control.CURSOR_MOVE
		else:
			mouse_default_cursor_shape = Control.CURSOR_ARROW

func _input(event: InputEvent) -> void:
	if event is InputEventMouse:
		if Input.is_action_just_pressed("LeftMouseDown"):
			if get_global_rect().has_point(event.position):
				var localMousePos: Vector2 = event.position - get_global_position()
				
				# Ignore the close/minimize button area
				if localMousePos.x > get_size().x - BUTTON_AREA_SIZE and localMousePos.y < GrabThreshold:
					return
				
				# ALWAYS bring the window to the front when clicked, no matter where
				move_to_front()
				
				var rect: Rect2 = get_global_rect()
				
				var on_left: bool = localMousePos.x < resize_threshold
				var on_right: bool = abs(localMousePos.x - rect.size.x) < resize_threshold
				var on_top: bool = localMousePos.y < resize_threshold and not is_minimized
				var on_bottom: bool = abs(localMousePos.y - rect.size.y) < resize_threshold and not is_minimized
				
				if on_left or on_right or on_top or on_bottom:
					# We are resizing! NOW we consume the input.
					get_viewport().set_input_as_handled()
					
					if on_right:
						start.x = event.position.x
						initialSize.x = get_size().x
						resizeX = true
						isResizing = true
					if on_bottom:
						start.y = event.position.y
						initialSize.y = get_size().y
						resizeY = true
						isResizing = true
					if on_left:
						start.x = event.position.x
						initialPosition.x = get_global_position().x
						initialSize.x = get_size().x
						resizeX = true
						isResizing = true
						resizingLeft = true
					if on_top:
						start.y = event.position.y
						initialPosition.y = get_global_position().y
						initialSize.y = get_size().y
						resizeY = true
						isResizing = true
						resizingTop = true
				
				elif localMousePos.y < GrabThreshold:
					# We are moving the window! NOW we consume the input.
					get_viewport().set_input_as_handled()
					
					start = event.position
					initialPosition = get_global_position()
					isMoving = true
				
				# NOTICE: We did NOT put set_input_as_handled() in an "else" block.
				# If they clicked the content area, Godot will now let the event 
				# pass through to your sliders and buttons!
			
		if Input.is_action_pressed("LeftMouseDown"):
			if isMoving:
				set_position(initialPosition + (event.position - start))
			
			if isResizing:
				var newWidth: float = get_size().x
				var newHeight: float = get_size().y
				
				var min_size: Vector2 = get_combined_minimum_size()
				min_size.x = max(min_size.x, 100.0)
				min_size.y = max(min_size.y, GrabThreshold)
				
				if resizeX:
					if resizingLeft:
						newWidth = initialSize.x + (start.x - event.position.x)
						if newWidth < min_size.x:
							newWidth = min_size.x 
						set_position(Vector2(initialPosition.x - (newWidth - initialSize.x), get_position().y))
					else:
						newWidth = initialSize.x - (start.x - event.position.x)
						if newWidth < min_size.x:
							newWidth = min_size.x
						
				if resizeY:
					if resizingTop:
						newHeight = initialSize.y + (start.y - event.position.y)
						if newHeight < min_size.y:
							newHeight = min_size.y 
						set_position(Vector2(get_position().x, initialPosition.y - (newHeight - initialSize.y)))
					else:
						newHeight = initialSize.y - (start.y - event.position.y)
						if newHeight < min_size.y:
							newHeight = min_size.y
							
				set_size(Vector2(newWidth, newHeight))
				
	if Input.is_action_just_released("LeftMouseDown"):
		isMoving = false
		isResizing = false
		resizeX = false
		resizeY = false
		resizingLeft = false
		resizingTop = false