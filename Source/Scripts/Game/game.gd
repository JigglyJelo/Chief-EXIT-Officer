
extends Node
class_name Game
static var instance : Game

@export var money : int = 0
@export var reputation : int = 50

var event_creation_timer : Timer
var event_creation_time : int = 5

@export var stock_chart_points : Array[int]
@export var email_list : Array[EmailEventData]



@export var event_list : Array[EmailEventData] #this is all events list

func _ready() -> void:
    instance = self
    event_creation_timer = Timer.new()
    event_creation_timer.wait_time = event_creation_time
    event_creation_timer.one_shot = false
    event_creation_timer.timeout.connect(create_event)
    add_child(event_creation_timer)
    event_creation_timer.start()


func create_event():
    print("Creating Event")
    return

    var size : int = event_list.size() - 1
    var randint = randi_range(0,size)
    var new_event : EmailEventData = event_list.get(randint)
    ## Create window for event and add it to the scene
    return