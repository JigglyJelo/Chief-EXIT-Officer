@tool
extends Control
class_name Calculator

@onready var display: Label = $PanelContainer/VBoxContainer/Display

var current_input: String = "0"
var stored_value: float = 0.0
var pending_operator: String = ""
var should_reset_input: bool = false

const DIGIT_BUTTONS := ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"]
const OPERATOR_BUTTONS := {
	"Plus": "+",
	"Subtract": "-",
	"Multiply": "*",
	"Divide": "/",
}

func _ready() -> void:
	display.text = current_input

	for digit in DIGIT_BUTTONS:
		var btn: Button = get_node("%" + digit)
		btn.pressed.connect(_on_digit_pressed.bind(digit))

	for node_name in OPERATOR_BUTTONS:
		var btn: Button = get_node("%" + node_name)
		btn.pressed.connect(_on_operator_pressed.bind(OPERATOR_BUTTONS[node_name]))

	get_node("%Clear").pressed.connect(_on_clear_pressed)
	get_node("%Equals").pressed.connect(_on_equals_pressed)

func _on_digit_pressed(digit: String) -> void:
	if should_reset_input or current_input == "0":
		current_input = digit
		should_reset_input = false
	else:
		current_input += digit
	display.text = current_input

func _on_operator_pressed(op: String) -> void:
	stored_value = float(current_input)
	pending_operator = op
	should_reset_input = true

func _on_equals_pressed() -> void:
	var second_value: float = float(current_input)
	var result: float = second_value

	match pending_operator:
		"+":
			result = stored_value + second_value
		"-":
			result = stored_value - second_value
		"*":
			result = stored_value * second_value
		"/":
			if second_value == 0.0:
				current_input = "Error"
				pending_operator = ""
				should_reset_input = true
				display.text = current_input
				return
			result = stored_value / second_value

	current_input = str(result)
	pending_operator = ""
	should_reset_input = true
	display.text = current_input

func _on_clear_pressed() -> void:
	current_input = "0"
	stored_value = 0.0
	pending_operator = ""
	should_reset_input = false
	display.text = current_input
