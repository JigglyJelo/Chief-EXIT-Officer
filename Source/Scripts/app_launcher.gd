extends Button
class_name AppLauncher

@export var app_scene: PackedScene
@export var app_title: String = "New App"
@export var app_icon : Vector2i

func _ready() -> void:
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	print("CLICKED")
	if Taskbar.taskbar_node != null:
		Taskbar.taskbar_node.launch_or_focus_app(app_scene, app_title, app_icon)