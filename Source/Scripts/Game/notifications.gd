extends MarginContainer
class_name NotificationManager

static var instance: NotificationManager

@onready var vbox_container: VBoxContainer = $VBoxContainer
@export var notification_scene: PackedScene 

func _ready() -> void:
	instance = self
	notify("NEW: Email from Board of Directors", "Notification")



static func notify(message: String, sfx: String = "") -> void:
	if not instance:
		push_warning("NotificationManager is not in the scene tree!")
		return
	if sfx != "":
		SFXManager.play_sfx(sfx)
	var new_notification = instance.notification_scene.instantiate() as NotificationItem
	instance.vbox_container.add_child(new_notification)
	new_notification.setup(message, 3.0)
