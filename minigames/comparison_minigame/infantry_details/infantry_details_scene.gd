class_name InfantryDetailsScene
extends Control

signal dialog_finished(cue: String)

const BACKGROUNDS: Dictionary[String, Texture2D] = {
	"helmet": preload("res://assets/art/backgrounds/bg_museum_helmet_comparison.png"),
	"body": preload("res://assets/art/backgrounds/bg_museum_body_armor_comparison.png"),
	"shield": preload("res://assets/art/backgrounds/bg_museum_shield_comparison.png"),
	"spear": preload("res://assets/art/backgrounds/bg_museum_spear_comparison.png"),
	"clothing": preload("res://assets/art/backgrounds/bg_museum_clothing_comparison.png"),
}
const STUDENT_CALM: Texture2D = preload("res://assets/art/portraits/portrait_student_calm.png")
const STUDENT_SURPRISED: Texture2D = preload(
	"res://assets/art/portraits/portrait_student_surprised.png"
)
const ZINAIDA_CALM: Texture2D = preload("res://assets/art/portraits/portrait_zinaida_calm.png")

@export var dialogue_resource: DialogueResource
@export var dialogue_cue: String
@export var autoplay: bool = false

var _active_cue: String
var _current_line: DialogueLine
var _busy: bool = false

@onready var _background: TextureRect = $BackgroundContainer/TextureRect
@onready var _dialog_box: PanelContainer = $DialogBox
@onready var _portrait: TextureRect = %Portrait
@onready var _speaker: Label = %Speaker
@onready var _next_button: Button = %NextButton
@onready var _dialogue_text: DialogueLabel = %DialogueText


func _ready() -> void:
	_dialog_box.hide()
	if autoplay:
		start_dialogue()


func start_dialogue(cue: String = dialogue_cue) -> void:
	if dialogue_resource == null or _busy or _current_line != null:
		return
	if not cue.is_empty() and not dialogue_resource.cues.has(cue):
		push_warning("В диалоге %s нет метки «%s»." % [dialogue_resource.resource_path, cue])
		return

	_active_cue = cue
	await _show_line(cue)


func _show_line(line_id: String) -> void:
	_busy = true
	_next_button.disabled = true
	_current_line = await dialogue_resource.get_next_dialogue_line(line_id)
	_busy = false

	if _current_line == null:
		_dialog_box.hide()
		dialog_finished.emit(_active_cue)
		return

	_apply_background()
	_apply_portrait()
	_speaker.text = _current_line.character
	_dialog_box.show()
	_dialogue_text.dialogue_line = _current_line
	_dialogue_text.type_out()
	_next_button.text = "Закрыть" if _current_line.has_tag("last") else "Продолжить"
	_next_button.disabled = false
	_next_button.grab_focus()


func _apply_background() -> void:
	var background: String = _current_line.get_tag_value("bg")
	if background in BACKGROUNDS:
		_background.texture = BACKGROUNDS[background]


func _apply_portrait() -> void:
	match _current_line.character:
		"Студент":
			_portrait.texture = (
				STUDENT_SURPRISED
				if _current_line.get_tag_value("portrait") == "surprised"
				else STUDENT_CALM
			)
		"Зинаида Петровна":
			_portrait.texture = ZINAIDA_CALM
		_:
			_portrait.texture = null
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
