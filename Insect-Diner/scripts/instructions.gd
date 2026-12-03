extends Control
class_name InstructionsPanel

signal closed

@onready var back_button : TextureButton = %BackButton

func _ready() -> void:
	visible = false
	back_button.pressed.connect(_on_back_button_pressed)

func open() -> void:
	visible = true
	back_button.grab_focus()

func _on_back_button_pressed() -> void:
	AudioManager.play_click()
	visible = false
	closed.emit()