extends Control

var host_btn: Button
var join_btn: Button
var code_input: LineEdit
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
	title.text = "LOBBY_TITLE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	title.modulate = Color(0.8, 0.7, 0.5) # Pirinç rengi
	vbox.add_child(title)
	
	var subtitle = Label.new()
	subtitle.text = "LOBBY_SUBTITLE"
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
	host_btn.text = "BTN_HOST"
	host_btn.custom_minimum_size = Vector2(0, 80)
	host_btn.add_theme_font_size_override("font_size", 28)
	host_btn.pressed.connect(_on_host_pressed)
	btn_vbox.add_child(host_btn)
	
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 15)
	btn_vbox.add_child(hbox)
	
	code_input = LineEdit.new()
	code_input.placeholder_text = tr("IP_PLACEHOLDER")
	code_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	code_input.custom_minimum_size = Vector2(0, 80)
	code_input.add_theme_font_size_override("font_size", 24)
	code_input.max_length = 4
	code_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	hbox.add_child(code_input)
	
	join_btn = Button.new()
	join_btn.text = "BTN_JOIN"
	join_btn.custom_minimum_size = Vector2(300, 80)
	join_btn.add_theme_font_size_override("font_size", 24)
	join_btn.pressed.connect(_on_join_pressed)
	hbox.add_child(join_btn)
	
	status_lbl = Label.new()
	status_lbl.text = "MSG_WAITING"
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_lbl.add_theme_font_size_override("font_size", 20)
	status_lbl.modulate = Color(0.5, 0.5, 0.5)
	btn_vbox.add_child(status_lbl)
	
	NetworkManager.connection_established.connect(_on_connection_established)
	NetworkManager.connection_failed.connect(_on_connection_failed)
	NetworkManager.room_code_generated.connect(_on_room_code_generated)
	
	var lang_box = HBoxContainer.new()
	lang_box.alignment = BoxContainer.ALIGNMENT_CENTER
	lang_box.add_theme_constant_override("separation", 10)
	btn_vbox.add_child(lang_box)
	
	var lang_lbl = Label.new()
	lang_lbl.text = "Language: "
	lang_lbl.add_theme_font_size_override("font_size", 16)
	lang_box.add_child(lang_lbl)
	
	var lang_btn = OptionButton.new()
	lang_btn.add_item("English", 0)
	lang_btn.add_item("Türkçe", 1)
	lang_btn.add_item("Français", 2)
	
	# Set current selection based on OS language if possible, else English
	var os_locale = TranslationServer.get_locale()
	if os_locale.begins_with("tr"):
		lang_btn.select(1)
		_on_language_selected(1)
	elif os_locale.begins_with("fr"):
		lang_btn.select(2)
		_on_language_selected(2)
	else:
		lang_btn.select(0)
		_on_language_selected(0)
		
	lang_btn.item_selected.connect(_on_language_selected)
	lang_box.add_child(lang_btn)
	
	btn_vbox.add_child(HSeparator.new())
	
	# Solo Test Butonu
	var solo_btn = Button.new()
	solo_btn.text = "BTN_SOLO_TEST"
	solo_btn.custom_minimum_size = Vector2(0, 50)
	solo_btn.add_theme_font_size_override("font_size", 18)
	solo_btn.modulate = Color(0.6, 0.6, 0.7)
	solo_btn.pressed.connect(_on_solo_pressed)
	btn_vbox.add_child(solo_btn)
	
	# Geliştirici Kredisi
	var dev_lbl = Label.new()
	dev_lbl.text = "LOBBY_DEVELOPER"
	dev_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dev_lbl.add_theme_font_size_override("font_size", 14)
	dev_lbl.modulate = Color(0.45, 0.45, 0.5)
	btn_vbox.add_child(dev_lbl)

func _on_language_selected(index: int):
	if index == 0:
		NetworkManager.change_language("en")
	elif index == 1:
		NetworkManager.change_language("tr")
	elif index == 2:
		NetworkManager.change_language("fr")
	
	# Placeholder text manually update since it's not auto-translated like text
	code_input.placeholder_text = tr("IP_PLACEHOLDER")


func _on_host_pressed():
	host_btn.disabled = true
	join_btn.disabled = true
	code_input.editable = false
	status_lbl.text = tr("MSG_CONNECTING")
	status_lbl.modulate = Color(0.8, 0.8, 0.2)
	NetworkManager.host_game()

func _on_room_code_generated(code: String):
	status_lbl.text = tr("MSG_HOST_WAITING") % code
	status_lbl.modulate = Color(0.2, 0.8, 0.2)

func _on_join_pressed():
	var code = code_input.text.strip_edges().to_upper()
	if code.length() == 0:
		status_lbl.text = tr("MSG_CONN_FAILED")
		status_lbl.modulate = Color(1.0, 0.2, 0.2)
		return
		
	host_btn.disabled = true
	join_btn.disabled = true
	code_input.editable = false
	status_lbl.text = tr("MSG_CONNECTING")
	status_lbl.modulate = Color(0.8, 0.8, 0.2)
	NetworkManager.join_game(code)

func _on_connection_established(_is_host):
	status_lbl.text = "MSG_CONNECTED"
	status_lbl.modulate = Color(0.2, 1.0, 0.2)
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_file("res://main.tscn")

func _on_connection_failed():
	host_btn.disabled = false
	join_btn.disabled = false
	code_input.editable = true
	status_lbl.text = "MSG_CONN_FAILED"
	status_lbl.modulate = Color(1.0, 0.2, 0.2)

func _on_solo_pressed():
	NetworkManager.is_solo_mode = true
	NetworkManager.is_host = true
	get_tree().change_scene_to_file("res://main.tscn")
