extends Node
class_name Game

static var instance : Game
static var windows_node: Node

const STARTING_MONEY: int = 1000000000
const STARTING_REPUTATION: int = 50
const STARTING_STOCK_PRICE: float = 10.0

static var money: int
static var reputation: int
static var stock_price: float

static var time: int = 0
const END_TIME: int = 480

signal email_list_updated
signal stock_chart_updated
signal time_updated

@export var reply_spawn_chance: float = 0.5

@export var stock_chart_points : Array[int]:
	get:
		return stock_chart_points
	set(value):
		stock_chart_points = value
		stock_chart_updated.emit()

@export var email_list : Array[EmailEventData]:
	get:
		return email_list
	set(value):
		email_list = value
		email_list_updated.emit()

@export var event_list : Array[EmailEventData] #This is a pool of emails that the player can receive

var clock_timer : Timer

func _ready() -> void:
	money = STARTING_MONEY
	reputation = STARTING_REPUTATION
	stock_price = STARTING_STOCK_PRICE
	time = 0
	instance = self
	windows_node = $Windows
	if email_list.is_empty():
		var new_list : Array[EmailEventData]
		var welcome_email : EmailEventData = load("uid://cegjsclm0uu7h")
		new_list.append(welcome_email)
		email_list = new_list
		#spawn_events(1)
	clock_timer = Timer.new()
	clock_timer.wait_time = 0.625 
	clock_timer.timeout.connect(_on_clock_tick)
	add_child(clock_timer)
	clock_timer.start()

func spawn_events(amount: int) -> void:
	if event_list.is_empty():
		return
	var pool : Array[EmailEventData] = event_list.duplicate()
	var updated_inbox : Array[EmailEventData] = email_list.duplicate()

	for i in range(amount):
		if pool.is_empty():
			break
		var index : int = randi_range(0, pool.size() - 1)
		var new_event : EmailEventData = pool[index]
		pool.remove_at(index)
		updated_inbox.append(new_event)

	event_list = pool
	email_list = updated_inbox
	if amount > 0:
		SFXManager.play_sfx("Notification")

func handle_email_completed(email: EmailEventData, accepted: bool) -> void:
	var updated_inbox : Array[EmailEventData] = email_list.duplicate()
	updated_inbox.erase(email)
	email_list = updated_inbox

	var next_email := email.get_next_email(accepted)
	if next_email:
		var updated_pool : Array[EmailEventData] = event_list.duplicate()
		updated_pool.append(next_email)
		event_list = updated_pool

	var amount_to_spawn: int = 0
	if email_list.is_empty():
		amount_to_spawn = 1
	elif randf() <= reply_spawn_chance:
		amount_to_spawn = randi_range(1, 3)

	if amount_to_spawn > 0:
		spawn_events(amount_to_spawn)

func _on_clock_tick() -> void:
	if time < END_TIME:
		time += 1
		time_updated.emit()
	else:
		clock_timer.stop()
		_on_shift_ended()

static func get_formatted_time() -> String:
	var total_minutes: int = 540 + time
	
	var hours: int = (total_minutes / 60) % 12
	if hours == 0:
		hours = 12
		
	var minutes: int = total_minutes % 60
	minutes = minutes - (minutes % 5)
	var am_pm: String = "AM" if (total_minutes % 1440) < 720 else "PM"
	
	return "%d:%02d %s" % [hours, minutes, am_pm]

func _on_shift_ended() -> void:
	print("5:00 PM - Shift is over!")