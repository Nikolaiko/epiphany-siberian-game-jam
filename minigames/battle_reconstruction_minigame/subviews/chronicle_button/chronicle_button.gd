@tool
class_name ChronicleButton
extends Button

@export var initial: String:
    set(value):
        initial = value
        if is_node_ready():
            $Initial.text = initial

@export var normal_texture: Texture2D:
    set(value):
        normal_texture = value
        if is_node_ready():
            _update_styles()

@export var active_texture: Texture2D:
    set(value):
        active_texture = value
        if is_node_ready():
            _update_styles()


func _ready() -> void:
    $Initial.text = initial
    _update_styles()


func _update_styles() -> void:
    var normal := _make_style(normal_texture)
    var active := _make_style(active_texture)
    theme.set_stylebox("normal", "Button", normal)
    for state in ["hover", "pressed", "hover_pressed"]:
        theme.set_stylebox(state, "Button", active)


func _make_style(texture: Texture2D) -> StyleBoxTexture:
    var style := StyleBoxTexture.new()
    style.texture = texture
    style.set_texture_margin_all(6)
    style.content_margin_left = 8
    style.content_margin_top = 5
    style.content_margin_right = 10
    style.content_margin_bottom = 5
    return style
