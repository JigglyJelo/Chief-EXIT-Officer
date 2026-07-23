extends PanelContainer
class_name  EmailInboxEntry

var subject : String
var sender: String

func _ready() -> void:
    %email_label.text = subject + " | " + sender
