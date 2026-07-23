
extends Node
class_name Game
static var instance : Game
static var windows_node: Node

static var money : int = 1000000000
static var reputation : int = 50

var event_creation_timer : Timer
var event_creation_time : int = 5

signal email_list_updated
signal stock_chart_updated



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
    event_creation_timer = Timer.new()
    event_creation_timer.wait_time = event_creation_time
    event_creation_timer.one_shot = false
    event_creation_timer.timeout.connect(create_event)
    add_child(event_creation_timer)
    event_creation_timer.start()
    windows_node = $Windows


func create_event():
    print("Creating Event")
    var size : int = event_list.size() - 1
    var randint = randi_range(0, size)
    var new_event : EmailEventData = event_list.get(randint)
    
    var updated_list : Array[EmailEventData] = email_list.duplicate()
    updated_list.append(new_event)
    email_list = updated_list