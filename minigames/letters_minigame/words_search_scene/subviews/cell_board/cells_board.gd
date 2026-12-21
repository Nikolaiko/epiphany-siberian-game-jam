class_name CellsBoard
extends Control

signal word_found(word: String)

const WordGrid := preload("word_grid.gd")
const CELL_SIZE := 32
const GRID_SIZE := 6

const NORMAL_COLOR := Color("#2e222f")
const FOUND_COLOR := Color("#fdcbb0")

@export var _selected_style: StyleBoxTexture
@export var _found_style: StyleBoxTexture

@onready var cells: GridContainer = $Cells
@onready var selection: Panel = $SelectionPanel
@onready var letters: GridContainer = $Letters
@onready var found_bands: Control = $FoundPannels

@export var normal_texture: Texture2D
@export var hover_texture: Texture2D

var words: Array[String] = [
    "СВИНЬЯ",
    "УЗМЕНЬ",
    "СЕЧА",
    "ЧУДЬ",
    "ЛЁД",
    "ПОЛК"
]
var found_words: Array[String] = []

var hovered_cell: TextureRect

var _is_dragging: bool = false
var _start_cell: Vector2i = Vector2i.ZERO
var _end_cell: Vector2i = Vector2i.ZERO

var _found_cells: Array[Vector2i] = []
var _grid := WordGrid.new(GRID_SIZE)

func _ready() -> void:
    selection.hide()
    selection.add_theme_stylebox_override("panel", _selected_style)

    mouse_exited.connect(_on_mouse_exited)
    visibility_changed.connect(_on_visibility_changed)
    _on_visibility_changed()

func _on_visibility_changed() -> void:
    if not is_visible_in_tree():
        return

    var layout := _grid.generate(words)
    if layout.is_empty():
        push_error("Не удалось разместить слова на поле")
        return

    found_words.clear()
    _found_cells.clear()
    for band in found_bands.get_children():
        band.free()
    _set_hovered_cell(null)
    _cancel_drag()

    for i in range(layout.size()):
        var letter := letters.get_child(i) as Label
        letter.text = layout[i]

func _gui_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion:
        var cell := _get_cell(event.position)
        if _is_dragging:
            if _is_valid_cell(cell):
                _update_drag(cell)
        elif _is_valid_cell(cell):
            _set_hovered_cell(_get_cell_texture(cell))
        else:
            _set_hovered_cell(null)
    elif event is InputEventMouseButton:
        if event.button_index != MOUSE_BUTTON_LEFT:
            return

        var cell := _get_cell(event.position)
        if event.pressed:
            if _is_valid_cell(cell):
                _start_drag(cell)
        elif _is_dragging:
            if _is_valid_cell(cell):
                _update_drag(cell)
                _finish_drag()
                _set_hovered_cell(_get_cell_texture(cell))
            else:
                _cancel_drag()


func _start_drag(cell: Vector2i) -> void:
    _is_dragging = true

    _start_cell = cell
    _end_cell = cell

    _set_hovered_cell(null)

    selection.show()
    _update_selection()
    _update_letter_colors()

func _update_drag(cell: Vector2i) -> void:
    var difference := cell - _start_cell

    if abs(difference.x) >= abs(difference.y):
        cell.y = _start_cell.y
    else:
        cell.x = _start_cell.x

    if _end_cell == cell:
        return

    _end_cell = cell

    _update_selection()
    _update_letter_colors()

func _finish_drag() -> void:
    var word := _get_selected_word()

    if not words.has(word):
        word = word.reverse()

    if words.has(word) and not found_words.has(word):
        found_words.append(word)

        create_found_band()

        for cell in _get_selected_cells():
            if not _found_cells.has(cell):
                _found_cells.append(cell)

        _cancel_drag()
        word_found.emit(word)
        return

    _cancel_drag()

func _cancel_drag() -> void:
    _is_dragging = false
    selection.hide()
    _update_letter_colors()

func _set_hovered_cell(cell: TextureRect) -> void:
    if hovered_cell == cell:
        return

    if hovered_cell:
        hovered_cell.texture = normal_texture

    hovered_cell = cell

    if hovered_cell:
        hovered_cell.texture = hover_texture

func _update_selection() -> void:
    var first := _start_cell.min(_end_cell)
    var count := (_end_cell - _start_cell).abs() + Vector2i.ONE

    selection.position = Vector2(first * CELL_SIZE) + Vector2(3, 3)
    selection.size = Vector2(count * CELL_SIZE) - Vector2(5, 5)

func _get_selected_cells() -> Array[Vector2i]:
    var result: Array[Vector2i] = []

    var direction := (_end_cell - _start_cell).sign()
    var current := _start_cell

    result.append(current)

    while current != _end_cell:
        current += direction
        result.append(current)

    return result

func _update_letter_colors() -> void:
    var selected_cells: Array[Vector2i] = []

    if _is_dragging:
        selected_cells = _get_selected_cells()

    for row in range(GRID_SIZE):
        for column in range(GRID_SIZE):
            var cell := Vector2i(column, row)
            var letter := _get_letter(cell)

            var color := NORMAL_COLOR

            if _found_cells.has(cell) and not selected_cells.has(cell):
                color = FOUND_COLOR

            letter.add_theme_color_override("font_color", color)

func create_found_band() -> void:
    var band := Panel.new()

    found_bands.add_child(band)

    band.mouse_filter = Control.MOUSE_FILTER_IGNORE
    band.add_theme_stylebox_override("panel", _found_style)

    band.position = selection.position
    band.size = selection.size

func _get_selected_word() -> String:
    var word := ""

    for cell in _get_selected_cells():
        word += _get_letter(cell).text

    return word

func _on_mouse_exited() -> void:
    _set_hovered_cell(null)

func _get_cell(mouse_position: Vector2) -> Vector2i:
    return Vector2i((mouse_position / 32.0).floor())

func _is_valid_cell(cell: Vector2i) -> bool:
    return (
        cell.x >= 0 and cell.x < GRID_SIZE
        and cell.y >= 0 and cell.y < GRID_SIZE
    )

func _get_cell_texture(cell: Vector2i) -> TextureRect:
    return cells.get_child(_get_cell_index(cell)) as TextureRect

func _get_letter(cell: Vector2i) -> Label:
    return letters.get_child(_get_cell_index(cell)) as Label

func _get_cell_index(cell: Vector2i) -> int:
    return cell.y * GRID_SIZE + cell.x
