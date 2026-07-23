extends Node
class_name SFXManager

static var _sounds: Dictionary[String,AudioStreamPlayer]

func _ready() -> void:
	for child: Node in get_children():
		_sounds[child.name] = child as AudioStreamPlayer



static func play_sfx(sound_name: String) -> void:
	_sounds[sound_name].play()
