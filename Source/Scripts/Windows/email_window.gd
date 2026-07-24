extends MarginContainer
class_name EmailWindow

static var email_window_node: EmailWindow
@onready var email_screen: Email = $Email
@onready var email_inbox: EmailInbox = %email_inbox

var _in_inbox: bool = false
var in_inbox: bool = false:
	get:
		return _in_inbox
	set(value):
		_in_inbox = value
		email_screen.visible = !_in_inbox
		email_inbox.visible = _in_inbox
			
func set_up_email(data : EmailEventData):
	email_screen.data = data

func _ready() -> void:
	email_window_node = self
	in_inbox = true

func on_back_button_pressed():
	in_inbox = true;
