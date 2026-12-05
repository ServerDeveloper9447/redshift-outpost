extends Node

signal ambience_started
signal ambience_paused
signal ambience_resumed
signal ambience_stopped
signal button_sound_played
signal lost_sound_played
signal nextday_sound_played
signal gamewin_sound_played
signal menu_music_started
signal menu_music_stopped
signal volume_changed(channel: String, volume: float)
signal mute_changed(channel: String, is_muted: bool)

const AMBIENCE_PATH: String = "res://assets/sounds/ambience.mp3"
const MENU_MUSIC_PATH: String = "res://assets/sounds/menu.mp3"
const BUTTON_SFX_PATH: String = "res://assets/sounds/button.mp3"
const LOST_SFX_PATH: String = "res://assets/sounds/lost.mp3"
const NEXTDAY_SFX_PATH: String = "res://assets/sounds/nextday.mp3"
const GAMEWIN_SFX_PATH: String = "res://assets/sounds/gamewin.mp3"

const DEFAULT_VOLUME_DB: float = -6.0

var ambient_player: AudioStreamPlayer
var menu_music_player: AudioStreamPlayer
var button_player: AudioStreamPlayer
var lost_player: AudioStreamPlayer
var nextday_player: AudioStreamPlayer
var gamewin_player: AudioStreamPlayer

var is_gameplay_active: bool = false
var is_menu_suppressed: bool = false
var saved_playback_pos: float = 0.0

var fade_tween: Tween
var menu_fade_tween: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_audio_buses()
	_setup_ambient_player()
	_setup_menu_music_player()
	_setup_sfx_players()
	_connect_game_signals()

func _ensure_audio_buses() -> void:
	var ambience_bus = AudioServer.get_bus_index("Ambience")
	if ambience_bus == -1:
		AudioServer.add_bus()
		ambience_bus = AudioServer.get_bus_count() - 1
		AudioServer.set_bus_name(ambience_bus, "Ambience")
		AudioServer.set_bus_send(ambience_bus, "Master")

	var sfx_bus = AudioServer.get_bus_index("SFX")
	if sfx_bus == -1:
		AudioServer.add_bus()
		sfx_bus = AudioServer.get_bus_count() - 1
		AudioServer.set_bus_name(sfx_bus, "SFX")
		AudioServer.set_bus_send(sfx_bus, "Master")

func _setup_ambient_player() -> void:
	ambient_player = AudioStreamPlayer.new()
	ambient_player.name = "AmbientPlayer"
	ambient_player.bus = "Ambience"
	ambient_player.volume_db = DEFAULT_VOLUME_DB

	if ResourceLoader.exists(AMBIENCE_PATH):
		var stream: Resource = load(AMBIENCE_PATH)
		if stream is AudioStreamMP3:
			(stream as AudioStreamMP3).loop = true
		ambient_player.stream = stream as AudioStream

	add_child(ambient_player)

func _setup_menu_music_player() -> void:
	menu_music_player = AudioStreamPlayer.new()
	menu_music_player.name = "MenuMusicPlayer"
	menu_music_player.bus = "Ambience"
	menu_music_player.volume_db = -4.0

	if ResourceLoader.exists(MENU_MUSIC_PATH):
		var stream: Resource = load(MENU_MUSIC_PATH)
		if stream is AudioStreamMP3:
			(stream as AudioStreamMP3).loop = true
		menu_music_player.stream = stream as AudioStream

	add_child(menu_music_player)

func _setup_sfx_players() -> void:
	button_player = _create_sfx_player("ButtonSFXPlayer", BUTTON_SFX_PATH, -4.0, "SFX")
	lost_player = _create_sfx_player("LostSFXPlayer", LOST_SFX_PATH, 0.0, "SFX")
	nextday_player = _create_sfx_player("NextdaySFXPlayer", NEXTDAY_SFX_PATH, -2.0, "SFX")
	gamewin_player = _create_sfx_player("GamewinSFXPlayer", GAMEWIN_SFX_PATH, 0.0, "SFX")

func _create_sfx_player(node_name: String, path: String, volume: float, bus_name: String = "SFX") -> AudioStreamPlayer:
	var player = AudioStreamPlayer.new()
	player.name = node_name
	player.bus = bus_name
	player.volume_db = volume
	if ResourceLoader.exists(path):
		var sound_stream: Resource = load(path)
		if sound_stream is AudioStreamMP3:
			(sound_stream as AudioStreamMP3).loop = false
		player.stream = sound_stream as AudioStream
	add_child(player)
	return player

func _connect_game_signals() -> void:
	var game_state = get_node_or_null("/root/GameState")
	if game_state and game_state.has_signal("mission_ended"):
		game_state.mission_ended.connect(_on_mission_ended)

func get_master_volume() -> float:
	var bus_index = AudioServer.get_bus_index("Master")
	if bus_index >= 0:
		return clampf(db_to_linear(AudioServer.get_bus_volume_db(bus_index)), 0.0, 1.0)
	return 1.0

func set_master_volume(linear: float) -> void:
	var bus_index = AudioServer.get_bus_index("Master")
	if bus_index >= 0:
		var clamped = clampf(linear, 0.0, 1.0)
		var decibels = linear_to_db(clamped) if clamped > 0.0001 else -80.0
		AudioServer.set_bus_volume_db(bus_index, decibels)
		if AudioServer.is_bus_mute(bus_index) and clamped > 0.0001:
			AudioServer.set_bus_mute(bus_index, false)
		volume_changed.emit("master", clamped)

func is_master_muted() -> bool:
	var bus_index = AudioServer.get_bus_index("Master")
	return bus_index >= 0 and AudioServer.is_bus_mute(bus_index)

func set_master_muted(muted: bool) -> void:
	var bus_index = AudioServer.get_bus_index("Master")
	if bus_index >= 0:
		AudioServer.set_bus_mute(bus_index, muted)
		mute_changed.emit("master", muted)

func toggle_master_mute() -> bool:
	var new_state = not is_master_muted()
	set_master_muted(new_state)
	return new_state

func get_ambient_volume() -> float:
	var bus_index = AudioServer.get_bus_index("Ambience")
	if bus_index >= 0:
		return clampf(db_to_linear(AudioServer.get_bus_volume_db(bus_index)), 0.0, 1.0)
	return 1.0

func set_ambient_volume(linear: float) -> void:
	var bus_index = AudioServer.get_bus_index("Ambience")
	if bus_index >= 0:
		var clamped = clampf(linear, 0.0, 1.0)
		var decibels = linear_to_db(clamped) if clamped > 0.0001 else -80.0
		AudioServer.set_bus_volume_db(bus_index, decibels)
		if AudioServer.is_bus_mute(bus_index) and clamped > 0.0001:
			AudioServer.set_bus_mute(bus_index, false)
		volume_changed.emit("ambient", clamped)

func is_ambient_muted() -> bool:
	var bus_index = AudioServer.get_bus_index("Ambience")
	return bus_index >= 0 and AudioServer.is_bus_mute(bus_index)

func set_ambient_muted(muted: bool) -> void:
	var bus_index = AudioServer.get_bus_index("Ambience")
	if bus_index >= 0:
		AudioServer.set_bus_mute(bus_index, muted)
		mute_changed.emit("ambient", muted)

func toggle_ambient_mute() -> bool:
	var new_state = not is_ambient_muted()
	set_ambient_muted(new_state)
	return new_state

func get_sfx_volume() -> float:
	var bus_index = AudioServer.get_bus_index("SFX")
	if bus_index >= 0:
		return clampf(db_to_linear(AudioServer.get_bus_volume_db(bus_index)), 0.0, 1.0)
	return 1.0

func set_sfx_volume(linear: float) -> void:
	var bus_index = AudioServer.get_bus_index("SFX")
	if bus_index >= 0:
		var clamped = clampf(linear, 0.0, 1.0)
		var decibels = linear_to_db(clamped) if clamped > 0.0001 else -80.0
		AudioServer.set_bus_volume_db(bus_index, decibels)
		if AudioServer.is_bus_mute(bus_index) and clamped > 0.0001:
			AudioServer.set_bus_mute(bus_index, false)
		volume_changed.emit("sfx", clamped)

func is_sfx_muted() -> bool:
	var bus_index = AudioServer.get_bus_index("SFX")
	return bus_index >= 0 and AudioServer.is_bus_mute(bus_index)

func set_sfx_muted(muted: bool) -> void:
	var bus_index = AudioServer.get_bus_index("SFX")
	if bus_index >= 0:
		AudioServer.set_bus_mute(bus_index, muted)
		mute_changed.emit("sfx", muted)

func toggle_sfx_mute() -> bool:
	var new_state = not is_sfx_muted()
	set_sfx_muted(new_state)
	return new_state

func play_button_sound() -> void:
	if button_player and button_player.stream:
		button_player.pitch_scale = randf_range(0.94, 1.06)
		button_player.play()
		button_sound_played.emit()

func play_lost_sound() -> void:
	if lost_player and lost_player.stream:
		lost_player.pitch_scale = 1.0
		lost_player.play()
		lost_sound_played.emit()

func play_nextday_sound() -> void:
	if nextday_player and nextday_player.stream:
		nextday_player.pitch_scale = randf_range(0.98, 1.02)
		nextday_player.play()
		nextday_sound_played.emit()

func play_gamewin_sound() -> void:
	if gamewin_player and gamewin_player.stream:
		gamewin_player.pitch_scale = 1.0
		gamewin_player.play()
		gamewin_sound_played.emit()

func is_button_sound_playing() -> bool:
	return button_player != null and button_player.playing

func is_lost_sound_playing() -> bool:
	return lost_player != null and lost_player.playing

func is_nextday_sound_playing() -> bool:
	return nextday_player != null and nextday_player.playing

func is_gamewin_sound_playing() -> bool:
	return gamewin_player != null and gamewin_player.playing

func play_menu_music() -> void:
	if not menu_music_player or not menu_music_player.stream:
		return
	if not menu_music_player.playing:
		menu_music_player.volume_db = -20.0
		menu_music_player.play(0.0)
		if menu_fade_tween and menu_fade_tween.is_valid():
			menu_fade_tween.kill()
		menu_fade_tween = create_tween()
		menu_fade_tween.tween_property(menu_music_player, "volume_db", -4.0, 0.4)
		menu_music_started.emit()

func stop_menu_music() -> void:
	if menu_fade_tween and menu_fade_tween.is_valid():
		menu_fade_tween.kill()
	if menu_music_player and menu_music_player.playing:
		menu_music_player.stop()
		menu_music_stopped.emit()

func is_menu_music_playing() -> bool:
	return menu_music_player != null and menu_music_player.playing

func start_gameplay() -> void:
	stop_menu_music()
	if gamewin_player and gamewin_player.playing:
		gamewin_player.stop()
	if lost_player and lost_player.playing:
		lost_player.stop()
	is_gameplay_active = true
	is_menu_suppressed = false
	saved_playback_pos = 0.0
	_play_with_fade(0.0)
	ambience_started.emit()

func resume_gameplay() -> void:
	stop_menu_music()
	is_menu_suppressed = false
	if is_gameplay_active:
		_play_with_fade(saved_playback_pos)
		ambience_resumed.emit()

func pause_ambience() -> void:
	is_menu_suppressed = true
	if fade_tween and fade_tween.is_valid():
		fade_tween.kill()
	if ambient_player and ambient_player.playing:
		saved_playback_pos = ambient_player.get_playback_position()
		ambient_player.stop()
		ambience_paused.emit()

func stop_ambience() -> void:
	is_gameplay_active = false
	is_menu_suppressed = false
	saved_playback_pos = 0.0
	if fade_tween and fade_tween.is_valid():
		fade_tween.kill()
	if ambient_player and ambient_player.playing:
		ambient_player.stop()
		ambience_stopped.emit()

func is_ambience_playing() -> bool:
	return ambient_player != null and ambient_player.playing

func get_ambient_player() -> AudioStreamPlayer:
	return ambient_player

func _play_with_fade(from_pos: float = 0.0) -> void:
	if not ambient_player or not ambient_player.stream:
		return

	if not is_gameplay_active or is_menu_suppressed:
		return

	# fading audio so ears dont bleed
	if not ambient_player.playing:
		ambient_player.volume_db = -24.0
		ambient_player.play(from_pos)
		if fade_tween and fade_tween.is_valid():
			fade_tween.kill()
		fade_tween = create_tween()
		fade_tween.tween_property(ambient_player, "volume_db", DEFAULT_VOLUME_DB, 0.4)

func _on_mission_ended(status: String, _summary: Dictionary) -> void:
	stop_ambience()
	if status == "EVACUATED":
		play_lost_sound()
		_trigger_micro_hitstop()
	elif status == "SURVIVED":
		play_gamewin_sound()

func _trigger_micro_hitstop() -> void:
	# slowing down time for dramatic effect idk
	Engine.time_scale = 0.05
	var hitstop_timer: SceneTreeTimer = get_tree().create_timer(0.06 * 0.05, true, false, true)
	hitstop_timer.timeout.connect(func():
		Engine.time_scale = 1.0
	)
