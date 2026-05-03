class_name Board
extends Node

const WIDTH = 25
const HEIGHT = 20

enum Terrain {
	PLAIN,
	MOUNTAIN,
	PASS,
	FORTRESS,
	ARSENAL_NORTH,
	ARSENAL_SOUTH
}

var grid: Array = []

func _ready():
	_generate_static_debord_board()

# Sabit Guy Debord Haritası (1978 Orijinal Koordinatları)
func _generate_static_debord_board():
	grid.clear()
	for x in range(WIDTH):
		var column = []
		for y in range(HEIGHT):
			column.append(Terrain.PLAIN)
		grid.append(column)
		
	# --- KUZEY ORDUSU ---
	# Cephanelikler (D8 ve B15)
	set_terrain(7, 3, Terrain.ARSENAL_NORTH)  # D8  (D=3, 8=7)
	set_terrain(14, 1, Terrain.ARSENAL_NORTH) # B15 (B=1, 15=14)
	
	# Kaleler (B8, I13, H21)
	set_terrain(7, 1, Terrain.FORTRESS)  # B8  (B=1, 8=7)
	set_terrain(12, 8, Terrain.FORTRESS) # I13 (I=8, 13=12)
	set_terrain(20, 7, Terrain.FORTRESS) # H21 (H=7, 21=20)
	
	# Dağ Geçidi (F10)
	set_terrain(9, 5, Terrain.PASS) # F10 (F=5, 10=9)
	
	# Kuzey L-Şekilli Dağları (Geçidin etrafında L harfi. İletişim hatlarını kesmeyecek şekilde)
	# D8(7,3) -> I13(12,8) çapraz iletişim hattı tam geçitten (9,5) geçer. Dağlar bu hattı bloklamaz.
	set_terrain(8, 5, Terrain.MOUNTAIN)
	set_terrain(7, 5, Terrain.MOUNTAIN)
	set_terrain(6, 5, Terrain.MOUNTAIN)
	set_terrain(10, 5, Terrain.MOUNTAIN)
	set_terrain(11, 5, Terrain.MOUNTAIN)
	set_terrain(12, 5, Terrain.MOUNTAIN)
	set_terrain(8, 6, Terrain.MOUNTAIN)
	set_terrain(8, 7, Terrain.MOUNTAIN)
	set_terrain(8, 8, Terrain.MOUNTAIN)
	
	# --- GÜNEY ORDUSU ---
	# Cephanelikler (T3 ve T23)
	set_terrain(2, 19, Terrain.ARSENAL_SOUTH)  # T3  (T=19, 3=2)
	set_terrain(22, 19, Terrain.ARSENAL_SOUTH) # T23 (T=19, 23=22)
	
	# Kaleler (M3, L15, O23)
	set_terrain(2, 12, Terrain.FORTRESS)  # M3  (M=12, 3=2)
	set_terrain(14, 11, Terrain.FORTRESS) # L15 (L=11, 15=14)
	set_terrain(22, 14, Terrain.FORTRESS) # O23 (O=14, 23=22)
	
	# Dağ Geçidi (N10)
	set_terrain(9, 13, Terrain.PASS) # N10 (N=13, 10=9)
	
	# Güney L-Şekilli Dağları
	set_terrain(8, 13, Terrain.MOUNTAIN)
	set_terrain(7, 13, Terrain.MOUNTAIN)
	set_terrain(6, 13, Terrain.MOUNTAIN)
	set_terrain(10, 13, Terrain.MOUNTAIN)
	set_terrain(11, 13, Terrain.MOUNTAIN)
	set_terrain(12, 13, Terrain.MOUNTAIN)
	set_terrain(10, 14, Terrain.MOUNTAIN)
	set_terrain(10, 15, Terrain.MOUNTAIN)
	set_terrain(10, 16, Terrain.MOUNTAIN)

func is_valid_coord(x: int, y: int) -> bool:
	return x >= 0 and x < WIDTH and y >= 0 and y < HEIGHT

func get_terrain(x: int, y: int) -> int:
	if is_valid_coord(x, y):
		return grid[x][y]
	return Terrain.MOUNTAIN 

func set_terrain(x: int, y: int, terrain: int):
	if is_valid_coord(x, y):
		grid[x][y] = terrain
