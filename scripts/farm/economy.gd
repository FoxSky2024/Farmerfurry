extends RefCounted
## Compras y ventas. Todas las funciones devuelven un estado nuevo; si la
## operacion no es posible devuelven una copia igual al original.

const GameData = preload("res://scripts/core/game_data.gd")

const UPGRADE_BASE := 80

static func buy_seed(state: Dictionary, crop_id: String) -> Dictionary:
	var s := state.duplicate(true)
	var crop := GameData.get_crop(crop_id)
	if crop.is_empty() or s["money"] < crop["seed_price"]:
		return s
	s["money"] -= crop["seed_price"]
	s["seeds"][crop_id] = s["seeds"].get(crop_id, 0) + 1
	return s

## Compra un objeto de la tienda (p. ej. un panal) y lo guarda en la mochila.
static func buy_item(state: Dictionary, item_id: String) -> Dictionary:
	var s := state.duplicate(true)
	var price: int = GameData.items().get(item_id, {}).get("shop_price", 0)
	if price <= 0 or s["money"] < price:
		return s
	s["money"] -= price
	s["inventory"][item_id] = s["inventory"].get(item_id, 0) + 1
	return s

static func price_of(item_id: String) -> int:
	if GameData.crops().has(item_id):
		return GameData.crops()[item_id]["sell_price"]
	return GameData.items().get(item_id, {}).get("sell_price", 0)

static func sell_all(state: Dictionary) -> Dictionary:
	var s := state.duplicate(true)
	var kept := {}
	for id in s["inventory"]:
		var qty: int = s["inventory"][id]
		var price := price_of(id)
		if price > 0:
			s["money"] += price * qty
		else:
			kept[id] = qty
	s["inventory"] = kept
	return s

static func upgrade_cost(level: int) -> int:
	return UPGRADE_BASE * level

static func upgrade_shotgun(state: Dictionary) -> Dictionary:
	var s := state.duplicate(true)
	var cost := upgrade_cost(s["shotgun_level"])
	if s["money"] < cost:
		return s
	s["money"] -= cost
	s["shotgun_level"] += 1
	return s
