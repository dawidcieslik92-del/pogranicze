extends RefCounted
class_name Progression

var level: int = 1
var xp: int = 0
var gold: int = 20
var hp: int = 100
var max_hp: int = 100
var mana: int = 60
var max_mana: int = 60
var weapon_rank: int = 0
var mastery: int = 0
var kills: int = 0
var boss_kills: int = 0
var items: Dictionary = {"Mikstura": 3, "Drewno": 0, "Ruda": 0, "Skóra": 0, "Rdzeń": 0}

func needed_xp() -> int:
	return 50 + (level - 1) * 35

func grant_xp(amount: int) -> void:
	xp += maxi(0, amount)
	while xp >= needed_xp():
		xp -= needed_xp()
		level += 1
		max_hp += 12
		max_mana += 5
		hp = max_hp
		mana = max_mana

func add_item(item: String, count: int) -> void:
	items[item] = maxi(0, int(items.get(item, 0)) + count)

func damage() -> int:
	return 16 + (level - 1) * 3 + weapon_rank * 5 + mastery / 15

func upgrade_cost() -> int:
	return 25 + weapon_rank * 20

func upgrade() -> bool:
	if weapon_rank >= 5 or gold < upgrade_cost() or items["Ruda"] < 2 or items["Drewno"] < 1:
		return false
	gold -= upgrade_cost()
	add_item("Ruda", -2)
	add_item("Drewno", -1)
	weapon_rank += 1
	return true

func use_potion() -> bool:
	if items["Mikstura"] <= 0 or hp == max_hp:
		return false
	add_item("Mikstura", -1)
	hp = mini(max_hp, hp + 45)
	return true

func sell_skin() -> bool:
	if items["Skóra"] <= 0:
		return false
	add_item("Skóra", -1)
	gold += 7
	return true

func buy_potion() -> bool:
	if gold < 12:
		return false
	gold -= 12
	add_item("Mikstura", 1)
	return true

func snapshot() -> Dictionary:
	return {"level":level,"xp":xp,"gold":gold,"max_hp":max_hp,"max_mana":max_mana,"hp":hp,"mana":mana,"weapon_rank":weapon_rank,"mastery":mastery,"kills":kills,"boss_kills":boss_kills,"items":items.duplicate()}

func restore(data: Dictionary) -> void:
	level = clampi(int(data.get("level", 1)), 1, 200)
	max_hp = 100 + (level - 1) * 12
	max_mana = 60 + (level - 1) * 5
	xp = clampi(int(data.get("xp", 0)), 0, needed_xp() - 1)
	gold = maxi(0,int(data.get("gold",20)))
	hp = clampi(int(data.get("hp",max_hp)),1,max_hp)
	mana = clampi(int(data.get("mana",max_mana)),0,max_mana)
	weapon_rank = clampi(int(data.get("weapon_rank",0)),0,5)
	mastery = maxi(0,int(data.get("mastery",0)))
	kills = maxi(0,int(data.get("kills",0)))
	boss_kills = maxi(0,int(data.get("boss_kills",0)))
	var saved = data.get("items", {})
	if saved is Dictionary:
		for key in items:
			items[key] = maxi(0,int(saved.get(key,items[key])))
