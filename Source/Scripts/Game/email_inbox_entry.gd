extends PanelContainer
class_name  EmailInboxEntry

var subject : String
var sender: String

func _ready() -> void:
	$EmailButton.text = subject + " | " + sender


func _on_email_button_pressed() -> void:
	EmailWindow.email_window_node.in_inbox = false
