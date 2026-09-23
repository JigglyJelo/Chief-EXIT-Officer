extends Control


func _ready() -> void:
	%AttributionLabel.text = FileAccess.get_file_as_string("res://Credits/ATTRIBUTIONS.txt")
	%CodeLabel.text = "Additional open-source code used:\n" + FileAccess.get_file_as_string("res://Credits/Window_LICENSE.txt")
	%CodeLabel.text += "\nFont used Barlow-Black:\n" + FileAccess.get_file_as_string("res://Credits/OFL.txt")
	var version: Dictionary = Engine.get_version_info()
	%GodotLabel.text = "Game made in Godot %d.%d.%d\n" % [version.major, version.minor, version.patch] + get_all_licenses_string()
	%GodotLabel.text += "\n Chief. EXIT. Officer. code license: GPL 3.0-or-later\n" + FileAccess.get_file_as_string("res://LICENSE")
	%VersionLabel.text = "V" + str(ProjectSettings.get_setting("application/config/version")) + " "

static func get_all_licenses_string() -> String:
	var full_text: String = ""
	
	full_text += "========================================\n"
	full_text += "          GODOT ENGINE LICENSE          \n"
	full_text += "========================================\n\n"
	full_text += Engine.get_license_text() + "\n\n\n"
	
	full_text += "========================================\n"
	full_text += "         THIRD-PARTY LICENSES           \n"
	full_text += "========================================\n\n"
	
	var licenses: Dictionary = Engine.get_license_info()
	for license_name in licenses.keys():
		full_text += "--- " + license_name + " ---\n"
		full_text += str(licenses[license_name]) + "\n\n"
		
	full_text += "========================================\n"
	full_text += "        COPYRIGHT ATTRIBUTIONS          \n"
	full_text += "========================================\n\n"
	
	var copyrights: Array = Engine.get_copyright_info()
	for component in copyrights:
		full_text += "Component: " + str(component["name"]) + "\n"
		
		for part in component["parts"]:
			full_text += "  License: " + str(part["license"]) + "\n"
			full_text += "  Copyright Holders: \n"
			
			for cp in part["copyright"]:
				full_text += "    - " + str(cp) + "\n"
				
		full_text += "----------------------------------------\n"
		
	return full_text