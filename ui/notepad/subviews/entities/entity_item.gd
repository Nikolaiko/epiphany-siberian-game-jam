class_name EntityItem
extends TextureButton

const CHECKED_LIGHT: Texture2D = preload(
	"res://assets/art/ui/notebook/icons/icon_notebook_verified_light.png"
)
const CHECKED: Texture2D = preload("res://assets/art/ui/notebook/icons/icon_notebook_verified.png")

const UNCHECKED_LIGHT: Texture2D = preload(
	"res://assets/art/ui/notebook/icons/icon_notebook_unchecked_light.png"
)
const UNCHECKED: Texture2D = preload(
	"res://assets/art/ui/notebook/icons/icon_notebook_unchecked.png"
)

const USUAL_COLOR := Color("#4c3e24")
const SELECTED_COLOR := Color("#c7dcd0")

var card_item: CardData = null
var item_ready: bool = false
var card_side: GameState.CardSide = GameState.CardSide.MYTH


func _ready() -> void:
	toggled.connect(_on_toggled)


func init_data(index: int, card_name: String, side: GameState.CardSide) -> void:
	%Number.text = str(index + 1)
	%Number.add_theme_color_override("font_color", USUAL_COLOR)

	%Name.text = card_name
	%Name.add_theme_color_override("font_color", USUAL_COLOR)

	card_side = side
	%Icon.texture = _get_icon_image()

	item_ready = true


func _on_toggled(_selected: bool) -> void:
	var color: Color = SELECTED_COLOR if button_pressed else USUAL_COLOR

	%Name.add_theme_color_override("font_color", color)
	%Number.add_theme_color_override("font_color", color)
	%Icon.texture = _get_icon_image()


func update_card_side(side: GameState.CardSide) -> void:
	card_side = side
	%Icon.texture = _get_icon_image()


func _get_icon_image() -> Texture2D:
	if button_pressed:
		return CHECKED_LIGHT if card_side == GameState.CardSide.FACT else UNCHECKED_LIGHT
	return CHECKED if card_side == GameState.CardSide.FACT else UNCHECKED
