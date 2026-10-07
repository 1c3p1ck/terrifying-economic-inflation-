extends Node3D

var shopping_items = [
	{"name": "Sky High", "price":  2.40},
	{"name": "Angel Wings", "price":  2.50},
	{"name": "White Bull", "price":  1.90},
	{"name": "Happy Faces", "price":  2.00},
	{"name": "Eggs", "price": 3.50},
	{"name": "Energy Drink", "price": 2.00},
	#{"name": "Energy Drink 2", "price": 2.50},
	{"name": "Tendies", "price": 5.00},
	{"name": "Dorritos", "price": 3.00},
	{"name": "Chips", "price": 2.50},
	{"name": "Coffee", "price": 4.00},
	{"name": "Sandwich", "price": 4.50},
	{"name": "Turkey Slices", "price": 6.00},
	{"name": "Cheese Slices", "price": 3.50},
	#{"name": "Cheddar Slices", "price": 4.00},
	{"name": "Frozen Pizza", "price": 7.00}
]

var shopping_list = {}
var budget: float

var selected_menu_item: Area3D

@onready var confirmation: PanelContainer = $CanvasLayer/Confirmation
@onready var confirmation_message: Label = $CanvasLayer/Confirmation/VBoxContainer/Message
@onready var options_panel: PanelContainer = $CanvasLayer/Options
@onready var help_panel: PanelContainer = $CanvasLayer/HelpPanel


func _ready() -> void:
	generate_shopping_list()
	
	var menu_items = get_tree().get_nodes_in_group("menu_items")
	print(menu_items)
	
	for item in menu_items:
		#item.item_hovered.connect(_on_item_hovered)
		#item.item_unhovered.connect(_on_item_unhovered)
		item.item_clicked.connect(_on_item_clicked)


func generate_shopping_list():
	shopping_list.clear()
	budget = 0.0
	$ShoppingList/Model/ShoppingList.text = ""

	var available_items = shopping_items.duplicate()
	available_items.shuffle()

	for i in range(randi_range(5, 7)):
		var item = available_items[i]
		var quantity = randi_range(1, 3)

		shopping_list[item] = quantity

		# Add this item's total cost
		budget += item.price * quantity
		
		$ShoppingList/Model/ShoppingList.text += str(item["name"]) + "χ" + str(quantity) + "\n"

	print(shopping_list)
	print("Products total price = ", budget)
	budget *= randi_range(12, 17) / 10.0
	GameState.money = budget
	print("Budget = ", budget)
	$CashLabel2.text = "ω%.2f" % budget
	
	GameState.shopping_list = shopping_list.duplicate(true)
	
	GameState.cart.clear()
	GameState.collected_items.clear()

	for item in shopping_list.keys():
		GameState.collected_items[item["name"]] = 0


func _on_item_clicked(item_name: String, item: Area3D):
	# Extra protection against another item being clicked
	# while a menu window is already open.
	if selected_menu_item != null:
		return

	selected_menu_item = item
	selected_menu_item.is_selected = true

	# Immediately stop all menu objects from being interacted with.
	set_menu_interaction_enabled(false)

	match item_name:
		"Start":
			confirmation_message.text = "Are you sure you want to go shopping?"
			confirmation.show()

		"Options":
			open_options()

		"Exit":
			confirmation_message.text = "Are you sure you want to exit?"
			confirmation.show()

		"List":
			confirmation_message.text = "Reroll shopping list?"
			confirmation.show()

		#_:
			# Safety: if this item doesn't actually open anything,
			# unlock the menu again.
			#close_menu_ui()


func set_menu_interaction_enabled(enabled: bool):
	var menu_items = get_tree().get_nodes_in_group("menu_items")

	for item in menu_items:
		item.interaction_enabled = enabled


func open_options():
	#confirmation_panel.hide()
	options_panel.show()

	# Disable menu item hover/click while options are open
	#menu_locked = true


func _on_yes_pressed() -> void:
	$SoundEffect.stream = load("res://assets/sounds/click.wav")
	$SoundEffect.play()
	
	if selected_menu_item == null:
		return

	match selected_menu_item.item_name:
		"Start":
			#get_tree().change_scene_to_file("res://scenes/supermarket/supermarket.tscn")
			get_tree().change_scene_to_file("res://scenes/market.tscn")
			return

		"List":
			generate_shopping_list()

		"Exit":
			#$SoundEffect.stream = load("res://assets/sounds/realistic-gun-fire-100696.wav")
			#$SoundEffect.play()
			#await get_tree().create_timer(0.3).timeout
			get_tree().quit()
			return

	confirmation.hide()
	close_menu_ui()


func _on_no_pressed() -> void:
	$SoundEffect.stream = load("res://assets/sounds/click.wav")
	$SoundEffect.play()
	
	confirmation.hide()
	close_menu_ui()

	if selected_menu_item:
		selected_menu_item.is_selected = false
		selected_menu_item.retract()
		selected_menu_item = null
	
	set_menu_interaction_enabled(true)


func _on_return_pressed() -> void:
	$SoundEffect.stream = load("res://assets/sounds/click.wav")
	$SoundEffect.play()
	
	options_panel.hide()
	close_menu_ui()


func close_menu_ui():
	if selected_menu_item:
		selected_menu_item.is_selected = false
		selected_menu_item.retract()
		selected_menu_item = null

	set_menu_interaction_enabled(true)


func _on_help_pressed() -> void:
	$SoundEffect.stream = load("res://assets/sounds/click.wav")
	$SoundEffect.play()
	
	options_panel.hide()
	help_panel.show()


func _on_back_button_pressed() -> void:
	$SoundEffect.stream = load("res://assets/sounds/click.wav")
	$SoundEffect.play()
	
	help_panel.hide()
	options_panel.show()


func set_bus_volume(bus_name: String, value: float):
	var bus_index := AudioServer.get_bus_index(bus_name)

	if value <= 0.0:
		AudioServer.set_bus_mute(bus_index, true)
	else:
		AudioServer.set_bus_mute(bus_index, false)
		AudioServer.set_bus_volume_db(
			bus_index,
			linear_to_db(value / 100.0)
		)


func _on_bgm_slider_value_changed(value: float) -> void:
	set_bus_volume("BGM", value)


func _on_sfx_slider_value_changed(value: float) -> void:
	set_bus_volume("SFX", value)
