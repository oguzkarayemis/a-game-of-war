class_name Unit
extends Resource

enum Faction { NORTH, SOUTH }
enum UnitType {
	INFANTRY,
	CAVALRY,
	FOOT_ARTILLERY,
	HORSE_ARTILLERY,
	FOOT_RELAY,
	HORSE_RELAY
}

var faction: int
var type: int
var grid_pos: Vector2
var is_in_communication: bool = true

# TEMEL İSTATİSTİKLER (Debord Kuralları)
var base_attack: int
var base_defense: int
var attack_range: int
var max_movement: int

func initialize(_faction: int, _type: int, x: int, y: int):
	faction = _faction
	type = _type
	grid_pos = Vector2(x, y)
	
	match type:
		UnitType.INFANTRY:
			base_attack = 4
			base_defense = 6
			attack_range = 2
			max_movement = 1
		UnitType.CAVALRY:
			base_attack = 4 # Menzilli saldırı 4'tür. Hedefe bitişikse (Hücum) 7 olur.
			base_defense = 5
			attack_range = 2
			max_movement = 2
		UnitType.FOOT_ARTILLERY:
			base_attack = 5
			base_defense = 8
			attack_range = 3
			max_movement = 1
		UnitType.HORSE_ARTILLERY:
			base_attack = 5
			base_defense = 8
			attack_range = 3
			max_movement = 2
		UnitType.FOOT_RELAY:
			base_attack = 0
			base_defense = 1
			attack_range = 2
			max_movement = 1
		UnitType.HORSE_RELAY:
			base_attack = 0
			base_defense = 1
			attack_range = 2
			max_movement = 2

# Topografik Savunma Bonusu
func get_defense_in_terrain(terrain: int) -> int:
	match type:
		UnitType.INFANTRY:
			if terrain == Board.Terrain.FORTRESS: return 10
			if terrain == Board.Terrain.PASS: return 8
			return 6
		UnitType.FOOT_ARTILLERY, UnitType.HORSE_ARTILLERY:
			if terrain == Board.Terrain.FORTRESS: return 12
			if terrain == Board.Terrain.PASS: return 10
			return 8
		UnitType.CAVALRY:
			# Süvari dağ geçidinde veya kalede savunma bonusu almaz!
			return 5
		_:
			return base_defense

# Hücum Saldırısı Mantığı (Süvari Şoku)
func get_attack_against(target_pos: Vector2, current_terrain: int) -> int:
	if type == UnitType.CAVALRY:
		# Kaledeyken hücum yapamaz
		if current_terrain == Board.Terrain.FORTRESS:
			return 4
			
		# Düşmanla komşuysa (Yatay, dikey veya çapraz - mesafe 1) Hücum 7'dir
		var dist_x = abs(target_pos.x - grid_pos.x)
		var dist_y = abs(target_pos.y - grid_pos.y)
		if max(dist_x, dist_y) == 1:
			return 7
		return 4 # Uzaktan yaya saldırısı
	
	return base_attack

# Gets a unit at a specific grid position from an array of units
static func get_unit_at(pos: Vector2, units: Array) -> Unit:
	for u in units:
		if u.grid_pos.x == pos.x and u.grid_pos.y == pos.y:
			return u
	return null
