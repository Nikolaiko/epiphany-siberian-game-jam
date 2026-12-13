class_name CompareRegion
extends Button

signal region_selected(region_name: RegionType)

enum RegionType {
    BODY,
    HELMET,
    SHIELD,
    SPEAR,
    SURCOAT
}

@export var region_name: RegionType

func _ready() -> void:
    hide_region()
    pressed.connect(_on_button_pressed)

func _on_button_pressed() -> void:
    region_selected.emit(region_name)

func show_region() -> void:
    %BorderRectangle.show()

func hide_region() -> void:
    %BorderRectangle.hide()
