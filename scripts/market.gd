extends Node3D

@onready var music_player: AudioStreamPlayer = $MenuMusic

var playlist: Array[AudioStream] = []
var current_track :int = 0


func _ready() -> void:
	load_music_folder("res://assets/music/")
	playlist.shuffle()

	music_player.finished.connect(_on_music_finished)

	play_next_song()


func load_music_folder(folder_path: String) -> void:
	var dir := DirAccess.open(folder_path)

	if dir == null:
		push_error("Could not open music folder: " + folder_path)
		return

	dir.list_dir_begin()

	var file_name := dir.get_next()

	while file_name != "":
		if not dir.current_is_dir():
			if file_name.ends_with(".ogg") or file_name.ends_with(".mp3"):
				var stream := load(folder_path + file_name)

				if stream is AudioStream:
					playlist.append(stream)

		file_name = dir.get_next()

	dir.list_dir_end()


func play_next_song() -> void:
	if playlist.is_empty():
		return

	if current_track >= playlist.size():
		current_track = 0
		playlist.shuffle()

	music_player.stream = playlist[current_track]
	current_track += 1

	music_player.play()


func _on_music_finished() -> void:
	play_next_song()


func _on_return_pressed() -> void:
	$SoundEffect.stream = load("res://assets/sounds/click.wav")
	$SoundEffect.play()
	
	$CanvasLayer/Options.hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_help_pressed() -> void:
	$SoundEffect.stream = load("res://assets/sounds/click.wav")
	$SoundEffect.play()
	
	$CanvasLayer/Options.hide()
	$CanvasLayer/HelpPanel.show()


func _on_back_button_pressed() -> void:
	$SoundEffect.stream = load("res://assets/sounds/click.wav")
	$SoundEffect.play()
	
	$CanvasLayer/HelpPanel.hide()
	$CanvasLayer/Options.show()


func _on_to_main_menu_pressed() -> void:
	$SoundEffect.stream = load("res://assets/sounds/click.wav")
	$SoundEffect.play()
	
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	return
