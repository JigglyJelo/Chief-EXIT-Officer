extends CanvasLayer

@onready var texture_rect : TextureRect = %TextureRect
@export var textures : Array[Texture2D]

func _ready() -> void:
	change_texture()

func change_texture():
	if textures.is_empty():
		return
		
	var random_index = randi_range(0, textures.size() - 1)
	texture_rect.texture = textures[random_index]
