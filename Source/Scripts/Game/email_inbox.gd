extends Control
class_name EmailInbox

@onready var vbox_container : VBoxContainer = %VBoxContainer
@export var email_entry_scene : PackedScene

func _ready() -> void:
    create_all_email_tabs()
    Game.instance.email_list_updated.connect(create_all_email_tabs)

func _exit_tree() -> void:
    Game.instance.email_list_updated.disconnect(create_all_email_tabs)

func create_all_email_tabs():
    for child in vbox_container.get_children():
        child.queue_free()
        
    for data in Game.instance.email_list:
        var new_entry : EmailInboxEntry = email_entry_scene.instantiate() as EmailInboxEntry
        
        if new_entry:
            new_entry.subject = data.subject
            new_entry.sender = data.sender
            vbox_container.add_child(new_entry)