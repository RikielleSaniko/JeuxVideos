extends Node2D

const MAX_WAITING = 4
const MAX_LOST_CUSTOMERS = 3
var waiting_customers : Array[Customer] = []
var level : Dictionary = {}
var time_left : float = 0.0
var is_day_over = false
const CUSTOMER_SCENE = preload("res://scenes/client.tscn")
const FLOATING_TEXT_SCENE = preload("res://scenes/floating_text.tscn")
const END_SCENE : String = "res://scenes/end_screen.tscn"
const GAME_MUSIC : AudioStream = preload("res://assets/audio/music/u_98673jp944-addis-jazz-344790.mp3")
const WAITING_SPACING = 70.0

const CUSTOMER_TYPES = {
	"ant": {
		"sheet": preload("res://assets/sprites/clients/fourmi_planche.png"),
		"dishes": {
			"honey_donuts": preload("res://assets/sprites/beignets_miel_3.png"),
		},
	},
	"ladybug": {
		"sheet": preload("res://assets/sprites/clients/coccinelle_planche.png"),
		"dishes": {
			"hibiscus_juice": preload("res://assets/sprites/jus_bissap_2.png"),
		},
	},
	"butterfly": {
		"sheet": preload("res://assets/sprites/clients/papillon_planche.png"),
		"dishes": {
			"mango_juice": preload("res://assets/sprites/jus_mangue_1.png"),
			"pollen": preload("res://assets/sprites/couscous_legumes_3.png"),
		},
	},
}

@onready var furniture : Node2D = $Furniture
@onready var entrance_point : Marker2D = $EntrancePoint
@onready var waiting_point : Marker2D = $WaitingPoint
@onready var path_grid : PathGrid = $PathGrid
@onready var money_label : Label = $HUD/HudPanel/VBoxContainer/MoneyLabel
@onready var lost_label : Label = $HUD/HudPanel/VBoxContainer/LostLabel
@onready var time_label : Label = $HUD/HudPanel/VBoxContainer/TimeLabel
@onready var customer_timer : Timer = $CustomerTimer
@onready var level_label : Label = $HUD/HudPanel/VBoxContainer/LevelLabel
@onready var coin_sound : AudioStreamPlayer = $CoinSound
@onready var difficulty_badge : PanelContainer = $HUD/DifficultyBadge
@onready var difficulty_label : Label = $HUD/DifficultyBadge/DifficultyLabel

var money : int = 0
var lost_customers : int = 0

func _ready() -> void:
	level = GameState.get_level()
	for dish in get_tree().get_nodes_in_group("dishes"):
		dish.set_locked(!(dish.dish_name in level["dishes"]))
	time_left = level["duration"]
	customer_timer.wait_time = level["spawn_time"] * GameState.get_spawn_time_multiplier()
	update_hud()
	AudioManager.play_music(GAME_MUSIC)
	update_difficulty_badge()

func _process(delta : float) -> void:
	if is_day_over:
		return
	time_left -= delta
	update_hud()
	if time_left <= 0:
		end_day(false)

func _on_customer_timer_timeout() -> void:
	if waiting_customers.size() >= MAX_WAITING:
		return

	var customer : Customer = CUSTOMER_SCENE.instantiate()
	var customer_name : String = level["customers"].pick_random()
	var customer_type : Dictionary = CUSTOMER_TYPES[customer_name]
	
	customer.sprite_sheet = customer_type["sheet"]
	var possible_dishes : Array = []
	for dish_name in customer_type["dishes"]:
		if dish_name in level["dishes"]:
			possible_dishes.append(dish_name)
	
	var chosen_dish : String = possible_dishes.pick_random()
	customer.favorite_dish = chosen_dish
	customer.dish_texture = customer_type["dishes"][chosen_dish]
	customer.left_queue.connect(_on_customer_left_queue)
	customer.paid.connect(_on_customer_paid)
	customer.path_grid = path_grid
	customer.exit_position = entrance_point.global_position
	customer.left_angry.connect(_on_customer_left_angry)
	customer.max_patience = level["patience"] * GameState.get_patience_multiplier()

	furniture.add_child(customer)
	customer.global_position = entrance_point.global_position

	waiting_customers.append(customer)
	customer.move_to(get_waiting_position(waiting_customers.size() - 1))

func get_waiting_position(index : int) -> Vector2:
	return waiting_point.global_position + Vector2(index * WAITING_SPACING, 0)

func _on_customer_left_queue(customer : Customer) -> void:
	waiting_customers.erase(customer)
	for i in waiting_customers.size():
		waiting_customers[i].move_to(get_waiting_position(i))

func _on_customer_paid(amount : int, customer_position : Vector2) -> void:
	money += amount
	update_hud()

	if money >= level["goal"] and !is_day_over:
		GameState.last_time = level["duration"] - time_left
		end_day(true)

	var floating_text : FloatingText = FLOATING_TEXT_SCENE.instantiate()
	floating_text.text = "+" + str(amount)
	floating_text.position = customer_position + Vector2(-20, -120)
	add_child(floating_text)
	coin_sound.play()

func _on_customer_left_angry() -> void:
	lost_customers += 1
	update_hud()
	if lost_customers >= MAX_LOST_CUSTOMERS:
		end_day(false)

func update_hud() -> void:
	money_label.text = "Argent : %d / %d $" % [money, level["goal"]]

	var minutes : int = floori(time_left / 60.0)
	var seconds : int = int(time_left) % 60

	lost_label.text = "Clients perdus : %d / %d" % [lost_customers, MAX_LOST_CUSTOMERS]
	time_label.text = "Temps : %d:%02d" % [minutes, seconds]

	level_label.text = "Niveau %d" % (GameState.current_level + 1)

func end_day(won : bool) -> void:
	if is_day_over:
		return
	is_day_over = true
	customer_timer.stop()
	GameState.last_won = won
	GameState.last_money = money
	get_tree().change_scene_to_file(END_SCENE)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("end_game"):
		if money >= level["goal"]:
			GameState.last_time = level["duration"] - time_left
			end_day(true)
		else:
			end_day(false)

func update_difficulty_badge() -> void:
	difficulty_label.text = GameState.get_difficulty_name()
	var style : StyleBoxFlat = difficulty_badge.get_theme_stylebox("panel").duplicate()
	style.bg_color = GameState.get_difficulty_color()
	difficulty_badge.add_theme_stylebox_override("panel", style)
