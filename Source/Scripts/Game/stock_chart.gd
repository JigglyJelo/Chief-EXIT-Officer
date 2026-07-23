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

func _ready() -> void:
	if Game.instance == null:
		return
	Game.instance.stock_chart_updated.connect(update_chart)
	panel.resized.connect(update_chart)
	update_chart.call_deferred()

func _exit_tree() -> void:
	if Game.instance == null:
		return
	if Game.instance.stock_chart_updated.is_connected(update_chart):
		Game.instance.stock_chart_updated.disconnect(update_chart)
	if panel != null and panel.resized.is_connected(update_chart):
		panel.resized.disconnect(update_chart)

func add_point(new_y_position : int):
	var updated_points := points.duplicate()
	if updated_points.size() > 30:
		updated_points.clear()
	updated_points.append(new_y_position)
	points = updated_points

func update_chart():
	if panel == null or line2d == null:
		return

	line2d.clear_points()
	var children = line2d.get_children()

	if points.is_empty():
		for child in children:
			child.hide()
		return

	var width : float = panel.size.x - 50.0
	var center_y : float = panel.size.y / 2.0
	var count : int = points.size()

	while children.size() < count:
		var new_segment = Line2D.new()
		line2d.add_child(new_segment)
		children.append(new_segment)

	var prev_pos : Vector2 = Vector2(25.0, center_y - points[0])

	for i in range(children.size()):
		if i >= count:
			children[i].hide()
			continue

		var segment := children[i] as Line2D
		segment.width = line2d.width

		var t : float = 0.0 if count <= 1 else float(i) / float(count - 1)
		var x : float = 25.0 + width * t
		var y : float = center_y - points[i]
		var current_pos := Vector2(x, y)

		if i == 0:
			segment.hide()
			segment.clear_points()
		else:
			segment.show()
			segment.clear_points()
			segment.add_point(prev_pos)
			segment.add_point(current_pos)

			if current_pos.y == prev_pos.y:
				segment.default_color = Color.BLUE
			elif current_pos.y < prev_pos.y:
				segment.default_color = Color.GREEN
			else:
				segment.default_color = Color.RED

		prev_pos = current_pos