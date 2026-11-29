class_name LocationsRow
extends HBoxContainer

signal revert_requested(location: GameState.Location)

var _location: GameState.Location


func display(location: GameState.Location) -> void:
	_location = location
	$Name.text = String(GameState.Location.find_key(_location))


func set_button_title(title: String) -> void:
	$RevertButton.text = title


func _on_reset_requested() -> void:
	revert_requested.emit(_location)
