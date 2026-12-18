class_name CellsBoard
extends Control

const CELL_SIZE := 32
const GRID_SIZE := 6

@onready var cells: GridContainer = $Cells
@onready var selection: Panel = $SelectionPanel
@onready var letters: GridContainer = $Letters

@export var normal_texture: Texture2D
@export var hover_texture: Texture2D

var hovered_cell: TextureRect

var _is_dragging: bool = false
var _start_cell: Vector2i = Vector2i.ZERO
var _end_cell: Vector2i = Vector2i.ZERO

func _ready() -> void:
    selection.hide()

    mouse_exited.connect(_on_mouse_exited)
    #update_letter_colors()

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
    #update_letter_colors()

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
    #update_letter_colors()

func _finish_drag() -> void:
    _cancel_drag()


func _cancel_drag() -> void:
    _is_dragging = false
    selection.hide()
    #update_letter_colors()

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