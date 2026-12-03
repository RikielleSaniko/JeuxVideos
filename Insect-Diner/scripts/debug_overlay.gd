extends CanvasLayer

const BYTES_PER_MB : float = 1024.0 * 1024.0

@onready var info_label : Label = $InfoLabel

var is_active : bool = false
var min_memory : float = INF
var max_memory : float = 0.0

func _ready() -> void:
	visible = false

func _unhandled_input(event : InputEvent) -> void:
	if event.is_action_pressed("debug"):
		toggle()

func toggle() -> void:
	is_active = !is_active
	visible = is_active
	show_collision_shapes(is_active)
	get_tree().call_group("path_grid", "queue_redraw") 

func _process(_delta : float) -> void:
	var memory : float = OS.get_static_memory_usage() / BYTES_PER_MB
	min_memory = min(min_memory, memory)
	max_memory = max(max_memory, memory)
	
	if is_active:
		var node_count : int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
		info_label.text = "FPS : %d\nMémoire : %.1f Mo\nMin : %.1f Mo\nMax : %.1f Mo\nNœuds : %d" % [
			Engine.get_frames_per_second(), memory, min_memory, max_memory, node_count]

func show_collision_shapes(shown : bool) -> void:
	get_tree().debug_collisions_hint = shown
	var scene : Node = get_tree().current_scene
	if !scene:
		return
	var shapes : Array = scene.find_children("*", "CollisionShape2D", true, false)
	shapes += scene.find_children("*", "CollisionPolygon2D", true, false)
	for shape in shapes:
		shape.queue_redraw()
