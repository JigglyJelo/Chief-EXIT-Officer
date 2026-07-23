extends MarginContainer
class_name EmailWindow

static var email_window_node: EmailWindow
@onready var email_screen: Control = $Email
@onready var email_inbox: Control = $email_inbox
var _in_inbox: bool = false
var in_inbox: bool = false:
	get:
		return _in_inbox
	set(value):
		_in_inbox = value
		email_screen.visible = !_in_inbox
		email_inbox.visible = _in_inbox
			
		

func _ready() -> void:
	email_window_node = self


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
