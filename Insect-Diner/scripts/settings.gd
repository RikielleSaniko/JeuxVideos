extends Control
class_name Settings

signal closed

const MENU_SCENE : String = "res://scenes/menu_principal.tscn"

@onready var music_slider : HSlider = %MusicSlider
@onready var sfx_slider : HSlider = %SfxSlider
@onready var difficulty_option : OptionButton = %DifficultyOption
@onready var back_button : TextureButton = %BackButton
@onready var background : TextureRect = $Background
@onready var shade : ColorRect = $Shade
@onready var mute_check : CheckButton = %MuteCheck 
@onready var center_container : CenterContainer = %CenterContainer
@onready var instructions_button : TextureButton = %InstructionsButton 
@onready var instructions_panel : InstructionsPanel = %InstructionsPanel

func is_in_game() -> bool:
	return get_tree().current_scene != self

func _ready() -> void:
	music_slider.value = get_bus_volume("Music")
	sfx_slider.value = get_bus_volume("SFX")
	difficulty_option.selected = GameState.difficulty
	mute_check.set_pressed_no_signal(AudioServer.is_bus_mute(0))
	
	music_slider.value_changed.connect(_on_music_slider_value_changed)
	sfx_slider.value_changed.connect(_on_sfx_slider_value_changed)
	difficulty_option.item_selected.connect(_on_difficulty_option_item_selected)
	back_button.pressed.connect(_on_back_button_pressed)
	mute_check.toggled.connect(_on_mute_check_toggled)
	instructions_button.pressed.connect(_on_instructions_button_pressed) 
	instructions_panel.closed.connect(_on_instructions_panel_closed)
	music_slider.grab_focus()
	
	
	if is_in_game():
		visible = false
		background.visible = false
		shade.visible = false
		difficulty_option.disabled = true

	else:
		music_slider.grab_focus()


func open() -> void:
	visible = true
	mute_check.set_pressed_no_signal(AudioServer.is_bus_mute(0))
	center_container.visible = true 
	instructions_panel.visible = false
	music_slider.grab_focus()

func _on_back_button_pressed() -> void:
	AudioManager.play_click()
	if is_in_game():
		visible = false
		closed.emit()
	else:
		get_tree().change_scene_to_file(MENU_SCENE)

func get_bus_volume(bus_name : String) -> float:
	var bus_index : int = AudioServer.get_bus_index(bus_name)
	return db_to_linear(AudioServer.get_bus_volume_db(bus_index))

func set_bus_volume(bus_name : String, value : float) -> void:
	var bus_index : int = AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))

func _on_music_slider_value_changed(value : float) -> void:
	set_bus_volume("Music", value)

func _on_sfx_slider_value_changed(value : float) -> void:
	set_bus_volume("SFX", value)

func _on_difficulty_option_item_selected(index : int) -> void:
	GameState.difficulty = index

func _on_mute_check_toggled(toggled_on : bool) -> void:
	AudioManager.set_muted(toggled_on)

func _on_instructions_button_pressed() -> void:
	AudioManager.play_click()
	center_container.visible = false
	instructions_panel.open()

func _on_instructions_panel_closed() -> void:
	center_container.visible = true
	instructions_button.grab_focus()