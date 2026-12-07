class_name WalkableCityScene
extends Node

signal notebook_button_pressed()
signal enter_location(location: GameData.Location, exit_marker: Marker2D)

@onready var _player: CharacterBody2D = $Player

@onready var _museum_area: Area2D = get_node("TileMapLayer/%MuseumEntranceArea")
@onready var _museum_return: Marker2D = get_node("TileMapLayer/%MuseumEntrance")

func _notebook_button_click() -> void:
    notebook_button_pressed.emit()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed(&"interact") and _museum_area.overlaps_body(_player):
        get_viewport().set_input_as_handled()
        enter_location.emit(GameData.Location.MUSEUM, _museum_return)