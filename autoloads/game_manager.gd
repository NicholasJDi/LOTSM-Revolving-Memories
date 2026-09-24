extends Node


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit()

## Quits the game while making sure things save properly
func quit() -> void:
	Settings.save()
	get_tree().quit()
