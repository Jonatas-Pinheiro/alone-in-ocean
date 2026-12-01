extends VBoxContainer


const NOTIFICATION := preload("res://Scenes/UI/Notification.tscn")


func push(icon: Texture2D, text: String) -> void:
	var n := NOTIFICATION.instantiate()
	add_child(n)
	move_child(n, 0)
	n.setup(icon, text)
	if get_child_count() > 6:
		get_child(-1).queue_free()
