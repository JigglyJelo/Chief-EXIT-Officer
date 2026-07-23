extends PanelContainer
class_name  EmailInboxEntry

var subject : String
var sender: String

func _ready() -> void:
	#%email_label.text = subject + " | " + sender
	$EmailButton.text = subject + " | " + sender


func _on_email_button_pressed() -> void:
	(get_parent().get_parent().get_parent().get_parent() as EmailWindow).in_inbox = false
	#Switch email indox to email window
