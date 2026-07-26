extends Node2D

@onready var username_label : Label      = %UsernameLabel
#@onready var error_message_label : Label = %ErrorMessageLabel
#@onready var password_entry : LineEdit   = %PasswordEntry
@onready var start_button : Button       = %Start

@export var unlock_chance: float = 0.25

func _ready() -> void:
	var os_name := OS.get_environment("USERNAME") if OS.get_name() == "Windows" \
		else OS.get_environment("USER")
	username_label.text = os_name if os_name != "" else "Player"
	if username_label.text == "web_user":
		username_label.text = "C.E.O."

	#password_entry.text = ""
	#password_entry.secret = true
	#password_entry.secret_character = "*"
	
	#start_button.disabled = true
	#error_message_label.visible = false
	
	#password_entry.text_changed.connect(_on_password_text_changed)
	#if OS.has_feature("debug"): start_button.disabled = false

#func _on_password_text_changed(new_text: String) -> void:
	#if not start_button.disabled:
	#	return
		
	#if randf() <= unlock_chance:
	#	start_button.disabled = false
	#	print("Start button unlocked!")

func _on_start_pressed() -> void:
	Global.switch_scene(Global.SceneType.GAME)
	#if OS.has_feature("debug"): Global.switch_scene(Global.SceneType.GAME)
	#var randint : int = randi_range(0,1)
	#if (randint == 0):
		#start_button.disabled = true
	#	error_message_label.visible = true
	#else:
	#	Global.switch_scene(Global.SceneType.GAME)