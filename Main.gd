class_name Main
extends Node3D

var board: Board
var grid_visualizer: GridVisualizer
var units: Array = []

enum GameState {
	DEPLOYMENT_NORTH,
	TRANSITION_TO_SOUTH,
	DEPLOYMENT_SOUTH,
	TRANSITION_TO_START,
	PLAYING
}
var current_state = GameState.DEPLOYMENT_NORTH

var current_turn: int = Unit.Faction.NORTH
var moves_left: int = 5
var selected_unit: Unit = null

# DEPLOYMENT INVENTORY (Tersane)
var default_inventory = {
	Unit.UnitType.INFANTRY: 9,
	Unit.UnitType.CAVALRY: 4,
	Unit.UnitType.FOOT_ARTILLERY: 1,
	Unit.UnitType.HORSE_ARTILLERY: 1,
	Unit.UnitType.FOOT_RELAY: 1,
	Unit.UnitType.HORSE_RELAY: 1
}
var current_inventory = default_inventory.duplicate()
var selected_inventory_type: int = -1

var my_faction: int
var is_my_deployment_ready: bool = false
var is_opponent_ready: bool = false
var opponent_units_data: Array = []

# GUI Düğümleri
var ui_layer: CanvasLayer
var status_label: Label
var turn_label: RichTextLabel
var log_label: RichTextLabel

# Deployment UI Nodes
var right_panel: PanelContainer
var inventory_buttons: Dictionary = {}
var finish_deployment_btn: Button

# Geçiş (Savaş Sisi) ekranı iptal edildiği için silinmişti

const DEBUG_SHOWCASE = false # Sorun tamamen çözüldü, normal oyuna dönüyoruz

func _ready():
	board = Board.new()
	board._ready() 
	
	_setup_camera_and_light()
	
	grid_visualizer = GridVisualizer.new()
	add_child(grid_visualizer)
	grid_visualizer.initialize(board)
	
	# Komuta Merkezini ve Panelleri Başlat
	_setup_ui()
	_update_turn_ui()
	
	# Lobi'den gelen Ağ Kimliğine göre Taraf Seçimi (Host = Güney, Client = Kuzey)
	my_faction = Unit.Faction.SOUTH if NetworkManager.is_host else Unit.Faction.NORTH
	
	if DEBUG_SHOWCASE:
		_spawn_showcase()
	else:
		_start_deployment(my_faction)

func _setup_ui():
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	
	# ==============================
	# SOL PANEL (SAVAŞ KOMUTA MERKEZİ)
	# ==============================
	var left_panel = PanelContainer.new()
	left_panel.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	left_panel.custom_minimum_size = Vector2(300, 0)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.08, 0.1, 0.85) 
	style.border_width_right = 3
	style.border_color = Color(0.3, 0.3, 0.35, 1.0)
	left_panel.add_theme_stylebox_override("panel", style)
	ui_layer.add_child(left_panel)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 25)
	margin.add_theme_constant_override("margin_bottom", 20)
	left_panel.add_child(margin)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 15)
	margin.add_child(vbox)
	
	var title = Label.new()
	title.text = "A GAME OF WAR"
	title.add_theme_font_size_override("font_size", 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.modulate = Color(0.8, 0.8, 0.8)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(title)
	
	var restart_margin = MarginContainer.new()
	restart_margin.add_theme_constant_override("margin_left", 30)
	restart_margin.add_theme_constant_override("margin_right", 30)
	vbox.add_child(restart_margin)
	
	var restart_btn = Button.new()
	restart_btn.text = "🔄 Haritayı Yeniden Üret"
	restart_btn.add_theme_font_size_override("font_size", 20)
	restart_btn.pressed.connect(func(): get_tree().reload_current_scene())
	restart_margin.add_child(restart_btn)
	
	vbox.add_child(HSeparator.new())
	
	turn_label = RichTextLabel.new()
	turn_label.bbcode_enabled = true
	turn_label.custom_minimum_size = Vector2(0, 80)
	turn_label.add_theme_font_size_override("normal_font_size", 20)
	turn_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(turn_label)
	
	vbox.add_child(HSeparator.new())
	
	var status_title = Label.new()
	status_title.text = "--- AKTİF SEÇİM ---"
	status_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_title.modulate = Color(0.5, 0.7, 1.0)
	status_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(status_title)
	
	status_label = Label.new()
	status_label.text = "Bekleniyor...\nHaritadan bir birim seçin."
	status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(status_label)
	
	vbox.add_child(HSeparator.new())
	
	var log_title = Label.new()
	log_title.text = "--- TAKTİKSEL KAYIT ---"
	log_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	log_title.modulate = Color(0.5, 0.7, 1.0)
	log_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(log_title)
	
	var log_panel = PanelContainer.new()
	log_panel.custom_minimum_size = Vector2(0, 200) # Dinamik uzama yerine sabit yükseklik
	var log_style = StyleBoxFlat.new()
	log_style.bg_color = Color(0.02, 0.02, 0.02, 0.9)
	log_panel.add_theme_stylebox_override("panel", log_style)
	vbox.add_child(log_panel)
	
	var log_margin = MarginContainer.new()
	log_margin.add_theme_constant_override("margin_left", 10)
	log_margin.add_theme_constant_override("margin_right", 10)
	log_margin.add_theme_constant_override("margin_top", 10)
	log_margin.add_theme_constant_override("margin_bottom", 10)
	log_panel.add_child(log_margin)
	
	log_label = RichTextLabel.new()
	log_label.scroll_following = true
	log_label.text = ""
	log_label.add_theme_font_size_override("normal_font_size", 13)
	log_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	log_margin.add_child(log_label)

	# ==============================
	# SAĞ PANEL (ENVANTER / YERLEŞİM)
	# ==============================
	right_panel = PanelContainer.new()
	right_panel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	right_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	right_panel.offset_left = -260
	right_panel.offset_right = 0
	right_panel.custom_minimum_size = Vector2(260, 0)
	
	var right_style = StyleBoxFlat.new()
	right_style.bg_color = Color(0.1, 0.08, 0.08, 0.85) 
	right_style.border_width_left = 3
	right_style.border_color = Color(0.35, 0.3, 0.3, 1.0)
	right_panel.add_theme_stylebox_override("panel", right_style)
	ui_layer.add_child(right_panel)
	
	var r_margin = MarginContainer.new()
	r_margin.add_theme_constant_override("margin_left", 20)
	r_margin.add_theme_constant_override("margin_right", 20)
	r_margin.add_theme_constant_override("margin_top", 25)
	r_margin.add_theme_constant_override("margin_bottom", 20)
	right_panel.add_child(r_margin)
	
	var r_vbox = VBoxContainer.new()
	r_vbox.add_theme_constant_override("separation", 15)
	r_margin.add_child(r_vbox)
	
	var inv_title = Label.new()
	inv_title.text = "-- BİRLİK ENVANTERİ --"
	inv_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inv_title.modulate = Color(1.0, 0.7, 0.5)
	r_vbox.add_child(inv_title)
	
	var inv_desc = Label.new()
	inv_desc.text = "Birliğe tıkla ve cephendeki\n(kendi yarı alanındaki) boş alana yerleştir."
	inv_desc.add_theme_font_size_override("font_size", 14)
	r_vbox.add_child(inv_desc)
	
	r_vbox.add_child(HSeparator.new())
	
	# Envanter Butonları
	var types = [
		{"type": Unit.UnitType.INFANTRY, "name": "Piyade"},
		{"type": Unit.UnitType.CAVALRY, "name": "Süvari"},
		{"type": Unit.UnitType.FOOT_ARTILLERY, "name": "Yaya Topçu"},
		{"type": Unit.UnitType.HORSE_ARTILLERY, "name": "Atlı Topçu"},
		{"type": Unit.UnitType.FOOT_RELAY, "name": "Yaya Rölesi"},
		{"type": Unit.UnitType.HORSE_RELAY, "name": "Atlı Rölesi"}
	]
	
	for t in types:
		var btn = Button.new()
		btn.text = "%s (0)" % t.name
		btn.add_theme_font_size_override("font_size", 16)
		btn.custom_minimum_size = Vector2(0, 40)
		btn.pressed.connect(func(): _select_inventory_type(t.type))
		r_vbox.add_child(btn)
		inventory_buttons[t.type] = btn
		
	r_vbox.add_child(HSeparator.new())
	
	finish_deployment_btn = Button.new()
	finish_deployment_btn.text = "YERLEŞİMİ BİTİR"
	finish_deployment_btn.add_theme_font_size_override("font_size", 20)
	finish_deployment_btn.custom_minimum_size = Vector2(0, 60)
	finish_deployment_btn.disabled = true
	var green_style = StyleBoxFlat.new()
	green_style.bg_color = Color(0.2, 0.6, 0.2)
	finish_deployment_btn.add_theme_stylebox_override("normal", green_style)
	finish_deployment_btn.pressed.connect(_on_finish_deployment_pressed)
	r_vbox.add_child(finish_deployment_btn)
	# Savaş Sisi Ekranı Ağ Mimarisinde (Simultaneous Deployment) kullanımdan kaldırıldı.


# ==============================
# GÖRSEL TEST (SHOWCASE) MODU
# ==============================
func _spawn_showcase():
	current_state = GameState.PLAYING 
	ui_layer.hide() # UI'ı tamamen gizle
	
	units.clear()
	
	# Test birimlerini ekranın tam ortasına diziyoruz
	# Kuzey (Gümüş/Alüminyum)
	var u1 = Unit.new(); u1.initialize(Unit.Faction.NORTH, Unit.UnitType.INFANTRY, 10, 8); units.append(u1)
	var u2 = Unit.new(); u2.initialize(Unit.Faction.NORTH, Unit.UnitType.CAVALRY, 12, 8); units.append(u2)
	var u3 = Unit.new(); u3.initialize(Unit.Faction.NORTH, Unit.UnitType.FOOT_ARTILLERY, 14, 8); units.append(u3)
	var u4 = Unit.new(); u4.initialize(Unit.Faction.NORTH, Unit.UnitType.FOOT_RELAY, 16, 8); units.append(u4)
	
	# Güney (Sarı Pirinç)
	var u5 = Unit.new(); u5.initialize(Unit.Faction.SOUTH, Unit.UnitType.INFANTRY, 10, 11); units.append(u5)
	var u6 = Unit.new(); u6.initialize(Unit.Faction.SOUTH, Unit.UnitType.CAVALRY, 12, 11); units.append(u6)
	var u7 = Unit.new(); u7.initialize(Unit.Faction.SOUTH, Unit.UnitType.FOOT_ARTILLERY, 14, 11); units.append(u7)
	var u8 = Unit.new(); u8.initialize(Unit.Faction.SOUTH, Unit.UnitType.FOOT_RELAY, 16, 11); units.append(u8)
	
	# Yükseklik/Kale uyumu testi için ek birimler
	board.set_terrain(8, 8, Board.Terrain.FORTRESS)
	var u9 = Unit.new(); u9.initialize(Unit.Faction.NORTH, Unit.UnitType.INFANTRY, 8, 8); units.append(u9)
	
	board.set_terrain(8, 11, Board.Terrain.FORTRESS)
	var u10 = Unit.new(); u10.initialize(Unit.Faction.SOUTH, Unit.UnitType.CAVALRY, 8, 11); units.append(u10)
	
	board.set_terrain(18, 8, Board.Terrain.MOUNTAIN)
	var u11 = Unit.new(); u11.initialize(Unit.Faction.NORTH, Unit.UnitType.FOOT_ARTILLERY, 18, 8); units.append(u11)
	
	grid_visualizer._draw_grid() 
	CommunicationManager.update_communication(board, units)
	grid_visualizer.draw_units(units, -1)
	
	var camera = get_viewport().get_camera_3d()
	camera.position = Vector3(0, 18, 14)
	camera.look_at_from_position(Vector3(0, 18, 14), Vector3(0, 0, 0), Vector3.UP)
	camera.fov = 50


# ==============================================================
# DEPLOYMENT (YERLEŞİM) MANTIĞI
# ==============================================================

func _start_deployment(faction: int):
	current_inventory = default_inventory.duplicate()
	selected_inventory_type = -1
	_update_inventory_ui()
	
	right_panel.visible = true
	
	if faction == Unit.Faction.NORTH:
		current_state = GameState.DEPLOYMENT_NORTH
		_log("KUZEY DİZİLİMİ BAŞLADI (A-J satırları aralığı).")
		grid_visualizer.draw_units(units, Unit.Faction.NORTH) # Sadece Kuzey görünür
	else:
		current_state = GameState.DEPLOYMENT_SOUTH
		_log("GÜNEY DİZİLİMİ BAŞLADI (K-T satırları aralığı).")
		grid_visualizer.draw_units(units, Unit.Faction.SOUTH) # Sadece Güney görünür
		
	_update_turn_ui()

func _update_inventory_ui():
	var total_left = 0
	for type in inventory_buttons.keys():
		var count = current_inventory[type]
		var btn = inventory_buttons[type]
		var type_name = "Piyade"
		match type:
			Unit.UnitType.CAVALRY: type_name = "Süvari"
			Unit.UnitType.FOOT_ARTILLERY: type_name = "Yaya Topçu"
			Unit.UnitType.HORSE_ARTILLERY: type_name = "Atlı Topçu"
			Unit.UnitType.FOOT_RELAY: type_name = "Yaya Röle"
			Unit.UnitType.HORSE_RELAY: type_name = "Atlı Röle"
			
		btn.text = "%s (%d)" % [type_name, count]
		
		if count > 0:
			btn.disabled = false
			if type == selected_inventory_type:
				btn.modulate = Color(0.5, 1.0, 0.5) 
			else:
				btn.modulate = Color(1, 1, 1)
		else:
			btn.disabled = true
			btn.modulate = Color(0.4, 0.4, 0.4)
			if type == selected_inventory_type:
				selected_inventory_type = -1
		
		total_left += count
		
	if total_left == 0:
		finish_deployment_btn.disabled = false
	else:
		finish_deployment_btn.disabled = true

func _select_inventory_type(type: int):
	if current_inventory[type] > 0:
		selected_inventory_type = type
		_update_inventory_ui()

func _on_finish_deployment_pressed():
	is_my_deployment_ready = true
	right_panel.visible = false
	
	status_label.text = "Karşı tarafın dizilimi bitirmesi bekleniyor..."
	_log("Dizilimin tamamlandı. İstihbarat ağının (karşı oyuncunun) onayı bekleniyor...")
	
	var my_data = []
	for u in units:
		if u.faction == my_faction:
			my_data.append({"type": u.type, "x": u.grid_pos.x, "y": u.grid_pos.y})
			
	rpc("sync_opponent_ready", my_data)
	_check_both_ready()

@rpc("any_peer", "call_remote")
func sync_opponent_ready(data: Array):
	opponent_units_data = data
	is_opponent_ready = true
	_log("Düşman dizilimini tamamladı!")
	_check_both_ready()

func _check_both_ready():
	if is_my_deployment_ready and is_opponent_ready:
		# Rakibin gönderdiği birimleri haritaya ekle
		var enemy_faction = Unit.Faction.NORTH if my_faction == Unit.Faction.SOUTH else Unit.Faction.SOUTH
		for d in opponent_units_data:
			var u = Unit.new()
			u.initialize(enemy_faction, d.type, d.x, d.y)
			units.append(u)
			
		_start_game()

func _start_game():
	current_state = GameState.PLAYING
	right_panel.visible = false
	
	# Guy Debord'un Kura Kuralı
	current_turn = Unit.Faction.NORTH if randf() > 0.5 else Unit.Faction.SOUTH
	moves_left = 5
	
	_log("===============================")
	_log("SAVAŞ BAŞLADI!")
	_log("Yazı-tura atıldı: " + ("KUZEY Başlıyor!" if current_turn == Unit.Faction.NORTH else "GÜNEY Başlıyor!"))
	
	CommunicationManager.update_communication(board, units)
	grid_visualizer.draw_units(units) # Artık tüm birlikler görünür
	_update_turn_ui()


# ==============================================================
# SİSTEM FONKSİYONLARI VE ETKİLEŞİM
# ==============================================================

func _log(msg: String):
	if log_label:
		log_label.text += msg + "\n"

func _update_turn_ui():
	var faction_str = "KUZEY (BAKIR)" if current_turn == Unit.Faction.NORTH else "GÜNEY (PİRİNÇ)"
	var color_hex = "#D96C3C" if current_turn == Unit.Faction.NORTH else "#D4AF37"
	
	if current_state == GameState.DEPLOYMENT_NORTH:
		turn_label.text = "[center][color=#D96C3C][b]KUZEY DİZİLİMİ[/b][/color]\nBirliklerinizi A-J satırları arasına yerleştirin[/center]"
	elif current_state == GameState.DEPLOYMENT_SOUTH:
		turn_label.text = "[center][color=#D4AF37][b]GÜNEY DİZİLİMİ[/b][/color]\nBirliklerinizi K-T satırları arasına yerleştirin[/center]"
	else:
		if turn_label:
			turn_label.text = "[center]SIRA: [color=%s][b]%s[/b][/color]\nKalan Hamle: [b]%d / 5[/b][/center]" % [color_hex, faction_str, moves_left]

func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_click(event.position)
	elif event is InputEventScreenTouch and event.pressed:
		_handle_click(event.position)

func _handle_click(mouse_pos: Vector2):
	var camera = get_viewport().get_camera_3d()
	var from = camera.project_ray_origin(mouse_pos)
	
	var plane = Plane(Vector3.UP, 0.2)
	var intersection = plane.intersects_ray(from, camera.project_ray_normal(mouse_pos))
	
	if intersection != null:
		var grid_x = round(intersection.x / GridVisualizer.TILE_SIZE + Board.WIDTH / 2.0)
		var grid_y = round(intersection.z / GridVisualizer.TILE_SIZE + Board.HEIGHT / 2.0)
		_process_grid_click(int(grid_x), int(grid_y))

func _process_grid_click(x: int, y: int):
	if x < 0 or x >= Board.WIDTH or y < 0 or y >= Board.HEIGHT:
		return
		
	var clicked_unit = _get_unit_at(x, y)
	
	# YERLEŞİM AŞAMASI (DEPLOYMENT) TIKLAMALARI
	if current_state == GameState.DEPLOYMENT_NORTH or current_state == GameState.DEPLOYMENT_SOUTH:
		var is_north = current_state == GameState.DEPLOYMENT_NORTH
		var faction = Unit.Faction.NORTH if is_north else Unit.Faction.SOUTH
		
		if clicked_unit != null:
			# Yanlış yere koyulan birliği geri al (Undo/Geri Çek)
			if clicked_unit.faction == faction:
				units.erase(clicked_unit)
				current_inventory[clicked_unit.type] += 1
				_update_inventory_ui()
				CommunicationManager.update_communication(board, units)
				grid_visualizer.draw_units(units, faction)
			return
		
		# Kendi bölgesi mi kontrol et (Kuzey Y=0..9 (A-J), Güney Y=10..19 (K-T))
		if (is_north and y >= 10) or (not is_north and y < 10):
			_log("Sadece kendi cephene (A-J veya K-T) yerleşim yapabilirsin!")
			return
			
		var terrain = board.get_terrain(x, y)
		if terrain == Board.Terrain.MOUNTAIN:
			_log("Dağların üzerine birlik yerleştirilemez!")
			return
			
		# Envanterden seçilen birliği haritaya indir
		if selected_inventory_type != -1 and current_inventory[selected_inventory_type] > 0:
			var u = Unit.new()
			u.initialize(faction, selected_inventory_type, x, y)
			units.append(u)
			current_inventory[selected_inventory_type] -= 1
			_update_inventory_ui()
			
			CommunicationManager.update_communication(board, units)
			grid_visualizer.draw_units(units, faction)
			
		return
		
	# OYUN AŞAMASI TIKLAMALARI
	if current_state != GameState.PLAYING:
		return
		
	if selected_unit == null:
		if clicked_unit != null and clicked_unit.faction == my_faction:
			_select_unit(clicked_unit)
	else:
		if clicked_unit != null and clicked_unit.faction == my_faction:
			_select_unit(clicked_unit)
		else:
			var target_pos = Vector2(x, y)
			var valid_moves = _get_valid_moves(selected_unit)
			
			var is_valid = false
			for m in valid_moves:
				if m.x == target_pos.x and m.y == target_pos.y:
					is_valid = true
					break
			
			if is_valid:
				if clicked_unit != null and clicked_unit.faction != current_turn:
					rpc("sync_combat", selected_unit.grid_pos.x, selected_unit.grid_pos.y, clicked_unit.grid_pos.x, clicked_unit.grid_pos.y)
				else:
					rpc("sync_move", selected_unit.grid_pos.x, selected_unit.grid_pos.y, x, y)
			else:
				_clear_selection()

func _select_unit(unit: Unit):
	if not unit.is_in_communication and unit.type != Unit.UnitType.FOOT_RELAY and unit.type != Unit.UnitType.HORSE_RELAY:
		_log("⚠️ [HATA] Bu birim felç durumda! İletişim ağında değil.")
		status_label.text = "BİRİM FELÇ DURUMDA\nHareket Edemez!"
		return
		
	selected_unit = unit
	var valid_moves = _get_valid_moves(selected_unit)
	
	var type_name = "Piyade"
	if unit.type == Unit.UnitType.CAVALRY: type_name = "Süvari"
	elif unit.type == Unit.UnitType.FOOT_ARTILLERY: type_name = "Yaya Topçu"
	elif unit.type == Unit.UnitType.HORSE_ARTILLERY: type_name = "Atlı Topçu"
	elif unit.type == Unit.UnitType.FOOT_RELAY or unit.type == Unit.UnitType.HORSE_RELAY: type_name = "İletişim Rölesi"
	
	var current_terrain = board.get_terrain(int(unit.grid_pos.x), int(unit.grid_pos.y))
	var def_power = unit.get_defense_in_terrain(current_terrain)
	
	status_label.text = "Sınıf: %s\nGüç (Sal/Sav): %d / %d\nMenzil: %d | Har: %d" % [type_name, unit.base_attack, def_power, unit.attack_range, unit.max_movement]
	
	grid_visualizer.highlight_unit(selected_unit)
	grid_visualizer.highlight_valid_moves(valid_moves)

func _clear_selection():
	selected_unit = null
	grid_visualizer.clear_highlights()
	status_label.text = "Bekleniyor...\nHaritadan bir birim seçin."

func _get_valid_moves(unit: Unit) -> Array:
	if not unit.is_in_communication and unit.type != Unit.UnitType.FOOT_RELAY and unit.type != Unit.UnitType.HORSE_RELAY:
		return [] 
		
	var valid_moves = []
	var max_steps = unit.max_movement
	var queue = [{"pos": unit.grid_pos, "steps": 0}]
	
	var visited = {str(unit.grid_pos.x) + "," + str(unit.grid_pos.y): true}
	var directions = [Vector2(0,1), Vector2(1,0), Vector2(0,-1), Vector2(-1,0), Vector2(1,1), Vector2(-1,-1), Vector2(1,-1), Vector2(-1,1)]
	
	while queue.size() > 0:
		var current = queue.pop_front()
		if current.steps < max_steps:
			for dir in directions:
				var next_pos = (current.pos + dir).round()
				var key = str(next_pos.x) + "," + str(next_pos.y)
				
				if next_pos.x >= 0 and next_pos.x < Board.WIDTH and next_pos.y >= 0 and next_pos.y < Board.HEIGHT:
					if not visited.has(key):
						var terrain = board.get_terrain(int(next_pos.x), int(next_pos.y))
						if terrain != Board.Terrain.MOUNTAIN:
							visited[key] = true
							queue.append({"pos": next_pos, "steps": current.steps + 1})
							
							var occupant = _get_unit_at(next_pos.x, next_pos.y)
							if occupant == null or occupant.faction != unit.faction:
								valid_moves.append(next_pos)
	return valid_moves

@rpc("any_peer", "call_local")
func sync_move(from_x: float, from_y: float, to_x: float, to_y: float):
	var unit = _get_unit_at(from_x, from_y)
	if unit == null: return
	
	_log("> Hareket: " + str(unit.grid_pos) + " -> " + str(Vector2(to_x, to_y)))
	unit.grid_pos = Vector2(to_x, to_y)
	
	var terrain = board.get_terrain(int(to_x), int(to_y))
	if terrain == Board.Terrain.ARSENAL_NORTH and unit.faction == Unit.Faction.SOUTH:
		_log("   ⚠️ KUZEY CEPHANELİĞİ İŞGAL EDİLİP YIKILDI!")
		board.set_terrain(int(to_x), int(to_y), Board.Terrain.PLAIN)
	elif terrain == Board.Terrain.ARSENAL_SOUTH and unit.faction == Unit.Faction.NORTH:
		_log("   ⚠️ GÜNEY CEPHANELİĞİ İŞGAL EDİLİP YIKILDI!")
		board.set_terrain(int(to_x), int(to_y), Board.Terrain.PLAIN)
		
	_end_action()

@rpc("any_peer", "call_local")
func sync_combat(attacker_x: float, attacker_y: float, defender_x: float, defender_y: float):
	var attacker = _get_unit_at(attacker_x, attacker_y)
	var defender = _get_unit_at(defender_x, defender_y)
	if attacker == null or defender == null: return
	_log("> ⚔️ SAVAŞ! Hedef: " + str(defender.grid_pos))
	var result = CombatManager.resolve_combat(board, units, defender.grid_pos, attacker)
	
	match result:
		CombatManager.CombatResult.RESISTED: 
			_log("   🛡️ SONUÇ: DİRENME (Püskürtüldü)")
		CombatManager.CombatResult.FORCED_RETREAT: 
			_log("   🔙 SONUÇ: ÇEKİLME (Geri itildi)") 
		CombatManager.CombatResult.DESTROYED: 
			_log("   💥 SONUÇ: YOK OLMA (Düşman imha edildi!)")
			units.erase(defender)
			attacker.grid_pos = defender.grid_pos 
			
			var terrain = board.get_terrain(int(defender.grid_pos.x), int(defender.grid_pos.y))
			if terrain == Board.Terrain.ARSENAL_NORTH and attacker.faction == Unit.Faction.SOUTH:
				board.set_terrain(int(defender.grid_pos.x), int(defender.grid_pos.y), Board.Terrain.PLAIN)
				_log("   ⚠️ KUZEY CEPHANELİĞİ YIKILDI!")
			elif terrain == Board.Terrain.ARSENAL_SOUTH and attacker.faction == Unit.Faction.NORTH:
				board.set_terrain(int(defender.grid_pos.x), int(defender.grid_pos.y), Board.Terrain.PLAIN)
				_log("   ⚠️ GÜNEY CEPHANELİĞİ YIKILDI!")
	
	_end_action()

func _end_action():
	moves_left -= 1
	_clear_selection()
	
	CommunicationManager.update_communication(board, units)
	grid_visualizer.draw_units(units) 
	_update_turn_ui()
	
	if moves_left <= 0:
		_switch_turn()

func _switch_turn():
	if current_turn == Unit.Faction.NORTH:
		current_turn = Unit.Faction.SOUTH
		_log("----------------------------------\n>>> SIRA GÜNEY'E GEÇTİ <<<")
	else:
		current_turn = Unit.Faction.NORTH
		_log("----------------------------------\n>>> SIRA KUZEY'E GEÇTİ <<<")
	
	moves_left = 5
	_update_turn_ui()

func _get_unit_at(x: float, y: float) -> Unit:
	for u in units:
		if u.grid_pos.x == x and u.grid_pos.y == y:
			return u
	return null

func _setup_camera_and_light():
	var camera = Camera3D.new()
	
	if NetworkManager.is_host:
		# Kurucu / Güney Oyuncusu Kamerası (Güneyden Kuzeye bakar)
		camera.position = Vector3(-2.0, 42, 24) 
		camera.rotation_degrees = Vector3(-55, 0, 0)
	else:
		# İstemci / Kuzey Oyuncusu Kamerası (180 Derece Dönmüş - Kuzeyden Güneye bakar)
		camera.position = Vector3(2.0, 42, -24)
		camera.rotation_degrees = Vector3(-55, 180, 0)
		
	camera.fov = 65
	
	var env = Environment.new()
	
	# Yansımalar (Krom/Gümüş) için Koyu Stüdyo Gökyüzü
	var sky = Sky.new()
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.05, 0.05, 0.08) # Koyu Uzay/Stüdyo Siyahı
	sky_mat.sky_horizon_color = Color(0.12, 0.12, 0.15)
	sky_mat.ground_bottom_color = Color(0.02, 0.02, 0.02)
	sky_mat.ground_horizon_color = Color(0.12, 0.12, 0.15)
	sky.sky_material = sky_mat
	
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.65, 0.7) # OpenGL'de karanlığı bozmak için güçlü ortam ışığı
	env.ambient_light_energy = 1.5
	
	env.glow_enabled = true # Güç hatlarının ve rölelerin parlaması için
	env.glow_intensity = 0.8
	env.glow_strength = 1.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	
	env.ssao_enabled = false 
	env.volumetric_fog_enabled = false
	
	camera.environment = env
	add_child(camera)
	
	# Ana Sergi Salonu Işığı
	var main_light = DirectionalLight3D.new()
	main_light.rotation_degrees = Vector3(-50, 45, 0)
	main_light.light_color = Color(1.0, 0.98, 0.95) 
	main_light.light_energy = 2.0  # OpenGL'de parlaklığı kurtarmak için artırıldı
	main_light.shadow_enabled = true
	add_child(main_light)
	
	# Metalleri parlatacak yardımcı ters ışık
	var rim_light = DirectionalLight3D.new()
	rim_light.rotation_degrees = Vector3(-30, 225, 0)
	rim_light.light_color = Color(0.9, 0.95, 1.0) 
	rim_light.light_energy = 1.2
	rim_light.shadow_enabled = false
	add_child(rim_light)
