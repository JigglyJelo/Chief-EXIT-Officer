extends Control
class_name EmailInbox

@onready var vbox_container : VBoxContainer = %VBoxContainer
@export var email_entry_scene : PackedScene

func _ready() -> void:
	# Listen for new emails arriving while the window is open
	EmailManager.instance.inbox_updated.connect(refresh_inbox_ui)
	
	# Draw the UI immediately using the permanent list from EmailManager
	refresh_inbox_ui()

func refresh_inbox_ui() -> void:
	for child in vbox_container.get_children():
		child.queue_free()
		
	for data in EmailManager.instance.email_list:
		var new_entry: EmailInboxEntry = email_entry_scene.instantiate() as EmailInboxEntry
		if new_entry:
			new_entry.data = data
			vbox_container.add_child(new_entry)