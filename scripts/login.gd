extends "res://scripts/menu_screen.gd"

@onready var logo: TextureRect = $Logo
@onready var login_panel: PanelContainer = $LoginPanel
@onready var animation_player: AnimationPlayer = $AnimationPlayer
var floating_logo: Tween


func _ready() -> void:
	if previous_logo_y >= 0.0:
		# Returning from Settings keeps the logo visible instead of replaying startup.
		logo.scale = Vector2.ONE
		await enter_screen(logo)
	else:
		transitioning = true
		login_panel.hide()
		animation_player.play("logo_intro")
		await animation_player.animation_finished
		login_panel.show()
		var intro := create_tween().set_parallel()
		login_panel.position.y += 150
		login_panel.modulate.a = 0.0
		intro.tween_property(login_panel, "position:y", -150.0, 0.5).as_relative().set_trans(
			Tween.TRANS_CUBIC
		).set_ease(Tween.EASE_OUT)
		intro.tween_property(login_panel, "modulate:a", 1.0, 0.5)
		await intro.finished
		transitioning = false

	_float_logo()


func _float_logo() -> void:
	floating_logo = create_tween().set_loops()
	floating_logo.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	floating_logo.tween_property(logo, "position:y", logo.position.y - 8, 1.5)
	floating_logo.tween_property(logo, "position:y", logo.position.y, 1.5)


func _on_guest_button_pressed() -> void:
	if transitioning:
		return
	await navigate("res://scenes/main_menu.tscn", logo)
	if is_inside_tree() and not floating_logo.is_running():
		_float_logo()


func _animate_content(tween: Tween, entering: bool) -> void:
	if not entering:
		floating_logo.kill()
		tween.tween_property(logo, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_SINE)
	slide(tween, login_panel, entering, 48.0)
