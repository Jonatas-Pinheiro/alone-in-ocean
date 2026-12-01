extends PanelContainer


func _ready() -> void:
	$AnimationPlayer.animation_finished.connect(func(_name): queue_free())
	$AnimationPlayer.play("life")


func setup(icon: Texture2D, text: String) -> void:
	$HBoxContainer/Icon.texture = icon
	$HBoxContainer/Text.text = text
