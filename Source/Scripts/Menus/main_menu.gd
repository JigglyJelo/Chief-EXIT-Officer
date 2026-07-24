extends Node2D

@onready var username_label : Label      = %UsernameLabel
@onready var error_message_label : Label = %ErrorMessageLabel
@onready var password_entry : LineEdit   = %PasswordEntry

func _ready() -> void:
	var os_name := OS.get_environment("USERNAME") if OS.get_name() == "Windows" \
		else OS.get_environment("USER")
	username_label.text = os_name if os_name != "" else "Player"

	password_entry.text = ""
	password_entry.secret = true
	password_entry.secret_character = "*"


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_start_pressed() -> void:
	var randint : int = randi_range(0,1)
	if (randint == 0):
		error_message_label.visible = true
	else:
		Global.switch_scene(Global.SceneType.GAME)
