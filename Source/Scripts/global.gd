extends Node
class_name Global
static var global_node: Global
static var _scene_type: SceneType = SceneType.MENU
static var _scenes: Dictionary[SceneType,PackedScene] = {
	SceneType.MENU: load("res://Source/Scenes/menu.tscn"),
	SceneType.GAME: load("res://Source/Scenes/game.tscn"),
	SceneType.END: load("res://Source/Scenes/end.tscn"),
}

enum SceneType{
	MENU, GAME, END
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	global_node = self
	switch_scene(SceneType.MENU)
	#get_window().size = Vector2i(1280, 720)
	#get_window().move_to_center()

static func switch_scene(new_scene_type: SceneType) -> void:
	global_node.get_tree().paused = false
	_scene_type = new_scene_type
	var old_scene: Node = global_node.get_node_or_null("CurrentScene")
	if old_scene != null:
		old_scene.name = "OldScene"
		old_scene.queue_free()
	var new_scene: Node = _scenes[_scene_type].instantiate()
	new_scene.name = "CurrentScene"
	global_node.add_child(new_scene)
