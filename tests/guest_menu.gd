# Run after importing the project: godot --headless --fixed-fps 60 -s tests/guest_menu.gd
extends SceneTree

const ITEMS := "Overlay/Center/Card/Items/"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	for size in [Vector2i(440, 956), Vector2i(717, 956), Vector2i(440, 1024)]:
		root.size = size
		await process_frame
		if change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene")) != OK:
			quit(1)
			return
		await scene_changed
		if not await _round_trip():
			push_error("Guest menu test failed at %s" % size)
			quit(1)
			return
		print("Guest menu passed at ", size)
	quit(0)


func _round_trip() -> bool:
	await create_timer(1.7).timeout
	await _click("LoginPanel/LoginForm/GuestButton")
	if not current_scene or current_scene.name != &"MainMenu":
		return false

	var overlay := current_scene.get_node("Overlay") as Control
	var back := current_scene.get_node(ITEMS + "BackButton") as Button
	var heading := current_scene.get_node(ITEMS + "Heading") as Label
	for choice in ["Classic", "Blitz", "Daily", "Ranks", "Settings"]:
		await _click("Content/" + choice)
		if not overlay.visible or heading.text != choice or back.visible != (choice == "Settings"):
			return false
		await _click(ITEMS + "Close")
		if overlay.visible:
			return false

	await _click("Content/Settings")
	await _click(ITEMS + "BackButton")
	if not current_scene or current_scene.name != &"Login":
		return false
	await create_timer(1.7).timeout
	return current_scene.get_node("LoginPanel").is_visible_in_tree()


func _click(path: String) -> void:
	var button := current_scene.get_node(path) as BaseButton
	var center := button.get_global_rect().get_center()
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = center
		event.global_position = center
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event, true)
		await process_frame
	await process_frame
