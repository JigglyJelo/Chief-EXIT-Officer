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

@export var event_list : Array[EmailEventData] #this is all events list

var clock_timer : Timer

func _ready() -> void:
	money = STARTING_MONEY
	reputation = STARTING_REPUTATION
	stock_price = STARTING_STOCK_PRICE
	time = 0
	instance = self
	windows_node = $Windows
	if email_list.is_empty():
		spawn_events(1)
	clock_timer = Timer.new()
	clock_timer.wait_time = 0.625 
	clock_timer.timeout.connect(_on_clock_tick)
	add_child(clock_timer)
	clock_timer.start()

func spawn_events(amount: int) -> void:
	if event_list.is_empty():
		return
		
	var updated_list : Array[EmailEventData] = email_list.duplicate()
	
	for i in range(amount):
		print("Creating Event")
		var size : int = event_list.size() - 1
		var randint = randi_range(0, size)
		var new_event : EmailEventData = event_list.get(randint)
		updated_list.append(new_event)
		
	email_list = updated_list

func handle_email_completed() -> void:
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