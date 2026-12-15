class_name CityScene
extends Node

signal notebook_button_pressed()


func _notebook_button_click():
    notebook_button_pressed.emit()