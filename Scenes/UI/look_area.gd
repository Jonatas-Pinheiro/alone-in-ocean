extends Control

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		for p in get_tree().get_nodes_in_group("players"):
			if p.owner_peer_id == multiplayer.get_unique_id():
				p.apply_touch_look(event.relative)
