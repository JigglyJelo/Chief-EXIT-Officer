@tool
extends Control
class_name StockChart

@onready var panel : Panel   = %Panel
@onready var line2d : Line2D = %Line2D

var points: Array:
	get:
		if Game.instance == null:
			return []
		return Game.instance.stock_chart_points
	set(value):
		if Game.instance != null:
			Game.instance.stock_chart_points = value

func _process(_delta: float) -> void:
	update_chart()

func add_point(new_y_position : int):
	if points.size() > 30:
		points.clear()
	points.append(new_y_position)
	update_chart()

func update_chart():
	line2d.points.clear()
	
	if points.is_empty():
		return
		
	var size : int = panel.size.x - 50
	var start_pos : Vector2 = Vector2(25, panel.size.y / 2)
	var point_array : Array[Vector2]
	point_array.append(start_pos)

	for i in range(points.size()):
		var x : int = start_pos.x + size * (i + 1) / points.size()
		var y : int = int(panel.size.y / 2 - points[i])
		point_array.append(Vector2(x,y))
	
	line2d.points = point_array
