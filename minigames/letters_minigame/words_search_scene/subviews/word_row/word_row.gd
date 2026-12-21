@tool
class_name WordRow
extends Control

enum StrikeType {
    FOUND,
    MISSING
}

@export var text: String:
    set(value):
        text = value
        if is_node_ready():
            word.text = text

@export var show_divider := true:
    set(value):
        show_divider = value
        if is_node_ready():
            divider.visible = show_divider

@export var found_line: Texture2D
@export var missing_line: Texture2D

@export var found_icon: Texture2D
@export var missing_icon: Texture2D

@onready var mark: TextureRect = $Mark
@onready var word: Label = $Word
@onready var strike: TextureRect = $Strike
@onready var divider: TextureRect = $Divider


func _ready() -> void:
    word.text = text
    divider.visible = show_divider


func _update_strike_size() -> void:
    var font:Font = word.get_theme_font("font")
    var font_size:int = word.get_theme_font_size("font_size")

    var text_size:Vector2 = font.get_string_size(
        word.text,
        HORIZONTAL_ALIGNMENT_LEFT,
        -1,
        font_size
    )

    strike.size.x = ceilf(text_size.x) + 4

func show_strike(type: StrikeType) -> void:
    match type:
        StrikeType.FOUND:
            strike.texture = found_line
            mark.texture = found_icon
            word.add_theme_color_override("font_color", Color("#165a4c"))

        StrikeType.MISSING:
            strike.texture = missing_line
            mark.texture = missing_icon
            word.add_theme_color_override("font_color", Color("#9e4539"))


    _update_strike_size()

    var target_width := strike.size.x

    strike.size.x = 0
    strike.show()

    var tween:Tween = create_tween()
    tween.tween_property(strike, "size:x", target_width, 0.25)
