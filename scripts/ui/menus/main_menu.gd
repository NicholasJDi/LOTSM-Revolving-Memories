@icon("res://assets/Textures/pixel-boy/IconGodotNode/control/icon_list.png")
extends Control

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var settings_menu: Control = $SettingsMenu
@onready var buttons: VBoxContainer = $Buttons
@onready var settings: InteractiveButton = $Buttons/Settings


func _ready() -> void:
	enter(1)


func enter(selector: int) -> void:
	buttons.show()
	animation_player.play("new_animation")
	await animation_player.animation_finished
	if selector == 0:
		return
	if selector > 0:
		selector -= 1
	var child := buttons.get_children()[selector] as InteractiveButton
	child.grab_focus.call_deferred()


func exit() -> void:
	animation_player.play("new_animation")
	await animation_player.animation_finished
	buttons.hide()


func _on_new_game_pressed() -> void:
	pass # Replace with function body.


func _on_continue_pressed() -> void:
	pass # Replace with function body.


func _on_settings_pressed() -> void:
	var focused := settings.focused
	await exit()
	if focused:
		settings_menu.enter(5)
	else:
		settings_menu.enter(0)


func _on_badges_pressed() -> void:
	pass # Replace with function body.


func _on_quit_pressed() -> void:
	Game.quit()
