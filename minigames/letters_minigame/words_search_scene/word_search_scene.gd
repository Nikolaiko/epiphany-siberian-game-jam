class_name WordSearchScene
extends Control

signal game_completed()

@export var dialog_resource: DialogueResource
@export var dialog_visuals: DialogVisuals

@onready var words_list: WordsList = %WordsList
@onready var board: CellsBoard = %Board
@onready var dialog: DialogBox = %DialogBox

func _ready() -> void:
    board.word_found.connect(_on_word_found)


func _on_word_found(word: String) -> void:
    words_list.mark_word_found(word, WordRow.StrikeType.FOUND)

    if board.found_words.size() == board.words.size():
        dialog.show()
        dialog.dialog_finished.connect(game_completed.emit)
        dialog.start_dialogue(
            dialog_resource,
            dialog_visuals
        )

        words_list.mark_word_found("УТОНУЛИ", WordRow.StrikeType.MISSING)
