class_name UnitData
extends Resource

enum UnitType {
    ORDER,
    BISHOP,
    CHUD,
    ARCHERS,
    NOVGOROD
}

@export var type: UnitType
@export var title: String
@export var texture: Texture2D
@export var selected_texture: Texture2D