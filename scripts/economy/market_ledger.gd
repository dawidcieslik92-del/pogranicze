extends RefCounted
# In-memory prototype. Call only from a single authoritative execution context.
# Production requires durable atomic database transactions and authenticated IDs.
var gold: Dictionary = {}
var stock: Dictionary = {}
var offers: Dictionary = {}
var next_id: int = 1
const MAX_AMOUNT = 1000000000
const MAX_PRICE = 1000000000

func balance(owner: String) -> int:
	return int(gold.get(owner, 0))

func quantity(owner: String, item: String) -> int:
	return int(stock.get(owner, {}).get(item, 0))

func _stock_add(owner: String, item: String, delta: int) -> void:
	if not stock.has(owner):
		stock[owner] = {}
	stock[owner][item] = quantity(owner, item) + delta

func place(owner: String, item: String, amount: int, price: int, buy: bool) -> int:
	if owner.is_empty() or item.is_empty() or amount <= 0 or amount > MAX_AMOUNT or price <= 0 or price > MAX_PRICE:
		return 0
	if buy:
		if balance(owner) < amount * price:
			return 0
		gold[owner] = balance(owner) - amount * price
	else:
		if quantity(owner, item) < amount:
			return 0
		_stock_add(owner, item, -amount)
	var id = next_id
	next_id += 1
	offers[id] = {"owner": owner, "item": item, "amount": amount, "price": price, "buy": buy}
	return id

func cancel(owner: String, id: int) -> bool:
	if not offers.has(id) or offers[id].owner != owner:
		return false
	var o: Dictionary = offers[id]
	if o.buy:
		gold[owner] = balance(owner) + o.amount * o.price
	else:
		_stock_add(owner, o.item, o.amount)
	offers.erase(id)
	return true

func fill(actor: String, id: int, amount: int) -> bool:
	if actor.is_empty() or not offers.has(id) or amount <= 0:
		return false
	var o: Dictionary = offers[id]
	if actor == o.owner or amount > o.amount:
		return false
	var total: int = amount * o.price
	if o.buy:
		if quantity(actor, o.item) < amount:
			return false
		_stock_add(actor, o.item, -amount)
		_stock_add(o.owner, o.item, amount)
		gold[actor] = balance(actor) + total
	else:
		if balance(actor) < total:
			return false
		gold[actor] = balance(actor) - total
		gold[o.owner] = balance(o.owner) + total
		_stock_add(actor, o.item, amount)
	o.amount -= amount
	if o.amount == 0:
		offers.erase(id)
	return true

# Match an existing reserved order against compatible resting orders.
# Execution uses the older order's price; excess reserved gold is refunded.
func match_order(id: int) -> int:
	if not offers.has(id):
		return 0
	var incoming: Dictionary = offers[id]
	var candidates: Array = []
	for other_id in offers.keys():
		var other: Dictionary = offers[other_id]
		if other_id == id or other.owner == incoming.owner or other.item != incoming.item or other.buy == incoming.buy:
			continue
		if (incoming.buy and other.price <= incoming.price) or (not incoming.buy and other.price >= incoming.price):
			candidates.append(other_id)
	candidates.sort_custom(func(a, b):
		if offers[a].price == offers[b].price:
			return a < b
		return offers[a].price < offers[b].price if incoming.buy else offers[a].price > offers[b].price
	)
	var filled: int = 0
	for other_id in candidates:
		if incoming.amount == 0:
			break
		var other: Dictionary = offers[other_id]
		var bid: Dictionary = incoming if incoming.buy else other
		var ask: Dictionary = other if incoming.buy else incoming
		var units: int = mini(bid.amount, ask.amount)
		var price: int = other.price if other_id < id else incoming.price
		gold[ask.owner] = balance(ask.owner) + units * price
		gold[bid.owner] = balance(bid.owner) + units * (bid.price - price)
		_stock_add(bid.owner, bid.item, units)
		bid.amount -= units
		ask.amount -= units
		filled += units
		if other.amount == 0:
			offers.erase(other_id)
	if incoming.amount == 0:
		offers.erase(id)
	return filled
