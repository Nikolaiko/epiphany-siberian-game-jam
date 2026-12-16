class_name WalkableCityScene
extends Node

signal notebook_button_pressed()
signal enter_location(location: GameData.Location)

var _returned_from_location: bool = false
var _return_from: GameData.Location

@onready var _player: CharacterBody2D = $Player

@onready var _museum_area: Area2D = get_node("TileMapLayer/%MuseumEntranceArea")
@onready var _museum_position: Marker2D = get_node("TileMapLayer/%MuseumEntrance")

@onready var _default_position: Marker2D = get_node("TileMapLayer/%StudentHomeEntrance")

func _ready() -> void:
    if _returned_from_location:
        match _return_from:
            GameData.Location.MUSEUM:
                _player.global_position = _museum_position.global_position
            _:
                _player.global_position = _default_position.global_position
    else:
        _player.global_position = _default_position.global_position

func _notebook_button_click() -> void:
    notebook_button_pressed.emit()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed(&"interact") and _museum_area.overlaps_body(_player):
        get_viewport().set_input_as_handled()
        enter_location.emit(GameData.Location.MUSEUM)

func set_return_from(location: GameData.Location) -> void:
    _returned_from_location = true
    _return_from = location
