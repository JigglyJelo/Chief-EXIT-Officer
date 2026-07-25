extends Control
class_name EmailInbox

static var instance: EmailInbox

static var emails_replied_to: int = 0
@onready var vbox_container : VBoxContainer = %VBoxContainer
@export var email_entry_scene : PackedScene

@export_category("Email Settings")
@export var event_list : Array[EmailEventData] # Pool of potential emails
@export var reply_spawn_chance: float = 0.5
@export var spawn_delay: float = 2.0

const INBOX_SIZE: int = 8
const MISSED_EMAIL_REP_LOSS: int = 3
@export var steady_spawn_threshold: int = 5
@export var steady_spawn_interval: float = 10.0

var email_list : Array[EmailEventData] # Active emails in the inbox

var spawn_timer : Timer
var steady_spawn_timer : Timer
var _pending_spawns : int = 0
var _total_emails_spawned : int = 0

func _ready() -> void:
	instance = self
	
	# Initialize Timers
	spawn_timer = Timer.new()
	spawn_timer.wait_time = spawn_delay
	spawn_timer.one_shot = true
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	add_child(spawn_timer)

	steady_spawn_timer = Timer.new()
	steady_spawn_timer.wait_time = steady_spawn_interval
	steady_spawn_timer.one_shot = false
	steady_spawn_timer.timeout.connect(_on_steady_spawn_timeout)
	add_child(steady_spawn_timer)
	
	# Load Welcome Email if inbox is empty
	if email_list.is_empty():
		var welcome_email : EmailEventData = load("uid://cegjsclm0uu7h")
		if welcome_email:
			email_list.append(welcome_email)
			
	refresh_inbox_ui()

func refresh_inbox_ui() -> void:
	for child in vbox_container.get_children():
		child.queue_free()
		
	for data in email_list:
		var new_entry: EmailInboxEntry = email_entry_scene.instantiate() as EmailInboxEntry
		if new_entry:
			new_entry.data = data
			vbox_container.add_child(new_entry)

static func spawn_events(amount: int) -> void:
	if amount <= 0:
		return
	instance._pending_spawns += amount
	if instance.spawn_timer.is_stopped():
		instance.spawn_timer.start()

func _on_spawn_timer_timeout() -> void:
	_spawn_single_event()
	_pending_spawns -= 1
	if _pending_spawns > 0:
		spawn_timer.start()

func _on_steady_spawn_timeout() -> void:
	spawn_events(1)

func _spawn_single_event() -> void:
	if event_list.is_empty():
		return

	# Penalize player if inbox is full
	if email_list.size() >= INBOX_SIZE:
		Game.reputation -= MISSED_EMAIL_REP_LOSS
		NotificationManager.notify("Missed Email: -Approval", "Decline")
		return

	var valid_indices: Array[int] = []
	
	for i in range(event_list.size()):
		var email = event_list[i]
		if emails_replied_to >= email.appears_at_reply_count and emails_replied_to < email.disapears_at_reply_count:
			valid_indices.append(i)
			
	if valid_indices.is_empty():
		push_warning("Spawn blocked: No emails match reply count ", emails_replied_to)
		return

	var random_valid_index: int = valid_indices.pick_random()
	var new_event : EmailEventData = event_list[random_valid_index]
	
	if not new_event.repeatable:
		event_list.remove_at(random_valid_index)
		
	email_list.append(new_event)
	
	refresh_inbox_ui()
	NotificationManager.notify("NEW: Email from " + new_event.sender, "Notification")

	_total_emails_spawned += 1
	if _total_emails_spawned == steady_spawn_threshold and steady_spawn_timer.is_stopped():
		steady_spawn_timer.start()

# External UI scripts (like buttons) call this when a player acts on an email
static func handle_email_completed(email: EmailEventData, accepted: bool) -> void:
	emails_replied_to += 1
	
	instance.email_list.erase(email)

	var next_email := email.get_next_email(accepted)
	if next_email:
		instance.event_list.append(next_email)

	var amount_to_spawn: int = 0
	if instance.email_list.is_empty():
		amount_to_spawn = 1
	elif randf() <= instance.reply_spawn_chance:
		amount_to_spawn = randi_range(1, 3)

	instance.refresh_inbox_ui()

	if amount_to_spawn > 0:
		spawn_events(amount_to_spawn)