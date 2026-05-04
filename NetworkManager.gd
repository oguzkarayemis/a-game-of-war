extends Node

const PORT = 7777
var peer = ENetMultiplayerPeer.new()

signal connection_established(is_host: bool)
signal connection_failed
signal opponent_disconnected

var is_host := false

func host_game():
	var err = peer.create_server(PORT, 2)
	if err != OK:
		print("Sunucu oluşturulamadı! Hata: ", err)
		return
		
	multiplayer.multiplayer_peer = peer
	is_host = true
	
	peer.peer_connected.connect(_on_peer_connected)
	peer.peer_disconnected.connect(_on_peer_disconnected)
	
	print("Sunucu kuruldu, bekleniyor...")

func join_game(ip: String):
	var err = peer.create_client(ip, PORT)
	if err != OK:
		print("İstemci oluşturulamadı! Hata: ", err)
		connection_failed.emit()
		return
		
	multiplayer.multiplayer_peer = peer
	is_host = false
	
	multiplayer.connected_to_server.connect(_on_connected_ok)
	multiplayer.connection_failed.connect(_on_connected_fail)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	
	print("Bağlanılıyor: " + ip)

func _on_peer_connected(id):
	print("Rakip bağlandı! ID: ", id)
	connection_established.emit(true)

func _on_peer_disconnected(_id):
	opponent_disconnected.emit()

func _on_connected_ok():
	print("Sunucuya bağlanıldı!")
	connection_established.emit(false)

func _on_connected_fail():
	print("Bağlantı başarısız!")
	connection_failed.emit()

func _on_server_disconnected():
	print("Sunucu koptu!")
	opponent_disconnected.emit()

func change_language(language_code: String):
	TranslationServer.set_locale(language_code)
