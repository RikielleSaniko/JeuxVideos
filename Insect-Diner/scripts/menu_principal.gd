extends Control
class_name MainMenu

const MENU_MUSIC : AudioStream = preload("res://assets/audio/music/tunetank-mysterious-african-music-349048.mp3")
const SETTINGS_SCENE : String = "res://scenes/settings.tscn"


@onready var start_button : TextureButton = %StartButton
@onready var options_button : TextureButton = %OptionsButton
@onready var quit_button : TextureButton = %QuitButton

func _ready() -> void:
	AudioManager.play_music(MENU_MUSIC)
	start_button.pressed.connect(_on_start_pressed)
	options_button.pressed.connect(_on_options_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	start_button.grab_focus()

func _on_start_pressed() -> void:
	AudioManager.play_click()
	GameState.reset_game()
	get_tree().change_scene_to_file("res://scenes/restaurant.tscn")

func _on_options_pressed() -> void:
	AudioManager.play_click()
	get_tree().change_scene_to_file(SETTINGS_SCENE)

func _on_quit_pressed() -> void:
	AudioManager.play_click()
	await AudioManager.click_player.finished
	get_tree().quit()

