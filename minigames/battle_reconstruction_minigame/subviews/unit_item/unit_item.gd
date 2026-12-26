@tool
class_name UnitItem
extends VBoxContainer

@export var unit_data: UnitData:
    set(value):
        unit_data = value
        if is_node_ready():
            _update_unit()

@onready var unit_scene: UnitScene = $UnitScene
@onready var label: Label = $Label

func _ready() -> void:
    _update_unit()

func _update_unit() -> void:
    unit_scene.unit_data = unit_data
    label.text = unit_data.title if unit_data else ""

func reset_item() -> void:
    unit_scene.mouse_filter = Control.MOUSE_FILTER_PASS
    unit_scene.self_modulate.a = 1.0
