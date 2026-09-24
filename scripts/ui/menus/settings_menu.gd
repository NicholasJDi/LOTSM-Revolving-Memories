@icon("res://assets/Textures/pixel-boy/IconGodotNode/control/icon_gear.png")
extends Control

@export var parent_menu: Control

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var buttons: VBoxContainer = $Buttons
@onready var gameplay: InteractiveButton = $Buttons/Gameplay
@onready var graphics: InteractiveButton = $Buttons/Graphics
@onready var controls: InteractiveButton = $Buttons/Controls
@onready var audio: InteractiveButton = $Buttons/Audio
@onready var back: InteractiveButton = $Buttons/Back
@onready var tab_container: TabContainer = $SubViewportContainer/SubViewport/TabContainer


func enter(selector: int) -> void:
	show()
	animation_player.play("new_animation")
	await animation_player.animation_finished
	if selector == 0: return
	if selector > 0: selector -= 1
	var child := buttons.get_children()[selector] as InteractiveButton
	child.grab_focus.call_deferred()


func exit() -> void:
	Settings.save()
	animation_player.play("new_animation")
	await animation_player.animation_finished
	hide()


func _on_gameplay_pressed() -> void:
	graphics.button_pressed = false
	controls.button_pressed = false
	audio.button_pressed = false
	gameplay.button_pressed = true
	tab_container.current_tab = 0


func _on_graphics_pressed() -> void:
	gameplay.button_pressed = false
	controls.button_pressed = false
	audio.button_pressed = false
	graphics.button_pressed = true
	tab_container.current_tab = 1


func _on_controls_pressed() -> void:
	gameplay.button_pressed = false
	graphics.button_pressed = false
	audio.button_pressed = false
	controls.button_pressed = true
	tab_container.current_tab = 2


func _on_audio_pressed() -> void:
	gameplay.button_pressed = false
	graphics.button_pressed = false
	controls.button_pressed = false
	audio.button_pressed = true
	tab_container.current_tab = 3


func _on_back_pressed() -> void:
	var focused := back.focused
	await exit()
	if focused:
		parent_menu.enter(3)
	else:
		parent_menu.enter(0)
