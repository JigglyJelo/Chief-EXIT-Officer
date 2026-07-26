extends Panel


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_settings_button_pressed() -> void:
	print("a")
	var windows_node: Node = get_parent().get_node("Windows")
	if windows_node.get_child_count() == 0:
		var settings_menu: ComputerWindow = load("res://Source/Scenes/Windows/settings_window.tscn").instantiate()
		settings_menu.window_title = "Settings"
		windows_node.add_child(settings_menu)
		var viewport_size: Vector2 = get_viewport_rect().size
		settings_menu.position = (viewport_size / 2.0) - (settings_menu.size / 2.0)
		settings_menu.get_node("VBoxContainer/TitleBar/MinimizeButton").visible = false
