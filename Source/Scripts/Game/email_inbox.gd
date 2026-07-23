extends Control
class_name EmailInbox
@onready var vbox_container : VBoxContainer = %VBoxContainer

func create_all_email_tabs():
    for i in range(Game.instance.event_list.size()):
        var data : EmailEventData = Game.instance.event_list.get(i)
        var new_entry : EmailInboxEntry = EmailInboxEntry.new()
        new_entry.email_name = data.email_name
        vbox_container.add_child(new_entry)