extends Control


# Procura as barras pelo nome das linhas (HealthRow, HungerRow, ThirstRow).
# Não precisa renomear nada nem mexer no script do Player.


var health_bar: ProgressBar
var hunger_bar: ProgressBar
var thirst_bar: ProgressBar


var _player: SurvivalPlayer




func _ready() -> void:
	health_bar = _find_bar("HealthRow")
	hunger_bar = _find_bar("HungerRow")
	thirst_bar = _find_bar("ThirstRow")
	for bar in [health_bar, hunger_bar, thirst_bar]:
		if bar != null:
			bar.min_value = 0.0
			bar.max_value = 100.0
			bar.show_percentage = false




func _process(delta: float) -> void:
	if not is_instance_valid(_player):
		_player = _find_local_player()
		return


	var t := 1.0 - exp(-10.0 * delta)
	_smooth(health_bar, _player.health, t)
	_smooth(hunger_bar, _player.hunger, t)
	_smooth(thirst_bar, _player.thirst, t)




func _find_bar(row_name: String) -> ProgressBar:
	var row := find_child(row_name, true, false)
	if row == null:
		push_warning("HUD: linha '%s' não encontrada" % row_name)
		return null
	return row.get_node_or_null("ProgressBar") as ProgressBar




func _find_local_player() -> SurvivalPlayer:
	for node in get_tree().get_nodes_in_group("players"):
		var p := node as SurvivalPlayer
		if p != null and p.owner_peer_id == multiplayer.get_unique_id():
			return p
	return null




func _smooth(bar: ProgressBar, target: float, t: float) -> void:
	if bar != null:
		bar.value = lerpf(bar.value, target, t)
