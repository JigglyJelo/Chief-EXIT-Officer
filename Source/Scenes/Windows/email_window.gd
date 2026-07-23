extends MarginContainer
class_name EmailWindow

static var email_window_node: EmailWindow
@onready var email_screen: Control = %Email
@onready var email_inbox: Control = %email_inbox
@onready var back_button:Button = %BackButton
var _in_inbox: bool = false
var in_inbox: bool = false:
	get:
		return _in_inbox
	set(value):
		_in_inbox = value
		email_screen.visible = !_in_inbox
		email_inbox.visible = _in_inbox
		back_button.visible = !_in_inbox
			
		

func _ready() -> void:
	email_window_node = self
	back_button.visible = false
	back_button.pressed.connect((on_back_button_pressed))

func on_back_button_pressed():
	in_inbox = true;

