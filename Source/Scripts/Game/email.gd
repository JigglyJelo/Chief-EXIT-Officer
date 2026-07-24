extends Control
class_name Email

@onready var subject_label         : Label = %SubjectLabel
@onready var sender_label        : Label = %SenderLabel
@onready var email_content_label : Label = %EmailContentLabel

@onready var yes_button : Button = %YesButton
@onready var no_button  : Button = %NoButton

var data : EmailEventData
func _ready() -> void:
	pass

func set_up_mail() -> void:
	subject_label.text       = data.subject
	sender_label.text        = data.sender
	email_content_label.text = data.email_content
	yes_button.pressed.connect(on_yes_button_pressed)
	no_button.pressed.connect(on_no_button_pressed)

func on_yes_button_pressed() -> void:
	Game.money += data.money_cost + data.money_reward
	Game.reputation += data.reputation_cost + data.reputation_reward
	EmailWindow.email_window_node.in_inbox = true

func on_no_button_pressed() -> void:
	Game.money += data.money_decline_reward
	Game.reputation += data.reputation_decline_reward
	EmailWindow.email_window_node.in_inbox = true

func _on_back_button_pressed() -> void:
	EmailWindow.email_window_node.in_inbox = true
	print("back")
