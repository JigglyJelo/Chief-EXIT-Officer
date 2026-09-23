extends Panel

@onready var clock_label: Label = $ClockLabel

func _process(_delta: float) -> void:
	if clock_label.text != Taskbar.get_12_hour_time():
		clock_label.text = Taskbar.get_12_hour_time()
	if OS.has_feature("web"):
		%ExitButton.queue_free()

func _on_exit_button_pressed() -> void:
	_spawn_window("res://Source/Scenes/Windows/sign_out_window.tscn")

func _on_credits_button_pressed() -> void:
	_spawn_window("res://Source/Scenes/Windows/draggable_credits.tscn")

func _on_settings_button_pressed() -> void:
	_spawn_window("res://Source/Scenes/Windows/settings_window.tscn")

func _spawn_window(window_path: String) -> void:
	var windows_node: Node = get_parent().get_node("Windows")
	if windows_node.get_child_count() == 0:
		var settings_menu: ComputerWindow = load(window_path).instantiate()
		settings_menu.window_title = "Settings"
		windows_node.add_child(settings_menu)
		var viewport_size: Vector2 = get_viewport_rect().size
		settings_menu.position = (viewport_size / 2.0) - (settings_menu.size / 2.0)
		settings_menu.get_node("VBoxContainer/TitleBar/MinimizeButton").visible = false
