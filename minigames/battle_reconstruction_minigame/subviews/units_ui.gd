class_name UnitsUI
extends Control

signal positions_all_set()

const SUCCESS_DELAY := 1.0

@export var reset_button: Button
@export var check_button: Button
@export var units_panel: UnitsPanel
@export var positions_container: Control

@export var positions: Array[PositionScene]

func _ready() -> void:
    reset_button.pressed.connect(_reset_positions)
    check_button.pressed.connect(_check_positions)

func _reset_positions() -> void:
    for current_position: PositionScene in positions:
        current_position.reset_state()

    units_panel.reset_all_units()

func _check_positions() -> void:
    var all_positions_correct: bool = true

    for current_position: PositionScene in positions:
        if !current_position.check_correctness_and_mark():
            all_positions_correct = false

    if all_positions_correct:
        _set_interaction_enabled(false)
        await get_tree().create_timer(SUCCESS_DELAY, false).timeout
        positions_all_set.emit()

func _set_interaction_enabled(enabled: bool) -> void:
    check_button.disabled = !enabled
    reset_button.disabled = !enabled
    var behavior := Control.MOUSE_BEHAVIOR_INHERITED if enabled else Control.MOUSE_BEHAVIOR_DISABLED
    positions_container.mouse_behavior_recursive = behavior
    units_panel.mouse_behavior_recursive = behavior

func start_game() -> void:
    _set_interaction_enabled(true)
    show()
    positions_container.show()

func end_game() -> void:
    hide()
    positions_container.hide()
