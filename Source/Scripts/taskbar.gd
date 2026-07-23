extends Panel
class_name Taskbar

static var TaskbarNode: Taskbar = null

const ICON_SIZE: Vector2 = Vector2(64.0, 64.0)

@export var icon_atlas: Texture2D

@onready var button_container: HBoxContainer = %HBoxContainer
@onready var start_button: Button = %StartButton
@onready var start_menu: Panel = %StartMenu

var open_windows: Dictionary = {}

func _enter_tree() -> void:
	if TaskbarNode == null:
		TaskbarNode = self

func _exit_tree() -> void:
	if TaskbarNode == self:
		TaskbarNode = null

func _ready() -> void:
	if start_menu:
		start_menu.hide()
		
	if start_button:
		start_button.pressed.connect(_on_start_button_pressed)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if start_menu and start_menu.visible:
			var mouse_event: InputEventMouseButton = event as InputEventMouseButton
			var global_mouse: Vector2 = mouse_event.global_position
			
			var clicked_in_menu: bool = start_menu.get_global_rect().has_point(global_mouse)
			var clicked_in_button: bool = start_button.get_global_rect().has_point(global_mouse)
			
			if not clicked_in_menu and not clicked_in_button:
				start_menu.hide()

func _on_start_button_pressed() -> void:
	if start_menu:
		start_menu.visible = not start_menu.visible
		if start_menu.visible:
			start_menu.move_to_front()

func launch_or_focus_app(app_scene: PackedScene, app_title: String, app_icon: Vector2i = Vector2i(-1, -1)) -> void:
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
		new_window.icon_pos = Vector2(app_icon)
		
		Game.windows_node.add_child(new_window)
		
		var screen_size: Vector2 = get_viewport_rect().size
		var window_size: Vector2 = new_window.get_size()
		var center_position: Vector2 = (screen_size / 2.0) - (window_size / 2.0)
		
		new_window.set_global_position(center_position)
		
		start_menu.hide()

func register_window(window: ComputerWindow, window_title: String = "New Window", icon_pos: Vector2 = Vector2(-1.0, -1.0)) -> void:
	var btn: Button = Button.new()
	btn.custom_minimum_size = Vector2(120.0, 30.0)

	_style_taskbar_button(btn)

	var icon_texture: Texture2D = _get_icon_texture(icon_pos)
	if icon_texture:
		btn.icon = icon_texture
		btn.expand_icon = true
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		btn.text = ""
	else:
		btn.text = window_title

	window.window_closed.connect(_on_window_closed)
	window.window_minimized_toggled.connect(_on_window_minimized_toggled.bind(btn))
	
	btn.pressed.connect(_on_taskbar_button_pressed.bind(window))
	btn.gui_input.connect(_on_taskbar_button_gui_input.bind(window))
	
	button_container.add_child(btn)
	open_windows[window] = btn
	
func _style_taskbar_button(btn: Button) -> void:
	var normal: StyleBoxFlat = StyleBoxFlat.new()
	normal.bg_color = Color(1.0, 1.0, 1.0, 0.06)
	normal.set_corner_radius_all(3)
	normal.content_margin_left = 6.0
	normal.content_margin_right = 6.0
	normal.content_margin_top = 3.0
	normal.content_margin_bottom = 3.0

	var hover: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(1.0, 1.0, 1.0, 0.12)

	var pressed: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.0, 0.0, 0.0, 0.15)
	pressed.border_width_left = 1
	pressed.border_width_right = 1
	pressed.border_width_top = 1
	pressed.border_width_bottom = 1
	pressed.border_color = Color(1.0, 1.0, 1.0, 0.15)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func _get_icon_texture(icon_pos: Vector2) -> Texture2D:
	if icon_atlas == null or icon_pos.x < 0.0 or icon_pos.y < 0.0:
		return null

	var atlas_tex: AtlasTexture = AtlasTexture.new()
	atlas_tex.atlas = icon_atlas
	atlas_tex.region = Rect2(icon_pos * ICON_SIZE, ICON_SIZE)
	return atlas_tex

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

func _on_taskbar_button_gui_input(event: InputEvent, window: ComputerWindow) -> void:
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_RIGHT:
			window._on_close_pressed()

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