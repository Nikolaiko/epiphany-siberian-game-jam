extends ColorRect

const MYTH_CARD: Texture2D = preload("res://assets/art/ui/notebook/cards/ui_card_myth.png")
const FACT_CARD: Texture2D = preload("res://assets/art/ui/notebook/cards/ui_card_fact.png")

@onready var _card: NinePatchRect = %Card
@onready var _continue_button: Button = %ContinueButton


func _ready() -> void:
	_continue_button.pressed.connect(hide)


func show_card(card: CardData) -> void:
	%Location.text = card.location.to_upper()
	%Topic.text = card.epiphany_title if not card.epiphany_title.is_empty() else card.short_text
	%Myth.text = card.myth_text
	%Fact.text = card.fact_text
	%Source.text = card.source
	%CardId.text = String(card.id).to_upper()
	%Illustration.texture = card.epiphany_image
	show()
	_continue_button.grab_focus()
	_flip_card()


func _flip_card() -> void:
	_card.texture = MYTH_CARD
	%Side.text = "МИФ"
	%Side.modulate = Color("#6e2727")
	%Illustration.hide()
	var tween := create_tween().set_trans(Tween.TRANS_QUAD)
	tween.tween_property(_card, "scale:x", 0.0, 0.18).set_ease(Tween.EASE_IN)
	tween.tween_callback(_reveal_fact)
	tween.tween_property(_card, "scale:x", 1.0, 0.22).set_ease(Tween.EASE_OUT)


func _reveal_fact() -> void:
	_card.texture = FACT_CARD
	%Side.text = "ФАКТ"
	%Side.modulate = Color("#165a4c")
	%Illustration.show()


func _input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		hide()
