extends Node

var money :float = 0.0

var shopping_list := {}
var collected_items := {}
var cart := {}
var has_room_key :bool = false

var wordle_uses_remaining :int = 3
# item_name : price multiplier
var product_discounts := {}

var item_data = {
	"Sky High": 2.40,
	"Angel Wings": 2.50,
	"White Bull": 1.9,
	"Happy Faces": 2.00,
	"緑色のクソ": 1.70,
	"Sweet Lobotomy": 1.50,
	"Laughing Stock": 2.50,
	"AΣXHMO": 7.00,
	"Frozen Pizza": 9.60,
	"Sausage Fest": 5.10,
	"Expired Milk": 0.90,
	"eggs": 3.00
	#"Energy Drink": 2.00,
	#"Tendies": 5.00,
	#"Dorritos": 3.00,
	#"Chips": 2.50,
	#"Coffee": 4.00,
	#"Sandwich": 4.50,
	#"Turkey Slices": 6.00,
	#"Cheese Slices": 3.50,
}
