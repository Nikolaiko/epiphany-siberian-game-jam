class_name WalkableCityScene
extends Node

signal notebook_button_pressed()


func _notebook_button_click() -> void:
    notebook_button_pressed.emit()