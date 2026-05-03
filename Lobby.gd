extends Control

var host_btn: Button
var join_btn: Button
var ip_input: LineEdit
var status_lbl: Label

func _ready():
	var panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.08) # Main.gd ile aynı karanlık ton
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	
	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 30)
	panel.add_child(vbox)
	
	var title = Label.new()
	title.text = "A GAME OF WAR"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	title.modulate = Color(0.8, 0.7, 0.5) # Pirinç rengi
	vbox.add_child(title)
	
	var subtitle = Label.new()
	subtitle.text = "P2P Taktiksel Savaş Ağı"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 24)
	vbox.add_child(subtitle)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_top", 50)
	margin.add_theme_constant_override("margin_left", 300)
	margin.add_theme_constant_override("margin_right", 300)
	vbox.add_child(margin)
	
	var btn_vbox = VBoxContainer.new()
	btn_vbox.add_theme_constant_override("separation", 20)
	margin.add_child(btn_vbox)
	
	host_btn = Button.new()
	host_btn.text = "OYUN KUR (Kurucu / Güney)"
	host_btn.custom_minimum_size = Vector2(0, 80)
	host_btn.add_theme_font_size_override("font_size", 28)
	host_btn.pressed.connect(_on_host_pressed)
	btn_vbox.add_child(host_btn)
	
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 15)
	btn_vbox.add_child(hbox)
	
	ip_input = LineEdit.new()
	ip_input.placeholder_text = "Kurucunun IP Adresini Girin (Örn: 192.168.1.15)"
	ip_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ip_input.custom_minimum_size = Vector2(0, 80)
	ip_input.add_theme_font_size_override("font_size", 24)
	hbox.add_child(ip_input)
	
	join_btn = Button.new()
	join_btn.text = "BAĞLAN (Katılımcı / Kuzey)"
	join_btn.custom_minimum_size = Vector2(300, 80)
	join_btn.add_theme_font_size_override("font_size", 24)
	join_btn.pressed.connect(_on_join_pressed)
	hbox.add_child(join_btn)
	
	status_lbl = Label.new()
	status_lbl.text = "Bekleniyor..."
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_lbl.add_theme_font_size_override("font_size", 20)
	status_lbl.modulate = Color(0.5, 0.5, 0.5)
	btn_vbox.add_child(status_lbl)
	
	NetworkManager.connection_established.connect(_on_connection_established)
	NetworkManager.connection_failed.connect(_on_connection_failed)

func _on_host_pressed():
	host_btn.disabled = true
	join_btn.disabled = true
	ip_input.editable = false
	status_lbl.text = "Oyun kuruldu. Karşı tarafın bağlanması bekleniyor..."
	status_lbl.modulate = Color(0.2, 0.8, 0.2)
	NetworkManager.host_game()

func _on_join_pressed():
	var ip = ip_input.text.strip_edges()
	ip = ip.replace("http://", "").replace("https://", "") # http girilirse temizle
	
	if ip == "":
		ip = "127.0.0.1" # Boşsa localhhost
	
	host_btn.disabled = true
	join_btn.disabled = true
	ip_input.editable = false
	status_lbl.text = "Bağlanılıyor: " + ip + "..."
	status_lbl.modulate = Color(0.8, 0.8, 0.2)
	NetworkManager.join_game(ip)

func _on_connection_established(_is_host):
	status_lbl.text = "BAĞLANTI BAŞARILI! Savaş alanına geçiliyor..."
	status_lbl.modulate = Color(0.2, 1.0, 0.2)
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_file("res://main.tscn")

func _on_connection_failed():
	host_btn.disabled = false
	join_btn.disabled = false
	ip_input.editable = true
	status_lbl.text = "BAĞLANTI BAŞARISIZ! IP adresini kontrol edin."
	status_lbl.modulate = Color(1.0, 0.2, 0.2)
