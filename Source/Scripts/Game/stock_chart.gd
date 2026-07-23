@tool
extends Control
class_name StockChart

@onready var panel : Panel   = %Panel
@onready var line2d : Line2D = %Line2D


@export var left_margin : float = 40.0
@export var right_margin : float = 20.0
@export var top_margin : float = 10.0
@export var bottom_margin : float = 26.0

@export var y_tick_step : float = 50.0 
@export var x_tick_step : int = 5

@export var axis_color : Color = Color(0, 0, 0, 0.35)
@export var tick_color : Color = Color(0, 0, 0, 0.2)
@export var label_color_positive : Color = Color("#1E8449")
@export var label_color_negative : Color = Color("#C0392B")
@export var label_color_neutral : Color = Color("#616161")
@export var label_font_size : int = 12

var points: Array:
	get:
		if Game.instance == null:
			return []
		return Game.instance.stock_chart_points
	set(value):
		if Game.instance != null:
			Game.instance.stock_chart_points = value

func _ready() -> void:
	panel.draw.connect(_draw_axes)
	if Game.instance == null:
		return
	Game.instance.stock_chart_updated.connect(update_chart)
	panel.resized.connect(update_chart)
	update_chart.call_deferred()

func _exit_tree() -> void:
	if panel != null and panel.draw.is_connected(_draw_axes):
		panel.draw.disconnect(_draw_axes)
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

func _plot_rect() -> Rect2:
	if panel == null:
		return Rect2()
	return Rect2(
		left_margin,
		top_margin,
		panel.size.x - left_margin - right_margin,
		panel.size.y - top_margin - bottom_margin
	)

func update_chart():
	if panel == null or line2d == null:
		return

	line2d.clear_points()
	var children = line2d.get_children()

	panel.queue_redraw()

	if points.is_empty():
		for child in children:
			child.hide()
		return

	var plot := _plot_rect()
	var width : float = plot.size.x
	var center_y : float = plot.position.y + plot.size.y / 2.0
	var x_start : float = plot.position.x
	var count : int = points.size()

	while children.size() < count:
		var new_segment = Line2D.new()
		line2d.add_child(new_segment)
		children.append(new_segment)

	var prev_pos : Vector2 = Vector2(x_start, center_y - points[0])

	for i in range(children.size()):
		if i >= count:
			children[i].hide()
			continue

		var segment := children[i] as Line2D
		segment.width = line2d.width

		var t : float = 0.0 if count <= 1 else float(i) / float(count - 1)
		var x : float = x_start + width * t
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

func _draw_axes() -> void:
	if panel == null:
		return

	var plot := _plot_rect()
	if plot.size.x <= 0.0 or plot.size.y <= 0.0:
		return

	var font := get_theme_default_font()
	var font_size := label_font_size
	var center_y : float = plot.position.y + plot.size.y / 2.0

	# Zero baseline (net-change reference line)
	panel.draw_line(Vector2(plot.position.x, center_y), Vector2(plot.position.x + plot.size.x, center_y), axis_color, 1.0)
	# Left axis line
	panel.draw_line(plot.position, Vector2(plot.position.x, plot.position.y + plot.size.y), axis_color, 1.0)

	# --- Y-axis ticks: net change from zero, evenly spaced by y_tick_step ---
	if y_tick_step > 0.0:
		var steps_up := int(floor((center_y - plot.position.y) / y_tick_step))
		var steps_down := int(floor((plot.position.y + plot.size.y - center_y) / y_tick_step))

		for s in range(-steps_down, steps_up + 1):
			var value := s * y_tick_step
			var y := center_y - value
			panel.draw_line(Vector2(plot.position.x - 5.0, y), Vector2(plot.position.x, y), tick_color, 1.0)

			var label := "0" if s == 0 else ("+%d" % int(value) if value > 0 else "%d" % int(value))
			var color := label_color_neutral
			if value > 0.0:
				color = label_color_positive
			elif value < 0.0:
				color = label_color_negative
			var text_size := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
			var label_pos := Vector2(plot.position.x - 8.0 - text_size.x, y + text_size.y * 0.25)
			panel.draw_string(font, label_pos, label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)

	# --- X-axis ticks: point index, every x_tick_step points ---
	var count : int = points.size()
	if count > 0 and x_tick_step > 0:
		var x_start : float = plot.position.x
		var bottom_y : float = plot.position.y + plot.size.y

		var i := 0
		while i < count:
			var t : float = 0.0 if count <= 1 else float(i) / float(count - 1)
			var x : float = x_start + plot.size.x * t
			panel.draw_line(Vector2(x, bottom_y), Vector2(x, bottom_y + 4.0), tick_color, 1.0)

			var label := str(i)
			var text_size := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
			var baseline_y := bottom_y + 4.0 + font.get_ascent(font_size) - 5.0
			panel.draw_string(font, Vector2(x - text_size.x / 2.0, baseline_y), label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, label_color_neutral)

			i += x_tick_step

		# always label the last point too, if it wasn't already hit by the stride
		if (count - 1) % x_tick_step != 0:
			var t_last : float = 0.0 if count <= 1 else float(count - 1) / float(count - 1)
			var x_last : float = x_start + plot.size.x * t_last
			panel.draw_line(Vector2(x_last, bottom_y), Vector2(x_last, bottom_y + 4.0), tick_color, 1.0)
			var label_last := str(count - 1)
			var text_size_last := font.get_string_size(label_last, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
			var baseline_y_last := bottom_y + 4.0 + font.get_ascent(font_size)
			panel.draw_string(font, Vector2(x_last - text_size_last.x / 2.0, baseline_y_last), label_last, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, label_color_neutral)