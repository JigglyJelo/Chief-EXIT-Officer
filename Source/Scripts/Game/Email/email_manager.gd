extends Node
class_name EmailManager

static var instance: EmailManager

static var emails_replied_to: int = 0

@export_category("Email Settings")
const EMAIL_PATH: String = "res://Assets/Misc/Emails/" 
@export var spawn_delay: float = 2.0

@export_group("Dynamic Difficulty (Logistic Curve)")

# Timer Speed Settings
@export var initial_spawn_interval: float = 10    # The slowest speed (starts here)
@export var min_spawn_interval: float = 2.0          # The fastest speed (caps here)
@export var timer_steepness: float = 0.15            # How suddenly the speed ramps up (higher = sharper ramp)
@export var timer_midpoint: int = 15              # At what reply count the speed is exactly halfway between initial and min

# Burst Chance Settings
@export var initial_reply_chance: float = 0.2        # The lowest chance (starts here)
@export var max_reply_chance: float = 0.8            # The highest chance (caps here)
@export var chance_steepness: float = 0.15           # How suddenly the chance ramps up
@export var chance_midpoint: int = 15                # At what reply count the chance is exactly halfway

const INBOX_SIZE: int = 8
const MISSED_EMAIL_REP_LOSS: int = 5
@export var steady_spawn_threshold: int = 5

var event_list : Array[EmailEventData] = [] 
var email_list : Array[EmailEventData] = [] 

var spawn_timer : Timer
var steady_spawn_timer : Timer
var _pending_spawns : int = 0
var _total_emails_spawned : int = 0

var current_reply_chance: float

signal inbox_updated 

func _ready() -> void:
	instance = self
	_load_emails_from_folder(EMAIL_PATH)
	
	current_reply_chance = initial_reply_chance
	
	spawn_timer = Timer.new()
	spawn_timer.wait_time = spawn_delay
	spawn_timer.one_shot = true
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	add_child(spawn_timer)

	steady_spawn_timer = Timer.new()
	steady_spawn_timer.wait_time = initial_spawn_interval 
	steady_spawn_timer.one_shot = false
	steady_spawn_timer.timeout.connect(_on_steady_spawn_timeout)
	add_child(steady_spawn_timer)
	
	if email_list.is_empty():
		var welcome_email : EmailEventData = load("uid://cegjsclm0uu7h")
		if welcome_email:
			email_list.append(welcome_email)
			
	inbox_updated.emit()

func _load_emails_from_folder(folder_path: String) -> void:
	var dir = DirAccess.open(folder_path)
	
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		
		while file_name != "":
			if not dir.current_is_dir() and not file_name.begins_with("."):
				var clean_name = file_name.trim_suffix(".remap")
				
				if not clean_name.ends_with(".import"):
					var full_path = folder_path.path_join(clean_name)
					var resource = load(full_path) as EmailEventData 
					
					if resource:
						event_list.append(resource)
						
			file_name = dir.get_next()
		print("EmailManager: Loaded ", event_list.size(), " emails from ", folder_path)
	else:
		push_error("EmailManager: Could not open directory at: " + folder_path)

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
	
	inbox_updated.emit()
	NotificationManager.notify("NEW: Email from " + new_event.sender, "Notification")

	_total_emails_spawned += 1
	if _total_emails_spawned == steady_spawn_threshold and steady_spawn_timer.is_stopped():
		steady_spawn_timer.start()

func _update_rates() -> void:
	# Standard Logistic Function: f(x) = L / (1 + e^(-k(x-x0)))
	# L = maximum value, k = steepness, x0 = midpoint, x = current replies
	
	var timer_range = initial_spawn_interval - min_spawn_interval
	var timer_progress = timer_range / (1.0 + exp(-timer_steepness * (emails_replied_to - timer_midpoint)))
	# Subtract progress because we want the interval to go DOWN (get faster)
	steady_spawn_timer.wait_time = initial_spawn_interval - timer_progress
	
	var chance_range = max_reply_chance - initial_reply_chance
	var chance_progress = chance_range / (1.0 + exp(-chance_steepness * (emails_replied_to - chance_midpoint)))
	# Add progress because we want the chance to go UP (get likelier)
	current_reply_chance = initial_reply_chance + chance_progress

static func handle_email_completed(email: EmailEventData, accepted: bool) -> void:
	emails_replied_to += 1
	
	instance._update_rates()
	
	instance.email_list.erase(email)

	var next_email := email.get_next_email(accepted)
	if next_email:
		instance.event_list.append(next_email)

	var amount_to_spawn: int = 0
	var current_size: int = instance.email_list.size()
	
	# 1. Calculate if we need to spawn new emails immediately
	if current_size == 0:
		amount_to_spawn = 1
	elif current_size < (INBOX_SIZE * 0.75) and randf() <= instance.current_reply_chance: 
		amount_to_spawn = randi_range(1, 3)

	# 2. Reset the background timer if the inbox has 0 emails, or 4 or more
	if current_size >= (INBOX_SIZE / 2) or current_size == 0:
		if not instance.steady_spawn_timer.is_stopped():
			instance.steady_spawn_timer.start()

	instance.inbox_updated.emit()

	if amount_to_spawn > 0:
		spawn_events(amount_to_spawn)