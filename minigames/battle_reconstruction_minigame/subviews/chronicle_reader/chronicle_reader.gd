class_name ChronicleReader
extends Control

@export var initial_book: ChronicleText

var _book: ChronicleText
var _spread_by_book: Dictionary[ChronicleText, int] = {}

@onready var _previous: Button = %Previous
@onready var _next: Button = %Next
@onready var _modes: Control = %ReadingModes
@onready var _original: Button = %Original


func _ready() -> void:
    _previous.pressed.connect(_turn_page.bind(-1))
    _next.pressed.connect(_turn_page.bind(1))
    _original.pressed.connect(_turn_page.bind(0))
    %Translation.pressed.connect(_turn_page.bind(0))
    %BackToMap.pressed.connect(hide)
    if visible:
        open(initial_book)


func open(book: ChronicleText) -> void:
    if not book or book.pages.is_empty():
        hide()
        return
    _book = book
    _modes.visible = book.has_original()
    %Caption.visible = not _modes.visible
    %Bookmark.texture = book.bookmark
    %Initial.text = book.initial
    _turn_page(0)
    show()


func _turn_page(step: int) -> void:
    var count := ceili(_book.pages.size() / 2.0)
    var spread := clampi(_spread_by_book.get(_book, 0) + step, 0, count - 1)
    _spread_by_book[_book] = spread
    _fill_page(%LeftPage, spread * 2)
    _fill_page(%RightPage, spread * 2 + 1)
    %Counter.text = "%d из %d" % [spread + 1, count]
    _previous.disabled = spread == 0
    _next.disabled = spread == count - 1


func _fill_page(side: Control, index: int) -> void:
    side.visible = index < _book.pages.size()
    if not side.visible:
        return

    var page := _book.pages[index]
    var heading: Label = side.get_node("Heading")
    var number: Label = side.get_node("Number")
    heading.text = page.heading
    heading.modulate = _book.accent
    side.get_node("Divider").texture = _book.divider
    var show_original := _modes.visible and _original.button_pressed
    side.get_node("Body").text = page.original if show_original else page.translation
    number.text = str(index + 1)
    number.modulate = _book.accent


func _input(event: InputEvent) -> void:
    if is_visible_in_tree() and event.is_action_pressed(&"ui_cancel"):
        get_viewport().set_input_as_handled()
        hide()
