class_name MenuScreen
extends Control

# Screen-local state keeps navigation from affecting the next game's input.
var transitioning := false
var previous_logo_y := -1.0


func _input(_event: InputEvent) -> void:
	# Consume taps and keyboard shortcuts before they reach the moving controls.
	if transitioning:
		get_viewport().set_input_as_handled()


func navigate(path: String, logo: Control) -> void:
	if transitioning:
		return
	var destination := load(path) as PackedScene
	if destination == null:
		push_error("Could not load " + path)
		return

	transitioning = true
	var exit_tween := create_tween().set_parallel()
	_animate_content(exit_tween, false)
	await exit_tween.finished
	# Tweens finish late in the frame. Swap on the next tick so Godot can
	# attach the incoming scene before drawing the viewport.
	await get_tree().process_frame

	# Pass the final logo position before the new scene runs _ready().
	var next := destination.instantiate()
	if next is MenuScreen:
		next.previous_logo_y = logo.global_position.y
		var error := get_tree().change_scene_to_node(next)
		if error == OK:
			return
		push_error("Could not open %s: %s" % [path, error_string(error)])
	else:
		push_error("Expected a MenuScreen at " + path)

	if next != null:
		next.free()
	await enter_screen(logo)


func enter_screen(logo: Control) -> void:
	transitioning = true
	var enter := create_tween().set_parallel()
	if previous_logo_y >= 0.0:
		# Login is top-anchored while the Play screen centers on taller displays.
		var target_y := logo.position.y
		logo.position.y += previous_logo_y - logo.global_position.y
		enter.tween_property(logo, "position:y", target_y, 0.28).set_trans(Tween.TRANS_SINE)
	_animate_content(enter, true)
	previous_logo_y = -1.0
	await enter.finished
	transitioning = false


# Each scene defines which controls move while the shared background stays put.
func _animate_content(_tween: Tween, _entering: bool) -> void:
	pass


func slide(tween: Tween, control: Control, entering: bool, distance: float, delay := 0.0) -> void:
	var duration := 0.28 if entering else 0.18
	var motion_y := -distance if entering else distance
	# A failed swap leaves controls at their exit offsets, ready to slide back.
	if entering and previous_logo_y >= 0.0:
		control.position.y += distance
		control.modulate.a = 0.0
	var motion := tween.tween_property(control, "position:y", motion_y, duration).as_relative()
	motion.set_delay(delay).set_trans(Tween.TRANS_CUBIC)
	motion.set_ease(Tween.EASE_OUT if entering else Tween.EASE_IN)
	tween.tween_property(control, "modulate:a", 1.0 if entering else 0.0, duration).set_delay(delay)
