extends Node2D

@onready var music_player : AudioStreamPlayer = $MusicPlayer
@onready var click_player : AudioStreamPlayer = $ClickPlayer

func play_music(stream : AudioStream) -> void:
	if music_player.stream == stream and music_player.playing:
		return
	music_player.stream = stream
	music_player.play()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("mute"):
		toggle_mute()

func toggle_mute() -> void:
	set_muted(!AudioServer.is_bus_mute(0))

func play_click() -> void:
	click_player.play()

func set_muted(muted : bool) -> void:
	AudioServer.set_bus_mute(0, muted)
