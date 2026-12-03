extends Sprite2D
class_name Dish

@export var dish_name : String = ""
const LOCKED_COLOR : Color = Color(0.4, 0.4, 0.4, 0.7)
var is_locked : bool = false

func _ready() -> void:
	add_to_group("dishes")

func interact(player) -> void:

	if player.carried_dish == dish_name:
		player.drop_dish()
		return
		
	if player.carried_dish != "":
		return
	player.take_dish(dish_name, texture)

# prendre un plat seulement si player a les mains vides
func can_interact(player) -> bool:
	return (player.carried_dish == "" or player.carried_dish == dish_name) and !is_locked

func set_locked(locked : bool) -> void:
	is_locked = locked
	if locked:
		modulate = LOCKED_COLOR
	else:
		modulate = Color.WHITE