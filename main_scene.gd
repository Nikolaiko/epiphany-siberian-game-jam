class_name MainScene
extends Node

const TITLE_SCENE: PackedScene = preload("res://ui/initial_screen/initial_screen.tscn")
const STORY_SCENE: PackedScene = preload("res://locations/history/initial_story.tscn")
const TOWN_SCENE: PackedScene = preload("res://locations/walkable_city/City.tscn")

const MUSEUM_INITIAL_DIALOG_SCENE: PackedScene = preload("res://locations/museum/initial_dialog/museum_initial_dialog.tscn")

var _notebook_available: bool = false
@onready var _notebook_control: Control = $NotebookScene/NotepadMenu


func _ready() -> void:
	SceneRouter.setup($Container)
	SceneRouter.scene_opened.connect(_on_scene_opened)

	_notebook_control.close_button_pressed.connect(_toggle_notebook)

	var title_scene: Node = TITLE_SCENE.instantiate()
	title_scene.start_game_pressed.connect(_on_start_game_pressed)
	title_scene.exit_game_pressed.connect(_on_exit_game_pressed)
	SceneRouter.fast_go_to(title_scene)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_notebook", false, true):
		if _toggle_notebook():
			get_viewport().set_input_as_handled()


func _toggle_notebook() -> bool:
	if not _notebook_control.visible and (not _notebook_available or get_tree().is_paused()):
		return false

	_notebook_control.visible = not _notebook_control.visible
	get_tree().paused = _notebook_control.visible
	return true


func _on_scene_opened(scene: Node) -> void:
	_notebook_available = scene.scene_file_path == TOWN_SCENE.resource_path

	var city_scene: CityScene = scene as CityScene
	if city_scene != null:
		city_scene.enter_area.connect(_on_enter_town_area)
		city_scene.notebook_button_pressed.connect(_toggle_notebook)


func _on_start_game_pressed() -> void:
	var history_scene: StoryScene = STORY_SCENE.instantiate()
	history_scene.story_finished.connect(_on_history_scene_closed)
	SceneRouter.go_to(history_scene)


func _on_exit_game_pressed() -> void:
	get_tree().quit()


func _on_history_scene_closed() -> void:
	var town_scene: Node = TOWN_SCENE.instantiate()
	SceneRouter.go_to(town_scene)

func _on_enter_town_area(location: GameState.Location) -> void:
	var location_scene: Node = _get_scene_by_location(location)
	if location_scene == null:
		return

	SceneRouter.go_to(location_scene)

func _get_scene_by_location(location: GameState.Location) -> Node:
	match location:
		GameState.Location.MUSEUM:
			var dialog := MUSEUM_INITIAL_DIALOG_SCENE.instantiate() as DialogScene
			#dialog.dialog_finished.connect(_on_museum_initial_dialog_finished)
			return dialog
		_:
			return null

func _on_start_letters_game_button_pressed() -> void:
	pass
