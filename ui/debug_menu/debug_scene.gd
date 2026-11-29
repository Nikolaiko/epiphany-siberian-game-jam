extends CanvasLayer

const CARD_ROW := preload("res://ui/debug_menu/cards_row/cards_row.tscn")
const LOCATION_ROW := preload("res://ui/debug_menu/locations_row/locations_row.tscn")
const FINDING_ROW := preload("res://ui/debug_menu/findings_row/findings_row.tscn")

var _visited_locations: Array[GameState.Location] = []

var _rows: Dictionary[CardData, CardsRow] = {}
var _locations_rows: Dictionary[GameState.Location, LocationsRow] = {}
var _findings_rows: Dictionary[FindingsData, FindingsRow] = {}

@onready var _cards_list: VBoxContainer = %CardsList


func _ready() -> void:
	hide()
	set_process_input(OS.has_feature("editor_runtime"))

	GameState.card_give.connect(_update_card)
	GameState.card_flipped.connect(_update_card)

	GameState.location_visited.connect(_add_location)
	GameState.location_reset.connect(_remove_location)

	GameState.finding_founded.connect(_add_finding)

	GameState.reset_data.connect(_reset_data)

	%CloseButton.pressed.connect(self.hide)

	_init_locations()


func _update_card(card: CardData) -> void:
	if not _rows.has(card):
		var row: CardsRow = CARD_ROW.instantiate() as CardsRow
		_cards_list.add_child(row)

		row.flip_requested.connect(GameState.flip_card)
		_rows[card] = row

	_rows[card].disply_card(card, GameState.cards[card])


func _init_locations() -> void:
	for location: GameState.Location in GameState.Location.values():
		_init_location(location)


func _init_location(location: GameState.Location) -> void:
	if _locations_rows.has(location):
		return

	var row: LocationsRow = LOCATION_ROW.instantiate() as LocationsRow
	row.set_button_title("Посетить")
	row.display(location)
	row.revert_requested.connect(_flip_location)

	%LocationsList.add_child(row)
	_locations_rows[location] = row


func _add_location(location: GameState.Location) -> void:
	_visited_locations.append(location)

	var row: LocationsRow = _locations_rows[location]
	row.set_button_title("Сбросить")


func _remove_location(location: GameState.Location) -> void:
	_visited_locations.remove_at(_visited_locations.find(location))

	var row: LocationsRow = _locations_rows[location]
	row.set_button_title("Посетить")


func _flip_location(location: GameState.Location) -> void:
	if not _visited_locations.has(location):
		GameState.visit_location(location)
	else:
		GameState.reset_location(location)


func _add_finding(finding: FindingsData) -> void:
	if _findings_rows.has(finding):
		return

	var row: FindingsRow = FINDING_ROW.instantiate() as FindingsRow
	row.set_button_title("Выбросить")
	row.display(finding)

	%FindingsList.add_child(row)
	_findings_rows[finding] = row


func _reset_data() -> void:
	for row: CardsRow in _rows.values():
		row.queue_free()
	_rows.clear()

	for row: LocationsRow in _locations_rows.values():
		row.queue_free()
	_locations_rows.clear()

	for row: FindingsRow in _findings_rows.values():
		row.queue_free()
	_findings_rows.clear()

	_visited_locations.clear()

	_init_locations()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_F1:
		if event.is_pressed() and not event.is_echo():
			visible = not visible
			get_viewport().set_input_as_handled()
