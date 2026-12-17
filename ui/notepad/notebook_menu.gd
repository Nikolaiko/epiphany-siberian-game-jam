class_name NotebookMenu
extends Control

signal close_button_pressed

@export var tab_group: ButtonGroup = ButtonGroup.new()
@export var entites_group: ButtonGroup = ButtonGroup.new()

var _selected_item: EntityItem
var _items: Array[EntityItem] = []

@onready var tab1: TabNameItem = %Stories as TabNameItem
@onready var tab2: TabNameItem = %Findings as TabNameItem

@onready var _counter_text: Label = %CounterLabel as Label

@onready var _selected_card_id: Label = %ItemId as Label
@onready var _selected_card_title: Label = %CardTitle as Label
@onready var _selected_card_location: Label = %LocationName as Label
@onready var _selected_card_text: Label = %CardText as Label
@onready var _selected_source_text: Label = %Source as Label
@onready var _selected_source_panel: PanelContainer = %SourcePanel as PanelContainer
@onready var _previous_button: TextureButton = %PreviousButton as TextureButton

@onready var _item1: EntityItem = %EntityButton1 as EntityItem
@onready var _item2: EntityItem = %EntityButton2 as EntityItem
@onready var _item3: EntityItem = %EntityButton3 as EntityItem
@onready var _item4: EntityItem = %EntityButton4 as EntityItem
@onready var _item5: EntityItem = %EntityButton5 as EntityItem


func _ready() -> void:
	%CloseButton.pressed.connect(func() -> void: close_button_pressed.emit())

	GameState.card_give.connect(_on_card_give)
	GameState.card_flipped.connect(_on_card_flipped)

	tab1.button_group = tab_group
	tab2.button_group = tab_group

	tab1.button_pressed = true

	entites_group.pressed.connect(_on_item_changed)

	_item1.button_group = entites_group
	_item2.button_group = entites_group
	_item3.button_group = entites_group
	_item4.button_group = entites_group
	_item5.button_group = entites_group

	_items.append(_item1)
	_items.append(_item2)
	_items.append(_item3)
	_items.append(_item4)
	_items.append(_item5)

	_counter_text_update()


func _on_card_give(card: CardData) -> void:
	var index: int = _items.find_custom(
		func(item: EntityItem) -> bool: return item.item_ready == false
	)

	if index != -1:
		var item: EntityItem = _items[index]
		var card_side: GameState.CardSide = GameState.cards[card]
		item.init_data(index, card.title, card_side)
		item.card_item = card

	_counter_text_update()


func _on_card_flipped(card: CardData) -> void:
	var index: int = _items.find_custom(
		func(item: EntityItem) -> bool: return item.card_item == card
	)

	if index != -1:
		var item: EntityItem = _items[index]
		var card_side: GameState.CardSide = GameState.cards[card]
		item.update_card_side(card_side)

	_update_selected_card_info()
	_counter_text_update()


func _on_item_changed(button: BaseButton) -> void:
	var item: EntityItem = button as EntityItem
	if item == null or item == _selected_item:
		return

	%CardDetails.visible = true

	_selected_item = item

	_update_selected_card_info()


func _update_selected_card_info() -> void:
	if _selected_item == null:
		return

	%CardDetails.visible = true

	var state_title: String = (
		"Миф" if _selected_item.card_side == GameState.CardSide.MYTH else "Факт"
	)
	_selected_card_id.text = str(_selected_item.card_item.id) + "/" + state_title

	_selected_card_title.text = _selected_item.card_item.title
	_selected_card_location.text = _selected_item.card_item.location

	if _selected_item.card_side == GameState.CardSide.MYTH:
		_selected_card_text.text = _selected_item.card_item.myth_text
		_selected_source_panel.visible = false
		_previous_button.visible = false
	else:
		_selected_card_text.text = _selected_item.card_item.fact_text
		_selected_source_panel.visible = true
		_selected_source_text.text = _selected_item.card_item.source
		_previous_button.visible = true


func _counter_text_update() -> void:
	var total: int = GameState.cards.size()
	var found: int = (
		GameState
		. cards
		. keys()
		. filter(
			func(card: CardData) -> bool: return GameState.cards[card] == GameState.CardSide.FACT
		)
		. size()
	)

	_counter_text.text = str(found) + " / " + str(total)
