extends Control

func _ready() -> void:
	match Global.current_scene:
		Global.SceneType.MENU:
			$TextLabel.text = "Exit Game?"
		_:
			$TextLabel.text = "Log Out?"

func _on_yes_button_pressed() -> void:
	match Global.current_scene:
		Global.SceneType.MENU:
			get_tree().quit()
		_:
			Global.switch_scene(Global.SceneType.MENU)
