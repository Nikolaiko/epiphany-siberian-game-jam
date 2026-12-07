class_name TabNameItem
extends TextureButton

enum TabType {
    STORIES,
    FINDINGS
}

@export var tab_type: TabType = TabType.STORIES

func _ready() -> void:
    %TitleLabel.text = "Заметки" if tab_type == TabType.STORIES else "Находки"
