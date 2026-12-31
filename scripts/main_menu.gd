extends Control


func _on_back_button_pressed() -> void:
	var error := get_tree().change_scene_to_file("res://scenes/login.tscn")
	if error != OK:
		push_error("Could not open login: " + error_string(error))
