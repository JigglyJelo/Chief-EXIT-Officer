extends Node
const GOOD_STOCK_PRICE = 100
const BAD_STOCK_PRICE = 25

enum EndingCondition{
	BANKRUPT, FIRED
}

var end_condition: EndingCondition
@onready var game_over_label: Label = $MarginContainer/VBoxContainer/GameOverLabel
@onready var ending_label: Label = %EndingLabel
@onready var ending_rect : TextureRect = %EndingRect

func _ready() -> void:
	if Game.money <= 0 or Game.stock_price <= 0:
		end_condition = EndingCondition.BANKRUPT
	else:
		end_condition = EndingCondition.FIRED

	if Game.stock_price >= GOOD_STOCK_PRICE: # Good endings
		if end_condition == EndingCondition.BANKRUPT:
			_pump_n_dump_ending()
		elif end_condition == EndingCondition.FIRED:
			_golden_parachute_ending()
	elif Game.stock_price >= BAD_STOCK_PRICE: # bad endings
		if end_condition == EndingCondition.BANKRUPT:
			_bankrupt_ending()
		elif end_condition == EndingCondition.FIRED:
			_fired_ending()
	else: #BADDEST ENDINGS
		if end_condition == EndingCondition.BANKRUPT:
			_sued_liable_ending()
		elif end_condition == EndingCondition.FIRED:
			_sued_guilty_ending()
	%StatsLabel.text = "Final Stats:\n Company Balance: $" + FinanceWindow.format_with_commas(Game.money) + " | C.E.O. Approval Rating: " + str(Game.reputation) + "% | Stock Price: $" + "%.2f" % Game.stock_price

func _on_menu_button_pressed() -> void:
	Global.switch_scene(Global.SceneType.MENU)

func _pump_n_dump_ending() -> void:
	game_over_label.text = "Pump N Dump Ending"
	ending_label.text = FileAccess.get_file_as_string("res://Assets/Misc/Ending Text/Pump N Dump.txt")
	ending_rect.texture = load("uid://m4d2qiafiprc")
	pass

func _golden_parachute_ending() -> void:
	game_over_label.text = "Golden Parachute Ending"
	ending_label.text = FileAccess.get_file_as_string("res://Assets/Misc/Ending Text/Golden Parachute.txt")
	ending_rect.texture = load("uid://it36qx6xkctl")
	pass

func _fired_ending() -> void:
	game_over_label.text = "Fired Ending"
	ending_label.text = FileAccess.get_file_as_string("res://Assets/Misc/Ending Text/Fired.txt")
	ending_rect.texture = load("uid://dyua6a5soiqr7")
	pass

func _bankrupt_ending() -> void:
	#Company out of money and stock value bad
	game_over_label.text = "Bankrupt Ending"
	ending_label.text = FileAccess.get_file_as_string("res://Assets/Misc/Ending Text/Bankrupt.txt")
	ending_rect.texture = load("uid://d1yghtrud3hwb")
	pass

func _sued_liable_ending() -> void:
	game_over_label.text = "Liable Ending"
	ending_label.text = FileAccess.get_file_as_string("res://Assets/Misc/Ending Text/Liable.txt")
	ending_rect.texture = load("uid://cm5sbvq80s7oc")
	pass

func _sued_guilty_ending() -> void:
	game_over_label.text = "Guilty Ending"
	ending_label.text = FileAccess.get_file_as_string("res://Assets/Misc/Ending Text/Criminal.txt")
	ending_rect.texture = load("uid://ktv30yv0f3tb")
	pass