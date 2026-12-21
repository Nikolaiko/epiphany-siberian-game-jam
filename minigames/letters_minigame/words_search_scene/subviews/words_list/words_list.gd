class_name WordsList
extends VBoxContainer

func get_word_row(text: String) -> WordRow:
    for row: WordRow in get_children():
        if row.text == text:
            return row

    return null

func mark_word_found(text: String, type: WordRow.StrikeType) -> void:
    var row := get_word_row(text)

    if row:
        row.show_strike(type)
