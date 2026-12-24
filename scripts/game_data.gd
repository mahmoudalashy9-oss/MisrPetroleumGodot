extends Node

# أسعار الوقود الرسمية بالظبط
const FUELS := {
	"80": {"name": "بنزين ٨٠", "family": "gasoline", "price": 22.75, "wholesale": 10.0},
	"92": {"name": "بنزين ٩٢", "family": "gasoline", "price": 24.50, "wholesale": 11.0},
	"95": {"name": "بنزين ٩٥", "family": "gasoline", "price": 26.50, "wholesale": 12.0},
	"diesel": {"name": "سولار", "family": "diesel", "price": 22.50, "wholesale": 9.5},
	"gas": {"name": "غاز", "family": "gas", "price": 15.50, "wholesale": 6.5},
}

const VEHICLES := [
	{"id": "tuktuk", "name": "توك توك", "family": "gasoline", "model": "tuktuk", "min_l": 4, "max_l": 8, "min_tip": 12, "max_tip": 24, "len": 2.7},
	{"id": "motorcycle", "name": "موتوسيكل", "family": "gasoline", "model": "motorcycle", "min_l": 3, "max_l": 6, "min_tip": 10, "max_tip": 20, "len": 2.0},
	{"id": "taxi", "name": "تاكسي أبيض", "family": "gasoline", "model": "taxi", "min_l": 12, "max_l": 20, "min_tip": 25, "max_tip": 42, "len": 4.5},
	{"id": "microbus", "name": "ميكروباص", "family": "diesel", "model": "microbus", "min_l": 20, "max_l": 32, "min_tip": 42, "max_tip": 72, "len": 5.2},
	{"id": "dabbaba", "name": "دبابة ربع نقل", "family": "diesel", "model": "dabbaba", "min_l": 18, "max_l": 30, "min_tip": 40, "max_tip": 70, "len": 5.1},
	{"id": "gastaxi", "name": "تاكسي غاز", "family": "gas", "model": "taxi", "min_l": 14, "max_l": 24, "min_tip": 35, "max_tip": 65, "len": 4.5},
	{"id": "heavy_truck", "name": "نقل ثقيل", "family": "diesel", "model": "heavy_truck", "min_l": 32, "max_l": 50, "min_tip": 80, "max_tip": 130, "len": 9.0},
	{"id": "loader", "name": "لودر", "family": "diesel", "model": "loader", "min_l": 28, "max_l": 44, "min_tip": 75, "max_tip": 120, "len": 6.8},
	{"id": "excavator", "name": "حفار", "family": "diesel", "model": "excavator", "min_l": 30, "max_l": 48, "min_tip": 85, "max_tip": 135, "len": 7.8},
]

const STAGE_ITEMS := [
	{"id": "pump1_92", "stage": 1, "name": "طلمبة بنزين ٩٢", "price": 0},
	{"id": "lane_pump2", "stage": 2, "name": "حارة وطلمبة ٢", "price": 150},
	{"id": "lic_b95", "stage": 2, "name": "ترخيص بنزين ٩٥", "price": 0},
	{"id": "market_basic", "stage": 2, "name": "الماركت الأساسي (أرفف وكاشير)", "price": 0},
	{"id": "w_karim", "stage": 2, "name": "عامل طلمبات: كريم أحمد", "price": 260},
	{"id": "warehouse", "stage": 3, "name": "مخزن خلفي واستلام", "price": 280},
	{"id": "lic_b80", "stage": 3, "name": "ترخيص بنزين ٨٠", "price": 0},
	{"id": "lic_diesel", "stage": 3, "name": "ترخيص سولار", "price": 0},
	{"id": "w_youssef", "stage": 3, "name": "كاشير ماركت: يوسف سامي", "price": 220},
	{"id": "w_hossam", "stage": 3, "name": "عامل أرفف وتنضيف: حسام علي", "price": 240},
	{"id": "cafeteria", "stage": 4, "name": "ركن فواكه طازة وقهوة", "price": 340},
	{"id": "market_exp", "stage": 4, "name": "توسعة أرفف الماركت وركن عربيات", "price": 480},
	{"id": "carwash", "stage": 5, "name": "أرض ومبنى مغسلة", "price": 620},
	{"id": "lic_gas", "stage": 5, "name": "ترخيص غاز", "price": 420},
	{"id": "w_tarek", "stage": 5, "name": "فني مغسلة: طارق عادل", "price": 280},
	{"id": "workshop", "stage": 6, "name": "ورشة زيت وكاوتش + معرض موبيل ١", "price": 880},
	{"id": "island_34", "stage": 6, "name": "جزيرة طلمبات ٣ و٤", "price": 750},
	{"id": "w_mohamed", "stage": 6, "name": "بتاع موبيل ١: محمد عبد الله", "price": 310},
	{"id": "w_hassan", "stage": 6, "name": "ميكانيكي: الأسطى حسن", "price": 340},
	{"id": "truck_lane", "stage": 7, "name": "محطة سولار وشاحنات ٥ و٦", "price": 1150},
]

const SHOUTS := ["انجز يا بارد!", "خلص يا بيضة!", "يا جلنف خلص!"]
const THANKS := ["تسلم إيدك يا ريس!", "أحلى محطة في مصر!", "الله يباركلك يا بطل!"]

func validate_fuel(fuel_key: String, vehicle_family: String) -> String:
	var fam: String = FUELS[fuel_key]["family"]
	if fam == vehicle_family:
		return ""
	if vehicle_family == "diesel" and fam == "gasoline":
		return "دي عربية سولار، مش بنزين!"
	if vehicle_family == "diesel" and fam == "gas":
		return "دي عربية سولار، مش غاز!"
	if vehicle_family == "gasoline" and fam == "diesel":
		return "دي عربية بنزين، مش سولار!"
	if vehicle_family == "gasoline" and fam == "gas":
		return "دي عربية بنزين، مش غاز!"
	return "دي عربية غاز طبيعي يا ريس!"
