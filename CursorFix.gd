extends CanvasLayer

var software_cursor: Polygon2D

func _ready():
	# Android veya iOS cihazlarda donanım imleci zaten yoktur, dokunmatik ekranlar
	# için imleç çizmeyi tamamen iptal ediyoruz.
	if OS.get_name() == "Android" or OS.get_name() == "iOS":
		return
		
	# Sahne hiyerarşisinde en üstte olması için katman sırasını yükseltiyoruz
	layer = 128
	
	# Linux/PC ortamında gizli donanım imlecini gizleyip yazılımsal imleci kuruyoruz
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	
	software_cursor = Polygon2D.new()
	software_cursor.polygon = PackedVector2Array([
		Vector2(0, 0), Vector2(16, 6), Vector2(9, 9), Vector2(6, 16)
	])
	software_cursor.color = Color(1.0, 1.0, 1.0, 1.0)
	
	var cursor_outline = Polygon2D.new()
	cursor_outline.polygon = software_cursor.polygon
	cursor_outline.color = Color(0, 0, 0, 0.5)
	cursor_outline.position = Vector2(1, 1)
	cursor_outline.z_index = -1
	software_cursor.add_child(cursor_outline)
	
	add_child(software_cursor)

func _process(_delta):
	if software_cursor:
		software_cursor.position = get_viewport().get_mouse_position()
