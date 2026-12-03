extends Control
class_name  EndScreen

const GAME_SCENE : String = "res://scenes/restaurant.tscn"
const MENU_SCENE : String = "res://scenes/menu_principal.tscn"

const GOLD : Color = Color("ffd23f")
const RED : Color = Color("e04848")

@onready var title_label : Label = %TitleLabel
@onready var message_label : Label = %MessageLabel
@onready var next_level_button : TextureButton = %NextLevelButton
@onready var restart_button : TextureButton = %RestartButton
@onready var menu_button : TextureButton = %MenuButton
@onready var quit_button : TextureButton = %QuitButton
@onready var win_sound : AudioStreamPlayer = $WinSound
@onready var lose_sound : AudioStreamPlayer = $LoseSound
@onready var leaderboard_button : TextureButton = %LeaderboardButton 
@onready var leaderboard_panel : LeaderboardPanel = $LeaderboardPanel 

var new_rank : int = -1


func _ready() -> void:
	next_level_button.pressed.connect(_on_next_level_button_pressed)
	restart_button.pressed.connect(_on_restart_button_pressed)
	menu_button.pressed.connect(_on_menu_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)
	leaderboard_button.pressed.connect(_on_leaderboard_button_pressed) 
	leaderboard_panel.closed.connect(_on_leaderboard_panel_closed)

	var level_number : int = GameState.current_level + 1
	message_label.text = "Argent gagné : %d / %d $" % [GameState.last_money, GameState.get_level()["goal"]]

	if GameState.last_won:
		new_rank = Leaderboard.add_time(level_number, GameState.last_time)
		message_label.text += "\nTemps : " + Leaderboard.format_time(GameState.last_time)
		if GameState.is_last_level():
			title_label.text = "Victoire !"
		else:
			title_label.text = "Journée réussie !"
		title_label.add_theme_color_override("font_color", GOLD)
		win_sound.play()
	else:
		title_label.text = "Défaite..."
		title_label.add_theme_color_override("font_color", RED)
		lose_sound.play()

	next_level_button.visible = GameState.last_won and !GameState.is_last_level()

	if next_level_button.visible:
		next_level_button.grab_focus()
	else:
		restart_button.grab_focus()

func _on_next_level_button_pressed() -> void:
	AudioManager.play_click()
	GameState.current_level += 1
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_restart_button_pressed() -> void:
	AudioManager.play_click()
	GameState.reset_game()
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_menu_button_pressed() -> void:
	AudioManager.play_click()
	get_tree().change_scene_to_file(MENU_SCENE)

func _on_quit_button_pressed() -> void:
	AudioManager.play_click()
	await AudioManager.click_player.finished
	get_tree().quit()

func format_time(seconds : float) -> String:
	var minutes : int = int(seconds) / 60
	var rest : int = int(seconds) % 60
	return "%d:%02d" % [minutes, rest]

func _on_leaderboard_button_pressed() -> void:
	AudioManager.play_click()
	leaderboard_panel.open(GameState.current_level + 1, new_rank)

func _on_leaderboard_panel_closed() -> void:
	leaderboard_button.grab_focus()
