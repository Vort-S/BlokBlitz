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
	if not await _navigate("LoginPanel/LoginForm/GuestButton", &"MainMenu"):
		return false
	var classic := current_scene.get_node("Content/Classic") as Button
	if classic.position.y != 433.0 or not is_equal_approx(classic.modulate.a, 1.0):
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
	if not await _navigate(ITEMS + "BackButton", &"Login"):
		return false
	var panel := current_scene.get_node("LoginPanel") as Control
	return panel.is_visible_in_tree() and is_equal_approx(panel.modulate.a, 1.0) \
			and is_equal_approx(panel.position.y, root.size.y - 538.0)


func _navigate(path: String, destination: StringName) -> bool:
	var original := current_scene
	await _click(path)
	if current_scene != original or not original.transitioning:
		return false
	var moving := original.get_node("LoginPanel" if destination == &"MainMenu" else "Content/Daily") as Control
	if moving.modulate.a <= 0.0 or moving.modulate.a >= 1.0:
		return false
	# A second click during the exit must not start a second navigation.
	await _click(path)
	# Bound both waits so a stalled scene switch fails the test.
	for frame in 60:
		await process_frame
		if not current_scene:
			push_error("Empty frame during navigation")
			return false
		if current_scene and current_scene.name == destination:
			break
	if not current_scene or current_scene.name != destination or not current_scene.transitioning:
		return false
	var incoming := current_scene
	var logo := incoming.get_node("Content/LogoCrop" if destination == &"MainMenu" else "Logo") as Control
	if logo.scale.x < 0.9:
		return false
	if destination == &"MainMenu":
		await _click("Content/Settings")
		if incoming.get_node("Overlay").visible:
			return false
	for frame in 60:
		await process_frame
		if current_scene != incoming:
			return false
		if not incoming.transitioning:
			var expected_y := 130.0
			if destination == &"MainMenu":
				expected_y += (root.size.y - 956.0) / 2.0
			return absf(logo.global_position.y - expected_y) < 0.5
	return false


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
