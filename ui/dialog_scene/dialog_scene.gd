class_name DialogScene
extends Control

signal dialog_finished

@export var dialogue_resource: DialogueResource
@export var dialogue_cue: String = "start"
@export var last_button_text: String = "Завершить"
@export var visuals: DialogVisuals

var _current_line: DialogueLine
var _busy: bool = false

@onready var _dialogue_text: DialogueLabel = %DialogueText
@onready var _next_button: Button = %NextButton
@onready var _background: TextureRect = $BackgroundContainer/TextureRect
@onready var _portrait: TextureRect = %Portrait
@onready var _speaker: Label = %Speaker


func _ready() -> void:
	if dialogue_resource == null:
		_next_button.disabled = true
		push_warning("Для сцены %s не задан ресурс диалога." % scene_file_path)
		return

	await _show_line(dialogue_cue)


func _show_line(line_id: String) -> void:
	_busy = true
	_next_button.disabled = true
	_current_line = await dialogue_resource.get_next_dialogue_line(line_id)
	_busy = false

	if _current_line == null:
		dialog_finished.emit()
		return

	_dialogue_text.dialogue_line = _current_line
	_speaker.text = _current_line.character
	_apply_visuals()
	_dialogue_text.type_out()

	_next_button.text = last_button_text if _current_line.has_tag("last") else "Продолжить"
	_next_button.disabled = false
	_next_button.grab_focus()


func _apply_visuals() -> void:
	if visuals != null:
		var background: String = _current_line.get_tag_value("bg")
		if background in visuals.backgrounds:
			_background.texture = visuals.backgrounds[background]

		_portrait.texture = visuals.get_portrait(
			_current_line.character, _current_line.get_tag_value("portrait")
		)
	_portrait.visible = _portrait.texture != null


func _on_next_button_pressed() -> void:
	if _busy or _current_line == null:
		return

	if _dialogue_text.is_typing:
		_dialogue_text.skip_typing()
		return

	await _show_line(_current_line.next_id)


func _on_dialogue_text_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_dialogue_text.accept_event()
		_on_next_button_pressed()
