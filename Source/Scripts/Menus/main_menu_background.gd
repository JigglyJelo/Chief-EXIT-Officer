extends TextureRect

@export var color_pairs: Array[Array] = [
	[Color("#ff004d"), Color("#ffec27")],
	[Color("#29adff"), Color("#00e756")],
	[Color("#ff77a8"), Color("#7e2553")],
	[Color("#83769c"), Color("#1d2b53")],
]

func _ready() -> void:
	randomize_gradient_colors()

func randomize_gradient_colors() -> void:
	var gradient_texture: GradientTexture2D = texture as GradientTexture2D
	if gradient_texture == null:
		push_warning("Texture is not a GradientTexture2D")
		return

	var pair: Array = color_pairs[randi() % color_pairs.size()]
	var gradient: Gradient = gradient_texture.gradient
	gradient.set_color(0, pair[0])
	gradient.set_color(1, pair[1])