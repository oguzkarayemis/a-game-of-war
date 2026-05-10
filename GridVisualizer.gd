class_name GridVisualizer
extends Node3D

const TILE_SIZE = 2.0 
var board: Board

var units_node: Node3D
var highlights_node: Node3D
var lines_node: Node3D

func initialize(_board: Board):
	self.board = _board
	units_node = Node3D.new()
	add_child(units_node)
	highlights_node = Node3D.new()
	add_child(highlights_node)
	lines_node = Node3D.new()
	add_child(lines_node)
	_draw_grid()
	_draw_coordinates()

func _draw_grid():
	for x in range(Board.WIDTH):
		for y in range(Board.HEIGHT):
			var terrain = board.get_terrain(x, y)
			_create_tile(x, y, terrain)

func _create_tile(x: int, y: int, terrain_type: int):
	var node = Node3D.new()
	var pos_x = (x - Board.WIDTH / 2.0) * TILE_SIZE
	var pos_z = (y - Board.HEIGHT / 2.0) * TILE_SIZE
	node.position = Vector3(pos_x, 0, pos_z)
	add_child(node)
	
	# Orijinal Maket: Zemin tamamen krom / gümüş ayna kareleri (aralarında siyah boşluk)
	var floor_mesh = MeshInstance3D.new()
	var f_box = BoxMesh.new()
	f_box.size = Vector3(TILE_SIZE * 0.92, 0.2, TILE_SIZE * 0.92) # Aradaki siyah grid boşluğu genişledi
	var f_mat = StandardMaterial3D.new()
	f_mat.albedo_color = Color(0.12, 0.12, 0.15) # Koyu Obsidyen / Antrasit Metal
	f_mat.metallic = 0.4 # OpenGL kararmasını engellemek için düşürüldü
	f_mat.roughness = 0.4 # Işığı daha iyi yaysın diye artırıldı
	floor_mesh.mesh = f_box
	floor_mesh.material_override = f_mat
	floor_mesh.position.y = 0.1
	node.add_child(floor_mesh)

	# TARAFLAR İÇİN FİZİKSEL MATERYALLER (Machined Metal)
	var north_mat = StandardMaterial3D.new()
	north_mat.albedo_color = Color(0.85, 0.88, 0.9) # Saf Alüminyum / Gümüş Döküm
	north_mat.metallic = 1.0
	north_mat.roughness = 0.25 # Hafif mat fırçalanmış gümüş
	
	var south_mat = StandardMaterial3D.new()
	south_mat.albedo_color = Color(0.75, 0.65, 0.2) # Sarı Pirinç / Altın
	south_mat.metallic = 1.0
	south_mat.roughness = 0.3
	
	match terrain_type:
		Board.Terrain.MOUNTAIN:
			# Gerçekçi, çok yüksek ve keskin dağ zirveleri
			var m_node = Node3D.new()
			
			# Ana zirve
			var peak = MeshInstance3D.new()
			var pm = PrismMesh.new()
			pm.size = Vector3(TILE_SIZE * 0.9, 3.5 + randf(), TILE_SIZE * 0.9)
			var m_mat = StandardMaterial3D.new()
			m_mat.albedo_color = Color(0.8, 0.85, 0.9)
			m_mat.metallic = 0.9
			m_mat.roughness = 0.35
			peak.mesh = pm
			peak.material_override = m_mat
			peak.position.y = pm.size.y / 2.0 + 0.2
			m_node.add_child(peak)
			
			# Yan kayalıklar
			for i in range(2):
				var m_inst = MeshInstance3D.new()
				var m_prism = PrismMesh.new()
				m_prism.size = Vector3(TILE_SIZE * 0.6, 1.5 + randf()*1.5, TILE_SIZE * 0.6)
				m_inst.mesh = m_prism
				m_inst.material_override = m_mat
				m_inst.position.y = m_prism.size.y / 2.0 + 0.2
				m_inst.position.x = (randf() - 0.5) * 0.8
				m_inst.position.z = (randf() - 0.5) * 0.8
				m_inst.rotation_degrees.y = randf() * 180.0
				m_node.add_child(m_inst)
			node.add_child(m_node)
				
		Board.Terrain.PASS:
			pass # Geçit düz krom kalır, devasa dağların arasında çok daha belirgin olur.
			
		Board.Terrain.FORTRESS:
			# Yüksek ve görkemli Kale Sütunu
			var fort = CSGCombiner3D.new()
			fort.position.y = 0.2
			
			var base = CSGCylinder3D.new()
			base.sides = 8 # Sekizgen taban
			base.height = 2.4 # Gövde uzatıldı
			base.radius = TILE_SIZE * 0.4
			base.position.y = 1.2
			fort.add_child(base)
			
			var inner_hole = CSGCylinder3D.new()
			inner_hole.sides = 8
			inner_hole.height = 0.5
			inner_hole.radius = TILE_SIZE * 0.3
			inner_hole.position.y = 2.4 - 0.25 # Tepeye oyuk
			inner_hole.operation = CSGShape3D.OPERATION_SUBTRACTION
			fort.add_child(inner_hole)
			
			var cut1 = CSGBox3D.new()
			cut1.size = Vector3(TILE_SIZE, 0.5, 0.2)
			cut1.position.y = 2.4 - 0.25
			cut1.operation = CSGShape3D.OPERATION_SUBTRACTION
			fort.add_child(cut1)
			
			var cut2 = CSGBox3D.new()
			cut2.size = Vector3(0.2, 0.5, TILE_SIZE)
			cut2.position.y = 2.4 - 0.25
			cut2.operation = CSGShape3D.OPERATION_SUBTRACTION
			fort.add_child(cut2)
			
			var mat = StandardMaterial3D.new()
			mat.albedo_color = Color(0.7, 0.7, 0.75) 
			mat.metallic = 0.8
			mat.roughness = 0.5
			fort.material_override = mat
			node.add_child(fort)
			
		Board.Terrain.ARSENAL_NORTH, Board.Terrain.ARSENAL_SOUTH:
			# Dolgun 'Warehouse' (Depo/Karargah) Formu
			var ars = Node3D.new()
			var mat = north_mat if terrain_type == Board.Terrain.ARSENAL_NORTH else south_mat
			
			var body = MeshInstance3D.new()
			var b_box = BoxMesh.new()
			b_box.size = Vector3(TILE_SIZE * 0.8, 1.2, TILE_SIZE * 0.8)
			body.mesh = b_box
			body.material_override = mat
			body.position.y = 0.8 # 0.2 (zemin) + 0.6 (yarı boy) = 0.8
			ars.add_child(body)
			
			var roof = MeshInstance3D.new()
			var rm = PrismMesh.new()
			rm.size = Vector3(TILE_SIZE * 0.85, 0.6, TILE_SIZE * 0.85)
			roof.mesh = rm
			roof.material_override = mat
			roof.position.y = 1.7 # 1.4 (gövde üstü) + 0.3 (çatı yarı)
			ars.add_child(roof)
			
			node.add_child(ars)

func _draw_coordinates():
	var letters = ["A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T"]
	
	# Sol kenar (Harfler, Y=0..19, Z ekseni boyunca)
	for y in range(Board.HEIGHT):
		var lbl = Label3D.new()
		lbl.text = letters[y]
		lbl.pixel_size = 0.025
		lbl.modulate = Color(0.8, 0.7, 0.5) # Pirinç/Altın sarısı
		lbl.outline_modulate = Color(0,0,0, 0.8)
		lbl.outline_size = 2
		lbl.font_size = 32
		lbl.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		lbl.rotation_degrees = Vector3(-90, 0, 0) # Zemine yatık kazınmış gibi
		
		# Sol kenarın biraz dışına (Grid'in soluna)
		var pos_x = (-1.0 - Board.WIDTH / 2.0) * TILE_SIZE
		var pos_z = (y - Board.HEIGHT / 2.0) * TILE_SIZE
		lbl.position = Vector3(pos_x, 0.15, pos_z)
		add_child(lbl)
		
	# Alt kenar (Rakamlar, X=0..24, X ekseni boyunca)
	for x in range(Board.WIDTH):
		var lbl = Label3D.new()
		lbl.text = str(x + 1)
		lbl.pixel_size = 0.02
		lbl.modulate = Color(0.8, 0.7, 0.5)
		lbl.outline_modulate = Color(0,0,0, 0.8)
		lbl.outline_size = 2
		lbl.font_size = 28
		lbl.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		lbl.rotation_degrees = Vector3(-90, 0, 0)
		
		# Alt kenarın dışına (Grid'in altına, oyuncuya en yakın taraf)
		var pos_x = (x - Board.WIDTH / 2.0) * TILE_SIZE
		var pos_z = (Board.HEIGHT + 0.2 - Board.HEIGHT / 2.0) * TILE_SIZE
		lbl.position = Vector3(pos_x, 0.15, pos_z)
		add_child(lbl)

func draw_units(units: Array, visible_faction: int = -1):
	for child in units_node.get_children():
		child.queue_free()
		
	var north_mat = StandardMaterial3D.new()
	north_mat.albedo_color = Color(0.85, 0.88, 0.9) # Gümüş/Alüminyum
	north_mat.metallic = 1.0
	north_mat.roughness = 0.25
	
	var south_mat = StandardMaterial3D.new()
	south_mat.albedo_color = Color(0.75, 0.65, 0.2) # Sarı Pirinç
	south_mat.metallic = 1.0
	south_mat.roughness = 0.3
		
	for u in units:
		if visible_faction != -1 and u.faction != visible_faction:
			continue
			
		var unit_node = Node3D.new()
		var material = north_mat if u.faction == Unit.Faction.NORTH else south_mat
		
		if not u.is_in_communication:
			material = material.duplicate()
			material.albedo_color = material.albedo_color.darkened(0.5)
			material.metallic = 0.5
			material.roughness = 0.7 # Kararmış metal
		
		# 1. TABAN (YAYA = Kare, ATLI = Üçgen)
		var is_horse = (u.type == Unit.UnitType.CAVALRY or u.type == Unit.UnitType.HORSE_ARTILLERY or u.type == Unit.UnitType.HORSE_RELAY)
		var base = MeshInstance3D.new()
		
		if is_horse:
			var bm = CylinderMesh.new()
			bm.radial_segments = 3 # Üçgen/Kama Taban
			bm.height = 0.4
			bm.top_radius = 0.7
			bm.bottom_radius = 0.7
			base.mesh = bm
			# Kuzey (+Z yönüne hareket eder), Güney (-Z yönüne hareket eder)
			base.rotation_degrees.y = -90 if u.faction == Unit.Faction.NORTH else 90
		else:
			var bm = BoxMesh.new() # Kare Taban
			bm.size = Vector3(1.1, 0.4, 1.1)
			base.mesh = bm
			
		base.material_override = material
		base.position.y = 0.4
		unit_node.add_child(base)
		
		# 2. SÜTUN/GÖVDE (Sınıfı Belirler)
		if u.type == Unit.UnitType.INFANTRY or u.type == Unit.UnitType.CAVALRY:
			# Düz uzun çivi (Piyade/Süvari)
			var pin = MeshInstance3D.new()
			var pm = CylinderMesh.new()
			pm.height = 1.4
			pm.top_radius = 0.08
			pm.bottom_radius = 0.08
			pin.mesh = pm
			pin.material_override = material
			pin.position.y = 1.3
			unit_node.add_child(pin)
			
		elif u.type == Unit.UnitType.FOOT_ARTILLERY or u.type == Unit.UnitType.HORSE_ARTILLERY:
			var column = MeshInstance3D.new()
			var cm = BoxMesh.new()
			cm.size = Vector3(0.4, 0.6, 0.4)
			column.mesh = cm
			column.material_override = material
			column.position.y = 0.9 
			unit_node.add_child(column)
			
			var barrel = MeshInstance3D.new()
			var brm = CylinderMesh.new() # Yatay Silindir Namlu
			brm.height = 1.2
			brm.top_radius = 0.18
			brm.bottom_radius = 0.18
			barrel.mesh = brm
			barrel.material_override = material
			# Z eksenine (Kuzey/Güney) bakacak şekilde yatırıyoruz
			barrel.rotation_degrees = Vector3(90, 0, 0) 
			barrel.position.y = 1.3
			unit_node.add_child(barrel)
			
		elif u.type == Unit.UnitType.FOOT_RELAY or u.type == Unit.UnitType.HORSE_RELAY:
			var tower = MeshInstance3D.new()
			var tm = CylinderMesh.new()
			tm.radial_segments = 8
			tm.height = 1.6
			tm.top_radius = 0.15
			tm.bottom_radius = 0.3
			tower.mesh = tm
			tower.material_override = material
			tower.position.y = 1.4
			unit_node.add_child(tower)
		
		var pos_x = (u.grid_pos.x - Board.WIDTH / 2.0) * TILE_SIZE
		var pos_z = (u.grid_pos.y - Board.HEIGHT / 2.0) * TILE_SIZE
		var base_y = _get_terrain_surface_height(int(u.grid_pos.x), int(u.grid_pos.y))
		
		unit_node.position = Vector3(pos_x, base_y, pos_z)
		units_node.add_child(unit_node)
		
	# İletişim ağını çiz
	_draw_communication_lines(visible_faction)

func _get_terrain_surface_height(x: int, y: int) -> float:
	var terrain = board.get_terrain(x, y)
	if terrain == Board.Terrain.MOUNTAIN: return 3.5 
	elif terrain == Board.Terrain.FORTRESS: return 2.6 # 2.4 gövde + 0.2 taban
	elif terrain == Board.Terrain.ARSENAL_NORTH or terrain == Board.Terrain.ARSENAL_SOUTH: return 2.0 # 1.2 gövde + 0.6 çatı + 0.2 taban
	return 0.0

func _draw_communication_lines(visible_faction: int):
	for child in lines_node.get_children():
		child.queue_free()
		
	for line in CommunicationManager.active_lines:
		if visible_faction != -1 and line.faction != visible_faction:
			continue
			
		var start_grid = line.start
		var end_grid = line.end
		
		var start_x = (start_grid.x - Board.WIDTH / 2.0) * TILE_SIZE
		var start_z = (start_grid.y - Board.HEIGHT / 2.0) * TILE_SIZE
		var end_x = (end_grid.x - Board.WIDTH / 2.0) * TILE_SIZE
		var end_z = (end_grid.y - Board.HEIGHT / 2.0) * TILE_SIZE
		
		var base_y = 0.3
		var start_pos = Vector3(start_x, base_y, start_z) 
		var end_pos = Vector3(end_x, base_y, end_z)
		
		var length = start_pos.distance_to(end_pos)
		if length <= 0.1: continue
		
		var mesh_inst = MeshInstance3D.new()
		var mesh = BoxMesh.new() 
		mesh.size = Vector3(0.06, 0.02, length) 
		
		var mat = StandardMaterial3D.new()
		if line.faction == Unit.Faction.NORTH:
			mat.albedo_color = Color(0.2, 0.7, 1.0) # Buz Mavisi
			mat.emission = Color(0.2, 0.7, 1.0) * 2.5
		else:
			mat.albedo_color = Color(1.0, 0.6, 0.2) # Altın
			mat.emission = Color(1.0, 0.6, 0.2) * 2.5
			
		mat.emission_enabled = true
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color.a = 0.6
		
		mesh_inst.mesh = mesh
		mesh_inst.material_override = mat
		
		var mid_pos = (start_pos + end_pos) / 2.0
		mesh_inst.position = mid_pos
		mesh_inst.look_at_from_position(mid_pos, end_pos, Vector3.UP)
		
		lines_node.add_child(mesh_inst)

func highlight_unit(unit: Unit):
	clear_highlights()
	var x = int(unit.grid_pos.x)
	var y = int(unit.grid_pos.y)
	var pos_x = (x - Board.WIDTH / 2.0) * TILE_SIZE
	var pos_z = (y - Board.HEIGHT / 2.0) * TILE_SIZE
	var base_y = _get_terrain_surface_height(x, y)
	
	var highlight = MeshInstance3D.new()
	var mesh = CylinderMesh.new()
	mesh.radial_segments = 16 
	mesh.height = 0.1
	mesh.top_radius = 1.2
	mesh.bottom_radius = 1.2
	
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.8, 0.8, 0.8)
	mat.emission_enabled = true
	mat.emission = Color(0.8, 0.8, 0.8) * 4.0 
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a = 0.5
	
	highlight.mesh = mesh
	highlight.material_override = mat
	highlight.position = Vector3(pos_x, base_y + 0.22, pos_z)
	highlights_node.add_child(highlight)

func highlight_valid_moves(moves: Array):
	for move in moves:
		var x = int(move.x)
		var y = int(move.y)
		var pos_x = (x - Board.WIDTH / 2.0) * TILE_SIZE
		var pos_z = (y - Board.HEIGHT / 2.0) * TILE_SIZE
		var base_y = _get_terrain_surface_height(x, y)
		
		var highlight = MeshInstance3D.new()
		var mesh = BoxMesh.new()
		mesh.size = Vector3(TILE_SIZE * 0.9, 0.05, TILE_SIZE * 0.9)
		
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.3, 0.6, 0.9)
		mat.emission_enabled = true
		mat.emission = Color(0.3, 0.6, 0.9) * 2.0 
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color.a = 0.3
		
		highlight.mesh = mesh
		highlight.material_override = mat
		highlight.position = Vector3(pos_x, base_y + 0.22, pos_z)
		highlights_node.add_child(highlight)

func clear_highlights():
	for child in highlights_node.get_children():
		child.queue_free()
