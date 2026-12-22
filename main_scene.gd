class_name MainScene
extends Node

const TITLE_SCENE: PackedScene = preload("res://ui/title_scene/title_scene.tscn")
const STORY_SCENE: PackedScene = preload("res://locations/history/initial_story.tscn")
const CITY_SCENE: PackedScene = preload("res://locations/walkable_city/City.tscn")

const MUSEUM_INITIAL_DIALOG_SCENE: PackedScene = preload("res://locations/museum/initial_dialog/museum_initial_dialog.tscn")
const INFANTRY_COMPARISON_SCENE: PackedScene = preload(
	"res://minigames/comparison_minigame/infantry_comparison/infantry_comparison.tscn"
)
const MUSEUM_COMPLETION_DIALOG_SCENE: PackedScene = preload("res://locations/museum/completing_dialog/museum_completing_dialog.tscn")

const ARCHIVE_INITIAL_DIALOG_SCENE: PackedScene = preload(
	"res://locations/archive/initial_dialog/archive_initial_dialog.tscn"
)
const WORDS_SEARCH_SCENE: PackedScene = preload(
	"res://minigames/letters_minigame/words_search_scene/word_search_scene.tscn"
)
const ARCHIVE_COMPLETION_DIALOG_SCENE: PackedScene = preload(
	"res://locations/archive/completing_dialog/archive_completing_dialog.tscn"
)


var history_scene: StoryScene
var _notebook_available: bool = false
@onready var _notebook: Control = $NotebookLayer/NotebookMenu
@onready var _epiphany: Control = $NotebookLayer/Epiphany

func _ready() -> void:
	SceneRouter.setup($SceneContainer)
	SceneRouter.scene_opened.connect(_on_scene_opened)

	var title_scene: TitleScene = TITLE_SCENE.instantiate() as TitleScene
	title_scene.start_game_pressed.connect(_on_start_game_pressed)
	title_scene.exit_game_pressed.connect(_on_exit_game_pressed)
	SceneRouter.fast_go_to(title_scene)

	_notebook.close_button_pressed.connect(_toggle_notebook)


func _on_start_game_pressed() -> void:
	GameData.reset_data()

	history_scene = STORY_SCENE.instantiate()
	history_scene.story_finished.connect(_on_history_scene_closed)
	SceneRouter.go_to(history_scene)

func _on_exit_game_pressed() -> void:
	get_tree().quit()

func _on_scene_opened(scene: Node) -> void:
	_notebook_available = scene.scene_file_path == CITY_SCENE.resource_path

	if _notebook_available:
		var city_scene: WalkableCityScene = scene as WalkableCityScene
		city_scene.notebook_button_pressed.connect(_toggle_notebook)
		city_scene.enter_location.connect(_on_enter_location)

func _on_history_scene_closed() -> void:
	var city_scene: Node = CITY_SCENE.instantiate()
	SceneRouter.go_to(city_scene)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_notebook", false, true):
		if _toggle_notebook():
			get_viewport().set_input_as_handled()

func _toggle_notebook() -> bool:
	if not _notebook.visible and (not _notebook_available or get_tree().paused):
		return false

	_notebook.visible = not _notebook.visible
	get_tree().paused = _notebook.visible
	return true

func _on_enter_location(location: GameData.Location) -> void:
	var location_scene: Node = _get_scene_by_location(location)
	if location_scene == null:
		return

	SceneRouter.go_to(location_scene)

func _get_scene_by_location(location: GameData.Location) -> Node:
	match location:
		GameData.Location.MUSEUM:
			var dialog := MUSEUM_INITIAL_DIALOG_SCENE.instantiate() as DialogScene
			dialog.dialog_finished.connect(_on_museum_initial_dialog_finished)
			return dialog
		GameData.Location.ARCHIVE:
			var dialog := ARCHIVE_INITIAL_DIALOG_SCENE.instantiate() as DialogScene
			dialog.dialog_finished.connect(_on_archive_initial_dialog_finished)
			return dialog
		_:
			return null

func _on_archive_initial_dialog_finished() -> void:
	var words_minigame: WordSearchScene = WORDS_SEARCH_SCENE.instantiate() as WordSearchScene
	words_minigame.game_completed.connect(_on_letters_minigame_completed)
	SceneRouter.go_to(words_minigame)

func _on_letters_minigame_completed() -> void:
	var dialog := ARCHIVE_COMPLETION_DIALOG_SCENE.instantiate() as DialogScene
	dialog.dialog_finished.connect(_complete_location.bind(GameData.Location.ARCHIVE, &"k3"))
	SceneRouter.go_to(dialog)

func _on_museum_initial_dialog_finished() -> void:
	var comparison_scene: InfantryComparison = INFANTRY_COMPARISON_SCENE.instantiate() as InfantryComparison
	comparison_scene.comparison_finished.connect(_on_museum_comparison_scene_closed)
	SceneRouter.go_to(comparison_scene)

func _on_museum_comparison_scene_closed() -> void:
	var museum_scene: DialogScene = MUSEUM_COMPLETION_DIALOG_SCENE.instantiate() as DialogScene
	museum_scene.dialog_finished.connect(_complete_location.bind(GameData.Location.MUSEUM, &"k2"))
	SceneRouter.go_to(museum_scene)

func _complete_location(location: GameData.Location, card_id: StringName) -> void:
	GameData.visit_location(location)

	var city_scene: WalkableCityScene = CITY_SCENE.instantiate() as WalkableCityScene
	city_scene.set_return_from(location)
	await SceneRouter.go_to(city_scene)

	var card: CardData = GameData.get_card_by_id(card_id)
	if card == null or GameData.cards[card] == GameData.CardSide.FACT:
		return

	GameData.flip_card(card)
	get_tree().paused = true
	_epiphany.show_card(card)
	await _epiphany.hidden
	get_tree().paused = false
