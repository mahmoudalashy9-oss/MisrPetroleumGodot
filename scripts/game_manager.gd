extends Node

signal state_changed
signal announcement(msg: String, is_warning: bool)

const SAVE_PATH := "user://misr_petroleum_save.json"

var cash: float = 500.0
var scrap: int = 20
var energy: float = 50.0
var max_energy: float = 50.0
var rating: float = 3.1
var day: int = 1
var game_minutes: float = 480.0
var muted: bool = false
var owned_items: Array = ["pump1_92"]
var tanks := {"80": 450.0, "92": 450.0, "95": 450.0, "diesel": 450.0, "gas": 450.0}
var fueled_count: int = 0

var _save_timer := 0.0

func _ready() -> void:
	load_game()

func _process(delta: float) -> void:
	game_minutes += delta * 2.0
	if game_minutes >= 1440.0:
		game_minutes -= 1440.0
		day += 1
		energy = max_energy
		announce("صباح يوم %d! طاقتك اتجددت بالكامل." % day, false)
	_save_timer += delta
	if _save_timer >= 15.0:
		_save_timer = 0.0
		save_game()

func has_item(id: String) -> bool:
	return owned_items.has(id)

func is_stage_complete(stage_num: int) -> bool:
	for item in GameData.STAGE_ITEMS:
		if item["stage"] == stage_num and not has_item(item["id"]):
			return false
	return true

func current_stage() -> int:
	for s in range(1, 8):
		if not is_stage_complete(s):
			return s
	return 7

func try_buy_item(item_id: String) -> String:
	var target = null
	for i in GameData.STAGE_ITEMS:
		if i["id"] == item_id:
			target = i
			break
	if target == null:
		return "عنصر غير موجود"
	if has_item(item_id):
		return "مفعل بالفعل"
	if target["stage"] > 1 and not is_stage_complete(target["stage"] - 1):
		return "مقفول — أتمم مرحلة %d أولاً" % (target["stage"] - 1)
	if cash < target["price"]:
		return "ناقصك %d ج.م" % int(ceil(target["price"] - cash))
	cash = round((cash - target["price"]) * 100.0) / 100.0
	owned_items.append(item_id)
	rating = min(5.0, rating + 0.15)
	var msg := "تم تفعيل: %s" % target["name"]
	announce(msg, false)
	save_game()
	state_changed.emit()
	return msg

func try_refill_tank(fuel_key: String) -> String:
	var cur: float = tanks[fuel_key]
	var needed: float = max(0.0, 500.0 - cur)
	if needed < 10.0:
		return "الخزان مليان بالفعل"
	var cost := int(round(needed * GameData.FUELS[fuel_key]["wholesale"]))
	if cash < cost:
		return "ناقصك %d ج.م لطلب الصهريج" % (cost - int(cash))
	cash -= cost
	tanks[fuel_key] = 500.0
	var msg := "تم تفريغ صهريج %s (-%d ج.م)" % [GameData.FUELS[fuel_key]["name"], cost]
	announce(msg, false)
	save_game()
	state_changed.emit()
	return msg

func add_cash(amount: float, reason: String) -> void:
	var exact: float = round(amount * 100.0) / 100.0
	cash = round((cash + exact) * 100.0) / 100.0
	announce("+%.2f ج.م • %s" % [exact, reason], false)
	state_changed.emit()

func announce(msg: String, is_warning: bool) -> void:
	announcement.emit(msg, is_warning)

func save_game() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({
		"cash": cash, "scrap": scrap, "energy": energy, "max_energy": max_energy,
		"rating": rating, "day": day, "game_minutes": game_minutes,
		"muted": muted, "owned_items": owned_items, "tanks": tanks, "fueled_count": fueled_count
	}))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var data = JSON.parse_string(f.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return
	cash = float(data.get("cash", 500.0))
	day = int(data.get("day", 1))
	rating = float(data.get("rating", 3.1))
	owned_items = data.get("owned_items", ["pump1_92"])
	tanks = data.get("tanks", tanks)
	muted = bool(data.get("muted", false))

func reset_game() -> void:
	cash = 500.0
	scrap = 20
	energy = 50.0
	max_energy = 50.0
	rating = 3.1
	day = 1
	game_minutes = 480.0
	owned_items = ["pump1_92"]
	tanks = {"80": 450.0, "92": 450.0, "95": 450.0, "diesel": 450.0, "gas": 450.0}
	fueled_count = 0
	save_game()
	state_changed.emit()
