@tool
extends Control
class_name StockChart

@onready var panel : Panel   = %Panel
@onready var line2d : Line2D = %Line2D
@onready var value_label : Label = get_node_or_null("%ValueLabel")


@export var left_margin : float = 40.0
@export var right_margin : float = 20.0
@export var top_margin : float = 10.0
@export var bottom_margin : float = 26.0

@export var y_tick_target_count : int = 5
@export var y_padding_ratio : float = 0.08
@export var x_tick_step : int = 5

@export var axis_color : Color = Color(0, 0, 0, 0.35)
@export var tick_color : Color = Color(0, 0, 0, 0.2)
@export var label_color_positive : Color = Color("#1E8449")
@export var label_color_negative : Color = Color("#C0392B")
@export var label_color_neutral : Color = Color("#616161")
@export var label_font_size : int = 12
@export var value_format : String = "$%.2f"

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
		
	# Seed the chart using duplicate() to preserve Game.gd's strict Array type (e.g. Array[int])
	if points.is_empty() or (points.size() == 1 and points[0] == 0):
		var initial_points = points.duplicate()
		initial_points.clear()
		initial_points.append(int(Game.instance.stock_price))
		points = initial_points
		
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

func add_point(new_y_position : int) -> void:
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

# --- Auto-scaling helpers -------------------------------------------------

# Returns the padded [min, max] value range currently on the chart.
# The floor is always the lowest value reached (never floored at 0),
# so the chart rescales as the low-water mark moves.
# Returns the padded [min, max] value range currently on the chart.
func _value_bounds() -> Vector2:
	if points.is_empty():
		var current_price := float(Game.instance.stock_price) if Game.instance != null else 0.0
		return Vector2(current_price - 0.5, current_price + 0.5)

	var min_val : float = points[0]
	var max_val : float = points[0]
	for p in points:
		min_val = minf(min_val, p)
		max_val = maxf(max_val, p)

	var raw_range := max_val - min_val
	if raw_range <= 0.0:
		raw_range = 1.0
		# Center the flat line instead of forcing it to the bottom
		min_val -= 0.5
		max_val += 0.5

	var pad := raw_range * y_padding_ratio
	return Vector2(min_val - pad, max_val + pad)

# Rounds a raw step size to a "nice" 1/2/5 * 10^n value so tick labels
# land on clean numbers regardless of the current range.
func _nice_step(range_val: float, target_ticks: int) -> float:
	if range_val <= 0.0 or target_ticks <= 0:
		return 1.0
	var raw_step : float = range_val / float(target_ticks)
	var magnitude : float = pow(10.0, floor(log(raw_step) / log(10.0)))
	var residual : float = raw_step / magnitude
	var nice_residual : float
	if residual < 1.5:
		nice_residual = 1.0
	elif residual < 3.0:
		nice_residual = 2.0
	elif residual < 7.0:
		nice_residual = 5.0
	else:
		nice_residual = 10.0
	return nice_residual * magnitude

# Maps a data value to a y-coordinate within the plot rect, given the
# current value bounds (min_val at the bottom, max_val at the top).
func _value_to_y(value: float, bounds: Vector2, plot: Rect2) -> float:
	var range_val : float = bounds.y - bounds.x
	if range_val <= 0.0:
		range_val = 1.0
	var t : float = (bounds.y - value) / range_val
	return plot.position.y + t * plot.size.y

# --------------------------------------------------------------------------

func update_chart() -> void:
	if panel == null or line2d == null:
		return

	line2d.clear_points()
	var children = line2d.get_children()

	panel.queue_redraw()
	_update_value_label()

	if points.is_empty():
		for child in children:
			child.hide()
		return

	var plot := _plot_rect()
	var bounds := _value_bounds()
	var width : float = plot.size.x
	var x_start : float = plot.position.x
	var count : int = points.size()

	while children.size() < count:
		var new_segment = Line2D.new()
		line2d.add_child(new_segment)
		children.append(new_segment)

	var prev_pos : Vector2 = Vector2(x_start, _value_to_y(points[0], bounds, plot))

	for i in range(children.size()):
		if i >= count:
			children[i].hide()
			continue

		var segment := children[i] as Line2D
		segment.width = line2d.width

		var t : float = 0.0 if count <= 1 else float(i) / float(count - 1)
		var x : float = x_start + width * t
		var y : float = _value_to_y(points[i], bounds, plot)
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

func _update_value_label() -> void:
	if value_label == null or Game.instance == null:
		return

	value_label.text = value_format % Game.instance.stock_price

	var color := label_color_neutral
	if points.size() >= 2:
		var delta : float = points[points.size() - 1] - points[points.size() - 2]
		if delta > 0.0:
			color = label_color_positive
		elif delta < 0.0:
			color = label_color_negative
	value_label.add_theme_color_override("font_color", color)

func _draw_axes() -> void:
	if panel == null:
		return

	var plot := _plot_rect()
	if plot.size.x <= 0.0 or plot.size.y <= 0.0:
		return

	var font := get_theme_default_font()
	var font_size := label_font_size
	var bounds := _value_bounds()
	var range_val : float = bounds.y - bounds.x

	# Zero baseline (net-change reference line), only drawn if 0 is in range
	if bounds.x <= 0.0 and bounds.y >= 0.0:
		var zero_y := _value_to_y(0.0, bounds, plot)
		panel.draw_line(Vector2(plot.position.x, zero_y), Vector2(plot.position.x + plot.size.x, zero_y), axis_color, 1.0)

	# Left axis line
	panel.draw_line(plot.position, Vector2(plot.position.x, plot.position.y + plot.size.y), axis_color, 1.0)

	# --- Y-axis ticks: auto-scaled to the current min/max, on nice steps ---
	var step := _nice_step(range_val, y_tick_target_count)
	if step > 0.0:
		var first_tick : float = ceil(bounds.x / step) * step
		var value := first_tick
		while value <= bounds.y:
			var y := _value_to_y(value, bounds, plot)
			panel.draw_line(Vector2(plot.position.x - 5.0, y), Vector2(plot.position.x, y), tick_color, 1.0)

			var label := "0" if is_equal_approx(value, 0.0) else ("+%d" % int(value) if value > 0.0 else "%d" % int(value))
			var color := label_color_neutral
			if value > 0.0:
				color = label_color_positive
			elif value < 0.0:
				color = label_color_negative
			var text_size := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
			var label_pos := Vector2(plot.position.x - 8.0 - text_size.x, y + text_size.y * 0.25)
			panel.draw_string(font, label_pos, label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)

			value += step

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

		if (count - 1) % x_tick_step != 0:
			var t_last : float = 0.0 if count <= 1 else float(count - 1) / float(count - 1)
			var x_last : float = x_start + plot.size.x * t_last
			panel.draw_line(Vector2(x_last, bottom_y), Vector2(x_last, bottom_y + 4.0), tick_color, 1.0)
			var label_last := str(count - 1)
			var text_size_last := font.get_string_size(label_last, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
			var baseline_y_last := bottom_y + 4.0 + font.get_ascent(font_size)
			panel.draw_string(font, Vector2(x_last - text_size_last.x / 2.0, baseline_y_last), label_last, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, label_color_neutral)
