extends CanvasLayer

signal reinicia


func _on_button_pressed() -> void:
	reinicia.emit()
