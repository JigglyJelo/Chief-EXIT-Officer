extends Control

@onready var clock_label : Label = %ClockLabel

func _ready() -> void:
    set_up_clock()
    Game.instance.time_updated.connect(set_up_clock)

func _exit_tree() -> void:
    Game.instance.time_updated.disconnect(set_up_clock)

func set_up_clock():
    clock_label.text = Taskbar.get_12_hour_time()