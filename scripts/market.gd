extends Node3D

@onready var music_player: AudioStreamPlayer = $MenuMusic

var playlist: Array[AudioStream] = []
var current_track :int = 0


@onready var player = $Player
@onready var countdown_label: Label = $CanvasLayer/CountdownLabel
@onready var time_label: Label = $CanvasLayer/TimeLabel

#@onready var items_container: Label = $CanvasLayer/ShoppingListPanel/VBoxContainer/ItemsContainer
@onready var items_container: VBoxContainer = $CanvasLayer/ShoppingListPanel/VBoxContainer/ItemsContainer


var run_time :float = 0.0
var timer_running :bool = false


func _ready() -> void:	
	update_shopping_list_ui()
	
	player.movement_locked = true
	time_label.text = "00:00"

	start_countdown()
	
	load_music_folder("res://assets/music/")
	playlist.shuffle()

	music_player.finished.connect(_on_music_finished)

	play_next_song()


func _process(delta: float) -> void:
	if timer_running:
		run_time += delta
		update_time_label()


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


func start_countdown() -> void:
	countdown_label.show()

	for number in [3, 2, 1]:
		countdown_label.text = str(number)
		await get_tree().create_timer(1.0).timeout

	countdown_label.text = "GO!"

	player.movement_locked = false

	await get_tree().create_timer(0.5).timeout
	
	timer_running = true

	countdown_label.hide()


func update_time_label() -> void:
	var minutes := int(run_time) / 60
	var seconds := int(run_time) % 60

	time_label.text = "%02d:%02d" % [minutes, seconds]


func update_shopping_list_ui() -> void:
	for child in items_container.get_children():
		child.queue_free()

	for item in GameState.shopping_list.keys():
		var item_name: String = item["name"]
		var needed: int = GameState.shopping_list[item]
		var collected: int = GameState.collected_items.get(item_name, 0)

		var label := Label.new()
		label.text = "%s %d/%d" % [
			item_name,
			collected,
			needed
		]

		if item_name in ["Sky High", "White Bull", "Angel Wings", "Happy Faces"]:
			label.text += "\n-(energy drink)"
		
		
		label.text += "\n"
		items_container.add_child(label)


func collect_item(item_name: String, price: float) -> bool:
	if GameState.money < price:
		print("Not enough money")
		return false

	GameState.money -= price

	if not GameState.cart.has(item_name):
		GameState.cart[item_name] = 0

	GameState.cart[item_name] += 1

	if GameState.collected_items.has(item_name):
		var needed := get_required_amount(item_name)

		GameState.collected_items[item_name] = min(
			GameState.collected_items[item_name] + 1,
			needed
		)

	update_shopping_list_ui()

	# update your money HUD too
	if $Player.has_method("update_money_label"):
		$Player.update_money_label()

	return true


func get_required_amount(item_name: String) -> int:
	for item in GameState.shopping_list.keys():
		if item["name"] == item_name:
			return GameState.shopping_list[item]

	return 0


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
