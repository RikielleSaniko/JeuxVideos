extends Control
class_name LeaderboardPanel

signal closed

const MAX_ROWS : int = 5
const GOLD : Color = Color("ffd23f")
const CREAM : Color = Color("fff3d6")

@onready var tabs : TabContainer = $Panel/Content/Tabs
@onready var back_button : TextureButton = $Panel/Content/BackButton

func _ready() -> void:
	back_button.pressed.connect(_on_back_button_pressed)


func open(level_number : int, highlight_rank : int = -1) -> void:
	for level in range(1, GameState.LEVELS.size() + 1):
		var grid : GridContainer = tabs.get_child(level - 1)
		if level == level_number:
			build_table(grid, level, highlight_rank)
		else:
			build_table(grid, level, -1)
	tabs.current_tab = level_number - 1
	visible = true
	back_button.grab_focus()

func build_table(grid : GridContainer, level_number : int, highlight_rank : int) -> void:
	
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	
	add_cell(grid, "Rang", GOLD)
	add_cell(grid, "Temps", GOLD)
	add_cell(grid, "Date", GOLD)
	
	var list : Array = Leaderboard.get_entries(level_number)
	for i in MAX_ROWS:
		var color : Color = GOLD if i == highlight_rank else CREAM
		add_cell(grid, str(i + 1), color)
		if i < list.size():
			add_cell(grid, format_time(list[i]["time"]), color)
			add_cell(grid, list[i]["date"], color)
		else:
			add_cell(grid, "—", color)
			add_cell(grid, "—", color)

func add_cell(grid : GridContainer, text : String, color : Color) -> void:
	var cell : Label = Label.new()
	cell.text = text
	cell.add_theme_color_override("font_color", color)
	cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(cell)

func format_time(seconds : float) -> String:
	var minutes : int = int(seconds) / 60
	var rest : int = int(seconds) % 60
	return "%d:%02d" % [minutes, rest]

func _on_back_button_pressed() -> void:
	AudioManager.play_click()
	visible = false
	closed.emit()

func _unhandled_input(event : InputEvent) -> void:
	if !visible:
		return
	var count : int = tabs.get_tab_count()
	if event.is_action_pressed("ui_left"):
		tabs.current_tab = (tabs.current_tab - 1 + count) % count
	elif event.is_action_pressed("ui_right"):
		tabs.current_tab = (tabs.current_tab + 1) % count
