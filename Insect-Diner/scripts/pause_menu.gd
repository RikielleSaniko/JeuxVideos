extends CanvasLayer

const MENU_SCENE : String = "res://scenes/menu_principal.tscn"

@onready var resume_button : TextureButton = %ResumeButton
@onready var menu_button : TextureButton = %MenuButton
@onready var title_label : Label = $TitleLabel
@onready var buttons : VBoxContainer = %Buttons 
@onready var settings_button : TextureButton = %SettingsButton 
@onready var settings : Control = %Settings


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false
	resume_button.pressed.connect(_on_resume_button_pressed)
	menu_button.pressed.connect(_on_menu_button_pressed)
	settings_button.pressed.connect(_on_settings_button_pressed)
	settings.closed.connect(_on_settings_closed)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()

func toggle_pause() -> void:
	get_tree().paused = !get_tree().paused
	visible = get_tree().paused
	show_pause_menu(true)
	if get_tree().paused:
		resume_button.grab_focus()

func show_pause_menu(shown : bool) -> void:
	title_label.visible = shown
	buttons.visible = shown
	settings.visible = !shown

func _on_settings_button_pressed() -> void:
	AudioManager.play_click()
	show_pause_menu(false)
	settings.open()

func _on_settings_closed() -> void:
	show_pause_menu(true)
	settings_button.grab_focus()

func _on_resume_button_pressed() -> void:
	AudioManager.play_click()
	toggle_pause()

func _on_menu_button_pressed() -> void:
	AudioManager.play_click()
	get_tree().paused = false 
	get_tree().change_scene_to_file(MENU_SCENE)
