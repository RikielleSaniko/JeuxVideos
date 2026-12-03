extends Node

const SAVE_PATH : String = "user://leaderboard.json"
const MAX_ENTRIES : int = 5

var entries : Dictionary = {}

func _ready() -> void:
	load_scores()

func load_scores() -> void:
	if !FileAccess.file_exists(SAVE_PATH):
		return
	var file : FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	var data = JSON.parse_string(file.get_as_text())
	if data is Dictionary:
		entries = data

func save_scores() -> void:
	var file : FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(entries))

func get_entries(level : int) -> Array:
	return entries.get(str(level), [])

func add_time(level : int, time : float) -> int:
	var key : String = str(level)
	if !entries.has(key):
		entries[key] = []
	var new_entry : Dictionary = {"time": time, "date": Time.get_date_string_from_system()}
	var list : Array = entries[key]
	list.append(new_entry)
	list.sort_custom(func(a, b): return a["time"] < b["time"])
	list = list.slice(0, MAX_ENTRIES)
	entries[key] = list
	save_scores()
	return list.find(new_entry)

func format_time(seconds : float) -> String:
	var minutes : int = floori(seconds / 60.0)
	var rest : int = int(seconds) % 60
	return "%d:%02d" % [minutes, rest]