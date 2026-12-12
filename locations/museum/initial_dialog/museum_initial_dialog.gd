class_name MuseumInitialDialog
extends Control

signal dialog_finished()

const MUSEUM_INITIAL: DialogueResource = preload("res://data/dialoges/museum_initial.dialogue")

const MUSEUM_ENTRANCE_BACKGROUND: Texture2D = preload("res://assets/art/backgrounds/bg_museum_entrance.png")
const MUSEUM_FOUR_WARRIORS_BACKGROUND: Texture2D = preload(
	"res://assets/art/backgrounds/bg_museum_four_warriors.png"
)

const ZINAIDA_CALM_AVATAR: Texture2D = preload("res://assets/art/portraits/portrait_zinaida_calm.png")
const STUDENT_CALM_AVATAR: Texture2D = preload("res://assets/art/portraits/portrait_student_calm.png")
const STUDENT_SUPRISED_AVATAR: Texture2D = preload("res://assets/art/portraits/portrait_student_surprised.png")

var _current_line: DialogueLine
var _busy: bool = false

@onready var _dialogue_text: DialogueLabel = %DialogueText
@onready var _next_button: Button = %NextButton
@onready var _background: TextureRect = $BackgroundContainer/TextureRect
@onready var _avatar: TextureRect = %Portrait
@onready var _avatar_title: Label = %Speaker

func _ready() -> void:
	await _show_line("start")

func _show_line(line_id: String) -> void:
	_busy = true
	_next_button.disabled = true

	_current_line = await MUSEUM_INITIAL.get_next_dialogue_line(line_id)
	if _current_line == null:
		dialog_finished.emit()
		return

	_dialogue_text.dialogue_line = _current_line
	_avatar_title.text = _current_line.character
	_avatar_title.visible = true

	_apply_background()
	_apply_portrait()
	_dialogue_text.type_out()

	_next_button.text = ("Начнем!" if _current_line.has_tag("last") else "Продолжить")
	_next_button.disabled = false
	_busy = false
	_next_button.grab_focus()

func _apply_background() -> void:
	match _current_line.get_tag_value("bg"):
		"initial":
			_background.texture = MUSEUM_ENTRANCE_BACKGROUND
		"four_warriors":
			_background.texture = MUSEUM_FOUR_WARRIORS_BACKGROUND

func _apply_portrait() -> void:
	_avatar.visible = true

	match _current_line.character:
		"Студент":
			_avatar.texture = (
				STUDENT_SUPRISED_AVATAR
				if _current_line.get_tag_value("portrait") == "surprised"
				else STUDENT_CALM_AVATAR
			)
		"Зинаида Петровна":
			_avatar.texture = ZINAIDA_CALM_AVATAR
		_:
			_avatar.texture = null
			_avatar.hide()

func _on_start_button_pressed() -> void:
	if _busy or _current_line == null:
		return

	if _dialogue_text.is_typing:
		_dialogue_text.skip_typing()
		return

	await _show_line(_current_line.next_id)

func _on_dialogue_text_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_dialogue_text.accept_event()
		_on_start_button_pressed()
