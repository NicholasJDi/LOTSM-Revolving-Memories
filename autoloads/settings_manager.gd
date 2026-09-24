extends Node
## A [ConfigFile] wrapper for loading and saving settings.

signal loaded
signal save_requested
signal saved

## The local path to the [member Config] file
const SETTINGS_FILE_PATH := "user://settings.cfg"

## A comtainer for nodes to store defaults globally if required
var defaults: Dictionary

## The settings config
@onready var Config := ConfigFile.new()


func _ready() -> void:
	if FileAccess.file_exists(SETTINGS_FILE_PATH):
		print("Loading Settings")
		Config.load(SETTINGS_FILE_PATH)
		loaded.emit()


## Returns [code]true[/code] if the [param section] exists in the [member Config].
func has_section(section: String) -> bool:
	return Config.has_section(section)


## Returns [code]true[/code] if the [param key] exists in the [member Config].
func has_key(section: String, key: String) -> bool:
	return Config.has_section_key(section, key)


## Returns the section names of the [member Config].
func get_sections() -> PackedStringArray:
	return Config.get_sections()


## Returns the keys of a [param section] in the [member Config] if it exists.[br][br][b]Note:[/b] Returns an empty array if the [param section] does not exist in the [member Config].
func get_keys(section: String) -> PackedStringArray:
	if not Config.has_section(section):
		return []
	return Config.get_section_keys(section)


## Returns the value of a [param key] in the [member Config].[br][br][b]Note:[/b] Returns [param default] if the [param key] does not exist in the [member Config].
func get_value(section: String, key: String, default: Variant = null) -> Variant:
	if not Config.has_section_key(section, key):
		return default
	return Config.get_value(section, key)


## Sets the value of a [param key] in the [member Config].
func set_value(section: String, key: String, value: Variant) -> void:
	Config.set_value(section, key, value)


## Removes and Returns a [param key]'s value from the [member Config] if it exists.[br][br][b]Note:[/b] Returns [param default] if the [param key] does not exist in the [member Config].
func clear_key(section: String, key: String, default: Variant = null) -> Variant:
	if not Config.has_section_key(section,key):
		return default
	var value = Config.get_value(section, key)
	Config.erase_section_key(section, key)
	return value


## Removes a [param section] and its keys from the [member Config] if it exists.
func clear_section(section: String) -> void:
	if not Config.has_section(section):
		return
	Config.erase_section(section)


## Completely clears the [member Config].[br][br]If [param delete] is [code]true[/code], also deletes the [member Config] file if it exists.
func clear(delete: bool = true) -> void:
	Config.clear()
	if delete:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SETTINGS_FILE_PATH))


## Saves the [member Config] to [constant SETTINGS_FILE_PATH].
func save() -> void:
	save_requested.emit()
	print("Saving Settings")
	Config.save(SETTINGS_FILE_PATH)
	saved.emit()


## Reloads the [member Config] from [constant SETTINGS_FILE_PATH].
func reload() -> void:
	if FileAccess.file_exists(SETTINGS_FILE_PATH):
		print("Reloading Settings")
		Config.load(SETTINGS_FILE_PATH)
		loaded.emit()
