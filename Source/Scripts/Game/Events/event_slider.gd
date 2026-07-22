extends Control
class_name EventWindowSlider

signal OnSliderDepleted

@onready var hslider : HSlider = %HSlider
@export var deletion_time : int
var deletion_timer : Timer

func _ready() -> void:
    deletion_timer = Timer.new()
    deletion_timer.wait_time = deletion_time
    deletion_timer.one_shot = false
    deletion_timer.timeout.connect(on_deletion_timer_timeout)
    add_child(deletion_timer)
    deletion_timer.start()

func _process(_delta: float) -> void:
    hslider.value = int(100 - (deletion_time - deletion_timer.time_left) / (deletion_time) * 100)

func on_deletion_timer_timeout():
    OnSliderDepleted.emit()