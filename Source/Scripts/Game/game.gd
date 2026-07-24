extends Node
class_name Game

static var instance : Game
static var windows_node: Node

static var money : int = 1000000000
static var reputation : int = 50
static var stock_price: float = 10.0

signal email_list_updated
signal stock_chart_updated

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

func _ready() -> void:
	instance = self
	windows_node = $Windows
	if email_list.is_empty():
		spawn_events(1)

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