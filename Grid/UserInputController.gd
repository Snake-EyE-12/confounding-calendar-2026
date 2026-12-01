extends Node

var buttonOff = preload("res://Sprites/buttonOff.png")
var buttonOn = preload("res://Sprites/buttonOn.png")

const INITIAL_DELAY := 0.3
const REPEAT_INTERVAL := 0.08

var z_timer := 0.0
var x_timer := 0.0
var z_held := false
var x_held := false
var z_repeating := false
var x_repeating := false


func click_advance_button():
	Global.undo_controller.move_tape()


func _process(delta: float) -> void:
	if z_held:
		z_timer -= delta
		if z_timer <= 0:
			Global.undo_controller.undo()
			z_timer = REPEAT_INTERVAL
			z_repeating = true

	if x_held:
		x_timer -= delta
		if x_timer <= 0:
			Global.tape.emit_signal("pressed")
			x_timer = REPEAT_INTERVAL
			x_repeating = true


func _input(event):
	if not event is InputEventKey:
		return

	# Handle key releases
	if not event.pressed:
		match event.keycode:
			KEY_Z:
				z_held = false
				z_repeating = false
			KEY_X:
				x_held = false
				x_repeating = false
				Global.tape.texture_normal = buttonOff
		return

	if event.is_echo():
		return

	if Engine.is_editor_hint():
		match event.keycode:
			KEY_1:
				Global.undo_controller.change_board_state(1)
			KEY_2:
				Global.undo_controller.change_board_state(2)
			KEY_3:
				Global.undo_controller.change_board_state(3)

	match event.keycode:
		KEY_W, KEY_UP:
			Global.undo_controller.move_player(Vector2i.UP)
		KEY_S, KEY_DOWN:
			Global.undo_controller.move_player(Vector2i.DOWN)
		KEY_A, KEY_LEFT:
			Global.undo_controller.move_player(Vector2i.LEFT)
		KEY_D, KEY_RIGHT:
			Global.undo_controller.move_player(Vector2i.RIGHT)

		KEY_Z:
			if not z_held:
				z_held = true
				z_timer = INITIAL_DELAY
				Global.undo_controller.undo()

		KEY_R:
			get_tree().reload_current_scene()

		KEY_X:
			if not x_held:
				x_held = true
				x_timer = INITIAL_DELAY
				Global.tape.texture_normal = buttonOn
				Global.tape.emit_signal("pressed")
