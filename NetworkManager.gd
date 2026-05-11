extends Node

# WebRTC and Signaling Server config
const SIGNALING_SERVER_URL = "wss://a-game-of-war-signaling-server.onrender.com"
var ws: WebSocketPeer = WebSocketPeer.new()
var rtc_mp: WebRTCMultiplayerPeer = WebRTCMultiplayerPeer.new()
var peers = {}

signal connection_established(is_host: bool)
signal connection_failed
signal opponent_disconnected
signal room_code_generated(code: String)

var is_host := false
var is_solo_mode := false
var is_connecting := false
var is_connected_to_signaling := false
var my_room_code := ""
var target_room_code := ""

func _ready():
	multiplayer.connected_to_server.connect(_on_connected_ok)
	multiplayer.connection_failed.connect(_on_connected_fail)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)

func _process(_delta):
	ws.poll()
	var state = ws.get_ready_state()
	
	if state == WebSocketPeer.STATE_OPEN:
		if is_connecting:
			is_connecting = false
			is_connected_to_signaling = true
			if is_host:
				_send_ws_message({"type": "create_room"})
			else:
				_send_ws_message({"type": "join_room", "code": target_room_code})
				
		while ws.get_available_packet_count():
			var packet = ws.get_packet()
			var msg_str = packet.get_string_from_utf8()
			var json = JSON.parse_string(msg_str)
			if json != null and typeof(json) == TYPE_DICTIONARY:
				_handle_signaling_message(json)
			else:
				push_error("Invalid JSON received or not a dictionary: " + msg_str)
				
	elif state == WebSocketPeer.STATE_CLOSED:
		if is_connecting or is_connected_to_signaling:
			is_connecting = false
			is_connected_to_signaling = false
			connection_failed.emit()

func host_game():
	is_host = true
	var err = ws.connect_to_url(SIGNALING_SERVER_URL)
	if err == OK:
		is_connecting = true
	else:
		print("Failed to connect to signaling server")
		connection_failed.emit()

func join_game(code: String):
	is_host = false
	target_room_code = code
	var err = ws.connect_to_url(SIGNALING_SERVER_URL)
	if err == OK:
		is_connecting = true
	else:
		print("Failed to connect to signaling server")
		connection_failed.emit()

func _send_ws_message(dict: Dictionary):
	if ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
		print("SENDING: ", dict.type)
		ws.send_text(JSON.stringify(dict))

func _handle_signaling_message(msg: Dictionary):
	match msg.type:
		"room_created":
			my_room_code = msg.code
			room_code_generated.emit(my_room_code)
			rtc_mp.create_server()
			multiplayer.multiplayer_peer = rtc_mp
			
		"room_joined":
			rtc_mp.create_client(2)
			multiplayer.multiplayer_peer = rtc_mp
			if not _setup_webrtc(1): return
			
			rtc_mp.add_peer(peers[1], 1)
			
		"peer_connected":
			var client_id = int(msg.id)
			if not _setup_webrtc(client_id): return
			
			rtc_mp.add_peer(peers[client_id], client_id)
			peers[client_id].create_offer()
			
		"offer", "answer":
			print("RECEIVED SDP: ", msg.type)
			var target_peer = 1 if not is_host else 2
			if peers.has(target_peer):
				peers[target_peer].set_remote_description(msg.type, msg.sdp)
			
		"candidate":
			print("RECEIVED ICE CANDIDATE")
			var target_peer = 1 if not is_host else 2
			if peers.has(target_peer):
				peers[target_peer].add_ice_candidate(msg.media, msg.index, msg.name)
			
		"error":
			print("Signaling error: ", msg.message)
			connection_failed.emit()
			
		"peer_disconnected":
			opponent_disconnected.emit()

func _setup_webrtc(id: int) -> bool:
	print("--- CALLED _setup_webrtc FOR ID: ", id, " ---")
	var peer = WebRTCPeerConnection.new()
	var config = {
		"iceServers": [
			{ "urls": ["stun:stun.l.google.com:19302"] }
		]
	}
	var err = peer.initialize(config)
	if err != OK:
		print("CRITICAL ERROR: WebRTC Initialization failed! Code: ", err)
		print("Make sure the WebRTC native plugin is installed and exported!")
		connection_failed.emit()
		return false
		
	peer.session_description_created.connect(_on_session_description_created.bind(id))
	peer.ice_candidate_created.connect(_on_ice_candidate_created.bind(id))
	peers[id] = peer
	return true

func _on_session_description_created(type: String, sdp: String, id: int):
	print("CREATED SDP: ", type)
	peers[id].set_local_description(type, sdp)
	_send_ws_message({"type": type, "sdp": sdp})

func _on_ice_candidate_created(media: String, index: int, name: String, id: int):
	print("CREATED ICE CANDIDATE")
	_send_ws_message({
		"type": "candidate",
		"media": media,
		"index": index,
		"name": name
	})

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
