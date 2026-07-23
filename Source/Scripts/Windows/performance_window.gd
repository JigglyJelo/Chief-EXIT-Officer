extends Control

@onready var performance_label: Label = $EmployeePerformanceLabel
func _ready() -> void:
	performance_label.text = str(Game.reputation)


func _process(delta: float) -> void:
	if performance_label.text != str(Game.reputation):
		performance_label.text = str(Game.reputation)
