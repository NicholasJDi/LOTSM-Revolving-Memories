extends Node


## Save a [Dictionary] to a [JSON] File
func save_json_file(path: String, data: Dictionary, advanced: bool = false, allow_objects: bool = false) -> void:
	path = ProjectSettings.globalize_path(path)
	var dict = data
	if advanced:
		dict = JSON.from_native(data,allow_objects)
	var json = JSON.stringify(dict,"\t",false)
	var file = FileAccess.open(path,FileAccess.WRITE)
	if file == null:
		printerr("Failed to open ", path)
		return
	var success = file.store_string(json)
	if success != true:
		printerr("Failed to store data into ", path)
	file.close()


## Load a [Dictionary] from a [JSON] File
func load_json_file(path: String, advanced: bool = false, allow_objects = false) -> Dictionary:
	path = ProjectSettings.globalize_path(path)
	var file: FileAccess = FileAccess.open(path,FileAccess.READ)
	if file == null:
		printerr("Failed to open ", path)
		return {}
	var json = file.get_as_text()
	var parsed = JSON.parse_string(json)
	if parsed == null:
		printerr("Failed to parse ", path)
		return {}
	var data = parsed
	if advanced:
		data = JSON.to_native(parsed,allow_objects)
	file.close()
	return data


### Save a [Resource] to a File
#func save_resource_file(path: String, resource: Resource, flags: int) -> void:
	#var save = ResourceSaver.save(resource,path,flags)
	#if save != OK:
		#printerr("Could not save a reasource to %s" % [path])
#
#
### Load a [Resource] from a File
#func load_resource_file(path: String, type: String = "", cache_mode: ResourceLoader.CacheMode = ResourceLoader.CACHE_MODE_REUSE) -> Resource:
	#var res = ResourceLoader.load(path,type,cache_mode)
	#return res
