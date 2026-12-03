extends CharacterBody2D

@export var max_speed: float = 300.0
@export var acceleration: float = 10.0
@onready var interaction_area : Area2D = $InteractionArea
@onready var carried_dish_sprite : Sprite2D = $CarriedDish
@onready var pickup_sound : AudioStreamPlayer = $PickupSound

var following_customer : Customer = null
var carried_dish : String = ""

var last_direction : Vector2 = Vector2.DOWN


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("action"):
		interact_with_closest()

#chercher l'objet le plus proche qui réagit a une interaction
func interact_with_closest() -> void:
	var candidates : Array = interaction_area.get_overlapping_bodies()
	for area in interaction_area.get_overlapping_areas():
		candidates.append(area.get_parent())

	var closest = null
	var closest_distance : float = INF

	for candidate in candidates:
		if !candidate.has_method("can_interact") or !candidate.can_interact(self):
			continue
		var distance := global_position.distance_to(candidate.global_position)
		if distance < closest_distance:
			closest = candidate
			closest_distance = distance

	if closest:
		closest.interact(self)


func _physics_process(delta : float) -> void:
	var direction : Vector2 = Input.get_vector("left", "right", "up", "down").normalized()

	if direction.length() > 0:
		velocity = velocity.lerp(direction * max_speed, acceleration * delta)
	else:
		velocity = velocity.lerp(Vector2.ZERO, acceleration * delta)

	
	update_animation(direction)

	move_and_slide()

func update_animation(direction : Vector2) -> void:
	if direction == Vector2.ZERO: 
		match last_direction:
			Vector2.RIGHT: $AnimatedSprite2D.play("idle_right")
			Vector2.LEFT: $AnimatedSprite2D.play("idle_left")
			Vector2.DOWN: $AnimatedSprite2D.play("idle_down")
			Vector2.UP: $AnimatedSprite2D.play("idle_up")
		return

	if abs(direction.x) > abs(direction.y):
		direction = Vector2.RIGHT if direction.x > 0 else Vector2.LEFT
	else:
		direction = Vector2.DOWN if direction.y > 0 else Vector2.UP

	last_direction = direction

	match direction:
		Vector2.RIGHT: $AnimatedSprite2D.play("walk_right")
		Vector2.LEFT: $AnimatedSprite2D.play("walk_left")
		Vector2.DOWN: $AnimatedSprite2D.play("walk_down")
		Vector2.UP: $AnimatedSprite2D.play("walk_up")

func take_dish(dish_name, texture) -> void :
	carried_dish = dish_name
	carried_dish_sprite.texture = texture
	carried_dish_sprite.visible = true
	pickup_sound.play()
func drop_dish() -> void:
	carried_dish = ""
	carried_dish_sprite.visible = false
