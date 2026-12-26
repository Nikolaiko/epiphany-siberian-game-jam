class_name BattleReconstructionScene
extends Control

enum ReconstructionStage {
    POSITIONS,
    FORMATION,
    ATTACK,
    SCALE,
}

const VISUALS: DialogVisuals = preload("res://locations/archive/archive_dialog_visuals.tres")
const DIALOGS: DialogueResource = preload("res://data/dialoges/archive_reconstructions.dialogue")

@export var novgorod: ChronicleText
@export var livonia: ChronicleText
@export var units_ui: UnitsUI

var _chronicles: ButtonGroup = ButtonGroup.new()
var _state: ReconstructionStage = ReconstructionStage.POSITIONS:
    set(value):
        _state = value
        if is_node_ready():
            %StageHeader.stage = _state

@onready var _reader: ChronicleReader = %OpenedBook
@onready var _dialog_panel: DialogBox = %DialogBox

func _ready() -> void:
    %StageHeader.stage = _state
    _init_chronicles()
    _next_game_step()


func _init_chronicles() -> void:
    _chronicles.allow_unpress = true
    _connect_chronicle(%NovgorodButton, novgorod)
    _connect_chronicle(%LivoniaButton, livonia)
    _reader.hidden.connect(_on_reader_hidden)

func _next_game_step() -> void:
    match _state:
        ReconstructionStage.POSITIONS:
            _start_stage_dialogue("start", _start_positional_game)
        ReconstructionStage.FORMATION:
            _start_stage_dialogue("formation", _start_formation_game)

func _start_stage_dialogue(cue: String, on_finished: Callable) -> void:
    _dialog_panel.dialog_finished.connect(on_finished, CONNECT_ONE_SHOT)
    _dialog_panel.start_dialogue(DIALOGS, VISUALS, cue, "Приступим")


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

func _start_positional_game() -> void:
    _dialog_panel.hide()
    units_ui.positions_all_set.connect(_end_positional_game, CONNECT_ONE_SHOT)
    units_ui.start_game()

func _end_positional_game() -> void:
    units_ui.end_game()
    _state = ReconstructionStage.FORMATION
    if _reader.visible:
        await _reader.hidden
    _next_game_step()

func _start_formation_game() -> void:
    _dialog_panel.hide()
