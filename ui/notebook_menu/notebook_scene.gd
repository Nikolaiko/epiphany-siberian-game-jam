class_name NotebookScene
extends Control

signal close_button_pressed()

const CHECKED_LIGHT: Texture2D = preload("res://assets/art/ui/notebook/icons/icon_notebook_verified_light.png")
const CHECKED: Texture2D = preload("res://assets/art/ui/notebook/icons/icon_notebook_verified.png")

const UNCHECKED_LIGHT: Texture2D = preload("res://assets/art/ui/notebook/icons/icon_notebook_unchecked_light.png")
const UNCHECKED: Texture2D = preload("res://assets/art/ui/notebook/icons/icon_notebook_unchecked.png")


@export var tabs_group: ButtonGroup = ButtonGroup.new()
@export var items_group: ButtonGroup = ButtonGroup.new()

@onready var tab1: TabNameItem = %StoriesTab as TabNameItem
@onready var tab2: TabNameItem = %FindingsTab as TabNameItem

@onready var _selected_card_id: Label = %ItemId as Label
@onready var _selected_card_title: Label = %CardTitle as Label
@onready var _selected_card_location: Label = %LocationName as Label
@onready var _counter_text: Label = %CounterLabel as Label
@onready var _card_scroll: ScrollContainer = %ScrollContainer
@onready var _selected_card_text: Label = %CardText as Label
@onready var _selected_source_panel: PanelContainer = %SourcePanel as PanelContainer
@onready var _previous_button: TextureButton = %PreviousButton as TextureButton
@onready var _previous_thought: PreviousThought = %PreviousThought
@onready var _source_text: Label = %SourceText as Label

@onready var item_1: EntityItem = %Item_1 as EntityItem
@onready var item_2: EntityItem = %Item_2 as EntityItem
@onready var item_3: EntityItem = %Item_3 as EntityItem
@onready var item_4: EntityItem = %Item_4 as EntityItem
@onready var item_5: EntityItem = %Item_5 as EntityItem

var _items: Array[EntityItem] = []
var _selected_tab: TabNameItem = null
var _selected_item: EntityItem = null

func _ready() -> void:

    %CloseButton.pressed.connect(
        func() -> void:
            close_button_pressed.emit()
    )

    _previous_button.pressed.connect(_show_previous_thought)
    _previous_thought.hidden.connect(_on_previous_thought_closed)
    hidden.connect(_previous_thought.hide)

    GameData.card_given.connect(_on_card_given)
    GameData.card_flipped.connect(_on_card_flipped)

    tabs_group.pressed.connect(_on_tab_changed)
    items_group.pressed.connect(_on_item_changed)

    tab1.button_group = tabs_group
    tab2.button_group = tabs_group

    #tab1.toggled.connect(_on_tab_changed)
    #tab2.toggled.connect(_on_tab_changed)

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

    _counter_text_update()
    
func _on_card_flipped(card: CardData) -> void:
    var index: int = _items.find_custom(
        func(item: EntityItem) -> bool: return item.card_item == card
    )

    if index != -1:
        var item: EntityItem = _items[index]
        var card_side: GameData.CardSide = GameData.cards[card]
        item.update_card_side(card_side)

    _update_selected_card_info()
    _counter_text_update()

func _on_card_given(card: CardData) -> void:
    var index: int =_items.find_custom(
        func(item: EntityItem) -> bool: return item.item_ready == false
    )

    if index != -1:
        var item: EntityItem = _items[index]
        var card_side: GameData.CardSide = GameData.cards[card]
        item.init_data(index, card.short_text, card_side)
        item.card_item = card

    _counter_text_update()

func _on_item_changed(button: BaseButton) -> void:
    var item: EntityItem = button as EntityItem
    if item == null or not item.item_ready or item == _selected_item:
        return

    _selected_item = item
    _selected_card_id.text = str(item.card_item.id)
    _card_scroll.scroll_vertical = 0

    _update_selected_card_info()

func _show_previous_thought() -> void:
    if _selected_item == null or _selected_item._card_side != GameData.CardSide.FACT:
        return

    $Book.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
    _previous_thought.show_card(_selected_item.card_item)


func _on_previous_thought_closed() -> void:
    $Book.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
    if _previous_button.is_visible_in_tree():
        _previous_button.grab_focus()


func _on_tab_changed(tab_button: BaseButton) -> void:
    var tab: TabNameItem = tab_button as TabNameItem
    if tab == null or tab == _selected_tab:
        return

    _selected_tab = tab
    if _selected_tab.tab_type == TabNameItem.TabType.STORIES:
        _show_stories_tab()
    else:
        _show_findings_tab()

func _show_stories_tab() -> void:
    pass

func _show_findings_tab() -> void:
    pass

func _counter_text_update() -> void:
    var total: int = GameData.cards.size()
    var found: int = GameData.cards.keys().filter(
        func(card: CardData) -> bool:
            return GameData.cards[card] == GameData.CardSide.FACT
    ).size()

    _counter_text.text = str(found) + " / " + str(total)

func _update_selected_card_info() -> void:
    if _selected_item == null:
        return

    var _state_title: String = "Миф" if _selected_item._card_side == GameData.CardSide.MYTH else "Факт"
    _selected_card_title.text = _selected_item.card_item.short_text + "/" + _state_title
    _selected_card_location.text = _selected_item.card_item.location

    if _selected_item._card_side == GameData.CardSide.MYTH:
        _selected_card_text.text = _selected_item.card_item.myth_text
        _selected_source_panel.visible = false
        _previous_button.visible = false
        _previous_thought.hide()
    else:
        _selected_card_text.text = _selected_item.card_item.fact_text
        _selected_source_panel.visible = true
        _previous_button.visible = true
        _source_text.text = _selected_item.card_item.source
