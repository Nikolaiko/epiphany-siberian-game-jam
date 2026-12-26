class_name UnitsPanel
extends Control

@export var units: Array[UnitItem]

func reset_all_units() -> void:
    for item: UnitItem in units:
        item.reset_item()