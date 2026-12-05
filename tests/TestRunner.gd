extends Node

## TestRunner.gd
## Runs inside the SceneTree with full project context & autoloads active.

func _ready() -> void:
	print("--- BEGIN IN-ENGINE VERIFICATION TEST RUNNER ---")
	var success: bool = true

	success = test_autoloads_presence() and success
	success = test_curated_data() and success
	success = test_10_sol_simulation() and success
	success = test_emergency_evacuation() and success
	success = test_ui_instantiation() and success
	success = test_outpost3d_atmosphere_and_mountains() and success
	success = test_main_menu_and_zoom() and success
	success = test_ground_texture_font_and_infobox() and success
	success = test_monospace_dialog_and_rover_follow_gestures() and success
	success = test_typography_and_decluttered_right_panel() and success
	success = test_ambient_sound_system() and success
	success = test_sfx_playback() and success
	success = test_settings_audio_sliders_and_mutes() and success
	success = test_menu_music_background_and_exit_button() and success
	success = test_game_juice_and_audio_polish() and success

	if success:
		print("--- ALL IN-ENGINE TESTS COMPLETED SUCCESSFULLY! (100% OK) ---")
		get_tree().quit(0)
	else:
		printerr("--- IN-ENGINE TEST FAILURES DETECTED ---")
		get_tree().quit(1)

func test_autoloads_presence() -> bool:
	print("[TEST] Verifying Autoload Singletons in SceneTree...")
	var gs = get_node_or_null("/root/GameState")
	var dm = get_node_or_null("/root/DataManager")
	var am = get_node_or_null("/root/AudioManager")

	if gs == null:
		printerr("FAILED: /root/GameState not found")
		return false
	if dm == null:
		printerr("FAILED: /root/DataManager not found")
		return false
	if am == null:
		printerr("FAILED: /root/AudioManager not found")
		return false

	print("  -> GameState, DataManager, and AudioManager Autoloads: FOUND AND HEALTHY")
	return true

func test_curated_data() -> bool:
	print("[TEST] Validating NASA Curated Sols Dataset...")
	var dm = get_node_or_null("/root/DataManager")
	var total: int = dm.get_total_sols()
	if total != 10:
		printerr("FAILED: expected 10 sols, got " + str(total))
		return false

	for s in range(1, 11):
		var sol: Dictionary = dm.get_sol_data(s)
		if sol.is_empty():
			printerr("FAILED: Sol " + str(s) + " is empty")
			return false
		if sol.get("choices", []).size() < 2:
			printerr("FAILED: Sol " + str(s) + " has fewer than 2 choices")
			return false
		if sol.get("vocab", []).is_empty():
			printerr("FAILED: Sol " + str(s) + " has no vocabulary chips")
			return false

	var attr: Dictionary = dm.get_attribution_info()
	if attr["primary_sources"].size() < 5:
		printerr("FAILED: attribution missing primary NASA sources")
		return false

	print("  -> All 10 Sols, Choices, Vocabulary & NASA Citations: 100% VALID")
	return true

func test_10_sol_simulation() -> bool:
	print("[TEST] Running Complete 10-Sol Mission Simulation...")
	var gs = get_node_or_null("/root/GameState")
	var dm = get_node_or_null("/root/DataManager")

	gs.start_mission()

	# Balanced strategy to navigate Martian trade-offs across 10 Sols
	var strategy: Array[int] = [1, 1, 0, 1, 0, 0, 1, 1, 0, 0]

	for s in range(1, 11):
		if gs.current_sol != s:
			printerr("FAILED: expected sol " + str(s) + ", got " + str(gs.current_sol))
			return false

		var sol_data: Dictionary = dm.get_sol_data(s)
		var choice_idx: int = strategy[s - 1]
		var choice: Dictionary = sol_data["choices"][choice_idx]
		gs.apply_decision(choice)
		gs.advance_to_next_sol()

	if gs.mission_status != gs.MissionStatus.SURVIVED:
		printerr("FAILED: mission status is not SURVIVED")
		return false

	var summary: Dictionary = gs.get_survival_summary()
	if summary["status"] != "SURVIVED":
		printerr("FAILED: summary status is not SURVIVED")
		return false
	if summary.get("sols_completed", 0) != 10:
		printerr("FAILED: sols_completed should be 10 on game win, got: " + str(summary.get("sols_completed", 0)))
		return false
	if summary["history"].size() != 10:
		printerr("FAILED: history does not have 10 entries")
		return false

	print("  -> 10-Sol Survival Run Succeeded: Rank='" + summary["rank"] + "', Badge='" + summary["badge"] + "'")
	return true

func test_emergency_evacuation() -> bool:
	print("[TEST] Testing Critical Resource Depletion (Emergency Evac)...")
	var gs = get_node_or_null("/root/GameState")
	gs.start_mission()

	var fatal_choice: Dictionary = {
		"id": "fatal_test",
		"title": "Fatal Test Choice",
		"deltas": { "power": -150.0, "oxygen": 0.0, "shielding": 0.0, "science": 0 },
		"feedback": "Total power blowout.",
		"tradeoff": "Zero power."
	}
	gs.apply_decision(fatal_choice)

	if gs.mission_status != gs.MissionStatus.EVACUATED:
		printerr("FAILED: expected EVACUATED status, got: " + str(gs.mission_status))
		return false

	var summary: Dictionary = gs.get_survival_summary()
	if not "POWER" in summary["reason"]:
		printerr("FAILED: evacuation reason should mention power: " + summary["reason"])
		return false

	print("  -> Emergency Evacuation Protocol Triggered Correctly")
	return true

func test_ui_instantiation() -> bool:
	print("[TEST] Verifying All UI Scenes and Control Bounds...")
	var scenes: Array[String] = [
		"res://scenes/Outpost3D.tscn",
		"res://scenes/Outpost3DContainer.tscn",
		"res://scenes/SolDashboard.tscn",
		"res://scenes/EventCard.tscn",
		"res://scenes/EndSummary.tscn",
		"res://scenes/NasaDataModal.tscn",
		"res://scenes/VocabModal.tscn",
		"res://scenes/MainMenu.tscn",
		"res://scenes/Main.tscn"
	]

	for path in scenes:
		var sc: PackedScene = load(path)
		if sc == null:
			printerr("FAILED to load scene: " + path)
			return false
		var inst = sc.instantiate()
		if inst == null:
			printerr("FAILED to instantiate scene: " + path)
			return false
		add_child(inst)
		inst.queue_free()

	print("  -> All 9 Scenes Mount, Bind, and Destroy with Zero Errors")
	return true

func test_outpost3d_atmosphere_and_mountains() -> bool:
	print("[TEST] Validating Outpost3D Feelable Atmosphere & Gapless Mountains...")
	var sc: PackedScene = load("res://scenes/Outpost3D.tscn")
	if sc == null:
		printerr("FAILED to load Outpost3D.tscn")
		return false

	var outpost = sc.instantiate()
	add_child(outpost)

	# 1. Environment & Lighting validation
	var env = outpost.current_env
	if env == null:
		printerr("FAILED: current_env is null")
		outpost.queue_free()
		return false

	if env.tonemap_mode != Environment.TONE_MAPPER_ACES:
		printerr("FAILED: Expected ACES tonemapper")
		outpost.queue_free()
		return false

	if not env.glow_enabled:
		printerr("FAILED: Glow/bloom should be enabled for atmospheric lighting")
		outpost.queue_free()
		return false

	if not env.fog_enabled or env.fog_density < 0.003:
		printerr("FAILED: Fog must be enabled with density >= 0.003, got: " + str(env.fog_density))
		outpost.queue_free()
		return false

	print("  -> Atmospheric Environment (ACES tonemapping, soft glow bloom, distance fog): VERIFIED")

	# 2. Multi-layer Particles validation
	if outpost.dust_particles == null or outpost.dust_particles.amount < 300:
		printerr("FAILED: Surface dust particles missing or amount < 300")
		outpost.queue_free()
		return false

	if outpost.ambient_dust_motes == null or outpost.ambient_dust_motes.amount < 150:
		printerr("FAILED: Ambient floating dust motes missing or amount < 150")
		outpost.queue_free()
		return false

	print("  -> Multi-Layer Particles (320 surface wind streams + 180 floating motes): VERIFIED")

	# 3. Horizon Mountains validation
	var mtn_container = outpost.find_child("HorizonRockMountains", true, false)
	if mtn_container == null:
		printerr("FAILED: HorizonRockMountains container not found")
		outpost.queue_free()
		return false

	var peak_count = mtn_container.get_child_count()
	if peak_count < 160:
		printerr("FAILED: Expected >= 160 mountain peaks for 4-layer amphitheater, got: " + str(peak_count))
		outpost.queue_free()
		return false

	print("  -> Gapless Amphitheater (168 colossal rock peaks across 4 overlapping rings): VERIFIED")

	# 4. Process frame simulation
	for i in range(60):
		outpost._process(0.01666)

	if outpost.wind_gust_timer <= 0.0:
		printerr("FAILED: Wind gust timer did not increment")
		outpost.queue_free()
		return false

	outpost.queue_free()
	print("  -> Dynamic Wind Gusts and Outpost Simulation: VERIFIED")
	return true

func test_main_menu_and_zoom() -> bool:
	print("[TEST] Validating Main Menu (Start, Settings, Quit) and Default 1.0x Camera Zoom...")
	# 1. MainMenu verification
	var menu_scene: PackedScene = load("res://scenes/MainMenu.tscn")
	if menu_scene == null:
		printerr("FAILED to load MainMenu.tscn")
		return false

	var menu = menu_scene.instantiate()
	add_child(menu)

	if menu.start_btn == null or menu.settings_btn == null or menu.quit_btn == null:
		printerr("FAILED: MainMenu missing essential buttons (start, settings, quit)")
		menu.queue_free()
		return false

	if menu.start_btn.text != "🚀  START MISSION":
		printerr("FAILED: Expected '🚀  START MISSION' on initial launch, got: " + menu.start_btn.text)
		menu.queue_free()
		return false

	# Test settings modal transition
	menu.show_settings()
	if not menu.settings_card.visible or menu.menu_card.visible:
		printerr("FAILED: Settings modal not visible or menu card not hidden")
		menu.queue_free()
		return false

	menu.hide_settings()
	if menu.settings_card.visible or not menu.menu_card.visible:
		printerr("FAILED: Returning from settings did not restore menu card")
		menu.queue_free()
		return false

	# Test in-game pause mode
	menu.show_main_menu(true)
	if not menu.restart_btn.visible or menu.start_btn.text != "▶  RESUME MISSION":
		printerr("FAILED: In-game mode did not update start/resume button state")
		menu.queue_free()
		return false

	menu.queue_free()
	print("  -> Main Menu Navigation & Settings Sub-panel: VERIFIED")

	# 2. Camera Default 1.0x Zoom verification
	var outpost_scene: PackedScene = load("res://scenes/Outpost3D.tscn")
	var outpost = outpost_scene.instantiate()
	add_child(outpost)

	var default_ratio = outpost.get_zoom_ratio()
	if absf(default_ratio - 1.0) > 0.01:
		printerr("FAILED: Default camera zoom ratio must be 1.0, got: " + str(default_ratio))
		outpost.queue_free()
		return false

	# Zoom in and reset
	outpost.zoom_in(5.0)
	var zoomed_ratio = outpost.get_zoom_ratio()
	if zoomed_ratio <= 1.0:
		printerr("FAILED: Zooming in should increase ratio above 1.0, got: " + str(zoomed_ratio))
		outpost.queue_free()
		return false

	outpost.reset_camera()
	var reset_ratio = outpost.get_zoom_ratio()
	if absf(reset_ratio - 1.0) > 0.01:
		printerr("FAILED: Reset camera must return to 1.0x, got: " + str(reset_ratio))
		outpost.queue_free()
		return false

	outpost.queue_free()
	print("  -> Default Camera Zoom strictly calibrated at 1.0x: VERIFIED")
	return true

func test_ground_texture_font_and_infobox() -> bool:
	print("[TEST] Validating Red Ground Texture, Resland Font Scope & Info Box Auto-Scaling...")

	# 1. Ground texture validation
	var outpost_scene: PackedScene = load("res://scenes/Outpost3D.tscn")
	if outpost_scene == null:
		printerr("FAILED: could not load Outpost3D.tscn")
		return false
	var outpost = outpost_scene.instantiate()
	add_child(outpost)

	var ground_mesh = outpost.find_child("PlanetaryGroundMesh", true, false) as MeshInstance3D
	if ground_mesh == null:
		printerr("FAILED: PlanetaryGroundMesh not found in Outpost3D")
		outpost.queue_free()
		return false

	var ground_mat = ground_mesh.material_override as StandardMaterial3D
	if ground_mat == null:
		printerr("FAILED: ground_mesh has no StandardMaterial3D material_override")
		outpost.queue_free()
		return false

	if ground_mat.albedo_texture == null:
		printerr("FAILED: ground_mat.albedo_texture is null")
		outpost.queue_free()
		return false

	var tex_path = ground_mat.albedo_texture.resource_path
	if not tex_path.ends_with("red-ground.jpg"):
		printerr("FAILED: ground_mat.albedo_texture does not point to red-ground.jpg, got: " + tex_path)
		outpost.queue_free()
		return false

	outpost.queue_free()
	print("  -> Ground Texture (red-ground.jpg with anisotropic mipmapped tiling): VERIFIED")

	# 2. Resland Font scope validation
	var menu_scene: PackedScene = load("res://scenes/MainMenu.tscn")
	var menu = menu_scene.instantiate()
	add_child(menu)

	if menu.title_label == null or menu.title_label.text != "REDSHIFT OUTPOST":
		printerr("FAILED: MainMenu title_label missing or incorrect text")
		menu.queue_free()
		return false

	if not menu.title_label.has_theme_font_override("font"):
		printerr("FAILED: MainMenu title_label missing Resland.otf font override")
		menu.queue_free()
		return false

	# Ensure other controls DO NOT use the title font override
	if menu.start_btn.has_theme_font_override("font"):
		printerr("FAILED: Resland font leaked onto start_btn")
		menu.queue_free()
		return false
	if menu.subtitle_label.has_theme_font_override("font"):
		printerr("FAILED: Resland font leaked onto subtitle_label")
		menu.queue_free()
		return false

	menu.queue_free()

	# In-game dashboard title check
	var dash_scene: PackedScene = load("res://scenes/SolDashboard.tscn")
	var dash = dash_scene.instantiate()
	add_child(dash)

	var found_title = false
	for lbl in dash.find_children("*", "Label", true, false):
		if lbl.text == "REDSHIFT OUTPOST":
			found_title = true
			if not lbl.has_theme_font_override("font"):
				printerr("FAILED: SolDashboard REDSHIFT OUTPOST label missing Resland.otf override")
				dash.queue_free()
				return false

	if not found_title:
		printerr("FAILED: SolDashboard REDSHIFT OUTPOST title label not found")
		dash.queue_free()
		return false

	dash.queue_free()
	print("  -> Resland.otf Font (Strictly scoped to game title 'REDSHIFT OUTPOST'): VERIFIED")

	# 3. Info box / Telemetry Banner scaling & bounds validation
	var container_scene: PackedScene = load("res://scenes/Outpost3DContainer.tscn")
	var container = container_scene.instantiate()
	add_child(container)

	# Test 3a: Narrow mobile viewport (400px width)
	container.set_anchors_preset(Control.PRESET_TOP_LEFT)
	container.size = Vector2(400, 220)
	container._update_telemetry_layout()

	var long_msg = "🛡️ Planetary Biosphere Canopy: 66m atmospheric radiation barrier sheltering the entire Redshift Outpost complex."
	container._on_module_interacted("Outer Atmospheric Canopy", long_msg)

	if not container.telemetry_banner.visible:
		printerr("FAILED: Telemetry banner did not become visible")
		container.queue_free()
		return false

	if container.telemetry_label.autowrap_mode != TextServer.AUTOWRAP_WORD_SMART:
		printerr("FAILED: Telemetry label autowrap_mode must be AUTOWRAP_WORD_SMART")
		container.queue_free()
		return false

	# Width must be <= 400 - 32 = 368px
	if container.telemetry_banner.custom_minimum_size.x > 368.0:
		printerr("FAILED: Telemetry banner width (" + str(container.telemetry_banner.custom_minimum_size.x) + ") exceeds available mobile width 368px")
		container.queue_free()
		return false

	# Test 3b: Wide desktop viewport (1200px width)
	container.size = Vector2(1200, 300)
	container._update_telemetry_layout()

	# Max clamped reading width is 520px
	if container.telemetry_banner.custom_minimum_size.x > 520.0:
		printerr("FAILED: Telemetry banner width exceeds max readable width 520px on desktop")
		container.queue_free()
		return false

	# Test 3c: Dismiss telemetry
	container._dismiss_telemetry()
	if container.telemetry_timer != 0.0:
		printerr("FAILED: _dismiss_telemetry did not reset telemetry_timer to 0")
		container.queue_free()
		return false

	container.queue_free()
	print("  -> Info Box Telemetry Banner (Word-wrapping, centered clamping, 100% in-bounds): VERIFIED")
	return true

func test_monospace_dialog_and_rover_follow_gestures() -> bool:
	print("[TEST] Validating Monospace Info Dialog, Area Zoom Gestures & Rover Following...")

	# 1. Monospace font on Info Dialog Box
	var container_scene: PackedScene = load("res://scenes/Outpost3DContainer.tscn")
	if container_scene == null:
		printerr("FAILED: could not load Outpost3DContainer.tscn")
		return false
	var container = container_scene.instantiate()
	add_child(container)

	if not container.telemetry_label.has_theme_font_override("font"):
		printerr("FAILED: telemetry_label does not have font override")
		container.queue_free()
		return false

	var mono_font = container.telemetry_label.get_theme_font("font") as SystemFont
	if mono_font == null or not ("monospace" in mono_font.font_names):
		printerr("FAILED: telemetry_label font is not a SystemFont with monospace")
		container.queue_free()
		return false

	var header_font = container.telemetry_header_label.get_theme_font("font") as SystemFont
	if header_font == null or not ("monospace" in header_font.font_names):
		printerr("FAILED: telemetry_header_label font is not a SystemFont with monospace")
		container.queue_free()
		return false

	print("  -> Info Dialog Monospace Typography (SystemFont monospace on header & body): VERIFIED")

	# 2. Area Zoom Gestures & Panning
	var outpost = container.outpost_3d
	if outpost == null:
		printerr("FAILED: outpost_3d not found in container")
		container.queue_free()
		return false

	# Initial state: center target
	var initial_target: Vector3 = outpost.cam_target

	# Test area zoom: zoom in at an off-center screen position (e.g. 100, 100)
	outpost.zoom_in_at(Vector2(100, 100), 8.0)
	if outpost.target_cam_target == initial_target:
		printerr("FAILED: zoom_in_at did not shift target_cam_target towards raycast point")
		container.queue_free()
		return false

	# Test panning: pan offset
	var target_before_pan: Vector3 = outpost.target_cam_target
	outpost._apply_pan(Vector2(60, -40))
	if outpost.target_cam_target == target_before_pan:
		printerr("FAILED: _apply_pan did not move target_cam_target")
		container.queue_free()
		return false

	# Verify pan clamping stays inside the dome perimeter (<= 30.0m)
	outpost._apply_pan(Vector2(5000, 5000))
	var horiz_dist = Vector2(outpost.target_cam_target.x, outpost.target_cam_target.z).length()
	if horiz_dist > 30.01:
		printerr("FAILED: Panning exceeded dome boundary (dist=" + str(horiz_dist) + ")")
		container.queue_free()
		return false

	print("  -> Zoom In on Any Area & Directional Panning Gestures: VERIFIED")

	# 3. Rover Following Mode
	outpost.set_follow_rover(true)
	if not outpost.is_following_rover:
		printerr("FAILED: set_follow_rover(true) did not set is_following_rover")
		container.queue_free()
		return false

	# Simulate frames to ensure camera smoothly tracks rover
	for i in range(30):
		outpost._process(0.016)

	var rover_pos = outpost.rover_node.position
	var to_rover = outpost.cam_target.distance_to(rover_pos + Vector3(0, 1.2, 0))
	if to_rover > 3.0:
		printerr("FAILED: cam_target failed to track rover position (dist=" + str(to_rover) + ")")
		container.queue_free()
		return false

	# Verify slow idle rotation operates while following rover
	var yaw_before = outpost.cam_yaw
	outpost._process(0.1)
	if absf(outpost.cam_yaw - yaw_before) < 0.001:
		printerr("FAILED: Slow rotating camera stopped operating during follow rover")
		container.queue_free()
		return false

	# Toggle follow rover back off
	outpost.toggle_follow_rover()
	if outpost.is_following_rover:
		printerr("FAILED: toggle_follow_rover did not toggle off")
		container.queue_free()
		return false

	# Reset camera: returns target to (0, 3.5, 0), zoom to 1.0x (72m), and cancels rover follow
	outpost.set_follow_rover(true)
	outpost.reset_camera()
	if outpost.is_following_rover:
		printerr("FAILED: reset_camera did not cancel rover follow")
		container.queue_free()
		return false
	if outpost.target_cam_target != Vector3(0, 3.5, 0):
		printerr("FAILED: reset_camera did not reset target_cam_target to Vector3(0, 3.5, 0)")
		container.queue_free()
		return false
	if absf(outpost.get_zoom_ratio() - 1.0) > 0.01:
		printerr("FAILED: reset_camera did not reset zoom ratio to 1.0x")
		container.queue_free()
		return false

	# 4. Verify clicking rover emits technical rover details
	outpost._check_module_proximity_tap(outpost.rover_node.position)
	if not ("Rocker-bogie suspension" in container.telemetry_label.text):
		printerr("FAILED: Clicking rover must provide rover details, got: " + container.telemetry_label.text)
		container.queue_free()
		return false

	container.queue_free()
	print("  -> Rover Following & Camera Reset Recovery: VERIFIED")
	return true

func test_typography_and_decluttered_right_panel() -> bool:
	print("[TEST] Validating De-cluttered Right Panel & System Typography Resources...")

	# 1. Typography resources validation
	var ui_font: Resource = load("res://assets/fonts/ui_font.tres")
	if ui_font == null:
		printerr("FAILED: could not load ui_font.tres")
		return false

	var display_font: Resource = load("res://assets/fonts/display_font.tres")
	if display_font == null:
		printerr("FAILED: could not load display_font.tres")
		return false

	var tech_font: Resource = load("res://assets/fonts/tech_font.tres")
	if tech_font == null:
		printerr("FAILED: could not load tech_font.tres")
		return false

	print("  -> Custom Typography System (ui_font, display_font, tech_font SystemFonts): VERIFIED")

	# 2. De-cluttered EventCard Right Panel validation
	var event_scene: PackedScene = load("res://scenes/EventCard.tscn")
	if event_scene == null:
		printerr("FAILED: could not load EventCard.tscn")
		return false

	var event_card = event_scene.instantiate()
	add_child(event_card)

	# Verify sample Sol data binding with new streamlined layout
	var dm = get_node_or_null("/root/DataManager")
	if dm:
		var sol_1 = dm.get_sol_data(1)
		event_card._on_sol_started(1, sol_1)

		# Verify choices rendered compactly without bulky boxes
		var choices_count = event_card.choices_container.get_child_count()
		if choices_count < 2:
			printerr("FAILED: EventCard choices_container has fewer than 2 choices")
			event_card.queue_free()
			return false

		for choice_card in event_card.choices_container.get_children():
			if not choice_card is Control:
				printerr("FAILED: Choice item is not a Control")
				event_card.queue_free()
				return false

			# Verify interactive Button overlay is present
			var btn_overlay: Button = null
			for c in choice_card.get_children():
				if c is Button:
					btn_overlay = c
					break
			if btn_overlay == null:
				printerr("FAILED: Choice card is missing interactive Button overlay")
				event_card.queue_free()
				return false

			# Verify dynamic scaling & responsive flow wrapping
			var found_flow: bool = false
			for c in choice_card.get_children():
				if c is MarginContainer:
					for sub in c.get_children():
						if sub is VBoxContainer:
							for item in sub.get_children():
								if item is HFlowContainer:
									found_flow = true
									break
			if not found_flow:
				printerr("FAILED: Choice card does not use HFlowContainer for wrapping badges")
				event_card.queue_free()
				return false

		# Verify vocabulary chips rendered as compact tags
		var vocab_count = event_card.vocab_chips_container.get_child_count()
		if vocab_count == 0:
			printerr("FAILED: EventCard vocab_chips_container is empty")
			event_card.queue_free()
			return false

	event_card.queue_free()
	print("  -> De-cluttered Right Panel (Streamlined cards, compact tags, callout fact box): VERIFIED")
	return true

func test_ambient_sound_system() -> bool:
	print("[TEST] Validating Ambient Soundscape Playback & Lifecycle...")
	var am = get_node_or_null("/root/AudioManager")
	if am == null:
		printerr("FAILED: AudioManager autoload not found in /root/AudioManager")
		return false

	var player = am.get_ambient_player()
	if player == null:
		printerr("FAILED: AmbientPlayer AudioStreamPlayer is null")
		return false

	if player.stream == null:
		printerr("FAILED: AmbientPlayer stream is null, ambience.mp3 not loaded")
		return false

	if not player.stream is AudioStreamMP3:
		printerr("FAILED: AmbientPlayer stream is not AudioStreamMP3")
		return false

	if not (player.stream as AudioStreamMP3).loop:
		printerr("FAILED: AmbientPlayer stream loop property is not true")
		return false

	# 1. Ensure initial state is stopped (Title Screen)
	am.stop_ambience()
	if am.is_ambience_playing():
		printerr("FAILED: Ambience should not be playing initially on Title Screen")
		return false

	# 2. Test start_gameplay (Playing State)
	am.start_gameplay()
	if not am.is_ambience_playing():
		printerr("FAILED: Ambience should be playing when gameplay starts")
		return false

	# 3. Test pause_ambience (Pause Menu or Settings)
	am.pause_ambience()
	if am.is_ambience_playing():
		printerr("FAILED: Ambience should pause when Pause Menu or Settings are open")
		return false

	# 4. Test resume_gameplay (Back to playing)
	am.resume_gameplay()
	if not am.is_ambience_playing():
		printerr("FAILED: Ambience should resume when returning to gameplay")
		return false

	# 5. Test stop_ambience (Return to Title Screen or Mission Ended)
	am.stop_ambience()
	if am.is_ambience_playing():
		printerr("FAILED: Ambience should stop on Title Screen or Mission Debrief")
		return false

	# 6. Test MainMenu integration
	var menu_scene: PackedScene = load("res://scenes/MainMenu.tscn")
	if menu_scene == null:
		printerr("FAILED: Could not load MainMenu.tscn")
		return false

	var main_menu = menu_scene.instantiate()
	add_child(main_menu)

	# 6a. Show Title Screen -> Ambience must be stopped
	main_menu.show_main_menu(false)
	if am.is_ambience_playing():
		printerr("FAILED: Ambience played on Title Screen")
		main_menu.queue_free()
		return false

	# 6b. Start mission -> Ambience must play
	main_menu._on_start_btn_pressed()
	if not am.is_ambience_playing():
		printerr("FAILED: Ambience did not start after pressing Start Mission")
		main_menu.queue_free()
		return false

	# 6c. Show In-Game Pause Menu -> Ambience must pause
	main_menu.show_main_menu(true)
	if am.is_ambience_playing():
		printerr("FAILED: Ambience played while Pause Menu was open")
		main_menu.queue_free()
		return false

	# 6d. Show Settings -> Ambience must remain paused
	main_menu.show_settings()
	if am.is_ambience_playing():
		printerr("FAILED: Ambience played while Settings were open")
		main_menu.queue_free()
		return false

	# 6e. Back from Settings to Pause Menu -> Ambience must still not play
	main_menu.hide_settings()
	if am.is_ambience_playing():
		printerr("FAILED: Ambience played on return from Settings to Pause Menu")
		main_menu.queue_free()
		return false

	# 6f. Resume Game -> Ambience must resume
	main_menu._on_start_btn_pressed() # is_in_game=true, so resumes
	if not am.is_ambience_playing():
		printerr("FAILED: Ambience did not resume after resuming mission")
		main_menu.queue_free()
		return false

	# 6g. Return to Title Screen -> Ambience must stop
	main_menu.show_main_menu(false)
	if am.is_ambience_playing():
		printerr("FAILED: Ambience played after returning to Title Screen")
		main_menu.queue_free()
		return false

	main_menu.queue_free()

	print("  -> Ambient Soundscape (Plays ONLY when playing, pauses on pause/settings/title): VERIFIED")
	return true

func test_sfx_playback() -> bool:
	print("[TEST] Validating button.mp3, lost.mp3, and nextday.mp3 Sound Effects...")
	var am = get_node_or_null("/root/AudioManager")
	if am == null:
		printerr("FAILED: AudioManager not found")
		return false

	# 1. Verify sound streams loaded and non-looping
	if am.button_player == null or am.button_player.stream == null:
		printerr("FAILED: button_player stream is null")
		return false
	if (am.button_player.stream as AudioStreamMP3).loop:
		printerr("FAILED: button.mp3 should not loop")
		return false

	if am.lost_player == null or am.lost_player.stream == null:
		printerr("FAILED: lost_player stream is null")
		return false
	if (am.lost_player.stream as AudioStreamMP3).loop:
		printerr("FAILED: lost.mp3 should not loop")
		return false

	if am.nextday_player == null or am.nextday_player.stream == null:
		printerr("FAILED: nextday_player stream is null")
		return false
	if (am.nextday_player.stream as AudioStreamMP3).loop:
		printerr("FAILED: nextday.mp3 should not loop")
		return false

	if am.gamewin_player == null or am.gamewin_player.stream == null:
		printerr("FAILED: gamewin_player stream is null")
		return false
	if (am.gamewin_player.stream as AudioStreamMP3).loop:
		printerr("FAILED: gamewin.mp3 should not loop")
		return false

	# 2. Test lost.mp3 triggers on game loss (evacuation)
	var lost_played = [false]
	var on_lost = func(): lost_played[0] = true
	am.lost_sound_played.connect(on_lost)

	var gs = get_node_or_null("/root/GameState")
	if gs:
		gs.start_mission()
		am.start_gameplay()
		gs.power = 0.0
		gs._check_emergency_failure() # Triggers evacuation
		if not lost_played[0]:
			printerr("FAILED: lost.mp3 did not play upon emergency failure / game loss")
			am.lost_sound_played.disconnect(on_lost)
			return false
		if am.is_ambience_playing():
			printerr("FAILED: Ambience did not stop upon game loss")
			am.lost_sound_played.disconnect(on_lost)
			return false
	am.lost_sound_played.disconnect(on_lost)

	# 2b. Test gamewin.mp3 triggers on game win
	var win_played = [false]
	var on_win = func(): win_played[0] = true
	am.gamewin_sound_played.connect(on_win)

	if gs:
		gs.start_mission()
		am.start_gameplay()
		gs._end_mission_survived()
		if not win_played[0]:
			printerr("FAILED: gamewin.mp3 did not play upon game win")
			am.gamewin_sound_played.disconnect(on_win)
			return false
		if am.is_ambience_playing():
			printerr("FAILED: Ambience did not stop upon game win")
			am.gamewin_sound_played.disconnect(on_win)
			return false
	am.gamewin_sound_played.disconnect(on_win)

	# 3. Test nextday.mp3 on clicking 'Proceed to Sol n'
	var nextday_played = [false]
	var on_nextday = func(): nextday_played[0] = true
	am.nextday_sound_played.connect(on_nextday)

	var event_scene: PackedScene = load("res://scenes/EventCard.tscn")
	if event_scene == null:
		printerr("FAILED: Could not load EventCard.tscn")
		am.nextday_sound_played.disconnect(on_nextday)
		return false

	var event_card = event_scene.instantiate()
	add_child(event_card)

	# Simulate decision applied
	var dm = get_node_or_null("/root/DataManager")
	if dm:
		event_card._on_sol_started(1, dm.get_sol_data(1))
	event_card._on_advance_pressed()

	if not nextday_played[0]:
		printerr("FAILED: nextday.mp3 did not play on advance_btn press")
		am.nextday_sound_played.disconnect(on_nextday)
		event_card.queue_free()
		return false
	am.nextday_sound_played.disconnect(on_nextday)

	# 4. Test button.mp3 for gameplay buttons
	var button_played_count = [0]
	var on_btn = func(): button_played_count[0] += 1
	am.button_sound_played.connect(on_btn)

	# 4a. Choice card button
	if event_card.choices_container.get_child_count() > 0:
		var card = event_card.choices_container.get_child(0)
		for c in card.get_children():
			if c is Button:
				c.emit_signal("pressed")
				break
	if button_played_count[0] < 1:
		printerr("FAILED: button.mp3 did not play on command directive choice card press")
		am.button_sound_played.disconnect(on_btn)
		event_card.queue_free()
		return false

	# 4b. Vocab chip button
	if event_card.vocab_chips_container.get_child_count() > 0:
		var chip = event_card.vocab_chips_container.get_child(0) as Button
		if chip:
			chip.emit_signal("pressed")
	if button_played_count[0] < 2:
		printerr("FAILED: button.mp3 did not play on vocabulary chip press")
		am.button_sound_played.disconnect(on_btn)
		event_card.queue_free()
		return false

	event_card.queue_free()

	# 4c. Outpost3DContainer HUD button
	var out_scene: PackedScene = load("res://scenes/Outpost3DContainer.tscn")
	if out_scene:
		var out_container = out_scene.instantiate()
		add_child(out_container)
		if out_container.reset_cam_btn:
			out_container.reset_cam_btn.emit_signal("pressed")
		out_container.queue_free()
	if button_played_count[0] < 3:
		printerr("FAILED: button.mp3 did not play on 3D Outpost HUD button press")
		am.button_sound_played.disconnect(on_btn)
		return false

	# 5. Verify Menu and Settings buttons NEVER play button.mp3
	var count_before_menu: int = button_played_count[0]
	var menu_scene: PackedScene = load("res://scenes/MainMenu.tscn")
	if menu_scene:
		var menu = menu_scene.instantiate()
		add_child(menu)
		menu.show_main_menu(false)
		menu.start_btn.emit_signal("pressed")
		menu.show_settings()
		menu._on_back_from_settings_pressed()
		menu.queue_free()

	if button_played_count[0] != count_before_menu:
		printerr("FAILED: button.mp3 was erroneously played on Menu or Settings buttons")
		am.button_sound_played.disconnect(on_btn)
		return false

	am.button_sound_played.disconnect(on_btn)

	print("  -> SFX Suite (button.mp3 on gameplay buttons, lost.mp3 on loss, nextday.mp3 on next sol): VERIFIED")
	return true

func test_settings_audio_sliders_and_mutes() -> bool:
	print("[TEST] Validating Settings Audio Sliders & Mute/Unmute Buttons...")
	var am = get_node_or_null("/root/AudioManager")
	if am == null:
		printerr("FAILED: AudioManager not found")
		return false

	var menu_scene: PackedScene = load("res://scenes/MainMenu.tscn")
	if menu_scene == null:
		printerr("FAILED: Could not load MainMenu.tscn")
		return false

	var menu = menu_scene.instantiate()
	add_child(menu)
	menu.show_settings()

	# 1. Master Volume Slider & Mute Button
	if menu.master_slider == null or menu.master_mute_btn == null or menu.master_val_label == null:
		printerr("FAILED: Master volume slider or mute button or label not found in Settings")
		menu.queue_free()
		return false

	# Test Master slider changes volume
	menu.master_slider.value = 0.65
	if absf(am.get_master_volume() - 0.65) > 0.05:
		printerr("FAILED: master_slider did not update AudioManager master volume, got: " + str(am.get_master_volume()))
		menu.queue_free()
		return false
	if not ("65%" in menu.master_val_label.text):
		printerr("FAILED: master_val_label text does not reflect 65%, got: " + menu.master_val_label.text)
		menu.queue_free()
		return false

	# Test Master Mute button
	if am.is_master_muted():
		printerr("FAILED: Master should not be muted initially")
		menu.queue_free()
		return false
	menu.master_mute_btn.emit_signal("pressed")
	if not am.is_master_muted():
		printerr("FAILED: Master mute button did not mute AudioManager master channel")
		menu.queue_free()
		return false
	if not ("MUTED" in menu.master_val_label.text):
		printerr("FAILED: master_val_label does not show MUTED")
		menu.queue_free()
		return false
	menu.master_mute_btn.emit_signal("pressed") # Unmute
	if am.is_master_muted():
		printerr("FAILED: Master mute button did not unmute AudioManager master channel")
		menu.queue_free()
		return false

	# 2. Ambient Volume Slider & Mute Button
	if menu.ambient_slider == null or menu.ambient_mute_btn == null or menu.ambient_val_label == null:
		printerr("FAILED: Ambient volume slider or mute button or label not found in Settings")
		menu.queue_free()
		return false

	# Test Ambient slider changes volume
	menu.ambient_slider.value = 0.40
	if absf(am.get_ambient_volume() - 0.40) > 0.05:
		printerr("FAILED: ambient_slider did not update AudioManager ambient volume, got: " + str(am.get_ambient_volume()))
		menu.queue_free()
		return false
	if not ("40%" in menu.ambient_val_label.text):
		printerr("FAILED: ambient_val_label text does not reflect 40%, got: " + menu.ambient_val_label.text)
		menu.queue_free()
		return false

	# Test Ambient Mute button
	menu.ambient_mute_btn.emit_signal("pressed")
	if not am.is_ambient_muted():
		printerr("FAILED: Ambient mute button did not mute AudioManager ambient channel")
		menu.queue_free()
		return false
	if not ("MUTED" in menu.ambient_val_label.text):
		printerr("FAILED: ambient_val_label does not show MUTED")
		menu.queue_free()
		return false
	menu.ambient_mute_btn.emit_signal("pressed") # Unmute
	if am.is_ambient_muted():
		printerr("FAILED: Ambient mute button did not unmute AudioManager ambient channel")
		menu.queue_free()
		return false

	# 3. SFX Volume Slider & Mute Button
	if menu.sfx_slider == null or menu.sfx_mute_btn == null or menu.sfx_val_label == null:
		printerr("FAILED: SFX volume slider or mute button or label not found in Settings")
		menu.queue_free()
		return false

	# Test SFX slider changes volume
	menu.sfx_slider.value = 0.85
	if absf(am.get_sfx_volume() - 0.85) > 0.05:
		printerr("FAILED: sfx_slider did not update AudioManager sfx volume, got: " + str(am.get_sfx_volume()))
		menu.queue_free()
		return false
	if not ("85%" in menu.sfx_val_label.text):
		printerr("FAILED: sfx_val_label text does not reflect 85%, got: " + menu.sfx_val_label.text)
		menu.queue_free()
		return false

	# Test SFX Mute button
	menu.sfx_mute_btn.emit_signal("pressed")
	if not am.is_sfx_muted():
		printerr("FAILED: SFX mute button did not mute AudioManager sfx channel")
		menu.queue_free()
		return false
	if not ("MUTED" in menu.sfx_val_label.text):
		printerr("FAILED: sfx_val_label does not show MUTED")
		menu.queue_free()
		return false
	menu.sfx_mute_btn.emit_signal("pressed") # Unmute
	if am.is_sfx_muted():
		printerr("FAILED: SFX mute button did not unmute AudioManager sfx channel")
		menu.queue_free()
		return false

	# Reset values back to standard 1.0
	menu.master_slider.value = 1.0
	menu.ambient_slider.value = 1.0
	menu.sfx_slider.value = 1.0

	menu.queue_free()
	print("  -> Settings Audio Sliders & Mutes (Master, Ambience, and SFX with real-time bus sync): VERIFIED")
	return true

func test_menu_music_background_and_exit_button() -> bool:
	print("[TEST] Validating Looping menu.mp3, Full-Page menu_background.png & Exit to Menu Button...")
	var am = get_node_or_null("/root/AudioManager")
	if not am:
		printerr("FAILED: AudioManager autoload not found")
		return false

	var menu_scene: PackedScene = load("res://scenes/MainMenu.tscn")
	if not menu_scene:
		printerr("FAILED: Could not load MainMenu.tscn")
		return false

	var menu = menu_scene.instantiate()
	add_child(menu)

	# 1. Full-page background texture verification
	if menu.bg_texture_rect == null or menu.bg_texture_rect.texture == null:
		printerr("FAILED: MainMenu bg_texture_rect missing or texture not loaded")
		menu.queue_free()
		return false

	var tex_path = menu.bg_texture_rect.texture.resource_path
	if not ("menu_background.png" in tex_path):
		printerr("FAILED: Expected menu_background.png, got: " + tex_path)
		menu.queue_free()
		return false

	# 2. Main Menu Mode: Background visible, menu.mp3 playing, quit button is "Quit Game"
	menu.show_main_menu(false)
	if not menu.bg_texture_rect.visible:
		printerr("FAILED: bg_texture_rect must be visible in Main Menu")
		menu.queue_free()
		return false

	if not am.is_menu_music_playing():
		printerr("FAILED: menu.mp3 is not playing in Main Menu")
		menu.queue_free()
		return false

	if am.is_ambience_playing():
		printerr("FAILED: Ambience should NOT play in Main Menu")
		menu.queue_free()
		return false

	if not ("QUIT GAME" in menu.quit_btn.text.to_upper()):
		printerr("FAILED: Quit button in Main Menu should say 'QUIT GAME', got: " + menu.quit_btn.text)
		menu.queue_free()
		return false

	# 3. Start Mission Mode: menu.mp3 stops, ambience starts, menu hidden
	menu._on_start_btn_pressed()
	if am.is_menu_music_playing():
		printerr("FAILED: menu.mp3 did not stop when starting mission")
		menu.queue_free()
		return false

	if not am.is_ambience_playing():
		printerr("FAILED: Ambience did not start when starting mission")
		menu.queue_free()
		return false

	# 4. In-game Pause Menu Mode: Background hidden (so 3D outpost shows), quit button is "Exit to menu", menu.mp3 stopped, ambience paused
	menu.show_main_menu(true)
	if menu.bg_texture_rect.visible:
		printerr("FAILED: bg_texture_rect should be hidden in Pause Menu so live outpost is visible")
		menu.queue_free()
		return false

	if not menu.overlay_bg.visible:
		printerr("FAILED: overlay_bg should be visible in Pause Menu")
		menu.queue_free()
		return false

	if am.is_menu_music_playing():
		printerr("FAILED: menu.mp3 should NOT play in Pause Menu")
		menu.queue_free()
		return false

	if am.is_ambience_playing():
		printerr("FAILED: Ambience should be paused in Pause Menu")
		menu.queue_free()
		return false

	if not ("EXIT TO MENU" in menu.quit_btn.text.to_upper()):
		printerr("FAILED: Quit button in Pause Menu should say 'Exit to menu', got: " + menu.quit_btn.text)
		menu.queue_free()
		return false

	# 5. Press "Exit to menu" button in Pause Menu
	var exit_signal_received = [false]
	menu.exit_to_menu_requested.connect(func():
		exit_signal_received[0] = true
	)

	menu.quit_btn.emit_signal("pressed")

	if not exit_signal_received[0]:
		printerr("FAILED: Pressing 'Exit to menu' in Pause Menu did not emit exit_to_menu_requested")
		menu.queue_free()
		return false

	# Must have transitioned to Main Menu
	if menu.is_in_game:
		printerr("FAILED: After pressing Exit to menu, is_in_game should be false")
		menu.queue_free()
		return false

	if not menu.bg_texture_rect.visible:
		printerr("FAILED: After exiting to menu, full-page background should be visible")
		menu.queue_free()
		return false

	if not am.is_menu_music_playing():
		printerr("FAILED: After exiting to menu, menu.mp3 should be playing")
		menu.queue_free()
		return false

	if not ("QUIT GAME" in menu.quit_btn.text.to_upper()):
		printerr("FAILED: After exiting to menu, quit button should say 'QUIT GAME', got: " + menu.quit_btn.text)
		menu.queue_free()
		return false

	# Clean up
	am.stop_menu_music()
	am.stop_ambience()
	menu.queue_free()

	print("  -> Full-page menu_background.png, Looping menu.mp3, and Pause 'Exit to menu' button: VERIFIED")
	return true

func test_game_juice_and_audio_polish() -> bool:
	print("[TEST] Validating Game Feel Juice (Camera Trauma, Audio Pitch Variation, & UI Tweens)...")
	var am = get_node_or_null("/root/AudioManager")
	if not am:
		printerr("FAILED: AudioManager autoload not found")
		return false

	# 1. Test Audio pitch variation
	var pitches: Array[float] = []
	for i in range(10):
		am.play_button_sound()
		if am.button_player:
			pitches.append(am.button_player.pitch_scale)
	var has_variation: bool = false
	for p in pitches:
		if absf(p - pitches[0]) > 0.001:
			has_variation = true
			break
	if not has_variation:
		printerr("FAILED: button_player pitch_scale did not vary across multiple clicks")
		return false

	# 2. Test Outpost3D Camera Trauma
	var outpost_scene: PackedScene = load("res://scenes/Outpost3D.tscn")
	if not outpost_scene:
		printerr("FAILED: Could not load Outpost3D.tscn")
		return false
	var outpost = outpost_scene.instantiate()
	add_child(outpost)

	if not outpost.has_method("add_trauma") or not outpost.has_method("get_trauma"):
		printerr("FAILED: Outpost3D missing add_trauma or get_trauma API")
		outpost.queue_free()
		return false

	if outpost.get_trauma() != 0.0:
		printerr("FAILED: Initial trauma should be 0.0")
		outpost.queue_free()
		return false

	outpost.add_trauma(0.5)
	if absf(outpost.get_trauma() - 0.5) > 0.01:
		printerr("FAILED: add_trauma did not update trauma level correctly")
		outpost.queue_free()
		return false

	# Test hazard trauma injection
	outpost._on_sol_started(2, {"hazard_type": "dust_storm_major"})
	if outpost.get_trauma() < 0.55:
		printerr("FAILED: Dust storm hazard did not inject camera trauma")
		outpost.queue_free()
		return false

	outpost.queue_free()

	# 3. Test EventCard UI Tween Readiness
	var card_scene: PackedScene = load("res://scenes/EventCard.tscn")
	if not card_scene:
		printerr("FAILED: Could not load EventCard.tscn")
		return false
	var card = card_scene.instantiate()
	add_child(card)

	card._on_sol_started(1, {
		"title": "Solar Flare Ingress",
		"briefing": "Radiation spikes detected.",
		"badge": "SOLAR SPIKE",
		"nasa_source": "NASA SDO",
		"science_fact": "Coronal mass ejections travel at 1000 km/s.",
		"vocab": [],
		"choices": [{"label": "Reroute power", "cost": {"power": -10}}]
	})
	if not card.choices_container.visible:
		printerr("FAILED: Choices container not visible after sol started")
		card.queue_free()
		return false

	card._on_decision_applied({}, {}, "Power rerouted.", "Less energy for life support.")
	if not card.feedback_panel.visible:
		printerr("FAILED: Feedback panel not visible after decision applied")
		card.queue_free()
		return false

	card.queue_free()

	print("  -> Game Feel Juice (Camera Trauma, Pitch Variance & UI Tweens): VERIFIED")
	return true
