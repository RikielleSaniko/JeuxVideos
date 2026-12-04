extends Node

const LEVELS = [
	{
		"duration": 120,
		"goal": 50,
		"spawn_time": 12,
		"patience": 30,
		"customers": ["ant"],
		"dishes": ["honey_donuts"]
	},

	{
		"duration": 150,
		"goal": 100,
		"spawn_time": 9,
		"patience": 25,
		"customers": ["ant", "ladybug"],
		"dishes": ["hibiscus_juice", "honey_donuts"]
	},

	{
		"duration": 180,
		"goal": 200,
		"spawn_time": 7,
		"patience": 20,
		"customers": ["ant", "ladybug", "butterfly"],
		"dishes": ["mango_juice", "hibiscus_juice", "honey_donuts", "pollen"]
	}
		
]

var current_level : int = 0
var last_won : bool = 0
var last_money : int = 0
var difficulty : int = 1 
var last_time : float = 0.0

const PATIENCE_MULTIPLIERS : Array[float] = [1.3, 1.0, 0.7]
const SPAWN_TIME_MULTIPLIERS : Array[float] = [1.2, 1.0, 0.8]
const DIFFICULTY_NAMES : Array[String] = ["FACILE", "NORMAL", "DIFFICILE"]
const DIFFICULTY_COLORS : Array[Color] = [Color("2f8f4e"), Color("d9822b"), Color("c0392b")]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func get_level() -> Dictionary :
	return LEVELS[current_level]

func is_last_level() -> bool:
	return current_level == LEVELS.size() - 1

func get_patience_multiplier() -> float:
	return PATIENCE_MULTIPLIERS[difficulty]

func get_spawn_time_multiplier() -> float:
	return SPAWN_TIME_MULTIPLIERS[difficulty]

func reset_game():
	current_level = 0
	last_time = 0.0
	last_won = false
	last_money = 0

func is_on_arcade() -> bool:
	return OS.get_executable_path().to_lower().contains("/home/prof/")

func manage_end_game() -> void:
	if is_on_arcade() :
		if Input.is_action_pressed("hotkey") and Input.is_action_pressed("quit"):
			get_tree().quit()
	else :
		if Input.is_action_just_pressed("quit"):
			get_tree().quit()

func _process(_delta: float) -> void:
	manage_end_game()
	
func get_difficulty_name() -> String:
	return DIFFICULTY_NAMES[difficulty]

func get_difficulty_color() -> Color:
	return DIFFICULTY_COLORS[difficulty]
