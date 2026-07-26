extends Control
class_name Email

@onready var subject_label       : Label = %SubjectLabel
@onready var sender_label        : Label = %SenderLabel
@onready var email_content_label : RichTextLabel = %EmailContentLabel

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
	_render_content()

func _render_content() -> void:
	email_content_label.clear()

	var segments : PackedStringArray = data.email_content.split("{img}")
	var image_index := 0

	for i in range(segments.size()):
		email_content_label.add_text(segments[i])

		if i < segments.size() - 1:  # a marker sat between this segment and the next
			if image_index < data.images.size():
				email_content_label.add_image(data.images[image_index], 300, 0)
			image_index += 1

func _remove_email_from_game(accepted: bool) -> void:
	if Game.instance != null and data != null:
		EmailManager.handle_email_completed(data, accepted)

func on_yes_button_pressed() -> void:
	SFXManager.play_sfx("Accept")
	if data.accept_message != "":
		NotificationManager.notify(data.accept_message)
	Game.money += data.accept_money_gain
	if data.accept_money_gain != 0:
		NotificationManager.notify(("+" if data.accept_money_gain > 0 else "-") +  "$" + FinanceWindow.format_with_commas(abs(data.accept_money_gain)))
	Game.reputation += data.accept_reputation_gain
	if data.accept_reputation_gain != 0:
		NotificationManager.notify(("+" if data.accept_reputation_gain > 0 else "-") + str(abs(data.accept_reputation_gain)) + "% Approval")
	if data.accept_stock_percentage != 0:
		if data.accept_stock_percentage >= 0:
			NotificationManager.notify("Stock Price: +" + str(data.accept_stock_percentage*100) + "%")
		else:
			NotificationManager.notify("Stock Price: " + str(data.accept_stock_percentage*100) + "%")
	Game.update_stock_price(Game.stock_price * (1 + data.accept_stock_percentage))
	Game.costs_per_second += data.costs_per_second
	_remove_email_from_game(true)
	EmailWindow.email_window_node.in_inbox = true

func on_no_button_pressed() -> void:
	SFXManager.play_sfx("Decline")
	if data.decline_message != "":
		NotificationManager.notify(data.decline_message)
	Game.money += data.decline_money_gain
	if data.decline_money_gain != 0:
		NotificationManager.notify(("+" if data.decline_money_gain > 0 else "-") + "$" + FinanceWindow.format_with_commas(abs(data.decline_money_gain)))
	Game.reputation += data.decline_reputation_gain
	if data.decline_reputation_gain != 0:
		NotificationManager.notify(("+" if data.decline_reputation_gain > 0 else "-") + str(abs(data.decline_reputation_gain)) + "% Approval")
	Game.update_stock_price(Game.stock_price * (1 + data.decline_stock_percentage))
	if data.decline_stock_percentage != 0:
		if data.decline_stock_percentage >= 0:
			NotificationManager.notify("Stock Price: +" + str(data.decline_stock_percentage*100) + "%")
		else:
			NotificationManager.notify("Stock Price: " + str(data.decline_stock_percentage*100) + "%")
	_remove_email_from_game(false)
	EmailWindow.email_window_node.in_inbox = true

func _on_back_button_pressed() -> void:
	EmailWindow.email_window_node.in_inbox = true
	print("back")
