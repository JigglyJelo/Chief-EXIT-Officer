extends Control


func _ready() -> void:
	%AttributionLabel.text = FileAccess.get_file_as_string("res://Credits/ATTRIBUTIONS.txt")
	%CodeLabel.text = "Additional open-source code used:\n" + FileAccess.get_file_as_string("res://Credits/Window_LICENSE.txt")
	%VersionLabel.text = "V" + str(ProjectSettings.get_setting("application/config/version")) + " "
