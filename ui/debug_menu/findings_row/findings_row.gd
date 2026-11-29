class_name FindingsRow
extends HBoxContainer

signal revert_requested(finding: FindingsData)

var _finding: FindingsData


func display(finding: FindingsData) -> void:
	_finding = finding
	$Name.text = String(finding.text)


func set_button_title(title: String) -> void:
	$RevertButton.text = title


func _on_reset_requested() -> void:
	revert_requested.emit(_finding)
