extends Control

@onready var logo: TextureRect = $Logo

@onready var login_panel: PanelContainer = $LoginPanel

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:

	print("BlokBlitz initialized")
	
	login_panel.hide()
	
	animation_player.play("logo_intro")
	
	await animation_player.animation_finished
	
	await animate_login_panel()
	
	animate_floating_logo()
	
	print("Login animation completed")

func _on_guest_button_pressed() -> void:
	var error := get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	if error != OK:
		push_error("Could not open main menu: " + error_string(error))
	
func animate_login_panel() -> void:

	var original_y = login_panel.position.y
	login_panel.position.y += 150
	login_panel.modulate.a = 0.0
	login_panel.show()
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(
		login_panel,
		"position:y",
		original_y,
		0.5
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	tween.tween_property(
		login_panel,
		"modulate:a",
		1.0,
		0.5
	)

	await tween.finished
	
func animate_floating_logo() -> void:

	var original_y = logo.position.y

	var tween = create_tween()

	tween.set_loops()

	tween.set_trans(Tween.TRANS_SINE)

	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(
		logo,
		"position:y",
		original_y - 8,
		1.5
	)

	tween.tween_property(
		logo,
		"position:y",
		original_y,
		1.5
	)
