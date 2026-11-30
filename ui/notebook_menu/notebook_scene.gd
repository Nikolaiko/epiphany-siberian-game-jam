class_name NotebookScene
extends Control

const CHECKED_LIGHT: Texture2D = preload("res://assets/art/ui/notebook/icons/icon_notebook_verified_light.png")
const CHECKED: Texture2D = preload("res://assets/art/ui/notebook/icons/icon_notebook_verified.png")

const UNCHECKED_LIGHT: Texture2D = preload("res://assets/art/ui/notebook/icons/icon_notebook_unchecked_light.png")
const UNCHECKED: Texture2D = preload("res://assets/art/ui/notebook/icons/icon_notebook_unchecked.png")


@export var tabs_group: ButtonGroup = ButtonGroup.new()
@export var items_group: ButtonGroup = ButtonGroup.new()

@onready var tab1: TabNameItem = %StoriesTab as TabNameItem
@onready var tab2: TabNameItem = %FindingsTab as TabNameItem

@onready var item_1: EntityItem = %Item_1 as EntityItem
@onready var item_2: EntityItem = %Item_2 as EntityItem
@onready var item_3: EntityItem = %Item_3 as EntityItem
@onready var item_4: EntityItem = %Item_4 as EntityItem
@onready var item_5: EntityItem = %Item_5 as EntityItem

var _items: Array[EntityItem] = []

func _ready() -> void:

    GameData.card_given.connect(_on_card_given)

    tab1.button_group = tabs_group
    tab2.button_group = tabs_group

    tab1.set_tab_name("Заметки")
    tab2.set_tab_name("Находки")

    tab1.toggled.connect(_on_tab_changed)
    tab2.toggled.connect(_on_tab_changed)

    tab1.button_pressed = true

    _items.append(item_1)
    _items.append(item_2)
    _items.append(item_3)
    _items.append(item_4)
    _items.append(item_5)

    item_1.button_group = items_group
    item_2.button_group = items_group
    item_3.button_group = items_group
    item_4.button_group = items_group
    item_5.button_group = items_group

func _on_card_given(card: CardData) -> void:
    var index: int =_items.find_custom(
        func(item: EntityItem) -> bool: return item.item_ready == false
    )

    if index != -1:
        var item: EntityItem = _items[index]
        var card_side: GameData.CardSide = GameData.cards[card]
        item.init_data(index, card.short_text, card_side)

func _on_tab_changed(_is_on: bool) -> void:
    print(_is_on)
