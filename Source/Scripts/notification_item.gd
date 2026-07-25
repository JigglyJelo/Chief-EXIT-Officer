extends PanelContainer
class_name NotificationItem

@onready var label: Label = $MarginContainer/Label

# We call this right after instantiating it
func setup(message: String, display_time: float = 3.0) -> void:
	label.text = message
	
	# Start completely transparent
	modulate.a = 0.0 
	
	# Fade in smoothly over 0.3 seconds
	var fade_in_tween = create_tween()
	fade_in_tween.tween_property(self, "modulate:a", 1.0, 0.3)
	
	# Wait for the display time, then fade out
	var timer = get_tree().create_timer(display_time)
	timer.timeout.connect(_fade_out)

func _fade_out() -> void:
	# Fade out smoothly over 0.5 seconds
	var fade_out_tween = create_tween()
	fade_out_tween.tween_property(self, "modulate:a", 0.0, 0.5)
	
	# queue_free removes it from the VBoxContainer, making the others slide down automatically
	fade_out_tween.tween_callback(queue_free)