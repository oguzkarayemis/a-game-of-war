class_name CommunicationManager
extends Node

# 8 yön vektörü (Dikey, Yatay, Çapraz)
const DIRECTIONS = [
	Vector2(0, -1), Vector2(1, -1), Vector2(1, 0), Vector2(1, 1),
	Vector2(0, 1), Vector2(-1, 1), Vector2(-1, 0), Vector2(-1, -1)
]

static var active_lines: Array = []

# Oyun motoru her tur veya her hareket sonrası bu fonksiyonu çağırarak
# tüm birimlerin iletişim ağındaki durumunu günceller.
static func update_communication(board: Board, units: Array):
	active_lines.clear()
	
	# 1. Adım: Tüm birimlerin iletişimini kes (Sıfırla)
	for unit in units:
		unit.is_in_communication = false
		
	# 2. Adım: Her iki taraf için ağları baştan hesapla
	_calculate_faction_communication(board, units, Unit.Faction.NORTH)
	_calculate_faction_communication(board, units, Unit.Faction.SOUTH)

static func _calculate_faction_communication(board: Board, units: Array, faction: int):
	var connected_units = []
	var relay_queue = []
	
	# --- AŞAMA 1: Doğrudan İletişim (Cephaneliklerden Yayılan Hatlar) ---
	var arsenals = _get_arsenal_positions(board, faction)
	for arsenal_pos in arsenals:
		var found_units = _cast_communication_lines(board, units, faction, arsenal_pos)
		for u in found_units:
			if not connected_units.has(u):
				connected_units.append(u)
				if u.type == Unit.UnitType.FOOT_RELAY or u.type == Unit.UnitType.HORSE_RELAY:
					relay_queue.append(u)

	# --- AŞAMA 2: Röle (İletişim) Birimleri Üzerinden Yansıma ---
	# Eğer bir röle birimi ağa bağlandıysa, o da 8 yöne hat yaymaya başlar (BFS)
	while relay_queue.size() > 0:
		var current_relay = relay_queue.pop_front()
		var found_units = _cast_communication_lines(board, units, faction, current_relay.grid_pos)
		for u in found_units:
			if not connected_units.has(u):
				connected_units.append(u)
				if u.type == Unit.UnitType.FOOT_RELAY or u.type == Unit.UnitType.HORSE_RELAY:
					relay_queue.append(u)
					
	# --- AŞAMA 3: Dolaylı İletişim (Komşuluk) ---
	# Doğrudan veya röle ile ağa bağlanan birliklerin komşuları da (8 yön) ağa katılır.
	# Bu zincirleme etki yaratır (Birbirine değen ordular ağda kalır).
	var indirect_queue = connected_units.duplicate()
	while indirect_queue.size() > 0:
		var current_unit = indirect_queue.pop_front()
		current_unit.is_in_communication = true # Ağa bağlı olduğunu işaretle
		
		# Komşuları bul
		var neighbors = _get_adjacent_friendly_units(current_unit.grid_pos, units, faction)
		for neighbor in neighbors:
			if not connected_units.has(neighbor):
				connected_units.append(neighbor)
				indirect_queue.append(neighbor) # Yeni eklenen komşu da kendi komşularına ağ sağlayabilir
				neighbor.is_in_communication = true

# Belirli bir noktadan (Cephanelik veya Röle) 8 yöne Raycasting (Işın) atarak iletişim hattı çeker
static func _cast_communication_lines(board: Board, units: Array, faction: int, start_pos: Vector2) -> Array:
	var found = []
	for dir in DIRECTIONS:
		var current_pos = start_pos + dir
		var end_pos = start_pos
		
		while board.is_valid_coord(int(current_pos.x), int(current_pos.y)):
			# GEM Kuralı: Dağ iletişim hattını tamamen keser
			if board.get_terrain(int(current_pos.x), int(current_pos.y)) == Board.Terrain.MOUNTAIN:
				break
				
			# Bu karede bir birim var mı?
			var unit_at_pos = _get_unit_at(current_pos, units)
			if unit_at_pos != null:
				if unit_at_pos.faction == faction:
					# Dost birime hat ulaştı
					if not found.has(unit_at_pos):
						found.append(unit_at_pos)
					# Not: Hat dost birimin içinden geçip devam eder
				else:
					# KURAL 131: Düşman iletişim hatlarını kesemez. 
					# Bu yüzden break komutu kaldırıldı, hat düşmanın içinden/altından geçmeye devam eder.
					pass
			
			end_pos = current_pos
			current_pos += dir
			
		if end_pos != start_pos:
			active_lines.append({"start": start_pos, "end": end_pos, "faction": faction})
			
	return found

# Belirli bir fraksiyonun cephanelik (Arsenal) koordinatlarını bulur
static func _get_arsenal_positions(board: Board, faction: int) -> Array:
	var positions = []
	var target_terrain = Board.Terrain.ARSENAL_NORTH if faction == Unit.Faction.NORTH else Board.Terrain.ARSENAL_SOUTH
	
	for x in range(Board.WIDTH):
		for y in range(Board.HEIGHT):
			if board.get_terrain(x, y) == target_terrain:
				positions.append(Vector2(x, y))
	return positions

# Belirli bir koordinattaki birimi döndürür
static func _get_unit_at(pos: Vector2, units: Array) -> Unit:
	for u in units:
		if u.grid_pos == pos:
			return u
	return null

# Belirli bir koordinatın 8 yönündeki dost birlikleri döndürür
static func _get_adjacent_friendly_units(pos: Vector2, units: Array, faction: int) -> Array:
	var adjacent = []
	for dir in DIRECTIONS:
		var check_pos = pos + dir
		var u = _get_unit_at(check_pos, units)
		if u != null and u.faction == faction:
			adjacent.append(u)
	return adjacent
