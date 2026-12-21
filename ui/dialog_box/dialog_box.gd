class_name DialogBox
extends PanelContainer

signal dialog_finished
signal background_changed(key: String)

var _dialogue_resource: DialogueResource
var _last_button_text: String
var _visuals: DialogVisuals
var _current_line: DialogueLine
var _busy: bool = false

@onready var _dialogue_text: DialogueLabel = %DialogueText
@onready var _next_button: Button = %NextButton
@onready var _portrait: TextureRect = %Portrait
@onready var _speaker: Label = %Speaker


func _ready() -> void:
	hide()

func start_dialogue(
	resource: DialogueResource,
	visuals: DialogVisuals = null,
	cue: String = "start",
	last_button_text: String = "Завершить"
) -> void:
	if _busy or _current_line != null:
		return
	if resource == null:
		push_warning("Для %s не задан ресурс диалога." % get_path())
		return

	_dialogue_resource = resource
	_last_button_text = last_button_text
	_visuals = visuals
	_show_line(cue)


func _show_line(line_id: String) -> void:
	_busy = true
	_next_button.disabled = true
	_current_line = await _dialogue_resource.get_next_dialogue_line(line_id)
	_busy = false

	if _current_line == null:
		dialog_finished.emit()
		return

	var background: String = _current_line.get_tag_value("bg")
	if not background.is_empty():
		background_changed.emit(background)

	_speaker.text = _current_line.character
	_portrait.texture = null
	if _visuals != null:
		_portrait.texture = _visuals.get_portrait(
			_current_line.character, _current_line.get_tag_value("portrait")
		)
	_portrait.visible = _portrait.texture != null

	show()
	_dialogue_text.dialogue_line = _current_line
	_dialogue_text.type_out()
	_next_button.text = _last_button_text if _current_line.has_tag("last") else "Продолжить"
	_next_button.disabled = false
	_next_button.grab_focus()


func _on_next_button_pressed() -> void:
	if _busy or _current_line == null:
		return

	if _dialogue_text.is_typing:
		_dialogue_text.skip_typing()
		return

	_show_line(_current_line.next_id)


func _on_dialogue_text_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_dialogue_text.accept_event()
		_on_next_button_pressed()
