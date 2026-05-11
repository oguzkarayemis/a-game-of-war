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

# Oyun Kontrol
var end_turn_btn: Button
var game_over: bool = false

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
	elif NetworkManager.is_solo_mode:
		_start_solo_game()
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
	title.text = "LOBBY_TITLE"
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
	restart_btn.text = "BTN_REGEN_MAP"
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
	
	# Turu Bitir Butonu
	end_turn_btn = Button.new()
	end_turn_btn.text = "BTN_END_TURN"
	end_turn_btn.add_theme_font_size_override("font_size", 22)
	end_turn_btn.custom_minimum_size = Vector2(0, 50)
	var end_turn_style = StyleBoxFlat.new()
	end_turn_style.bg_color = Color(0.6, 0.15, 0.15)
	end_turn_btn.add_theme_stylebox_override("normal", end_turn_style)
	end_turn_btn.pressed.connect(_on_end_turn_pressed)
	end_turn_btn.visible = false
	vbox.add_child(end_turn_btn)
	
	vbox.add_child(HSeparator.new())
	
	var status_title = Label.new()
	status_title.text = "TITLE_ACTIVE_SEL"
	status_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_title.modulate = Color(0.5, 0.7, 1.0)
	status_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(status_title)
	
	status_label = Label.new()
	status_label.text = "MSG_WAITING_SELECTION"
	status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(status_label)
	
	vbox.add_child(HSeparator.new())
	
	var log_title = Label.new()
	log_title.text = "TITLE_TAC_LOG"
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
	inv_title.text = "TITLE_UNIT_INV"
	inv_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inv_title.modulate = Color(1.0, 0.7, 0.5)
	r_vbox.add_child(inv_title)
	
	var inv_desc = Label.new()
	inv_desc.text = "DESC_UNIT_INV"
	inv_desc.add_theme_font_size_override("font_size", 14)
	r_vbox.add_child(inv_desc)
	
	r_vbox.add_child(HSeparator.new())
	
	# Envanter Butonları
	var types = [
		{"type": Unit.UnitType.INFANTRY, "name": "UNIT_INFANTRY"},
		{"type": Unit.UnitType.CAVALRY, "name": "UNIT_CAVALRY"},
		{"type": Unit.UnitType.FOOT_ARTILLERY, "name": "UNIT_FOOT_ARTILLERY"},
		{"type": Unit.UnitType.HORSE_ARTILLERY, "name": "UNIT_HORSE_ARTILLERY"},
		{"type": Unit.UnitType.FOOT_RELAY, "name": "UNIT_FOOT_RELAY"},
		{"type": Unit.UnitType.HORSE_RELAY, "name": "UNIT_HORSE_RELAY"}
	]
	
	for t in types:
		var btn = Button.new()
		btn.text = tr("BTN_UNIT_DEPLOY") % [tr(t.name), 0]
		btn.add_theme_font_size_override("font_size", 16)
		btn.custom_minimum_size = Vector2(0, 40)
		btn.pressed.connect(func(): _select_inventory_type(t.type))
		r_vbox.add_child(btn)
		inventory_buttons[t.type] = btn
		
	r_vbox.add_child(HSeparator.new())
	
	finish_deployment_btn = Button.new()
	finish_deployment_btn.text = "BTN_FINISH_DEP"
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
		_log(tr("LOG_DEP_NORTH_START"))
		grid_visualizer.draw_units(units, Unit.Faction.NORTH) # Sadece Kuzey görünür
	else:
		current_state = GameState.DEPLOYMENT_SOUTH
		_log(tr("LOG_DEP_SOUTH_START"))
		grid_visualizer.draw_units(units, Unit.Faction.SOUTH) # Sadece Güney görünür
		
	_update_turn_ui()

func _update_inventory_ui():
	var total_left = 0
	for type in inventory_buttons.keys():
		var count = current_inventory[type]
		var btn = inventory_buttons[type]
		var type_name = "UNIT_INFANTRY"
		match type:
			Unit.UnitType.CAVALRY: type_name = "UNIT_CAVALRY"
			Unit.UnitType.FOOT_ARTILLERY: type_name = "UNIT_FOOT_ARTILLERY"
			Unit.UnitType.HORSE_ARTILLERY: type_name = "UNIT_HORSE_ARTILLERY"
			Unit.UnitType.FOOT_RELAY: type_name = "UNIT_FOOT_RELAY_SHORT"
			Unit.UnitType.HORSE_RELAY: type_name = "UNIT_HORSE_RELAY_SHORT"
			
		btn.text = tr("BTN_UNIT_DEPLOY") % [tr(type_name), count]
		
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
	
	status_label.text = "MSG_WAITING_OPPONENT"
	_log(tr("LOG_DEPLOYMENT_FINISH"))
	
	var my_data = []
	for u in units:
		if u.faction == my_faction:
			my_data.append({"type": u.type, "x": u.grid_pos.x, "y": u.grid_pos.y})
			
	if not NetworkManager.is_solo_mode:
		rpc("sync_opponent_ready", my_data)
		
	_check_both_ready()

@rpc("any_peer", "call_remote")
func sync_opponent_ready(data: Array):
	opponent_units_data = data
	is_opponent_ready = true
	_log(tr("LOG_ENEMY_READY"))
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
	
	# İlk hamleyi Host (GÜNEY) yapar
	current_turn = Unit.Faction.SOUTH
	moves_left = 5
	
	_log(tr("LOG_BATTLE_STARTED"))
	_log(tr("LOG_HOST_STARTS"))
	
	CommunicationManager.update_communication(board, units)
	grid_visualizer.draw_units(units) # Artık tüm birlikler görünür
	_update_turn_ui()

# Solo Test Modu: Kuzey (Yapay/Rastgele Rakip) Dizilimi
func _start_solo_game():
	my_faction = Unit.Faction.SOUTH

	# Kuzey Ordusu (Bakır) — A-J satırları (y=0..9) - RASTGELE DAĞILIM
	var north_counts = {
		Unit.UnitType.INFANTRY: 9,
		Unit.UnitType.CAVALRY: 4,
		Unit.UnitType.FOOT_ARTILLERY: 1,
		Unit.UnitType.HORSE_ARTILLERY: 1,
		Unit.UnitType.FOOT_RELAY: 1,
		Unit.UnitType.HORSE_RELAY: 1
	}
	
	var used_positions = []
	opponent_units_data = []
	for type in north_counts.keys():
		var count = north_counts[type]
		var placed = 0
		while placed < count:
			var rx = randi() % Board.WIDTH
			var ry = randi() % 10 # 0 ile 9 arası (Kuzey bölgesi)
			var pos_str = str(rx) + "," + str(ry)
			
			if not used_positions.has(pos_str) and board.get_terrain(rx, ry) != Board.Terrain.MOUNTAIN:
				used_positions.append(pos_str)
				opponent_units_data.append({"type": type, "x": rx, "y": ry})
				placed += 1

	is_opponent_ready = true
	_start_deployment(my_faction)


# ==============================================================
# SİSTEM FONKSİYONLARI VE ETKİLEŞİM
# ==============================================================

func _log(msg: String):
	if log_label:
		log_label.text += msg + "\n"

func _update_turn_ui():
	var faction_str = tr("FACTION_NORTH") if current_turn == Unit.Faction.NORTH else tr("FACTION_SOUTH")
	var color_hex = "#D96C3C" if current_turn == Unit.Faction.NORTH else "#D4AF37"
	
	if current_state == GameState.DEPLOYMENT_NORTH:
		turn_label.text = tr("MSG_DEP_NORTH")
		end_turn_btn.visible = false
	elif current_state == GameState.DEPLOYMENT_SOUTH:
		turn_label.text = tr("MSG_DEP_SOUTH")
		end_turn_btn.visible = false
	else:
		if turn_label:
			turn_label.text = tr("MSG_TURN_INFO") % [color_hex, faction_str, moves_left]
		# Turu Bitir butonu sadece kendi turumuzda görünür
		end_turn_btn.visible = (current_state == GameState.PLAYING and current_turn == my_faction and not game_over)

func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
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
		if is_my_deployment_ready:
			return
			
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
			_log(tr("MSG_ERR_OWN_TERRITORY"))
			return
			
		var terrain = board.get_terrain(x, y)
		if terrain == Board.Terrain.MOUNTAIN:
			_log(tr("MSG_ERR_MOUNTAIN"))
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
	if current_state != GameState.PLAYING or game_over:
		return
	
	# Sadece kendi turumuzda hamle yapabiliriz
	if current_turn != my_faction:
		return
	
	if selected_unit == null:
		if clicked_unit != null:
			if clicked_unit.faction == my_faction:
				_select_unit(clicked_unit)
			else:
				_show_enemy_info(clicked_unit)
	else:
		if clicked_unit != null and clicked_unit.faction == my_faction:
			_select_unit(clicked_unit)
		elif clicked_unit != null and clicked_unit.faction != my_faction:
			_show_enemy_info(clicked_unit)
		else:
			var target_pos = Vector2(x, y)
			var valid_moves = _get_valid_moves(selected_unit)
			
			var is_valid = false
			for m in valid_moves:
				if m.x == target_pos.x and m.y == target_pos.y:
					is_valid = true
					break
			
			if is_valid:
				if NetworkManager.is_solo_mode:
					sync_move(selected_unit.grid_pos.x, selected_unit.grid_pos.y, x, y)
				else:
					rpc("sync_move", selected_unit.grid_pos.x, selected_unit.grid_pos.y, x, y)
			else:
				_clear_selection()

func _select_unit(unit: Unit):
	if not unit.is_in_communication and unit.type != Unit.UnitType.FOOT_RELAY and unit.type != Unit.UnitType.HORSE_RELAY:
		_log(tr("MSG_ERR_PARALYZED"))
		status_label.text = "MSG_UNIT_PARALYZED"
		return
		
	selected_unit = unit
	var valid_moves = _get_valid_moves(selected_unit)
	
	var type_name = "UNIT_INFANTRY"
	if unit.type == Unit.UnitType.CAVALRY: type_name = "UNIT_CAVALRY"
	elif unit.type == Unit.UnitType.FOOT_ARTILLERY: type_name = "UNIT_FOOT_ARTILLERY"
	elif unit.type == Unit.UnitType.HORSE_ARTILLERY: type_name = "UNIT_HORSE_ARTILLERY"
	elif unit.type == Unit.UnitType.FOOT_RELAY or unit.type == Unit.UnitType.HORSE_RELAY: type_name = "UNIT_FOOT_RELAY_SHORT"
	
	var current_terrain = board.get_terrain(int(unit.grid_pos.x), int(unit.grid_pos.y))
	var def_power = unit.get_defense_in_terrain(current_terrain)
	
	status_label.text = tr("MSG_UNIT_STATS") % [tr(type_name), unit.base_attack, def_power, unit.attack_range, unit.max_movement]
	
	grid_visualizer.highlight_unit(selected_unit)
	grid_visualizer.highlight_valid_moves(valid_moves)

func _clear_selection():
	selected_unit = null
	grid_visualizer.clear_highlights()
	status_label.text = "MSG_WAITING_SELECTION"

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
							var occupant = _get_unit_at(next_pos.x, next_pos.y)
							if occupant == null:
								valid_moves.append(next_pos)
								queue.append({"pos": next_pos, "steps": current.steps + 1})
							elif occupant.faction == unit.faction:
								# Dost birimden geçilebilir ama durulmaz
								queue.append({"pos": next_pos, "steps": current.steps + 1})
							# Düşman birimi → ne geçilebilir ne durulabilir
	return valid_moves

@rpc("any_peer", "call_local")
func sync_move(from_x: float, from_y: float, to_x: float, to_y: float):
	var sender_id = multiplayer.get_remote_sender_id()
	if sender_id != 0:
		var expected_faction = Unit.Faction.SOUTH if sender_id == 1 else Unit.Faction.NORTH
		if current_turn != expected_faction:
			return

	var unit = _get_unit_at(from_x, from_y)
	if unit == null: return

	_log(tr("LOG_MOVE") % [str(unit.grid_pos), str(Vector2(to_x, to_y))])
	unit.grid_pos = Vector2(to_x, to_y)

	if _check_arsenal_destruction(int(to_x), int(to_y), unit.faction, false):
		CommunicationManager.update_communication(board, units)
		grid_visualizer.draw_units(units)
		return

	_end_action()

func _check_arsenal_destruction(x: int, y: int, faction: int, is_combat: bool) -> bool:
	var terrain = board.get_terrain(x, y)

	if terrain == Board.Terrain.ARSENAL_NORTH and faction == Unit.Faction.SOUTH:
		if is_combat:
			_log(tr("LOG_ARSENAL_NORTH_DEST"))
		else:
			_log(tr("LOG_ARSENAL_NORTH_OCC"))
		board.set_terrain(x, y, Board.Terrain.PLAIN)
		return _check_victory()

	elif terrain == Board.Terrain.ARSENAL_SOUTH and faction == Unit.Faction.NORTH:
		if is_combat:
			_log(tr("LOG_ARSENAL_SOUTH_DEST"))
		else:
			_log(tr("LOG_ARSENAL_SOUTH_OCC"))
		board.set_terrain(x, y, Board.Terrain.PLAIN)
		return _check_victory()

	return false

func _end_action():
	moves_left -= 1
	_clear_selection()

	CommunicationManager.update_communication(board, units)
	grid_visualizer.draw_units(units)
	_update_turn_ui()

	if moves_left <= 0:
		_end_turn_phase()

# ==============================
# TURU BİTİR BUTONU
# ==============================
func _on_end_turn_pressed():
	if current_turn != my_faction or game_over:
		return
	if NetworkManager.is_solo_mode:
		sync_end_turn()
	else:
		rpc("sync_end_turn")

@rpc("any_peer", "call_local")
func sync_end_turn():
	var sender_id = multiplayer.get_remote_sender_id()
	if sender_id != 0:
		var expected_faction = Unit.Faction.SOUTH if sender_id == 1 else Unit.Faction.NORTH
		if current_turn != expected_faction:
			return

	_end_turn_phase()

# ==============================
# TUR SONU SAVAŞ AŞAMASI
# ==============================
func _end_turn_phase():
	if game_over:
		return

	# 1. Otomatik savaş hesaplaması
	_resolve_end_of_turn_combat()

	# 2. Zafer kontrolü (savaş sonrası)
	if _check_victory():
		return

	# 3. Tur değişimi
	_switch_turn()

func _resolve_end_of_turn_combat():
	_log(tr("LOG_AUTO_COMBAT_HEADER"))

	var results = CombatManager.resolve_all_combats(board, units, current_turn)

	if results.size() == 0:
		_log(tr("LOG_NO_COMBAT"))
		return

	# Eşzamanlı çözüm: önce tüm sonuçları hesapla, sonra uygula
	var units_to_remove = []
	var retreats_to_apply = []

	for combat in results:
		var defender = combat.defender
		var result = combat.result

		_log(tr("LOG_ATTACK_SUMMARY") % [str(defender.grid_pos), combat.total_attack, combat.defense])

		match result:
			CombatManager.CombatResult.RESISTED:
				_log(tr("LOG_RESULT_RESISTED"))
			CombatManager.CombatResult.FORCED_RETREAT:
				_log(tr("LOG_RESULT_RETREAT"))
				retreats_to_apply.append({"defender": defender, "attackers": combat.attackers})
			CombatManager.CombatResult.DESTROYED:
				_log(tr("LOG_RESULT_DESTROYED"))
				units_to_remove.append(defender)

	# Yok edilen birimleri kaldır
	var arsenal_destroyed = false
	for defender in units_to_remove:
		# Cephanelik üzerindeyse cephanelik de düşer
		var pos = defender.grid_pos
		if _check_arsenal_destruction(int(pos.x), int(pos.y), current_turn, true):
			arsenal_destroyed = true
		units.erase(defender)

	if arsenal_destroyed:
		return

	# Zorunlu çekilmeleri uygula
	for retreat in retreats_to_apply:
		if units.has(retreat.defender):  # Henüz yok edilmediyse
			_execute_forced_retreat(retreat.defender, retreat.attackers)

	# Görsel güncelleme
	CommunicationManager.update_communication(board, units)
	grid_visualizer.draw_units(units)
	_update_turn_ui()

# ==============================
# ZORUNLU ÇEKİLME (FORCED RETREAT)
# ==============================
func _execute_forced_retreat(defender: Unit, attackers: Array):
	# Saldırganların ağırlık merkezini hesapla
	var centroid = Vector2.ZERO
	for atk in attackers:
		centroid += atk.grid_pos
	centroid /= float(attackers.size())

	# Çekilme yönü: savunucudan saldırganların merkezine ters yön
	var retreat_dir = (defender.grid_pos - centroid).normalized()

	# 8 yönde en uygun boş kareyi ara (çekilme yönüne en yakın olandan başla)
	var directions = [
		Vector2(0,1), Vector2(1,0), Vector2(0,-1), Vector2(-1,0),
		Vector2(1,1), Vector2(-1,-1), Vector2(1,-1), Vector2(-1,1)
	]

	# Yönleri çekilme vektörüne yakınlığına göre sırala (en iyi yön önce)
	directions.sort_custom(func(a, b): return retreat_dir.dot(a) > retreat_dir.dot(b))

	for dir in directions:
		var target = defender.grid_pos + dir
		# Tahta sınırları
		if not board.is_valid_coord(int(target.x), int(target.y)):
			continue
		# Dağ kontrolü
		if board.get_terrain(int(target.x), int(target.y)) == Board.Terrain.MOUNTAIN:
			continue
		# Herhangi bir birim var mı? (Dost VEYA düşman — tamamen boş olmalı)
		if _get_unit_at(target.x, target.y) != null:
			continue

		# Geçerli çekilme karesi bulundu
		_log(tr("LOG_RETREAT_TO") % [str(defender.grid_pos), str(target)])
		defender.grid_pos = target
		return

	# Çekilecek yer yok — birim sıkışmış, yok edilir
	_log(tr("LOG_RETREAT_BLOCKED"))
	units.erase(defender)

# ==============================
# ZAFER KOŞULLARI
# ==============================
func _check_victory() -> bool:
	var north_arsenals = 0
	var south_arsenals = 0
	for x in range(Board.WIDTH):
		for y in range(Board.HEIGHT):
			var t = board.get_terrain(x, y)
			if t == Board.Terrain.ARSENAL_NORTH:
				north_arsenals += 1
			elif t == Board.Terrain.ARSENAL_SOUTH:
				south_arsenals += 1

	if north_arsenals == 0:
		_show_victory(Unit.Faction.SOUTH)
		return true
	if south_arsenals == 0:
		_show_victory(Unit.Faction.NORTH)
		return true
	return false

func _show_victory(winner: int):
	game_over = true
	end_turn_btn.visible = false

	var winner_name = tr("FACTION_NORTH") if winner == Unit.Faction.NORTH else tr("FACTION_SOUTH")
	var color_hex = "#D96C3C" if winner == Unit.Faction.NORTH else "#D4AF37"

	turn_label.text = tr("MSG_VICTORY") % [color_hex, winner_name]
	status_label.text = tr("MSG_VICTORY_DESC")
	_log(tr("MSG_VICTORY") % [color_hex, winner_name])

# ==============================
# DÜŞMAN BİLGİ GÖSTERİMİ
# ==============================
func _show_enemy_info(unit: Unit):
	var type_name = "UNIT_INFANTRY"
	if unit.type == Unit.UnitType.CAVALRY: type_name = "UNIT_CAVALRY"
	elif unit.type == Unit.UnitType.FOOT_ARTILLERY: type_name = "UNIT_FOOT_ARTILLERY"
	elif unit.type == Unit.UnitType.HORSE_ARTILLERY: type_name = "UNIT_HORSE_ARTILLERY"
	elif unit.type == Unit.UnitType.FOOT_RELAY or unit.type == Unit.UnitType.HORSE_RELAY: type_name = "UNIT_FOOT_RELAY_SHORT"

	var current_terrain = board.get_terrain(int(unit.grid_pos.x), int(unit.grid_pos.y))
	var def_power = unit.get_defense_in_terrain(current_terrain)

	status_label.text = "👁️ " + tr("MSG_UNIT_STATS") % [tr(type_name), unit.base_attack, def_power, unit.attack_range, unit.max_movement]

func _switch_turn():
	if current_turn == Unit.Faction.NORTH:
		current_turn = Unit.Faction.SOUTH
		_log(tr("LOG_TURN_SWITCH") % tr("FACTION_NAME_SOUTH"))
	else:
		current_turn = Unit.Faction.NORTH
		_log(tr("LOG_TURN_SWITCH") % tr("FACTION_NAME_NORTH"))
	
	# Solo modda her iki tarafı da kontrol ederiz
	if NetworkManager.is_solo_mode:
		my_faction = current_turn
	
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
