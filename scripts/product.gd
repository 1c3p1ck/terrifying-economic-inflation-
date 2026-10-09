extends Node3D

@export var item_name :String
@export var price :float


func interact(player) -> void:
	var market = get_tree().current_scene
	var current_price :float = get_current_price()

	if market.has_method("collect_item"):
		if market.collect_item(item_name, current_price):
			queue_free()


func get_current_price() -> float:
	var base_price: float = GameState.item_data[item_name]
	var market = get_tree().current_scene

	var price :float = base_price + (market.run_time * base_price / 50.0)

	var discount_multiplier: float = GameState.product_discounts.get(
		item_name,
		1.0
	)

	return price * discount_multiplier
