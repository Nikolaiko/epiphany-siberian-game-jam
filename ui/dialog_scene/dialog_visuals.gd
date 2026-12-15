class_name DialogVisuals
extends Resource

## Ключ — значение тега [#bg=...]. Без тега сохраняется предыдущий фон.
@export var backgrounds: Dictionary[String, Texture2D] = {}
## Ключ — имя персонажа или «Имя:эмоция» для тега [#portrait=эмоция].
@export var portraits: Dictionary[String, Texture2D] = {}


func get_portrait(character: String, emotion: String) -> Texture2D:
	var key: String = "%s:%s" % [character, emotion]
	if not emotion.is_empty() and key in portraits:
		return portraits[key]
	return portraits.get(character)
