extends Node
class_name Global
static var global_node: Global
static var current_scene: SceneType = SceneType.MENU
static var _scenes: Dictionary[SceneType,PackedScene] = {
	SceneType.MENU: load("res://Source/Scenes/menu.tscn"),
	SceneType.GAME: load("res://Source/Scenes/game.tscn"),
	SceneType.END: load("res://Source/Scenes/end.tscn"),
}

enum SceneType{
	MENU, GAME, END
}

func _ready() -> void:
	global_node = self
	switch_scene(SceneType.MENU)

static func switch_scene(new_scene_type: SceneType) -> void:
	global_node.get_tree().paused = false
	current_scene = new_scene_type
	var old_scene: Node = global_node.get_node_or_null("CurrentScene")
	if old_scene != null:
		old_scene.name = "OldScene"
		old_scene.queue_free()
	var new_scene: Node = _scenes[current_scene].instantiate()
	new_scene.name = "CurrentScene"
	global_node.add_child(new_scene)
