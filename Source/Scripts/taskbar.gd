extends Panel
class_name Taskbar

static var TaskbarNode: Taskbar = null

@onready var button_container: HBoxContainer = $HBoxContainer

var open_windows: Dictionary = {}

func _enter_tree() -> void:
	if TaskbarNode == null:
		TaskbarNode = self

func _exit_tree() -> void:
	if TaskbarNode == self:
		TaskbarNode = null

func register_window(window: ComputerWindow, window_title: String = "New Window") -> void:
	var btn: Button = Button.new()
	btn.text = window_title
	btn.custom_minimum_size = Vector2(120.0, 30.0)
	
	window.window_closed.connect(_on_window_closed)
	window.window_minimized_toggled.connect(_on_window_minimized_toggled.bind(btn))
	
	btn.pressed.connect(_on_taskbar_button_pressed.bind(window))
	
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
