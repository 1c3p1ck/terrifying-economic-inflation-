extends Node3D

@onready var music_player: AudioStreamPlayer = $MenuMusic

var playlist: Array[AudioStream] = [
	preload("res://assets/music/Marron Fields Production - After_Eleven_Asphalt.ogg"),
	preload("res://assets/music/Marron Fields Production - Umbrella_Walts.ogg"),
	preload("res://assets/music/table_1 - ハレ.ogg"),
	preload("res://assets/music/Sound Of Incense - BGM_-_159_-_Air_Conditioner.ogg"),
	preload("res://assets/music/Tinymemory - Hotel_Pxx.ogg")]

var current_track :int = 0

var time_paused :bool = false

var game_won :bool = false

@onready var player = $Player
@onready var wordle_panel = $CanvasLayer/WordleWindow
@onready var system_message: Label = $CanvasLayer/SystemMessage

@onready var countdown_label: Label = $CanvasLayer/CountdownLabel
@onready var time_label: Label = $CanvasLayer/TimeLabel

#@onready var items_container: Label = $CanvasLayer/ShoppingListPanel/VBoxContainer/ItemsContainer
@onready var items_container: VBoxContainer = $CanvasLayer/ShoppingListPanel/VBoxContainer/ItemsContainer

@export_category("Shelf Spawning")
@export var shelf_scenes: Array[PackedScene]
@export var freezer_scenes: Array[PackedScene]

@onready var shelf_spawn_points = $ShelfSpawnPoints.get_children()
@onready var freezer_spawn_points = $FreezerSpawnPoints.get_children()

var wordle_active :bool = false

var run_time :float = 0.0
var timer_running :bool = false

var message_id :int = 0

func _ready() -> void:
	spawn_shelves()
	spawn_freezers()
	
	update_shopping_list_ui()
	
	player.movement_locked = true
	time_label.text = "00:00"

	start_countdown()
	
	#load_music_folder("res://assets/music/")
	playlist.shuffle()

	music_player.finished.connect(_on_music_finished)

	play_next_song()
	
	wordle_panel.game_finished.connect(_on_wordle_game_finished)


func _process(delta: float) -> void:
	if timer_running and not time_paused:
		run_time += delta
		update_time_label()


#func load_music_folder(folder_path: String) -> void:
	#var dir := DirAccess.open(folder_path)
#
	#if dir == null:
		#push_error("Could not open music folder: " + folder_path)
		#return
#
	#dir.list_dir_begin()
#
	#var file_name := dir.get_next()
#
	#while file_name != "":
		#if not dir.current_is_dir():
			#if file_name.ends_with(".ogg") or file_name.ends_with(".mp3"):
				#var stream := load(folder_path + file_name)
#
				#if stream is AudioStream:
					#playlist.append(stream)
#
		#file_name = dir.get_next()
#
	#dir.list_dir_end()
	
	#print("Loaded songs: ", playlist.size())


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


func spawn_shelves() -> void:
	var available_shelves = shelf_scenes.duplicate()
	available_shelves.shuffle()

	for i in range(min(shelf_spawn_points.size(), available_shelves.size())):
		var shelf = available_shelves[i].instantiate()
		var spawn: Marker3D = shelf_spawn_points[i]

		spawn.add_child(shelf)
		shelf.transform = Transform3D.IDENTITY


func spawn_freezers() -> void:
	var available_freezers = freezer_scenes.duplicate()
	available_freezers.shuffle()

	for i in range(min(freezer_spawn_points.size(), available_freezers.size())):
		var freezer = available_freezers[i].instantiate()
		var spawn: Marker3D = freezer_spawn_points[i]

		spawn.add_child(freezer)
		freezer.transform = Transform3D.IDENTITY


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
		
		if item_name in ["緑色のクソ", "Sweet Lobotomy", "Laughing Stock", "AΣXHMO"]:
			label.text += "\n-(snack)"
		
		label.text += "\n"
		items_container.add_child(label)


func collect_item(item_name: String, price: float) -> bool:
	if GameState.money < price:
		#print("Not enough money")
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
	
	if has_completed_shopping_list():
		win_game()

	return true


func get_required_amount(item_name: String) -> int:
	for item in GameState.shopping_list.keys():
		if item["name"] == item_name:
			return GameState.shopping_list[item]

	return 0


func open_wordle() -> void:
	if wordle_active:
		return

	if GameState.wordle_uses_remaining <= 0:
		return

	wordle_active = true

	player.movement_locked = true
	player.ui_locked = true

	wordle_panel.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	wordle_panel.start_new_game()


func close_wordle() -> void:
	wordle_active = false

	wordle_panel.hide()

	player.movement_locked = false
	player.ui_locked = false

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_wordle_game_finished(
	won: bool,
	answer: String,
	guesses_used: int
) -> void:
	GameState.wordle_uses_remaining -= 1

	if won:
		apply_wordle_discount()
	
	if GameState.wordle_uses_remaining <= 0:
		$OldTerminal/old_puter.queue_free()
	
	#print("Wordle finished")
	#print("Won: ", won)
	#print("Answer: ", answer)
	#print("Guesses: ", guesses_used)
	#print("Uses remaining: ", GameState.wordle_uses_remaining)

	await get_tree().create_timer(1.5).timeout

	wordle_panel.hide()
	wordle_active = false

	player.movement_locked = false
	player.ui_locked = false

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func apply_wordle_discount() -> void:
	var possible_items: Array[String] = []

	for item in GameState.shopping_list.keys():
		possible_items.append(item["name"])

	possible_items.shuffle()

	var amount :int = min(2, possible_items.size())

	var name_for_message: String
	for i in range(amount):
		var item_name := possible_items[i]
		name_for_message += item_name + ", "
		GameState.product_discounts[item_name] = 0.5

		#print(item_name, " is now 20% off!")
	
	display_message(name_for_message + "are now 50% off!", 5.5)


func display_message(text: String, duration: float = 3.0) -> void:
	message_id += 1
	var this_message_id := message_id

	system_message.text = text
	system_message.show()

	await get_tree().create_timer(duration).timeout

	if this_message_id == message_id:
		system_message.hide()


func _on_return_pressed() -> void:
	$SoundEffect.stream = load("res://assets/sounds/click.wav")
	$SoundEffect.play()

	$CanvasLayer/Options.hide()
	get_tree().paused = false

	if player.wordle_was_open:
		wordle_panel.show()
		wordle_panel.resume_input()

		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		player.wordle_was_open = false
	else:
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


func _on_safe_zone_body_entered(body: Node3D) -> void:
	if body == player:
		time_paused = true
		player.health_regen_enabled = false
		
		display_message("Time seems to stop here...", 5.0)


func _on_safe_zone_body_exited(body: Node3D) -> void:
	if body == player:
		time_paused = false
		player.health_regen_enabled = true


func has_completed_shopping_list() -> bool:
	for item in GameState.shopping_list.keys():
		var item_name: String = item["name"]
		var needed: int = GameState.shopping_list[item]
		var collected: int = GameState.collected_items.get(item_name, 0)

		if collected < needed:
			return false

	return true


func win_game() -> void:
	if game_won:
		return

	game_won = true
	timer_running = false

	display_message("YOU WON!", 10.0)

	await get_tree().create_timer(10.0).timeout

	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/main.tscn")
