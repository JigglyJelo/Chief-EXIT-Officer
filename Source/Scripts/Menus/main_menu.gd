extends Node2D

@onready var username_label : Label      = %UsernameLabel
@onready var start_button : Button       = %Start

@export var unlock_chance: float = 0.25

func _ready() -> void:
	var os_name := OS.get_environment("USERNAME") if OS.get_name() == "Windows" \
		else OS.get_environment("USER")
	username_label.text = os_name if os_name != "" else "Player"
	if username_label.text == "web_user":
		username_label.text = "C.E.O."

func _on_start_pressed() -> void:
	Global.switch_scene(Global.SceneType.GAME)