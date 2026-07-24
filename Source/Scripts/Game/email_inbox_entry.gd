extends Button
class_name  EmailInboxEntry

var data : EmailEventData

func _ready() -> void:
	text = data.subject + " | " + data.sender


func _on_email_button_pressed() -> void:
	EmailWindow.email_window_node.set_up_email(data)
	EmailWindow.email_window_node.in_inbox = false
