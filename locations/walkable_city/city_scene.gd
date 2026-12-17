class_name CityScene
extends Node

signal notebook_button_pressed
signal enter_area(location: GameState.Location)

@onready var _player: CharacterBody2D = %Student

@onready var _museum_entrance: Area2D = get_node("TileMapLayer/%MuseumEntranceArea")

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"interact"):
		return

	if _museum_entrance.overlaps_body(_player):
		enter_area.emit(GameState.Location.MUSEUM)

	get_viewport().set_input_as_handled()


func _notebook_button_click() -> void:
	notebook_button_pressed.emit()
