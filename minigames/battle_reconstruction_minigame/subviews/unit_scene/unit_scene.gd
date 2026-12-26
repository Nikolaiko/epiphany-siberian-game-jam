@tool
class_name UnitScene
extends TextureRect

@export var unit_data: UnitData:
    set(value):
        unit_data = value
        texture = unit_data.texture if unit_data else null

func _get_drag_data(_at_position: Vector2) -> Variant:
    if unit_data == null:
        return

    var preview := Control.new()

    var icon := TextureRect.new()
    icon.texture = unit_data.selected_texture
    icon.position = -icon.texture.get_size() / 2

    preview.add_child(icon)
    set_drag_preview(preview)

    return self