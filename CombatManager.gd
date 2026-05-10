class_name CombatManager
extends Node

enum CombatResult {
	RESISTED,
	FORCED_RETREAT,
	DESTROYED
}

# Debord Fark Tabanlı Savaş Formülü (BELLEK.md Kanonik Kuralları)
# Saldırı ≤ Savunma → Direnme
# Saldırı = Savunma + 1 → Zorunlu Çekilme
# Saldırı ≥ Savunma + 2 → Yok Olma
static func _resolve_by_difference(total_attack: int, defense: int) -> CombatResult:
	if total_attack >= defense + 2:
		return CombatResult.DESTROYED
	elif total_attack >= defense + 1:
		return CombatResult.FORCED_RETREAT
	else:
		return CombatResult.RESISTED

# Tur Sonu Otomatik Savaş: Aktif oyuncunun TÜM savaşlarını toplu hesapla
# Aynı düşman menzilindeki TÜM dost birimlerinin saldırı güçleri toplanır.
static func resolve_all_combats(board: Board, units: Array, attacking_faction: int) -> Array:
	var results = []

	var enemies = []
	var friendlies = []
	for u in units:
		if u.faction == attacking_faction:
			friendlies.append(u)
		else:
			enemies.append(u)

	for enemy in enemies:
		var total_attack = 0
		var attackers = []

		for friendly in friendlies:
			# Felçli birimler saldıramaz
			if not friendly.is_in_communication:
				continue
			# Saldırı gücü olmayan birimler (Röle) saldıramaz
			if friendly.base_attack == 0:
				continue

			# Menzil kontrolü (Chebyshev mesafesi — 8 yönlü)
			var dist = max(abs(friendly.grid_pos.x - enemy.grid_pos.x), abs(friendly.grid_pos.y - enemy.grid_pos.y))
			if dist <= friendly.attack_range:
				# Görüş hattı kontrolü (Dağlar ateşi keser)
				if _has_line_of_sight(board, friendly.grid_pos, enemy.grid_pos):
					var atk_terrain = board.get_terrain(int(friendly.grid_pos.x), int(friendly.grid_pos.y))
					var atk = friendly.get_attack_against(enemy.grid_pos, atk_terrain)
					total_attack += atk
					attackers.append(friendly)

		if total_attack > 0:
			var def_terrain = board.get_terrain(int(enemy.grid_pos.x), int(enemy.grid_pos.y))
			var def_power = enemy.get_defense_in_terrain(def_terrain)

			# İletişim kopukluğu (Felç) savunmayı zayıflatır
			if not enemy.is_in_communication:
				def_power = int(def_power / 2.0)
				if def_power < 1: def_power = 1

			var result = _resolve_by_difference(total_attack, def_power)

			results.append({
				"defender": enemy,
				"total_attack": total_attack,
				"defense": def_power,
				"result": result,
				"attackers": attackers
			})

	return results

# Bresenham Çizgi Algoritması ile Görüş Hattı (Line of Sight) Kontrolü
# Saldırgan ile hedef arasında dağ varsa ateş hattı kesilir → false
static func _has_line_of_sight(board: Board, from_pos: Vector2, to_pos: Vector2) -> bool:
	var x0 = int(from_pos.x)
	var y0 = int(from_pos.y)
	var x1 = int(to_pos.x)
	var y1 = int(to_pos.y)

	var dx = abs(x1 - x0)
	var dy = abs(y1 - y0)
	var sx = 1 if x0 < x1 else -1
	var sy = 1 if y0 < y1 else -1
	var err = dx - dy

	while true:
		# Başlangıç ve bitiş noktalarını kontrol etme (saldırgan ve hedef kareleri hariç)
		if not (x0 == int(from_pos.x) and y0 == int(from_pos.y)) and not (x0 == x1 and y0 == y1):
			if board.get_terrain(x0, y0) == Board.Terrain.MOUNTAIN:
				return false

		if x0 == x1 and y0 == y1:
			break

		var e2 = 2 * err
		if e2 > -dy:
			err -= dy
			x0 += sx
		if e2 < dx:
			err += dx
			y0 += sy

	return true

static func _get_unit_at(units: Array, x: float, y: float) -> Unit:
	for u in units:
		if u.grid_pos.x == x and u.grid_pos.y == y:
			return u
	return null
