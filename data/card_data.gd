class_name CardData
extends Resource

@export var id: StringName
@export_multiline var short_text: String
@export_multiline var myth_text: String
@export_multiline var previous_thought_text: String
@export_multiline var fact_text: String
@export_multiline var source: String
@export_multiline var location: String

@export_group("Прозрение")
@export var epiphany_title: String
@export var epiphany_image: Texture2D
