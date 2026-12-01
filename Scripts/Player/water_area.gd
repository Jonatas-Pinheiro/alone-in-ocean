extends Area3D
## Detecta a entrada e saída do jogador no volume da água.
## A detecção só altera o estado no servidor, que já controla a física.

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if not multiplayer.is_server():
		return

	var player := body as SurvivalPlayer
	if player != null:
		player.set_in_water(true)


func _on_body_exited(body: Node3D) -> void:
	if not multiplayer.is_server():
		return

	var player := body as SurvivalPlayer
	if player != null:
		player.set_in_water(false)
