extends RefCounted

const ALPHABET := "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ"

var _size: int
var _paths: Dictionary[String, Array] = {}
var _previous: Dictionary[String, Array] = {}


func _init(size: int) -> void:
    _size = size


func generate(words: Array[String]) -> PackedStringArray:
    var order := words.duplicate()
    order.shuffle()
    order.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())
    for word in order:
        if not _paths.has(word):
            _paths[word] = _build_paths(word.length())
        _paths[word].shuffle()

    var grid := PackedStringArray()
    grid.resize(_size * _size)
    var placed: Dictionary[String, Array] = {}
    var result := _place_words(order, grid, placed)
    if not result.is_empty():
        _previous = placed
    return result


func _build_paths(length: int) -> Array[Array]:
    var paths: Array[Array] = []
    for line in range(_size):
        for start in range(_size - length + 1):
            var horizontal := line * _size + start
            var vertical := start * _size + line
            paths.append(range(horizontal, horizontal + length))
            paths.append(range(vertical, vertical + length * _size, _size))
    return paths


func _place_words(words: Array[String], grid: PackedStringArray,
        placed: Dictionary[String, Array]) -> PackedStringArray:
    # Среди первых трёх слов нужны оба направления. Так можно сразу
    # отбросить раскладки, где все длинные слова идут параллельно.
    if placed.size() == 3 and not _has_both_directions(placed):
        return PackedStringArray()

    if placed.size() == words.size():
        for i in range(grid.size()):
            if grid[i].is_empty():
                grid[i] = ALPHABET[randi_range(0, ALPHABET.length() - 1)]
        if _has_duplicates(grid, placed):
            return PackedStringArray()
        return grid

    var word := words[placed.size()]
    for path: Array in _paths[word]:
        if path == _previous.get(word) or not _fits(grid, word, path):
            continue

        # При неудаче пробуем другой путь, не меняя уже размещённые слова.
        var next := grid.duplicate()
        for i in range(word.length()):
            next[path[i]] = word[i]
        placed[word] = path
        var result := _place_words(words, next, placed)
        if not result.is_empty():
            return result
        placed.erase(word)
    return PackedStringArray()


func _fits(grid: PackedStringArray, word: String, path: Array) -> bool:
    for i in range(word.length()):
        var letter := grid[path[i]]
        if not letter.is_empty() and letter != word[i]:
            return false
    return true


func _has_duplicates(grid: PackedStringArray, placed: Dictionary[String, Array]) -> bool:
    for word in placed:
        var reversed := word.reverse()
        for path: Array in _paths[word]:
            if path == placed[word]:
                continue
            if _fits(grid, word, path) or _fits(grid, reversed, path):
                return true
    return false


func _has_both_directions(placed: Dictionary[String, Array]) -> bool:
    var horizontal := false
    var vertical := false
    for path: Array in placed.values():
        if path[1] - path[0] == 1:
            horizontal = true
        else:
            vertical = true
    return horizontal and vertical
