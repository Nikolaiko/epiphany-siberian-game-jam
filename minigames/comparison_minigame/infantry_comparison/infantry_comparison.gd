class_name InfantryComparison
extends Control

const COMPLETION_DELAY: float = 0.6
const PROGRESS_EMPTY: Texture2D = preload(
    "res://assets/art/ui/infantry_comparison/ui_comparison_progress_empty.png"
)
const PROGRESS_FILLED: Texture2D = preload(
    "res://assets/art/ui/infantry_comparison/ui_comparison_progress_filled.png"
)

signal comparison_finished()

var _regions: Array[CompareRegion] = []
var _lenses: Dictionary[CompareRegion.RegionType, TextureButton] = {}
var _inspected_regions: Dictionary[CompareRegion.RegionType, bool] = {}

@onready var _details_scene: InfantryDetailsScene = %InfantryDetailsScene as InfantryDetailsScene
@onready var _progress_count: Label = %ProgressCount
@onready var _progress: HBoxContainer = %Progress

func _ready() -> void:
    _collect_regions(self)
    _collect_lenses()
    _update_progress()

    _details_scene.dialog_finished.connect(_on_details_dialog_finished)

func _update_progress() -> void:
    var inspected: int = _inspected_regions.size()
    var total: int = _progress.get_child_count()
    _progress_count.text = "ОСМОТРЕНО %d/%d" % [inspected, total]
    for index in total:
        var segment: TextureRect = _progress.get_child(index) as TextureRect
        segment.texture = PROGRESS_FILLED if index < inspected else PROGRESS_EMPTY

func _collect_lenses() -> void:
    _lenses[CompareRegion.RegionType.BODY] = %BodyLens
    _lenses[CompareRegion.RegionType.HELMET] = %HelmetLens
    _lenses[CompareRegion.RegionType.SHIELD] = %ShieldLens
    _lenses[CompareRegion.RegionType.SPEAR] = %SpearLens
    _lenses[CompareRegion.RegionType.SURCOAT] = %SurcoatLens

    for region_type: CompareRegion.RegionType in _lenses:
        _lenses[region_type].pressed.connect(_on_lens_pressed.bind(region_type))

func _collect_regions(root: Node) -> void:
    for node in root.find_children("*", "", true, false):
        var region: CompareRegion = node as CompareRegion
        if region != null:
            region.region_selected.connect(_on_region_selected)
            _regions.append(region)

func _on_region_selected(selected_region: CompareRegion.RegionType) -> void:
    for region in _regions:
        if region.region_name != selected_region:
            region.hide_region()
        else:
            region.show_region()

    for region_type: CompareRegion.RegionType in _lenses:
        _lenses[region_type].visible = region_type == selected_region

func _on_lens_pressed(region: CompareRegion.RegionType) -> void:
    var cue_name: String = str(CompareRegion.RegionType.keys()[region]).to_lower()
    _details_scene.show()
    _details_scene.start_dialogue(cue_name)

func _on_details_dialog_finished(cue: String) -> void:
    _details_scene.hide()

    var region_type: CompareRegion.RegionType = CompareRegion.RegionType.get(cue.to_upper())
    if region_type in _inspected_regions:
        return

    _inspected_regions[region_type] = true
    _update_progress()

    var lens: TextureButton = _lenses[region_type]
    lens.hide()
    lens.disabled = true
    _lenses.erase(region_type)

    for region in _regions:
        if region.region_name == region_type:
            region.disabled = true

    if _lenses.is_empty():
        await get_tree().create_timer(COMPLETION_DELAY, false).timeout
        comparison_finished.emit()
