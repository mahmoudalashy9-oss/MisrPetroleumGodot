extends Node3D

# يحمّل الـ 16 مجسم من res://models/ (يدعم .glb و .fbx تلقائيًا)
# ويحط بدائل مؤقتة بنفس المقاس لو أي مجسم ناقص.

var _player: Node3D
var _camera: Camera3D
var _selected_fuel := "92"
var _move_vec := Vector2.ZERO
var _sprinting := false

var _customers: Array = []
var _spawn_timer := 1.0
var _hud_cash: Label
var _hud_rating: Label
var _hud_time: Label
var _toast_lbl: Label
var _toast_timer := 0.0
var _fuel_btn: Button
var _tablet: Control
var _tablet_list: VBoxContainer
var _start_screen: Control

const LANE_SLOTS := [
	Vector3(-3.0, 0.0, -5.0),
	Vector3(5.0, 0.0, -5.0),
	Vector3(12.5, 0.0, -5.6),
]

func _ready() -> void:
	_setup_environment()
	_build_ground()
	_spawn_player()
	_spawn_structures()
	_build_ui()
	GameManager.announcement.connect(_on_announcement)
	GameManager.state_changed.connect(_refresh_hud)
	_refresh_hud()
	_spawn_customer()

func _process(delta: float) -> void:
	# حركة اللاعب
	var kb := Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	)
	var mv := _move_vec if _move_vec.length() > 0.05 else kb
	if _player != null and mv.length() > 0.05:
		var speed := 9.5 if _sprinting else 6.2
		var dir := Vector3(mv.x, 0.0, mv.y).normalized()
		_player.position += dir * speed * delta
		_player.position.x = clamp(_player.position.x, -30.0, 30.0)
		_player.position.z = clamp(_player.position.z, -20.0, 18.0)
		_player.look_at(_player.position + dir, Vector3.UP)

	# تتبع الكاميرا المائلة
	if _camera != null and _player != null:
		var target_pos := _player.position + Vector3(0.0, 16.5, 16.5)
		_camera.position = _camera.position.lerp(target_pos, clamp(delta * 6.0, 0.0, 1.0))
		_camera.look_at(_player.position + Vector3(0.0, 1.0, -1.5), Vector3.UP)

	# الزباين
	var max_c := 2 if GameManager.has_item("lane_pump2") else 1
	_spawn_timer -= delta
	if _spawn_timer <= 0.0 and _customers.size() < max_c:
		_spawn_customer()
		_spawn_timer = 5.5

	# زر فوّل السياقي
	var near = _get_nearest_customer()
	if _fuel_btn != null:
		if near != null:
			_fuel_btn.visible = true
			_fuel_btn.text = "فوّل %s (%d لتر • %.0f ج.م)" % [near["def"]["name"], near["liters"], near["bill"]]
		else:
			_fuel_btn.visible = false

	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and _toast_lbl != null:
			_toast_lbl.visible = false

	if _hud_time != null:
		var m := int(GameManager.game_minutes)
		_hud_time.text = "يوم %d  %02d:%02d" % [GameManager.day, m / 60, m % 60]

func _setup_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.56, 0.78, 0.96)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.76, 0.79, 0.84)
	env.ambient_light_energy = 0.9
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -35, 0)
	sun.light_energy = 1.25
	sun.light_color = Color(1.0, 0.95, 0.86)
	sun.shadow_enabled = true
	add_child(sun)

	_camera = Camera3D.new()
	_camera.position = Vector3(0, 16.5, 16.5)
	_camera.fov = 48.0
	add_child(_camera)

func _build_ground() -> void:
	_make_box("Forecourt", Vector3(0, -0.05, 0), Vector3(80, 0.1, 60), Color(0.56, 0.59, 0.63))
	_make_box("Highway", Vector3(0, 0.0, -20), Vector3(90, 0.05, 10), Color(0.20, 0.22, 0.25))
	_make_box("Island1", Vector3(-3, 0.1, -2), Vector3(4.2, 0.2, 1.8), Color(0.75, 0.77, 0.79))
	_make_box("Island2", Vector3(5, 0.1, -2), Vector3(4.2, 0.2, 1.8), Color(0.75, 0.77, 0.79))

func _spawn_player() -> void:
	_player = _load_model_or_placeholder("worker_player", Vector3(-6, 0, -5), 0.0, 1.82, true, Vector3(0.65, 1.82, 0.55), Color(0.11, 0.38, 0.76))

func _spawn_structures() -> void:
	_load_model_or_placeholder("canopy", Vector3(1, 0, -2), 0.0, 6.2, true, Vector3(16, 0.6, 9), Color(0.08, 0.22, 0.49))
	_load_model_or_placeholder("price_totem", Vector3(-13.5, 0, -12.5), 15.0, 6.0, true, Vector3(1.8, 6.0, 0.6), Color(0.95, 0.77, 0.14))
	_load_model_or_placeholder("pump_92", Vector3(-3, 0.2, -2), 0.0, 2.15, true, Vector3(1.1, 2.15, 0.75), Color(0.84, 0.18, 0.18))
	_load_model_or_placeholder("kiosk_market", Vector3(1, 0, 11.5), 180.0, 4.2, true, Vector3(9.0, 4.2, 5.5), Color(0.92, 0.94, 0.97))
	_load_model_or_placeholder("car_wash", Vector3(16.5, 0, 9), -90.0, 4.5, true, Vector3(8.5, 4.5, 7.5), Color(0.14, 0.45, 0.80))
	_load_model_or_placeholder("mobil1_shop", Vector3(-15.5, 0, 9.5), 90.0, 4.2, true, Vector3(8.5, 4.2, 6.0), Color(0.96, 0.96, 0.98))

func _spawn_customer() -> void:
	var diesel_open := GameManager.has_item("lic_diesel")
	var gas_open := GameManager.has_item("lic_gas")
	var pool := []
	for v in GameData.VEHICLES:
		if v["family"] == "diesel" and not diesel_open: continue
		if v["family"] == "gas" and not gas_open: continue
		pool.append(v)
	if pool.is_empty():
		return
	var def: Dictionary = pool[randi() % pool.size()]
	var slot: Vector3 = LANE_SLOTS[_customers.size() % LANE_SLOTS.size()]
	var liters: int = randi_range(def["min_l"], def["max_l"])
	var tip: int = randi_range(def["min_tip"], def["max_tip"])
	var fuel_key := "92"
	if def["family"] == "diesel": fuel_key = "diesel"
	elif def["family"] == "gas": fuel_key = "gas"
	var bill: float = round((liters * GameData.FUELS[fuel_key]["price"] + tip) * 100.0) / 100.0
	var col := Color(0.22, 0.52, 0.88)
	if def["family"] == "diesel": col = Color(0.92, 0.65, 0.14)
	elif def["family"] == "gas": col = Color(0.15, 0.72, 0.45)
	var node := _load_model_or_placeholder(def["model"], slot, 90.0, def["len"], false, Vector3(1.8, 1.6, def["len"]), col)
	_customers.append({"def": def, "node": node, "liters": liters, "fuel": fuel_key, "tip": tip, "bill": bill})

func _get_nearest_customer():
	if _player == null: return null
	var best = null
	var best_d := 6.5
	for c in _customers:
		var n: Node3D = c["node"]
		if not is_instance_valid(n): continue
		var d := _player.position.distance_to(n.position)
		if d <= best_d:
			best_d = d
			best = c
	return best

func _serve_nearest() -> void:
	var c = _get_nearest_customer()
	if c == null:
		GameManager.announce("قرّب من العربية عشان تموّنها", true)
		return
	var reject := GameData.validate_fuel(_selected_fuel, c["def"]["family"])
	if reject != "":
		GameManager.announce(reject, true)
		return
	if GameManager.tanks[_selected_fuel] < c["liters"]:
		GameManager.announce("خزان %s فاضي! اطلب صهريج." % GameData.FUELS[_selected_fuel]["name"], true)
		return
	GameManager.tanks[_selected_fuel] -= c["liters"]
	GameManager.fueled_count += 1
	GameManager.add_cash(c["bill"], c["def"]["name"])
	if is_instance_valid(c["node"]):
		c["node"].queue_free()
	_customers.erase(c)

func _load_model_or_placeholder(model_name: String, pos: Vector3, yaw_deg: float, target_size: float, by_height: bool, fallback_size: Vector3, fallback_col: Color) -> Node3D:
	var root := Node3D.new()
	root.name = model_name
	root.position = pos
	root.rotation_degrees = Vector3(0, yaw_deg, 0)
	add_child(root)

	for ext in [".glb", ".fbx", ".gltf"]:
		var path: String = "res://models/" + model_name + ext
		if ResourceLoader.exists(path):
			var packed = ResourceLoader.load(path)
			if packed is PackedScene:
				var inst: Node3D = packed.instantiate()
				root.add_child(inst)
				return root

	# بديل مؤقت لو المجسم ناقص
	var mesh_inst := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = fallback_size
	mesh_inst.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = fallback_col
	mesh_inst.material_override = mat
	mesh_inst.position = Vector3(0, fallback_size.y * 0.5, 0)
	if model_name == "canopy":
		mesh_inst.position = Vector3(0, 5.2, 0)
	root.add_child(mesh_inst)
	return root

func _make_box(n: String, pos: Vector3, size: Vector3, col: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.name = n
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	m.material_override = mat
	m.position = pos
	add_child(m)
	return m

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	# شريط علوي
	var top := ColorRect.new()
	top.color = Color(0.06, 0.16, 0.36, 0.94)
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_bottom = 64
	layer.add_child(top)

	var hbox := HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 40)
	top.add_child(hbox)

	_hud_cash = _mk_lbl("500 ج.م", 24, Color(0.96, 0.77, 0.14))
	_hud_rating = _mk_lbl("★ 3.1", 22, Color.WHITE)
	_hud_time = _mk_lbl("يوم 1 08:00", 22, Color.WHITE)
	hbox.add_child(_hud_cash)
	hbox.add_child(_hud_rating)
	hbox.add_child(_hud_time)

	# إشعار
	_toast_lbl = _mk_lbl("", 22, Color(0.96, 0.77, 0.14))
	_toast_lbl.position = Vector2(280, 80)
	_toast_lbl.visible = false
	layer.add_child(_toast_lbl)

	# زر فوّل السياقي
	_fuel_btn = Button.new()
	_fuel_btn.text = "فوّل"
	_fuel_btn.position = Vector2(490, 560)
	_fuel_btn.size = Vector2(300, 74)
	_fuel_btn.visible = false
	_fuel_btn.pressed.connect(_serve_nearest)
	layer.add_child(_fuel_btn)

	# أزرار اختيار الوقود
	var fbar := HBoxContainer.new()
	fbar.position = Vector2(820, 645)
	fbar.add_theme_constant_override("separation", 8)
	layer.add_child(fbar)
	for k in ["92", "95", "80", "diesel", "gas"]:
		var b := Button.new()
		b.text = GameData.FUELS[k]["name"]
		b.pressed.connect(func():
			_selected_fuel = k
			GameManager.announce("المسدس على: " + GameData.FUELS[k]["name"], false)
		)
		fbar.add_child(b)

	# أزرار حركة سريعة للموبايل
	var pad := GridContainer.new()
	pad.columns = 3
	pad.position = Vector2(36, 520)
	layer.add_child(pad)
	pad.add_child(Control.new())
	pad.add_child(_dir_btn("↑", Vector2(0, -1)))
	pad.add_child(Control.new())
	pad.add_child(_dir_btn("←", Vector2(-1, 0)))
	pad.add_child(_dir_btn("■", Vector2(0, 0)))
	pad.add_child(_dir_btn("→", Vector2(1, 0)))
	pad.add_child(Control.new())
	pad.add_child(_dir_btn("↓", Vector2(0, 1)))
	var sp := Button.new()
	sp.text = "جري"
	sp.pressed.connect(func(): _sprinting = not _sprinting)
	pad.add_child(sp)

	# زر التابلت الإداري
	var open_t := Button.new()
	open_t.text = "التابلت الإداري"
	open_t.position = Vector2(1070, 560)
	open_t.size = Vector2(170, 60)
	open_t.pressed.connect(func():
		_tablet.visible = not _tablet.visible
		if _tablet.visible: _rebuild_tablet()
	)
	layer.add_child(open_t)

	# لوحة التابلت
	_tablet = ColorRect.new()
	_tablet.color = Color(0.07, 0.11, 0.18, 0.96)
	_tablet.position = Vector2(110, 80)
	_tablet.size = Vector2(1060, 560)
	_tablet.visible = false
	layer.add_child(_tablet)

	var close_t := Button.new()
	close_t.text = "إغلاق"
	close_t.position = Vector2(930, 16)
	close_t.size = Vector2(110, 46)
	close_t.pressed.connect(func(): _tablet.visible = false)
	_tablet.add_child(close_t)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(24, 76)
	scroll.size = Vector2(1012, 460)
	_tablet.add_child(scroll)
	_tablet_list = VBoxContainer.new()
	_tablet_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_tablet_list)

	# شاشة البداية
	_start_screen = ColorRect.new()
	_start_screen.color = Color(0.06, 0.16, 0.36, 1.0)
	_start_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_start_screen)
	var title := _mk_lbl("محطة مصر للبترول", 50, Color(0.96, 0.77, 0.14))
	title.position = Vector2(400, 190)
	_start_screen.add_child(title)
	var play := Button.new()
	play.text = "ابدأ اللعب"
	play.position = Vector2(490, 340)
	play.size = Vector2(300, 84)
	play.pressed.connect(func(): _start_screen.visible = false)
	_start_screen.add_child(play)

func _rebuild_tablet() -> void:
	for ch in _tablet_list.get_children():
		ch.queue_free()
	var hdr := _mk_lbl("المرحلة الحالية: %d / 7 • خطة التطوير والخزانات" % GameManager.current_stage(), 22, Color(0.96, 0.77, 0.14))
	_tablet_list.add_child(hdr)
	for item in GameData.STAGE_ITEMS:
		var row := HBoxContainer.new()
		var owned := GameManager.has_item(item["id"])
		var ptxt := "ببلاش" if item["price"] == 0 else "%d ج.م" % item["price"]
		row.add_child(_mk_lbl("م%d • %s (%s)" % [item["stage"], item["name"], ptxt], 19, Color.WHITE))
		var btn := Button.new()
		btn.text = "مفعل ✓" if owned else "شراء"
		btn.disabled = owned
		var iid: String = item["id"]
		btn.pressed.connect(func():
			var res := GameManager.try_buy_item(iid)
			GameManager.announce(res, not GameManager.has_item(iid))
			_rebuild_tablet()
		)
		row.add_child(btn)
		_tablet_list.add_child(row)

	for k in ["92", "95", "80", "diesel", "gas"]:
		var r := HBoxContainer.new()
		r.add_child(_mk_lbl("خزان %s: %.0f / 500 لتر" % [GameData.FUELS[k]["name"], GameManager.tanks[k]], 19, Color(0.96, 0.77, 0.14)))
		var rb := Button.new()
		rb.text = "اطلب صهريج"
		rb.pressed.connect(func():
			var m := GameManager.try_refill_tank(k)
			GameManager.announce(m, false)
			_rebuild_tablet()
		)
		r.add_child(rb)
		_tablet_list.add_child(r)

func _dir_btn(txt: String, v: Vector2) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(54, 54)
	b.button_down.connect(func(): _move_vec = v)
	b.button_up.connect(func(): _move_vec = Vector2.ZERO)
	return b

func _mk_lbl(txt: String, sz: int, col: Color) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	return l

func _on_announcement(msg: String, is_warning: bool) -> void:
	if _toast_lbl == null: return
	_toast_lbl.text = msg
	_toast_lbl.add_theme_color_override("font_color", Color(1, 0.45, 0.4) if is_warning else Color(0.96, 0.77, 0.14))
	_toast_lbl.visible = true
	_toast_timer = 3.2

func _refresh_hud() -> void:
	if _hud_cash != null: _hud_cash.text = "%.0f ج.م" % GameManager.cash
	if _hud_rating != null: _hud_rating.text = "★ %.1f" % GameManager.rating
