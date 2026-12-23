extends SceneTree
const Ledger = preload("res://scripts/economy/market_ledger.gd")
var failures = 0
func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)
func _initialize() -> void:
	var m = Ledger.new()
	m.gold = {"buyer": 1000, "seller": 0}
	m.stock = {"seller": {"fang": 10}}
	var id = m.place("seller", "fang", 10, 20, false)
	check(id > 0 and m.quantity("seller", "fang") == 0, "escrow stock")
	check(m.place("seller", "fang", 1, 20, false) == 0, "double listing")
	check(not m.fill("seller", id, 1), "self trade")
	check(m.fill("buyer", id, 3), "partial fill")
	check(m.balance("buyer") == 940 and m.balance("seller") == 60 and m.quantity("buyer", "fang") == 3, "settlement")
	check(not m.fill("buyer", id, 8), "overfill")
	check(not m.cancel("buyer", id), "unauthorized cancellation")
	check(m.cancel("seller", id) and m.quantity("seller", "fang") == 7, "return stock")
	check(not m.fill("buyer", id, 1), "stale offer")
	var bid = m.place("buyer", "fang", 5, 10, true)
	check(bid > 0 and m.balance("buyer") == 890, "escrow gold")
	check(m.fill("seller", bid, 2), "fill bid")
	check(m.cancel("buyer", bid) and m.balance("buyer") == 920, "return gold")
	check(m.balance("buyer") + m.balance("seller") == 1000, "gold conservation")
	check(m.quantity("buyer", "fang") + m.quantity("seller", "fang") == 10, "stock conservation")
	check(m.place("buyer", "fang", -1, 10, true) == 0, "negative amount")
	var n = Ledger.new()
	n.gold = {"b": 1000}
	n.stock = {"s1": {"fang": 3}, "s2": {"fang": 4}}
	var expensive = n.place("s1", "fang", 3, 30, false)
	var cheap = n.place("s2", "fang", 4, 20, false)
	var order = n.place("b", "fang", 5, 40, true)
	check(n.match_order(order) == 5, "automatic matching")
	check(n.balance("b") == 890, "price improvement refund")
	check(n.balance("s2") == 80 and n.balance("s1") == 30, "best price priority")
	check(not n.offers.has(cheap) and n.offers[expensive].amount == 2, "partial resting offer")
	check(n.quantity("b", "fang") == 5, "matched stock")
	quit(1 if failures else 0)
