extends Control

@onready var overlay: ColorRect = $Overlay
@onready var heading: Label = $Overlay/Center/Card/Items/Heading
@onready var message: Label = $Overlay/Center/Card/Items/Message
@onready var back_button: Button = $Overlay/Center/Card/Items/BackButton
@onready var close_button: Button = $Overlay/Center/Card/Items/Close
@onready var buttons: Array[Button] = [
	$Content/Settings, $Content/Classic, $Content/Blitz, $Content/Daily, $Content/Ranks
]
var opener: Button


func _ready() -> void:
	for button in buttons:
		button.button_down.connect(_set_pressed.bind(button, true))
		button.button_up.connect(_set_pressed.bind(button, false))

	$Content/Settings.pressed.connect(_open_overlay.bind($Content/Settings, "Settings"))
	# These buttons can open their own scenes as each mode becomes available.
	$Content/Classic.pressed.connect(_open_overlay.bind(
		$Content/Classic, "Classic", "Classic mode is coming soon."
	))
	$Content/Blitz.pressed.connect(_open_overlay.bind(
		$Content/Blitz, "Blitz", "The 90-second challenge is coming soon."
	))
	$Content/Daily.pressed.connect(_open_overlay.bind(
		$Content/Daily, "Daily", "Daily challenges are coming soon."
	))
	$Content/Ranks.pressed.connect(_open_overlay.bind(
		$Content/Ranks, "Ranks", "Leaderboards are coming soon."
	))


func _set_pressed(button: Button, pressed: bool) -> void:
	button.modulate = Color(0.85, 0.85, 0.85) if pressed else Color.WHITE


func _open_overlay(button: Button, title: String, description: String = "") -> void:
	opener = button
	heading.text = title
	message.text = description
	message.visible = not description.is_empty()
	back_button.visible = button == $Content/Settings
	# Block keyboard activation behind the panel as well as pointer input.
	for control in buttons:
		control.disabled = true
	overlay.show()
	close_button.grab_focus()


func _close_overlay() -> void:
	overlay.hide()
	for control in buttons:
		control.disabled = false
	opener.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if overlay.visible:
			_close_overlay()
		else:
			_on_back_button_pressed()


func _on_back_button_pressed() -> void:
	var error := get_tree().change_scene_to_file("res://scenes/login.tscn")
	if error != OK:
		push_error("Could not open login: " + error_string(error))
