class_name PositionScene
extends Control

const CORRECT_ICON: Texture2D = preload("res://assets/art/ui/battle-reconstruction/ui_check.png")
const WRONG_ICON: Texture2D = preload("res://assets/art/ui/battle-reconstruction/ui_cross.png")

@export var allowed_figures: Array[UnitData] = []

@onready var unit_scene: UnitScene = $UnitScene
@onready var marker: Marker2D = $Position
@onready var background: TextureRect = $Background
@onready var result_icon: TextureRect = %ResultIcon

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
    if not data is UnitScene:
        return false

    var source: UnitScene = data as UnitScene

    if source == unit_scene:
        return false

    if source.get_parent() is PositionScene:
        return true

    return unit_scene.unit_data == null

func _drop_data(_at_position: Vector2, data: Variant) -> void:
    var source := data as UnitScene
    var source_position := source.get_parent() as PositionScene

    var previous_unit := unit_scene.unit_data

    set_unit(source.unit_data)

    if source_position:
        source_position.set_unit(previous_unit)
    else:
        source.mouse_filter = Control.MOUSE_FILTER_IGNORE
        source.self_modulate.a = 0.3

func set_unit(data: UnitData) -> void:
    unit_scene.unit_data = data
    result_icon.texture = null
    result_icon.hide()

    if data == null:
        unit_scene.hide()
        background.show()
        return

    unit_scene.show()

    var texture_size := unit_scene.texture.get_size()

    unit_scene.position = marker.position - Vector2(
        floorf(texture_size.x / 2),
        texture_size.y - 1
    )

    background.hide()

func check_correctness_and_mark() -> bool:
    var correct: bool = unit_scene.unit_data in allowed_figures

    result_icon.texture = CORRECT_ICON if correct else WRONG_ICON
    result_icon.show()

    return correct

func reset_state() -> void:
    set_unit(null)
