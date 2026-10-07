extends Node3D

@export var possible_products: Array[PackedScene]

@onready var product_spawns = $ProductSpawns.get_children()

#______________________________
@export var shelf_scenes: Array[PackedScene]

@onready var shelf_spawns: Array = $ShelfSpawns.get_children()

func spawn_shelves() -> void:
	var available_shelves = shelf_scenes.duplicate()
	available_shelves.shuffle()

	for i in range(min(shelf_spawns.size(), available_shelves.size())):
		var shelf = available_shelves[i].instantiate()

		shelf_spawns[i].add_child(shelf)

		shelf.position = Vector3.ZERO
		shelf.rotation = Vector3.ZERO
#______________________________

var categories = {
	"cheese": [],

	"milk_yogurt": [],

	"allantika": [],
	
	"snack": [],
	
	"sodas": [],
	
	"alcohol": [],
	
	"beer": [],
	
	"bread": [],
	
	"veg_fruit": [],
	
	"hygiene": []
}

#@onready var cheese_sect: Node3D = $"../CheeseSect"
#@onready var milk_yogurt_sect: Node3D = $"../MilkYogurtSect"
#@onready var allantika_sect: Node3D = $"../AllantikaSect"
#@onready var snack_sect: Node3D = $"../SnackSect"
#@onready var sodas_sect: Node3D = $"../SodasSect"
#@onready var alcohol_sect: Node3D = $"../AlcoholSect"
#@onready var beer_sect: Node3D = $"../BeerSect"
#@onready var bread_sect: Node3D = $"../BreadSect"
#@onready var veg_fruit_sect: Node3D = $"../VegFruitSect"
#@onready var hygiene_sect: Node3D = $"../HygieneSect"

func _ready() -> void:
	populate_shelf()


func populate_shelf() -> void:
	for spawn in product_spawns:
		if possible_products.is_empty():
			return

		var product_scene: PackedScene = possible_products.pick_random()
		var product = product_scene.instantiate()

		spawn.add_child(product)
