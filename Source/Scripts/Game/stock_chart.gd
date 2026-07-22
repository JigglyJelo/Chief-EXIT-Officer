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
	line2d.clear_points()
	var children = line2d.get_children()
	
	if points.is_empty():
		for child in children:
			child.hide()
		return
		
	var size : int = panel.size.x - 50
	var start_pos : Vector2 = Vector2(25, panel.size.y / 2)
	var prev_pos : Vector2 = start_pos

	while children.size() < points.size():
		var new_segment = Line2D.new()
		line2d.add_child(new_segment)
		children.append(new_segment)
		
	for i in range(children.size()):
		if i >= points.size():
			children[i].hide()
		else:
			var segment = children[i] as Line2D
			segment.show()
			segment.clear_points()
			
			var x : int = start_pos.x + size * (i + 1) / points.size()
			var y : int = int(panel.size.y / 2 - points[i])
			var current_pos : Vector2 = Vector2(x, y)
			
			segment.width = line2d.width
			segment.add_point(prev_pos)
			segment.add_point(current_pos)

			if current_pos.y == prev_pos.y:
				segment.default_color = Color.BLUE
			elif current_pos.y < prev_pos.y:
				segment.default_color = Color.GREEN
			else:
				segment.default_color = Color.RED
				
			prev_pos = current_pos
