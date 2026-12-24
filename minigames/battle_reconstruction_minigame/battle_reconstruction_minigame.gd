class_name BattleReconstructionScene
extends Control

enum ReconstructionStage {
    POSITIONS,
    FORMATION,
    ATTACK,
    SCALE,
}

@export var novgorod: ChronicleText
@export var livonia: ChronicleText

var _chronicles: ButtonGroup = ButtonGroup.new()
var _state: ReconstructionStage = ReconstructionStage.POSITIONS:
    set(value):
        _state = value
        if is_node_ready():
            %StageHeader.stage = _state

@onready var _reader: ChronicleReader = %OpenedBook


func _ready() -> void:
    %StageHeader.stage = _state
    _init_chronicles()


func _init_chronicles() -> void:
    _chronicles.allow_unpress = true
    _connect_chronicle(%NovgorodButton, novgorod)
    _connect_chronicle(%LivoniaButton, livonia)
    _reader.hidden.connect(_on_reader_hidden)

func _connect_chronicle(button: Button, book: ChronicleText) -> void:
    button.button_group = _chronicles
    button.pressed.connect(_on_chronicle_pressed.bind(button, book))

func _on_chronicle_pressed(button: Button, book: ChronicleText) -> void:
    if button.button_pressed:
        _reader.open(book)
    else:
        _reader.hide()

func _on_reader_hidden() -> void:
    var selected := _chronicles.get_pressed_button()
    if selected:
        selected.button_pressed = false
        if selected.is_visible_in_tree():
            selected.grab_focus()
