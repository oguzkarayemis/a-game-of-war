class_name CombatManager
extends Node

enum CombatResult {
	RESISTED,
	FORCED_RETREAT,
	DESTROYED,
	ARSENAL_DESTROYED
}

# Deterministik Zar Sistemi (1D6 Oran Tablosu)
static func resolve_combat(board: Board, units: Array, defender_pos: Vector2, attacker: Unit) -> CombatResult:
	var defender = _get_unit_at(units, defender_pos.x, defender_pos.y)
	var def_terrain = board.get_terrain(int(defender_pos.x), int(defender_pos.y))
	
	if defender == null:
		return CombatResult.RESISTED

	var attacker_terrain = board.get_terrain(int(attacker.grid_pos.x), int(attacker.grid_pos.y))
	
	# Dinamik Güç Hesaplaması
	var atk_power = attacker.get_attack_against(defender_pos, attacker_terrain)
	var def_power = defender.get_defense_in_terrain(def_terrain)
	
	# İletişim Kopukluğu (Felç) savunmayı zayıflatır
	if not defender.is_in_communication:
		def_power = int(def_power / 2.0)
		if def_power < 1: def_power = 1
		
	# Güç Oranı
	var ratio = float(atk_power) / float(def_power)
	var roll = (randi() % 6) + 1 # 1D6 Atış
	
	if ratio >= 2.0: # 2'ye 1 veya daha iyi oran
		if roll >= 2: return CombatResult.DESTROYED
		else: return CombatResult.FORCED_RETREAT
	elif ratio >= 1.0: # Birebir veya daha iyi
		if roll >= 4: return CombatResult.DESTROYED
		elif roll >= 2: return CombatResult.FORCED_RETREAT
		else: return CombatResult.RESISTED
	else: # Dezavantajlı oran (1'den küçük)
		if roll == 6: return CombatResult.FORCED_RETREAT
		return CombatResult.RESISTED

static func _get_unit_at(units: Array, x: float, y: float) -> Unit:
	for u in units:
		if u.grid_pos.x == x and u.grid_pos.y == y:
			return u
	return null
