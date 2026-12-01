extends HBoxContainer


signal slot_selected(index: int)


var selected := 0

func _ready() -> void:
	for i in get_child_count():
		var slot = get_child(i)
		slot.get_node("Number").text = str(i + 1)
		slot.pressed.connect(select.bind(i))
	select(0)

func _unhandled_input(event: InputEvent) -> void:
	for i in get_child_count():
		if event.is_action_pressed("hotbar_%d" % (i + 1)):
			select(i)
			return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			select((selected - 1 + get_child_count()) % get_child_count())
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			select((selected + 1) % get_child_count())


func select(index: int) -> void:
	selected = index
	for i in get_child_count():
		get_child(i).theme_type_variation = "SlotSelected" if i == index else "SlotButton"
	slot_selected.emit(index)


func set_item_icon(index: int, texture: Texture2D) -> void:
	get_child(index).get_node("Icon").texture = texture
