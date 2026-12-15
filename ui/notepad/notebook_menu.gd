class_name NotebookMenu
extends Control

signal close_button_pressed()

func _ready() -> void:
    %CloseButton.pressed.connect(
        func() -> void:
            close_button_pressed.emit()
    )
