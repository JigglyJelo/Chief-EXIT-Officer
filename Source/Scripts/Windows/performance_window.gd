extends Control

@onready var performance_label: Label = $EmployeePerformanceLabel
static var performance_gradient: Gradient
func _ready() -> void:
	performance_label.text = str(Game.reputation)
	if performance_gradient == null:
		performance_gradient = load("res://Assets/Misc/performance_gradient.tres")


func _process(_delta: float) -> void:
	if performance_label.text != str(Game.reputation) + "%":
		performance_label.self_modulate = performance_gradient.sample(Game.reputation / 100.0)
		performance_label.text = str(Game.reputation) + "%"
