class_name InfantryComparison
extends Control

var regions: Array[CompareRegion] = []
var lenses: Dictionary[CompareRegion.RegionType, TextureButton] = {}

func _ready() -> void:
    _collect_regions(self)
    _collect_lenses()

func _collect_lenses() -> void:
    lenses[CompareRegion.RegionType.BODY] = %BodyLens
    lenses[CompareRegion.RegionType.HELMET] = %HelmetLens

func _collect_regions(root: Node) -> void:
    for node in root.find_children("*", "", true, false):
        var region: CompareRegion = node as CompareRegion
        if region != null:
            region.region_selected.connect(_on_region_selected)
            regions.append(region)

func _on_region_selected(selected_region: CompareRegion.RegionType) -> void:
    for region in regions:
        if region.region_name != selected_region:
            region.hide_region()
        else:
            region.show_region()

    for lense_region: CompareRegion.RegionType in lenses.keys():
        if lense_region != selected_region:
            lenses[lense_region].hide()
        else:
            lenses[lense_region].show()
