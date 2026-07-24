extends Node
class_name Game

static var instance : Game
static var windows_node: Node

const STARTING_MONEY: int = 1000000000
const STARTING_REPUTATION: int = 50
const STARTING_STOCK_PRICE: float = 10.0
const STARTING_COSTS_PER_SECOND: int = 100

static var costs_per_second: int
static var money: int
static var reputation: int
static var stock_price: float

static var time: int = 0
const END_TIME: int = 480

signal email_list_updated
signal stock_chart_updated
signal time_updated

@export var reply_spawn_chance: float = 0.5
@export var spawn_delay: float = 2.0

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

var money_second_timer: float
var clock_timer : Timer
var spawn_timer : Timer
var _pending_spawns : int = 0

func _ready() -> void:
	costs_per_second = STARTING_COSTS_PER_SECOND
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

	spawn_timer = Timer.new()
	spawn_timer.wait_time = spawn_delay
	spawn_timer.one_shot = true
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	add_child(spawn_timer)

func _physics_process(delta: float) -> void:
	money_second_timer += delta
	if money_second_timer >= 1:
		money_second_timer = 0
		money -= costs_per_second

func _process(delta: float) -> void:
	if Input.is_key_pressed(KEY_T):
		money = 0
	if Input.is_key_pressed(KEY_Y):
		reputation = 0
	if process_mode != PROCESS_MODE_PAUSABLE:
		if time >= END_TIME or reputation <= 0 or money <= 0 or stock_price <= 0:
			_game_over()

func _game_over() -> void:
	SFXManager.play_sfx("Bell")
	get_tree().paused = true
	process_mode = Node.PROCESS_MODE_PAUSABLE
	var fade_out_polygon: Polygon2D = $FadeOut
	var tween: Tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(fade_out_polygon, "color", Color.BLACK, 2.0)
	tween.tween_callback(_load_end_scene)
		
func _load_end_scene() -> void:
	Global.switch_scene(Global.SceneType.END)

func spawn_events(amount: int) -> void:
	if amount <= 0:
		return
	_pending_spawns += amount
	if spawn_timer.is_stopped():
		spawn_timer.start()

func _on_spawn_timer_timeout() -> void:
	_spawn_single_event()
	_pending_spawns -= 1
	if _pending_spawns > 0:
		spawn_timer.start()

func _spawn_single_event() -> void:
	if event_list.is_empty():
		return

	var pool : Array[EmailEventData] = event_list.duplicate()
	var updated_inbox : Array[EmailEventData] = email_list.duplicate()

	var index : int = randi_range(0, pool.size() - 1)
	var new_event : EmailEventData = pool[index]
	pool.remove_at(index)
	updated_inbox.append(new_event)

	event_list = pool
	email_list = updated_inbox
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

static func update_stock_price(new_price: float) -> void:
	stock_price = new_price
	if instance:
		var updated_points : Array[int] = instance.stock_chart_points.duplicate()
		updated_points.append(int(round(new_price)))
		instance.stock_chart_points = updated_points

func _on_shift_ended() -> void:
	print("5:00 PM - Shift is over!")
