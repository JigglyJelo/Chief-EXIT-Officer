extends Node
class_name Game

static var instance : Game
static var windows_node: Node

const STARTING_MONEY: int = 10000000
const STARTING_REPUTATION: int = 50
const STARTING_STOCK_PRICE: float = 12.0
const STARTING_COSTS_PER_SECOND: int = 8000
const END_TIME: int = 480

static var costs_per_second: int:
	get:
		return costs_per_second
	set(value):
		if value < STARTING_COSTS_PER_SECOND:
			costs_per_second = STARTING_COSTS_PER_SECOND
		else:
			costs_per_second = value
static var money: int
static var stock_price: float
static var time: int = 0

static var _reputation: int
static var reputation: int:
	get:
		return _reputation
	set(value):
		# Prevents reputation from going above 100
		_reputation = min(value, 100)

signal stock_chart_updated
signal time_updated

@export var stock_chart_points : Array[int]:
	get:
		return stock_chart_points
	set(value):
		stock_chart_points = value
		stock_chart_updated.emit()

var money_second_timer: float = 0.0
var clock_timer : Timer

func _ready() -> void:
	instance = self
	windows_node = $Windows
	
	costs_per_second = STARTING_COSTS_PER_SECOND
	money = STARTING_MONEY
	reputation = STARTING_REPUTATION
	stock_price = STARTING_STOCK_PRICE
	time = 0
	EmailManager.emails_replied_to = 0
	
	clock_timer = Timer.new()
	clock_timer.wait_time = 0.625 
	clock_timer.timeout.connect(_on_clock_tick)
	add_child(clock_timer)
	clock_timer.start()

func _physics_process(delta: float) -> void:
	money_second_timer += delta
	if money_second_timer >= 1.0:
		money_second_timer = 0.0
		money -= costs_per_second

func _process(_delta: float) -> void:
	# Debug hotkeys
	if OS.has_feature("editor"):
		if Input.is_key_pressed(KEY_T):
			money = 0
		if Input.is_key_pressed(KEY_Y):
			reputation = 0
		
	# Game Over condition check
	if process_mode != Node.PROCESS_MODE_PAUSABLE:
		if reputation <= 0 or money <= 0 or stock_price <= 0:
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
