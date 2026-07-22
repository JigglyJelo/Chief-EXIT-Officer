extends Panel
class_name Taskbar

static var TaskbarNode: Taskbar = null

@onready var button_container: HBoxContainer = $HBoxContainer
@onready var start_button: Button = $HBoxContainer/StartButton
@onready var start_menu: Panel = $StartMenu

var open_windows: Dictionary = {}

func _enter_tree() -> void:
	if TaskbarNode == null:
		TaskbarNode = self

func _exit_tree() -> void:
	if TaskbarNode == self:
		TaskbarNode = null

func _ready() -> void:
	# Ensure the start menu is hidden when the game starts
	if start_menu:
		start_menu.hide()
		
	if start_button:
		start_button.pressed.connect(_on_start_button_pressed)

func _input(event: InputEvent) -> void:
	# Auto-close the start menu if the user clicks anywhere else on the screen
	if event is InputEventMouseButton and event.pressed:
		if start_menu and start_menu.visible:
			var global_mouse: Vector2 = event.global_position
			
			var clicked_in_menu: bool = start_menu.get_global_rect().has_point(global_mouse)
			var clicked_in_button: bool = start_button.get_global_rect().has_point(global_mouse)
			
			# If we didn't click inside the menu, and we didn't click the start button itself
			if not clicked_in_menu and not clicked_in_button:
				start_menu.hide()

func _on_start_button_pressed() -> void:
	if start_menu:
		start_menu.visible = not start_menu.visible
		if start_menu.visible:
			start_menu.move_to_front()

func launch_or_focus_app(app_scene: PackedScene, app_title: String) -> void:
	for window: ComputerWindow in open_windows:
		if window.window_title == app_title:
			if window.is_minimized:
				window.toggle_minimize()
			window.move_to_front()
			start_menu.hide()
			return
			
	if app_scene != null:
		var new_window: ComputerWindow = app_scene.instantiate() as ComputerWindow
		new_window.window_title = app_title
		
		get_parent().add_child(new_window)
		
		var screen_size: Vector2 = get_viewport_rect().size
		var window_size: Vector2 = new_window.get_size()
		var center_position: Vector2 = (screen_size / 2.0) - (window_size / 2.0)
		
		new_window.set_global_position(center_position)
		
		start_menu.hide()

func register_window(window: ComputerWindow, window_title: String = "New Window") -> void:
	var btn: Button = Button.new()
	btn.text = window_title
	btn.custom_minimum_size = Vector2(120.0, 30.0)
	
	window.window_closed.connect(_on_window_closed)
	window.window_minimized_toggled.connect(_on_window_minimized_toggled.bind(btn))
	
	btn.pressed.connect(_on_taskbar_button_pressed.bind(window))
	
	# Because StartButton is the first child, new buttons will naturally populate to its right
	button_container.add_child(btn)
	open_windows[window] = btn

func _on_taskbar_button_pressed(window: ComputerWindow) -> void:
	if window.is_minimized:
		window.toggle_minimize()
		window.move_to_front()
	else:
		var is_front_window: bool = window.get_index() == window.get_parent().get_child_count() - 1
		
		if is_front_window:
			window.toggle_minimize()
		else:
			window.move_to_front()

func _on_window_closed(window: ComputerWindow) -> void:
	if open_windows.has(window):
		var btn: Button = open_windows[window]
		btn.queue_free()
		open_windows.erase(window)

func _on_window_minimized_toggled(window: ComputerWindow, is_minimized: bool, btn: Button) -> void:
	if is_minimized:
		btn.modulate = Color(0.6, 0.6, 0.6, 1.0)
	else:
		btn.modulate = Color(1.0, 1.0, 1.0, 1.0)
