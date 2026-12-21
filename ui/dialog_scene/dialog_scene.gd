class_name DialogScene
extends Control

signal dialog_finished

@export var dialogue_resource: DialogueResource
@export var dialogue_cue: String = "start"
@export var last_button_text: String = "Завершить"
@export var visuals: DialogVisuals

@onready var _background: TextureRect = $BackgroundContainer/TextureRect
@onready var _dialog_box: DialogBox = $DialogBox


func _ready() -> void:
	_dialog_box.dialog_finished.connect(dialog_finished.emit)
	_dialog_box.background_changed.connect(_on_background_changed)
	_dialog_box.start_dialogue(dialogue_resource, visuals, dialogue_cue, last_button_text)


func _on_background_changed(key: String) -> void:
	if visuals != null and key in visuals.backgrounds:
		_background.texture = visuals.backgrounds[key]
