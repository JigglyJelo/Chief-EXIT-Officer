extends Control
class_name Email

@onready var subject_label       : Label = %SubjectLabel
@onready var sender_label        : Label = %SenderLabel
@onready var email_content_label : Label = %EmailContentLabel

@onready var yes_button : Button = %YesButton
@onready var no_button  : Button = %NoButton

var data: EmailEventData:
	set(value):
		data = value
		if is_node_ready() and data != null:
			set_up_mail()

func _ready() -> void:
	yes_button.pressed.connect(on_yes_button_pressed)
	no_button.pressed.connect(on_no_button_pressed)
	
	if data != null:
		set_up_mail()

func set_up_mail() -> void:
	subject_label.text       = data.subject
	sender_label.text        = data.sender
	email_content_label.text = data.email_content

func _remove_email_from_game(accepted: bool) -> void:
	if Game.instance != null and data != null:
		Game.instance.handle_email_completed(data, accepted)

func on_yes_button_pressed() -> void:
	Game.money += data.accept_money_gain
	Game.reputation += data.accept_reputation_gain
	Game.stock_price *= (1 + data.accept_stock_percentage)
	_remove_email_from_game(true)
	EmailWindow.email_window_node.in_inbox = true

func on_no_button_pressed() -> void:
	Game.money += data.decline_money_gain
	Game.reputation += data.decline_reputation_gain
	Game.stock_price *= (1 + data.decline_stock_percentage)
	_remove_email_from_game(false)
	EmailWindow.email_window_node.in_inbox = true

func _on_back_button_pressed() -> void:
	EmailWindow.email_window_node.in_inbox = true
	print("back")
