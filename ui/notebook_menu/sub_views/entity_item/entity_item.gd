class_name  EntityItem
extends TextureButton

var card_item: CardData = null
var item_ready: bool = false
var card_side: GameData.CardSide = GameData.CardSide.MYTH
var _usual_color: Color = Color("#4c3e24")
var _selected_color: Color = Color("#c7dcd0")

func _ready() -> void:
    toggled.connect(_on_toggled)

func init_data(index: int, card_name: String, side: GameData.CardSide) -> void:    
    %Number.text = str(index + 1)
    %Number.add_theme_color_override("font_color", _usual_color)

    %Name.text = card_name
    %Name.add_theme_color_override("font_color", _usual_color)

    card_side = side
    %Icon.texture = _get_icon_image()

    item_ready = true

func _on_toggled(_selected: bool) -> void:
    var color: Color = _selected_color if button_pressed else _usual_color

    %Name.add_theme_color_override("font_color", color)
    %Number.add_theme_color_override("font_color", color)
    %Icon.texture = _get_icon_image()

func _get_icon_image() -> Texture2D:
    if button_pressed:        
        return NotebookScene.CHECKED_LIGHT if card_side == GameData.CardSide.FACT else NotebookScene.UNCHECKED_LIGHT
    else:
        return NotebookScene.CHECKED if card_side == GameData.CardSide.FACT else NotebookScene.UNCHECKED