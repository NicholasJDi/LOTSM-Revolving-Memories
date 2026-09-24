class_name ActionBinder
extends FoldableContainer

## The [InputMap] action this [ActionBinder] handles
@export var action: String

var list := VBoxContainer.new()
var controls := HBoxContainer.new()

var active_bind: HBoxContainer

@onready var default_binds: Array[InputEvent] =\
		_defaults.get(action,InputMap.action_get_events(action))
@onready var binds := Settings.get_value("binds",action,default_binds).duplicate() as Array[InputEvent]
@onready var _defaults: Dictionary = Settings.defaults.get("binds", {})


func _ready() -> void:
	add_child(list)
	if title.is_empty():
		title = action.to_pascal_case()
	fold()
	connect("folding_changed", _on_folding_changed)
	connect("focus_entered",_on_focus_entered)
	get_viewport().connect("gui_focus_changed", _on_viewport_focus_changed)
	# Setup defaults
	if _defaults.is_empty():
		Settings.defaults.binds = {}
	if not _defaults.has(action):
		Settings.defaults.binds[action] = default_binds
	# Add base controls
	var reset := Button.new()
	reset.text = "Reset binds"
	reset.connect("pressed", _reset_binds)
	reset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(reset)
	var add := Button.new()
	add.text = "+"
	add.connect("pressed",func():
		if not active_bind:
			var bind := _create_bind()
			list.add_child(bind)
			_update_bind(bind,InputEventKey.new())
			bind.get_child(0).grab_focus()
			bind.get_child(0).text = "..."
			set.call_deferred("active_bind", bind)
	)
	controls.add_child(add)
	list.add_child(controls)
	# Add the binds
	for input in binds:
		var bind := _create_bind()
		list.add_child(bind)
		_update_bind(bind, input)


func _shortcut_input(event: InputEvent) -> void:
	_process_input(event)


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadMotion:
		_process_input(event)


func _on_folding_changed(now_folded: bool) -> void:
	if now_folded and active_bind:
		expand()
		active_bind.get_child(0).grab_focus()


func _on_focus_entered() -> void:
	if folded and not active_bind:
		expand.call_deferred()
		controls.get_child(0).grab_focus.call_deferred()


func _on_viewport_focus_changed(new_focus_owner: Control) -> void:
	if new_focus_owner == null or (not new_focus_owner == self and not is_ancestor_of(new_focus_owner)):
		fold()


func _process_input(input) -> void:
	if input.is_action("Escape") and not input.is_released() and not input.is_echo():
		if active_bind:
			accept_event()
			_update_bind(active_bind,binds[active_bind.get_index() - 1])
			active_bind = null
			return
		elif not folded:
			accept_event()
			grab_focus()
			fold()
			return
	if not active_bind or input.is_echo() or not input.is_action_type():
		return
	if input.is_released():
		_update_bind(active_bind, input)
		controls.get_child(0).grab_focus()
		active_bind = null
		accept_event()


func _reset_binds() -> void:
	for index in range(1,list.get_child_count()):
		list.get_child(1).free()
	binds.clear()
	Settings.clear_key("binds",action)
	InputMap.action_erase_events(action)
	for input in default_binds:
		var bind := _create_bind()
		list.add_child(bind)
		_update_bind(bind, input)


func _create_bind() -> HBoxContainer:
	var h_box := HBoxContainer.new()
	# rebind button
	var rebind := Button.new()
	rebind.connect("pressed", func():
		if active_bind:
			_update_bind(active_bind,binds[active_bind.get_index() - 1])
		if active_bind == h_box:
			set.call_deferred("active_bind", null)
			return
		set.call_deferred("active_bind",h_box)
		rebind.text = "..."
	)
	rebind.connect("focus_exited", func():
		if active_bind == h_box:
			rebind.grab_focus.call_deferred()
	)
	rebind.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rebind.clip_text = true
	h_box.add_child(rebind)
	# add/remove button
	var remove := Button.new()
	remove.text = "-"
	remove.connect("pressed", func():
		_remove_bind(h_box)
		controls.get_child(1).grab_focus()
	)
	h_box.add_child(remove)
	return h_box


func _remove_bind(bind: HBoxContainer) -> void:
	var index := bind.get_index() - 1
	binds.remove_at(index)
	bind.queue_free()
	if _are_binds_default():
		Settings.clear_key("binds",action)
	else:
		Settings.set_value("binds", action, binds)


func _update_bind(bind: HBoxContainer, input: InputEvent) -> void:
	if bind.get_parent() == null:
		push_warning("Attempted to update a bind while not in the tree")
		return
	# Update the binds for this action
	var index := bind.get_index() - 1
	if binds.size() == index:
		binds.append(input)
		InputMap.action_add_event(action, input)
	else:
		InputMap.action_erase_event(action,binds[index])
		binds[index] = input
		InputMap.action_add_event(action,input)
	# Update Settings.Config
	if _are_binds_default():
		Settings.clear_key("binds",action)
	else:
		Settings.set_value("binds", action, binds)
	bind.get_child(0).text = _get_input_text(input)


func _are_binds_default() -> bool:
	var i: int = 0
	for input in default_binds:
		if not binds.size() > i or not input.is_match(binds[i]):
			return false
		i += 1
	return true


func _get_input_text(input: InputEvent) -> String:
	var out := ""
	if input is InputEventKey:
		out = OS.get_keycode_string(input.get_keycode_with_modifiers())
	if out.is_empty():
		return input.as_text()
	else:
		return out
