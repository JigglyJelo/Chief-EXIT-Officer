extends Control


func _ready() -> void:
    %CreditsLabel.text =  FileAccess.get_file_as_string("res://Credits/ATTRIBUTIONS.txt")