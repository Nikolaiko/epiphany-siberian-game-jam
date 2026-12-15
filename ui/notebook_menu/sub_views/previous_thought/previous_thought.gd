class_name PreviousThought
extends ColorRect

@onready var _topic: Label = %Topic
@onready var _thought_text: Label = %ThoughtText
@onready var _return_button: TextureButton = %ReturnButton


func _ready() -> void:
    %CloseButton.pressed.connect(hide)
    _return_button.pressed.connect(hide)


func show_card(card: CardData) -> void:
    _topic.text = card.short_text
    _thought_text.text = card.previous_thought_text
    show()
    _return_button.grab_focus()


func _input(event: InputEvent) -> void:
    if not is_visible_in_tree():
        return

    if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"toggle_notebook", false, true):
        get_viewport().set_input_as_handled()
        hide()


func _gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        accept_event()
        hide()
