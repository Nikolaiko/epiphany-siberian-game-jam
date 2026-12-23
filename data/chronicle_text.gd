class_name ChronicleText
extends Resource

@export var initial: String
@export var accent: Color
@export var bookmark: Texture2D
@export var divider: Texture2D
@export var pages: Array[ChroniclePage]


func has_original() -> bool:
    for page in pages:
        if page.original.is_empty():
            return false
    return not pages.is_empty()
