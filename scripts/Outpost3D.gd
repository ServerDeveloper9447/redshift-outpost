extends Node3D

signal module_interacted(module_name: String, status_text: String)
signal zoom_changed(current_dist: float, min_dist: float, max_dist: float)
signal rover_follow_changed(is_following: bool)

const MIN_CAM_DISTANCE: float = 24.0
const MAX_CAM_DISTANCE: float = 72.0
const DEFAULT_CAM_DISTANCE: float = 72.0

const DEFAULT_PITCH: float = 24.0
const DEFAULT_YAW: float = -32.0
const MIN_PITCH: float = 10.0
const MAX_PITCH: float = 65.0

var camera: Camera3D
var cam_distance: float = DEFAULT_CAM_DISTANCE
var target_cam_distance: float = DEFAULT_CAM_DISTANCE
var cam_yaw: float = DEFAULT_YAW
var cam_pitch: float = DEFAULT_PITCH
var cam_target: Vector3 = Vector3(0, 3.5, 0)

var target_cam_target: Vector3 = Vector3(0, 3.5, 0)
var is_following_rover: bool = false

var trauma: float = 0.0
var trauma_power: float = 2.0
var max_shake_offset: float = 0.75

var is_dragging: bool = false
var is_panning: bool = false
var last_mouse_pos: Vector2 = Vector2.ZERO
var last_pan_pos: Vector2 = Vector2.ZERO
var touch_drag_threshold: float = 6.0
var has_moved_significantly: bool = false
var touch_points: Dictionary = {}
var prev_pinch_distance: float = 0.0
var last_click_time: float = -1.0
var last_click_pos: Vector2 = Vector2.ZERO

var main_dome_mesh: MeshInstance3D
var dome_light: OmniLight3D
var bio_dome_mesh: MeshInstance3D
var bio_light: OmniLight3D
var solar_array_node: Node3D
var comms_dish_node: Node3D
var comms_dish_mesh: Node3D
var martian_rock_positions: Array[Vector3] = []
var rtg_node: Node3D
var isru_node: Node3D
var weather_mast_node: Node3D
var rover_node: Node3D

var rover_waypoints: Array[Vector3] = [
	Vector3(3.0, 0.22, 13.0),

	Vector3(11.0, 0.22, 14.5),

	Vector3(18.0, 0.22, 11.5),

	Vector3(23.5, 0.22, 3.0),

	Vector3(22.5, 0.22, -8.5),

	Vector3(13.0, 0.22, -19.0),

	Vector3(0.0, 0.22, -21.5),

	Vector3(-13.0, 0.22, -19.5),

	Vector3(-21.5, 0.22, -11.0),

	Vector3(-23.0, 0.22, 2.0),

	Vector3(-18.5, 0.22, 13.0),

	Vector3(-10.0, 0.22, 16.0),

	Vector3(0.0, 0.22, 18.0),

	Vector3(7.5, 0.22, 21.5),

	Vector3(-5.5, 0.22, 22.0)

]

var rover_nav_edges: Array = [
	[1, 11, 12],

	[0, 2, 13],

	[1, 3, 13],

	[2, 4],

	[3, 5],

	[4, 6],

	[5, 7],

	[6, 8],

	[7, 9],

	[8, 10],

	[9, 11, 14],

	[0, 10, 14],

	[0, 1, 11, 13, 14],

	[1, 2, 12, 14],

	[10, 11, 12, 13]

]

var rover_current_wp_idx: int = 0
var rover_target_wp_idx: int = 1
var rover_target_pos: Vector3 = Vector3(11.0, 0.22, 14.5)
var rover_state: String = "IDLE"
var rover_state_timer: float = 3.0
var rover_drive_speed: float = 1.35
var rover_turn_speed: float = 1.6
var rover_anim_timer: float = 0.0
var outer_shield_dome: MeshInstance3D
var outer_shield_mat: StandardMaterial3D
var dust_particles: CPUParticles3D
var ambient_dust_motes: CPUParticles3D
var flare_particles: CPUParticles3D
var sun_light: DirectionalLight3D
var wind_gust_timer: float = 0.0
var world_environment_node: WorldEnvironment
var current_env: Environment

var anim_timer: float = 0.0
var dish_pulse_timer: float = 0.0
var dish_is_pulsing: bool = false
var solar_cleaning_timer: float = 0.0

var current_hazard: String = "normal"
var power_level: float = 100.0
var shield_level: float = 100.0

func _ready() -> void:
	_setup_camera()
	_setup_environment_and_lighting()
	_create_expansive_martian_planetary_surface()
	_create_grand_command_dome()
	_create_greenhouse_biodome()
	_create_connecting_tunnels()
	_create_nasa_realistic_objects()
	_create_ares_rover()
	_create_colossal_outer_shield_dome()
	_create_dust_particles()
	_connect_game_signals()
	_update_camera_transform()
	zoom_changed.emit(target_cam_distance, MIN_CAM_DISTANCE, MAX_CAM_DISTANCE)

func _setup_camera() -> void:
	camera = Camera3D.new()
	camera.name = "OrbitCamera"
	camera.current = true
	camera.fov = 48.0
	camera.near = 0.2
	camera.far = 1600.0

	add_child(camera)

func _setup_environment_and_lighting() -> void:
	var env: Environment = Environment.new()
	var sky_mat: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("180a06")

	sky_mat.sky_horizon_color = Color("e07844")

	sky_mat.ground_bottom_color = Color("381308")

	sky_mat.ground_horizon_color = Color("c45e34")
	sky_mat.sun_angle_max = 30.0
	sky_mat.energy_multiplier = 1.35

	var sky: Sky = Sky.new()
	sky.sky_material = sky_mat

	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.75
	env.ambient_light_color = Color("e07a5f")
	env.ambient_light_energy = 0.95

	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.08

	env.glow_enabled = true
	env.glow_normalized = true
	env.glow_intensity = 0.65
	env.glow_bloom = 0.22
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.glow_hdr_threshold = 1.0

	env.adjustment_enabled = true
	env.adjustment_contrast = 1.14
	env.adjustment_saturation = 1.18

	env.fog_enabled = true
	env.fog_light_color = Color("cf6842")
	env.fog_light_energy = 0.95
	env.fog_density = 0.0032
	env.fog_aerial_perspective = 0.65
	env.fog_sky_affect = 0.55
	env.fog_height = 14.0
	env.fog_height_density = 0.05

	var world_env: WorldEnvironment = WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)
	world_environment_node = world_env
	current_env = env

	# respect for gamedevs++
	sun_light = DirectionalLight3D.new()
	sun_light.rotation_degrees = Vector3(-45, 40, 0)
	sun_light.light_color = Color("fff3e2")
	sun_light.light_energy = 2.1
	sun_light.shadow_enabled = true
	sun_light.directional_shadow_max_distance = 300.0
	add_child(sun_light)

	var fill_light: DirectionalLight3D = DirectionalLight3D.new()
	fill_light.rotation_degrees = Vector3(25, -140, 0)
	fill_light.light_color = Color("d66848")
	fill_light.light_energy = 0.75
	add_child(fill_light)

func _create_expansive_martian_planetary_surface() -> void:
	var ground_mesh: MeshInstance3D = MeshInstance3D.new()
	ground_mesh.name = "PlanetaryGroundMesh"
	var ground_plane: PlaneMesh = PlaneMesh.new()
	ground_plane.size = Vector2(2400.0, 2400.0)
	ground_plane.subdivide_width = 64
	ground_plane.subdivide_depth = 64
	ground_mesh.mesh = ground_plane
	ground_mesh.position = Vector3(0, 0, 0)

	var ground_mat: StandardMaterial3D = StandardMaterial3D.new()
	var ground_tex: Texture2D = load("res://assets/textures/red-ground.jpg") as Texture2D
	if ground_tex:
		ground_mat.albedo_texture = ground_tex
		ground_mat.uv1_scale = Vector3(150.0, 150.0, 1.0)
		ground_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		ground_mat.albedo_color = Color(1.0, 1.0, 1.0)
	else:
		ground_mat.albedo_color = Color("bd4f32")

	ground_mat.roughness = 0.88
	ground_mesh.material_override = ground_mat
	add_child(ground_mesh)

	var rock_meshes: Array[Mesh] = []
	var rock_data: Array[Dictionary] = []
	var rock_mat: Material = null
	var rock_scene = load("res://assets/models/mars_rocks.glb")
	if rock_scene:
		var temp_inst = rock_scene.instantiate()
		for i in range(1, 16):
			var n_name = "Mars_rock_%03d" % i
			var r_node = temp_inst.find_child(n_name, true, false)
			if r_node:
				for sub in r_node.get_children():
					if sub is MeshInstance3D and sub.mesh:
						var aabb = sub.mesh.get_aabb()
						var r_xz = maxf(aabb.size.x, aabb.size.z) * 0.5
						rock_meshes.append(sub.mesh)
						rock_data.append({
							"mesh": sub.mesh,
							"radius": r_xz,
							"height": aabb.size.y
						})
						if rock_mat == null:
							rock_mat = sub.get_active_material(0)
						break
		temp_inst.queue_free()

	_create_colossal_rock_mountains(rock_data, rock_mat)

	var crater_rim: MeshInstance3D = MeshInstance3D.new()
	var torus: TorusMesh = TorusMesh.new()
	torus.inner_radius = 22.0
	torus.outer_radius = 28.0
	crater_rim.mesh = torus
	crater_rim.position = Vector3(48.0, 0.4, 32.0)
	crater_rim.scale = Vector3(1.0, 0.5, 1.0)
	var crater_mat: StandardMaterial3D = StandardMaterial3D.new()
	crater_mat.albedo_color = Color("8c321b")
	crater_mat.roughness = 0.95
	crater_rim.material_override = crater_mat
	add_child(crater_rim)

	_create_martian_rocks(rock_meshes, rock_mat)

func _create_colossal_rock_mountains(rock_data: Array[Dictionary], rock_mat: Material) -> void:
	# i have no fucking idea what is happening
	var mountain_container = Node3D.new()
	mountain_container.name = "HorizonRockMountains"
	add_child(mountain_container)

	if rock_data.size() > 0:
		var rng = RandomNumberGenerator.new()
		rng.seed = 20260412

		var ring3_count = 60
		for i in range(ring3_count):
			var r_info = rock_data[rng.randi() % rock_data.size()]
			var mi = MeshInstance3D.new()
			mi.mesh = r_info["mesh"]
			if rock_mat:
				mi.material_override = rock_mat

			var angle = (float(i) / float(ring3_count)) * TAU + rng.randf_range(-0.02, 0.02)
			var dist = rng.randf_range(255.0, 280.0)
			var target_diam = rng.randf_range(65.0, 95.0)
			var target_h = rng.randf_range(38.0, 65.0)

			var scale_xz = (target_diam * 0.5) / maxf(r_info["radius"], 0.4)
			var scale_y = target_h / maxf(r_info["height"], 0.4)
			mi.scale = Vector3(scale_xz * rng.randf_range(0.92, 1.12), scale_y, scale_xz * rng.randf_range(0.92, 1.12))
			mi.position = Vector3(cos(angle) * dist, -3.0, sin(angle) * dist)
			mi.rotation_degrees = Vector3(rng.randf_range(-8.0, 8.0), rng.randf_range(0.0, 360.0), rng.randf_range(-8.0, 8.0))
			mountain_container.add_child(mi)

		var ring2_count = 44
		for i in range(ring2_count):
			var r_info = rock_data[rng.randi() % rock_data.size()]
			var mi = MeshInstance3D.new()
			mi.mesh = r_info["mesh"]
			if rock_mat:
				mi.material_override = rock_mat

			var angle = (float(i) + 0.5) / float(ring2_count) * TAU + rng.randf_range(-0.03, 0.03)
			var dist = rng.randf_range(200.0, 230.0)
			var target_diam = rng.randf_range(55.0, 80.0)
			var target_h = rng.randf_range(26.0, 48.0)

			var scale_xz = (target_diam * 0.5) / maxf(r_info["radius"], 0.4)
			var scale_y = target_h / maxf(r_info["height"], 0.4)
			mi.scale = Vector3(scale_xz * rng.randf_range(0.92, 1.1), scale_y, scale_xz * rng.randf_range(0.92, 1.1))
			mi.position = Vector3(cos(angle) * dist, -2.5, sin(angle) * dist)
			mi.rotation_degrees = Vector3(rng.randf_range(-7.0, 7.0), rng.randf_range(0.0, 360.0), rng.randf_range(-7.0, 7.0))
			mountain_container.add_child(mi)

		var ring1_count = 28
		for i in range(ring1_count):
			var r_info = rock_data[rng.randi() % rock_data.size()]
			var mi = MeshInstance3D.new()
			mi.mesh = r_info["mesh"]
			if rock_mat:
				mi.material_override = rock_mat

			var angle = (float(i) / float(ring1_count)) * TAU + rng.randf_range(-0.04, 0.04)
			var dist = rng.randf_range(155.0, 185.0)
			var target_diam = rng.randf_range(42.0, 65.0)
			var target_h = rng.randf_range(18.0, 34.0)

			var scale_xz = (target_diam * 0.5) / maxf(r_info["radius"], 0.4)
			var scale_y = target_h / maxf(r_info["height"], 0.4)
			mi.scale = Vector3(scale_xz * rng.randf_range(0.9, 1.1), scale_y, scale_xz * rng.randf_range(0.9, 1.1))
			mi.position = Vector3(cos(angle) * dist, -2.0, sin(angle) * dist)
			mi.rotation_degrees = Vector3(rng.randf_range(-6.0, 6.0), rng.randf_range(0.0, 360.0), rng.randf_range(-6.0, 6.0))
			mountain_container.add_child(mi)

		var ring4_count = 36
		for i in range(ring4_count):
			var r_info = rock_data[rng.randi() % rock_data.size()]
			var mi = MeshInstance3D.new()
			mi.mesh = r_info["mesh"]
			if rock_mat:
				mi.material_override = rock_mat

			var angle = (float(i) + 0.25) / float(ring4_count) * TAU + rng.randf_range(-0.03, 0.03)
			var dist = rng.randf_range(360.0, 440.0)
			var target_diam = rng.randf_range(100.0, 150.0)
			var target_h = rng.randf_range(52.0, 85.0)

			var scale_xz = (target_diam * 0.5) / maxf(r_info["radius"], 0.4)
			var scale_y = target_h / maxf(r_info["height"], 0.4)
			mi.scale = Vector3(scale_xz * rng.randf_range(0.95, 1.15), scale_y, scale_xz * rng.randf_range(0.95, 1.15))
			mi.position = Vector3(cos(angle) * dist, -4.0, sin(angle) * dist)
			mi.rotation_degrees = Vector3(rng.randf_range(-8.0, 8.0), rng.randf_range(0.0, 360.0), rng.randf_range(-8.0, 8.0))
			mountain_container.add_child(mi)
	else:
		_create_fallback_mountains(mountain_container)

func _create_fallback_mountains(parent: Node3D) -> void:
	var mtn_mat: StandardMaterial3D = StandardMaterial3D.new()
	mtn_mat.albedo_color = Color("94341c")
	mtn_mat.roughness = 0.95
	var r_mesh: SphereMesh = SphereMesh.new()
	r_mesh.radius = 1.0
	r_mesh.height = 2.0
	var ring_count = 48
	for i in range(ring_count):
		var angle = (float(i) / float(ring_count)) * TAU
		var dist = 260.0
		var ridge: MeshInstance3D = MeshInstance3D.new()
		ridge.mesh = r_mesh
		ridge.position = Vector3(cos(angle) * dist, 10.0, sin(angle) * dist)
		ridge.scale = Vector3(55.0, 35.0, 55.0)
		ridge.material_override = mtn_mat
		parent.add_child(ridge)

func _create_martian_rocks(rock_meshes: Array[Mesh], rock_mat: Material) -> void:
	# i wrote this because i hate myself
	var rocks_container = Node3D.new()
	rocks_container.name = "MartianRocks"
	add_child(rocks_container)

	if rock_meshes.size() > 0:
		var rng = RandomNumberGenerator.new()
		rng.seed = 20261014

		var near_count = 28
		for i in range(near_count):
			var angle = (float(i) / float(near_count)) * TAU + rng.randf_range(-0.15, 0.15)
			var dist = rng.randf_range(18.5, 30.5)
			var rx = cos(angle) * dist
			var rz = sin(angle) * dist
			if abs(rx) < 22.5 and abs(rz) * 1.3 < 22.5:
				rx = sign(rx) * 23.5
			var near_rover_wp = false
			for wp in rover_waypoints:
				if Vector2(rx, rz).distance_to(Vector2(wp.x, wp.z)) < 2.2:
					near_rover_wp = true
					break
			if near_rover_wp:
				continue
			var scale_factor = rng.randf_range(0.7, 2.0)
			_spawn_rock_instance(rocks_container, rock_meshes, rock_mat, Vector3(rx, 0.0, rz), scale_factor, rng)

		var outer_apron_count = 45
		for i in range(outer_apron_count):
			var angle = rng.randf_range(0.0, TAU)
			var dist = rng.randf_range(34.5, 75.0)
			var rx = cos(angle) * dist
			var rz = sin(angle) * dist
			var scale_factor = rng.randf_range(0.8, 2.5)
			_spawn_rock_instance(rocks_container, rock_meshes, rock_mat, Vector3(rx, 0.0, rz), scale_factor, rng)

		var plains_count = 60
		for i in range(plains_count):
			var angle = rng.randf_range(0.0, TAU)
			var dist = rng.randf_range(75.0, 175.0)
			var rx = cos(angle) * dist
			var rz = sin(angle) * dist
			var scale_factor = rng.randf_range(1.0, 3.2)
			_spawn_rock_instance(rocks_container, rock_meshes, rock_mat, Vector3(rx, 0.0, rz), scale_factor, rng)

		var foothill_count = 40
		for i in range(foothill_count):
			var angle = rng.randf_range(0.0, TAU)
			var dist = rng.randf_range(175.0, 320.0)
			var rx = cos(angle) * dist
			var rz = sin(angle) * dist
			var scale_factor = rng.randf_range(2.0, 4.4)

			_spawn_rock_instance(rocks_container, rock_meshes, rock_mat, Vector3(rx, 0.2, rz), scale_factor, rng)

		var crater_count = 28
		for i in range(crater_count):
			var angle = rng.randf_range(0.0, TAU)
			var dist = rng.randf_range(20.0, 27.5)
			var rx = 48.0 + cos(angle) * dist
			var rz = 32.0 + sin(angle) * dist
			var scale_factor = rng.randf_range(1.3, 3.8)

			_spawn_rock_instance(rocks_container, rock_meshes, rock_mat, Vector3(rx, 0.35, rz), scale_factor, rng)
	else:
		_create_fallback_procedural_rocks(rocks_container)

func _spawn_rock_instance(parent: Node3D, meshes: Array[Mesh], mat: Material, pos: Vector3, scale_mult: float, rng: RandomNumberGenerator) -> void:
	var mi = MeshInstance3D.new()
	var mesh_idx = rng.randi() % meshes.size()
	mi.mesh = meshes[mesh_idx]
	if mat:
		mi.material_override = mat

	var sx = scale_mult * rng.randf_range(0.92, 1.08)
	var sy = scale_mult * rng.randf_range(0.85, 1.15)
	var sz = scale_mult * rng.randf_range(0.92, 1.08)
	mi.scale = Vector3(sx, sy, sz)

	mi.position = Vector3(pos.x, pos.y + rng.randf_range(0.02, 0.12) * sy, pos.z)
	mi.rotation_degrees = Vector3(rng.randf_range(-6.0, 6.0), rng.randf_range(0.0, 360.0), rng.randf_range(-6.0, 6.0))
	parent.add_child(mi)
	martian_rock_positions.append(mi.position)

func _create_fallback_procedural_rocks(parent: Node3D) -> void:
	var rock_mat: StandardMaterial3D = StandardMaterial3D.new()
	rock_mat.albedo_color = Color("692916")
	rock_mat.roughness = 0.95
	var boulder_positions: Array[Vector3] = [
		Vector3(-24.5, 0.5, 12.5), Vector3(26.5, 0.6, -14.0), Vector3(-25.0, 0.7, -18.5),
		Vector3(28.5, 0.5, 18.0), Vector3(-16.0, 0.4, -24.5), Vector3(20.5, 0.5, 25.5),
		Vector3(-8.0, 0.35, 22.5), Vector3(12.5, 0.35, -22.0), Vector3(0.0, 0.4, -28.0)
	]
	for bpos in boulder_positions:
		var rock: MeshInstance3D = MeshInstance3D.new()
		var s_mesh: SphereMesh = SphereMesh.new()
		s_mesh.radius = randf_range(0.8, 1.8)
		s_mesh.height = s_mesh.radius * 1.4
		rock.mesh = s_mesh
		rock.position = bpos
		rock.scale = Vector3(1.3, 0.65, 1.1)
		rock.material_override = rock_mat
		parent.add_child(rock)
		martian_rock_positions.append(rock.position)

func _create_grand_command_dome() -> void:
	# humans saw the beautiful nature and decided to build ts
	var slab: MeshInstance3D = MeshInstance3D.new()
	var slab_box: BoxMesh = BoxMesh.new()
	slab_box.size = Vector3(42.0, 0.45, 32.0)
	slab.mesh = slab_box
	slab.position = Vector3(0, 0.22, 0)
	var slab_mat: StandardMaterial3D = StandardMaterial3D.new()
	slab_mat.albedo_color = Color("28303d")
	slab_mat.roughness = 0.55
	slab.material_override = slab_mat
	add_child(slab)

	var dome_root: Node3D = Node3D.new()
	dome_root.name = "Module_MainDome"
	dome_root.position = Vector3(-5.0, 0.45, 0.0)
	add_child(dome_root)

	main_dome_mesh = MeshInstance3D.new()
	var dome_sphere: SphereMesh = SphereMesh.new()
	dome_sphere.radius = 8.5
	dome_sphere.height = 8.5
	dome_sphere.is_hemisphere = true
	main_dome_mesh.mesh = dome_sphere

	var dome_mat: StandardMaterial3D = StandardMaterial3D.new()
	dome_mat.albedo_color = Color("f1f5f9")
	dome_mat.metallic = 0.25
	dome_mat.roughness = 0.3
	main_dome_mesh.material_override = dome_mat
	dome_root.add_child(main_dome_mesh)

	var rib1: MeshInstance3D = MeshInstance3D.new()
	var tor1: TorusMesh = TorusMesh.new()
	tor1.inner_radius = 8.35
	tor1.outer_radius = 8.55
	rib1.mesh = tor1
	rib1.position = Vector3(0, 2.8, 0)
	var rib_mat: StandardMaterial3D = StandardMaterial3D.new()
	rib_mat.albedo_color = Color("475569")
	rib1.material_override = rib_mat
	dome_root.add_child(rib1)

	var rib2: MeshInstance3D = MeshInstance3D.new()
	var tor2: TorusMesh = TorusMesh.new()
	tor2.inner_radius = 6.4
	tor2.outer_radius = 6.6
	rib2.mesh = tor2
	rib2.position = Vector3(0, 5.6, 0)
	rib2.material_override = rib_mat
	dome_root.add_child(rib2)

	var chevron: MeshInstance3D = MeshInstance3D.new()
	var tor_strip: TorusMesh = TorusMesh.new()
	tor_strip.inner_radius = 8.42
	tor_strip.outer_radius = 8.58
	chevron.mesh = tor_strip
	chevron.position = Vector3(0, 4.2, 0)
	var chev_mat: StandardMaterial3D = StandardMaterial3D.new()
	chev_mat.albedo_color = Color("e11d48")
	chevron.material_override = chev_mat
	dome_root.add_child(chevron)

	for ang in [-38.0, -19.0, 0.0, 19.0, 38.0]:
		var win: MeshInstance3D = MeshInstance3D.new()
		var w_mesh: SphereMesh = SphereMesh.new()
		w_mesh.radius = 1.1
		w_mesh.height = 0.5
		win.mesh = w_mesh
		var rad: float = deg_to_rad(ang)
		win.position = Vector3(sin(rad) * 8.1, 4.4, cos(rad) * 8.1)
		win.scale = Vector3(1.0, 0.85, 0.3)
		var win_mat: StandardMaterial3D = StandardMaterial3D.new()
		win_mat.albedo_color = Color("fbbf24")
		win_mat.emission_enabled = true
		win_mat.emission = Color("fbbf24")
		win_mat.emission_energy_multiplier = 2.4
		win.material_override = win_mat
		dome_root.add_child(win)

	dome_light = OmniLight3D.new()
	dome_light.position = Vector3(0, 4.8, 0)
	dome_light.light_color = Color("fbbf24")
	dome_light.light_energy = 3.2
	dome_light.omni_range = 14.0
	dome_root.add_child(dome_light)

	var airlock: MeshInstance3D = MeshInstance3D.new()
	var al_box: BoxMesh = BoxMesh.new()
	al_box.size = Vector3(3.6, 3.2, 3.8)
	airlock.mesh = al_box
	airlock.position = Vector3(-5.0, 1.8, 8.8)
	var al_mat: StandardMaterial3D = StandardMaterial3D.new()
	al_mat.albedo_color = Color("334155")
	airlock.material_override = al_mat
	add_child(airlock)

	var door_wheel: MeshInstance3D = MeshInstance3D.new()
	var dw_torus: TorusMesh = TorusMesh.new()
	dw_torus.inner_radius = 0.32
	dw_torus.outer_radius = 0.52
	door_wheel.mesh = dw_torus
	door_wheel.position = Vector3(-5.0, 1.8, 10.72)
	door_wheel.rotation_degrees = Vector3(90, 0, 0)
	var dw_mat: StandardMaterial3D = StandardMaterial3D.new()
	dw_mat.albedo_color = Color("f59e0b")
	door_wheel.material_override = dw_mat
	add_child(door_wheel)

	var al_light: OmniLight3D = OmniLight3D.new()
	al_light.position = Vector3(-5.0, 3.6, 10.8)
	al_light.light_color = Color("22c55e")
	al_light.light_energy = 1.6
	al_light.omni_range = 3.5
	add_child(al_light)

	var ramp: MeshInstance3D = MeshInstance3D.new()
	var r_box: BoxMesh = BoxMesh.new()
	r_box.size = Vector3(3.4, 0.25, 3.2)
	ramp.mesh = r_box
	ramp.position = Vector3(-5.0, 0.25, 12.0)
	ramp.rotation_degrees = Vector3(-8, 0, 0)
	ramp.material_override = al_mat
	add_child(ramp)

func _create_greenhouse_biodome() -> void:
	var bio_root: Node3D = Node3D.new()
	bio_root.name = "Module_Biodome"
	bio_root.position = Vector3(9.5, 0.45, 1.5)
	add_child(bio_root)

	bio_dome_mesh = MeshInstance3D.new()
	var bio_sphere: SphereMesh = SphereMesh.new()
	bio_sphere.radius = 6.2
	bio_sphere.height = 6.2
	bio_sphere.is_hemisphere = true
	bio_dome_mesh.mesh = bio_sphere

	var bio_mat: StandardMaterial3D = StandardMaterial3D.new()
	bio_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bio_mat.albedo_color = Color(0.1, 0.88, 0.48, 0.65)
	bio_mat.roughness = 0.1
	bio_mat.emission_enabled = true
	bio_mat.emission = Color(0.08, 0.95, 0.35)
	bio_mat.emission_energy_multiplier = 0.55
	bio_dome_mesh.material_override = bio_mat
	bio_root.add_child(bio_dome_mesh)

	var algae_mat: StandardMaterial3D = StandardMaterial3D.new()
	algae_mat.albedo_color = Color("10b981")
	algae_mat.emission_enabled = true
	algae_mat.emission = Color("10b981")
	algae_mat.emission_energy_multiplier = 2.0

	for ax in [-2.2, 0.0, 2.2]:
		for az in [-1.8, 1.8]:
			var tube: MeshInstance3D = MeshInstance3D.new()
			var t_cyl: CylinderMesh = CylinderMesh.new()
			t_cyl.top_radius = 0.45
			t_cyl.bottom_radius = 0.45
			t_cyl.height = 3.6
			tube.mesh = t_cyl
			tube.position = Vector3(ax, 1.8, az)
			tube.material_override = algae_mat
			bio_root.add_child(tube)

	bio_light = OmniLight3D.new()
	bio_light.position = Vector3(0, 3.5, 0)
	bio_light.light_color = Color("34d399")
	bio_light.light_energy = 3.6
	bio_light.omni_range = 10.0
	bio_root.add_child(bio_light)

func _create_connecting_tunnels() -> void:
	var tunnel: MeshInstance3D = MeshInstance3D.new()
	var tun_cyl: CylinderMesh = CylinderMesh.new()
	tun_cyl.top_radius = 1.6
	tun_cyl.bottom_radius = 1.6
	tun_cyl.height = 7.5
	tunnel.mesh = tun_cyl
	tunnel.position = Vector3(2.25, 1.6, 0.75)
	tunnel.rotation_degrees = Vector3(0, 0, 90)

	var tun_mat: StandardMaterial3D = StandardMaterial3D.new()
	tun_mat.albedo_color = Color("64748b")
	tun_mat.metallic = 0.3
	tunnel.material_override = tun_mat
	add_child(tunnel)

	for rx in [-0.5, 1.3, 3.1, 4.9]:
		var ring: MeshInstance3D = MeshInstance3D.new()
		var r_tor: TorusMesh = TorusMesh.new()
		r_tor.inner_radius = 1.62
		r_tor.outer_radius = 1.78
		ring.mesh = r_tor
		ring.position = Vector3(rx, 1.6, 0.75)
		ring.rotation_degrees = Vector3(0, 0, 90)
		var r_mat: StandardMaterial3D = StandardMaterial3D.new()
		r_mat.albedo_color = Color("334155")
		ring.material_override = r_mat
		add_child(ring)

func _create_nasa_realistic_objects() -> void:
	# the ai agent wrote this and uninstalled itself
	var dark_metal: StandardMaterial3D = StandardMaterial3D.new()
	dark_metal.albedo_color = Color("1e293b")
	dark_metal.metallic = 0.6

	rtg_node = Node3D.new()
	rtg_node.name = "Module_RTG"
	rtg_node.position = Vector3(-16.0, 0.2, 5.0)
	add_child(rtg_node)

	var rtg_core: MeshInstance3D = MeshInstance3D.new()
	var rc_cyl: CylinderMesh = CylinderMesh.new()
	rc_cyl.top_radius = 0.9
	rc_cyl.bottom_radius = 0.95
	rc_cyl.height = 3.2
	rtg_core.mesh = rc_cyl
	rtg_core.position = Vector3(0, 1.6, 0)
	var rtg_mat: StandardMaterial3D = StandardMaterial3D.new()
	rtg_mat.albedo_color = Color("292524")
	rtg_core.material_override = rtg_mat
	rtg_node.add_child(rtg_core)

	var fin_mat: StandardMaterial3D = StandardMaterial3D.new()
	fin_mat.albedo_color = Color("1c1917")
	fin_mat.metallic = 0.7

	for i in range(8):
		var fin: MeshInstance3D = MeshInstance3D.new()
		var f_box: BoxMesh = BoxMesh.new()
		f_box.size = Vector3(0.1, 2.5, 0.9)
		fin.mesh = f_box
		var angle: float = i * (PI / 4.0)
		fin.position = Vector3(sin(angle) * 1.25, 1.6, cos(angle) * 1.25)
		fin.rotation_degrees = Vector3(0, rad_to_deg(angle), 0)
		fin.material_override = fin_mat
		rtg_node.add_child(fin)

	var cable: MeshInstance3D = MeshInstance3D.new()
	var c_box: BoxMesh = BoxMesh.new()
	c_box.size = Vector3(8.0, 0.15, 0.2)
	cable.mesh = c_box
	cable.position = Vector3(4.5, 0.15, -2.0)
	cable.rotation_degrees = Vector3(0, -22, 0)
	cable.material_override = dark_metal
	rtg_node.add_child(cable)

	isru_node = Node3D.new()
	isru_node.name = "Module_ISRU"
	isru_node.position = Vector3(-13.0, 0.2, -9.0)
	add_child(isru_node)

	var frame: MeshInstance3D = MeshInstance3D.new()
	var fr_box: BoxMesh = BoxMesh.new()
	fr_box.size = Vector3(6.5, 0.45, 3.8)
	frame.mesh = fr_box
	frame.position = Vector3(0, 0.22, 0)
	frame.material_override = dark_metal
	isru_node.add_child(frame)

	var sphere_mat: StandardMaterial3D = StandardMaterial3D.new()
	sphere_mat.albedo_color = Color("f8fafc")
	sphere_mat.metallic = 0.4
	sphere_mat.roughness = 0.2

	for sx in [-1.8, 1.8]:
		var sphere: MeshInstance3D = MeshInstance3D.new()
		var sp_mesh: SphereMesh = SphereMesh.new()
		sp_mesh.radius = 1.6
		sp_mesh.height = 3.2
		sphere.mesh = sp_mesh
		sphere.position = Vector3(sx, 2.0, 0)
		sphere.material_override = sphere_mat
		isru_node.add_child(sphere)

	var tower: MeshInstance3D = MeshInstance3D.new()
	var tw_cyl: CylinderMesh = CylinderMesh.new()
	tw_cyl.top_radius = 0.4
	tw_cyl.bottom_radius = 0.45
	tw_cyl.height = 4.0
	tower.mesh = tw_cyl
	tower.position = Vector3(0, 2.0, -1.2)
	var tw_mat: StandardMaterial3D = StandardMaterial3D.new()
	tw_mat.albedo_color = Color("94a3b8")
	tower.material_override = tw_mat
	isru_node.add_child(tower)

	solar_array_node = Node3D.new()
	solar_array_node.name = "Module_SolarArray"
	solar_array_node.position = Vector3(4.0, 0.2, -13.0)
	add_child(solar_array_node)

	var mast: MeshInstance3D = MeshInstance3D.new()
	var mast_cyl: CylinderMesh = CylinderMesh.new()
	mast_cyl.top_radius = 0.22
	mast_cyl.bottom_radius = 0.28
	mast_cyl.height = 4.2
	mast.mesh = mast_cyl
	mast.position = Vector3(0, 2.1, 0)
	mast.material_override = dark_metal
	solar_array_node.add_child(mast)

	var xbar: MeshInstance3D = MeshInstance3D.new()
	var x_box: BoxMesh = BoxMesh.new()
	x_box.size = Vector3(7.5, 0.22, 0.22)
	xbar.mesh = x_box
	xbar.position = Vector3(0, 4.0, 0)
	xbar.material_override = dark_metal
	solar_array_node.add_child(xbar)

	for side in [-1.0, 1.0]:
		var panel: MeshInstance3D = MeshInstance3D.new()
		var p_box: BoxMesh = BoxMesh.new()
		p_box.size = Vector3(3.2, 0.1, 4.2)
		panel.mesh = p_box
		panel.position = Vector3(side * 2.3, 4.0, 0)
		panel.rotation_degrees = Vector3(28, 0, 0)

		var p_mat: StandardMaterial3D = StandardMaterial3D.new()
		p_mat.albedo_color = Color("0a2540")
		p_mat.metallic = 0.7
		p_mat.roughness = 0.15
		p_mat.emission_enabled = true
		p_mat.emission = Color("1e40af")
		p_mat.emission_energy_multiplier = 0.35
		panel.material_override = p_mat
		solar_array_node.add_child(panel)

	weather_mast_node = Node3D.new()
	weather_mast_node.name = "Module_WeatherMast"
	weather_mast_node.position = Vector3(17.0, 0.2, -6.0)
	add_child(weather_mast_node)

	var w_mast: MeshInstance3D = MeshInstance3D.new()
	var wm_cyl: CylinderMesh = CylinderMesh.new()
	wm_cyl.top_radius = 0.1
	wm_cyl.bottom_radius = 0.2
	wm_cyl.height = 5.8
	w_mast.mesh = wm_cyl
	w_mast.position = Vector3(0, 2.9, 0)
	w_mast.material_override = dark_metal
	weather_mast_node.add_child(w_mast)

	for b_angle in [0.0, 120.0, 240.0]:
		var boom: MeshInstance3D = MeshInstance3D.new()
		var b_cyl: CylinderMesh = CylinderMesh.new()
		b_cyl.top_radius = 0.05
		b_cyl.bottom_radius = 0.05
		b_cyl.height = 1.1
		boom.mesh = b_cyl
		boom.position = Vector3(sin(deg_to_rad(b_angle)) * 0.55, 5.2, cos(deg_to_rad(b_angle)) * 0.55)
		boom.rotation_degrees = Vector3(90, b_angle, 0)
		boom.material_override = dark_metal
		weather_mast_node.add_child(boom)

	comms_dish_node = Node3D.new()
	comms_dish_node.name = "Module_CommsDish"
	comms_dish_node.position = Vector3(-4.0, 0.22, -15.0)
	add_child(comms_dish_node)

	var post_scene = load("res://assets/models/Tall Dish (post).glb")
	var turntable_scene = load("res://assets/models/Tall Dish (turntable).glb")
	var dish_scene = load("res://assets/models/Tall Dish (dish).glb")

	if post_scene and turntable_scene and dish_scene:
		var s = 0.006
		var base_y = 1025.0 * s


		var post_inst = post_scene.instantiate()
		post_inst.scale = Vector3(s, s, s)
		post_inst.position.y = base_y
		comms_dish_node.add_child(post_inst)

		var turntable_root = Node3D.new()
		turntable_root.name = "TurntableRoot"
		comms_dish_node.add_child(turntable_root)

		var turntable_inst = turntable_scene.instantiate()
		turntable_inst.scale = Vector3(s, s, s)
		turntable_inst.position.y = base_y
		turntable_root.add_child(turntable_inst)

		var dish_inst = dish_scene.instantiate()
		dish_inst.scale = Vector3(s, s, s)
		dish_inst.position.y = base_y
		turntable_root.add_child(dish_inst)

		comms_dish_mesh = turntable_root


		var beacon: OmniLight3D = OmniLight3D.new()
		beacon.name = "BeaconLight"
		beacon.position = Vector3(0, 10.4, 0)
		beacon.light_color = Color("ef4444")
		beacon.light_energy = 2.8
		beacon.omni_range = 8.0
		comms_dish_node.add_child(beacon)
	else:
		_create_fallback_comms_mast()

	var crate_colors = [Color("e06d28"), Color("2563eb"), Color("475569")]
	for i in range(3):
		var crate: MeshInstance3D = MeshInstance3D.new()
		var cr_box: BoxMesh = BoxMesh.new()
		cr_box.size = Vector3(1.4, 1.1, 1.6)
		crate.mesh = cr_box
		crate.position = Vector3(-9.0 + i * 1.8, 0.78, 10.5)
		var cr_mat: StandardMaterial3D = StandardMaterial3D.new()
		cr_mat.albedo_color = crate_colors[i]
		crate.material_override = cr_mat
		add_child(crate)

func _create_fallback_comms_mast() -> void:
	var dark_metal: StandardMaterial3D = StandardMaterial3D.new()
	dark_metal.albedo_color = Color("1e293b")
	dark_metal.metallic = 0.6

	var c_mast: MeshInstance3D = MeshInstance3D.new()
	var cm_cyl: CylinderMesh = CylinderMesh.new()
	cm_cyl.top_radius = 0.16
	cm_cyl.bottom_radius = 0.28
	cm_cyl.height = 5.0
	c_mast.mesh = cm_cyl
	c_mast.position = Vector3(0, 2.5, 0)
	c_mast.material_override = dark_metal
	comms_dish_node.add_child(c_mast)

	var fb_dish = MeshInstance3D.new()
	var d_mesh: SphereMesh = SphereMesh.new()
	d_mesh.radius = 1.8
	d_mesh.height = 0.7
	d_mesh.is_hemisphere = true
	fb_dish.mesh = d_mesh
	fb_dish.position = Vector3(0, 5.0, 0)
	fb_dish.rotation_degrees = Vector3(45, -35, 0)
	var d_mat: StandardMaterial3D = StandardMaterial3D.new()
	d_mat.albedo_color = Color("f1f5f9")
	d_mat.metallic = 0.6
	fb_dish.material_override = d_mat
	comms_dish_node.add_child(fb_dish)
	comms_dish_mesh = fb_dish

	var beacon: OmniLight3D = OmniLight3D.new()
	beacon.name = "BeaconLight"
	beacon.position = Vector3(0, 5.8, 0)
	beacon.light_color = Color("ef4444")
	beacon.light_energy = 2.5
	beacon.omni_range = 5.0
	comms_dish_node.add_child(beacon)

func _create_ares_rover() -> void:
	rover_node = Node3D.new()
	rover_node.name = "Module_Rover"
	rover_node.position = Vector3(3.0, 0.22, 12.0)
	rover_node.rotation_degrees = Vector3(0, -35, 0)
	add_child(rover_node)

	var rover_scene = load("res://assets/models/perseverance.glb")
	if rover_scene:
		var rover_inst = rover_scene.instantiate()
		rover_inst.scale = Vector3(1.15, 1.15, 1.15)
		rover_node.add_child(rover_inst)
	else:
		_create_fallback_rover()

func _create_fallback_rover() -> void:
	var body: MeshInstance3D = MeshInstance3D.new()
	var b_mesh: BoxMesh = BoxMesh.new()
	b_mesh.size = Vector3(1.8, 0.8, 2.6)
	body.mesh = b_mesh
	body.position = Vector3(0, 0.65, 0)
	var r_mat: StandardMaterial3D = StandardMaterial3D.new()
	r_mat.albedo_color = Color("e2e8f0")
	r_mat.metallic = 0.4
	body.material_override = r_mat
	rover_node.add_child(body)

	var wheel_mat: StandardMaterial3D = StandardMaterial3D.new()
	wheel_mat.albedo_color = Color("1e293b")
	wheel_mat.roughness = 0.9

	for wx in [-1.15, 1.15]:
		for wz in [-0.9, 0.0, 0.9]:
			var wheel: MeshInstance3D = MeshInstance3D.new()
			var w_cyl: CylinderMesh = CylinderMesh.new()
			w_cyl.top_radius = 0.28
			w_cyl.bottom_radius = 0.28
			w_cyl.height = 0.24
			wheel.mesh = w_cyl
			wheel.position = Vector3(wx, 0.28, wz)
			wheel.rotation_degrees = Vector3(0, 0, 90)
			wheel.material_override = wheel_mat
			rover_node.add_child(wheel)

func _create_colossal_outer_shield_dome() -> void:
	# my mom called me to have dinner in the middle of this so i now only know how half of this works
	outer_shield_dome = MeshInstance3D.new()
	var s_mesh: SphereMesh = SphereMesh.new()
	s_mesh.radius = 33.0
	s_mesh.height = 30.0
	s_mesh.is_hemisphere = true
	outer_shield_dome.mesh = s_mesh
	outer_shield_dome.position = Vector3(0, 0.2, 0)

	outer_shield_mat = StandardMaterial3D.new()
	outer_shield_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	outer_shield_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	outer_shield_mat.albedo_color = Color(0.2, 0.75, 1.0, 0.16)
	outer_shield_mat.emission_enabled = true
	outer_shield_mat.emission = Color(0.25, 0.85, 1.0)
	outer_shield_mat.emission_energy_multiplier = 0.25
	outer_shield_mat.roughness = 0.05
	outer_shield_dome.material_override = outer_shield_mat
	add_child(outer_shield_dome)

	var base_ring: MeshInstance3D = MeshInstance3D.new()
	var r_tor: TorusMesh = TorusMesh.new()
	r_tor.inner_radius = 32.6
	r_tor.outer_radius = 33.4
	base_ring.mesh = r_tor
	base_ring.position = Vector3(0, 0.4, 0)
	var br_mat: StandardMaterial3D = StandardMaterial3D.new()
	br_mat.albedo_color = Color("38bdf8")
	br_mat.emission_enabled = true
	br_mat.emission = Color("0284c7")
	br_mat.emission_energy_multiplier = 0.5
	base_ring.material_override = br_mat
	add_child(base_ring)

func _create_dust_particles() -> void:
	dust_particles = CPUParticles3D.new()
	dust_particles.name = "DustParticles"
	dust_particles.amount = 320
	dust_particles.lifetime = 4.5
	dust_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust_particles.emission_box_extents = Vector3(80.0, 9.0, 80.0)
	dust_particles.position = Vector3(0, 4.5, 0)
	dust_particles.direction = Vector3(1.0, 0.04, 0.22).normalized()
	dust_particles.spread = 22.0
	dust_particles.initial_velocity_min = 16.0
	dust_particles.initial_velocity_max = 28.0
	dust_particles.scale_amount_min = 0.18
	dust_particles.scale_amount_max = 0.45
	dust_particles.color = Color(0.96, 0.52, 0.28, 0.65)

	var p_mesh: SphereMesh = SphereMesh.new()
	p_mesh.radius = 0.16
	p_mesh.height = 0.32
	dust_particles.mesh = p_mesh
	add_child(dust_particles)

	ambient_dust_motes = CPUParticles3D.new()
	ambient_dust_motes.name = "AmbientDustMotes"
	ambient_dust_motes.amount = 180
	ambient_dust_motes.lifetime = 7.0
	ambient_dust_motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	ambient_dust_motes.emission_box_extents = Vector3(55.0, 14.0, 55.0)
	ambient_dust_motes.position = Vector3(0, 7.0, 0)
	ambient_dust_motes.direction = Vector3(0.6, 0.15, 0.2).normalized()
	ambient_dust_motes.spread = 45.0
	ambient_dust_motes.initial_velocity_min = 0.8
	ambient_dust_motes.initial_velocity_max = 2.4
	ambient_dust_motes.scale_amount_min = 0.08
	ambient_dust_motes.scale_amount_max = 0.22
	ambient_dust_motes.color = Color(1.0, 0.82, 0.52, 0.75)

	var mote_mesh: SphereMesh = SphereMesh.new()
	mote_mesh.radius = 0.09
	mote_mesh.height = 0.18
	var mote_mat: StandardMaterial3D = StandardMaterial3D.new()
	mote_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mote_mat.albedo_color = Color(1.0, 0.84, 0.55, 0.8)
	mote_mesh.material = mote_mat
	ambient_dust_motes.mesh = mote_mesh
	add_child(ambient_dust_motes)

	flare_particles = CPUParticles3D.new()
	flare_particles.name = "FlareParticles"
	flare_particles.amount = 80
	flare_particles.lifetime = 3.0
	flare_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	flare_particles.emission_box_extents = Vector3(70.0, 4.0, 70.0)
	flare_particles.position = Vector3(0, 28.0, 0)
	flare_particles.direction = Vector3(0, -1, 0)
	flare_particles.initial_velocity_min = 4.0
	flare_particles.initial_velocity_max = 8.0
	flare_particles.color = Color(0.3, 1.0, 0.85, 0.55)
	flare_particles.mesh = p_mesh
	flare_particles.emitting = false
	add_child(flare_particles)

func _connect_game_signals() -> void:
	var gs = get_node_or_null("/root/GameState")
	if gs:
		gs.resources_updated.connect(_on_resources_updated)
		gs.sol_started.connect(_on_sol_started)

func _process(delta: float) -> void:
	anim_timer += delta

	wind_gust_timer += delta
	var gust_cycle: float = sin(wind_gust_timer * 0.35) * 0.5 + sin(wind_gust_timer * 0.82) * 0.3 + 0.2
	gust_cycle = clampf(gust_cycle, 0.0, 1.0)
	if dust_particles:
		dust_particles.initial_velocity_min = 14.0 + gust_cycle * 16.0
		dust_particles.initial_velocity_max = 24.0 + gust_cycle * 20.0

	cam_distance = lerpf(cam_distance, target_cam_distance, delta * 7.0)

	if is_following_rover and rover_node:
		target_cam_target = rover_node.position + Vector3(0, 1.2, 0)
	cam_target = cam_target.lerp(target_cam_target, delta * 6.0)

	if not is_dragging and not is_panning:
		cam_yaw += delta * 1.5

	if trauma > 0.0:
		trauma = maxf(trauma - delta * 1.4, 0.0)

	_update_camera_transform()

	if outer_shield_dome and outer_shield_mat:
		var target_alpha: float = clampf((shield_level / 100.0) * 0.22 + sin(anim_timer * 2.5) * 0.04, 0.06, 0.35)
		outer_shield_mat.albedo_color.a = target_alpha
		outer_shield_mat.emission_energy_multiplier = 0.2 + (shield_level / 100.0) * 0.35

	var beacon = comms_dish_node.get_node_or_null("BeaconLight") as OmniLight3D
	if beacon:
		beacon.visible = fmod(anim_timer, 1.0) < 0.5

	if comms_dish_mesh:
		if dish_is_pulsing:
			dish_pulse_timer += delta
			comms_dish_mesh.rotation_degrees.y = -35.0 + sin(dish_pulse_timer * 6.0) * 25.0
			if dish_pulse_timer > 3.0:
				dish_is_pulsing = false
				comms_dish_mesh.rotation_degrees.y = -35.0
		else:
			comms_dish_mesh.rotation_degrees.y = -35.0 + sin(anim_timer * 0.35) * 6.0

	if solar_cleaning_timer > 0.0:
		solar_cleaning_timer -= delta
		solar_array_node.rotation_degrees.x = sin(solar_cleaning_timer * 12.0) * 15.0
	else:
		solar_array_node.rotation_degrees.x = 0.0
		solar_array_node.rotation_degrees.z = sin(anim_timer * 6.0) * (0.15 + gust_cycle * 0.35)

	if dome_light:
		if power_level < 25.0:
			var alert_blink: float = (sin(anim_timer * 6.0) + 1.0) * 0.5
			dome_light.light_color = Color("ef4444")
			dome_light.light_energy = 0.6 + alert_blink * 1.8
		elif power_level < 50.0:
			dome_light.light_color = Color("f59e0b")
			dome_light.light_energy = 1.8
		else:
			dome_light.light_color = Color("fbbf24")
			dome_light.light_energy = 3.2

	_update_rover_movement(delta)

func _update_rover_movement(delta: float) -> void:
	if rover_node == null:
		return

	# rover just vibing around the dome
	var horizontal_distance = Vector2(rover_node.position.x, rover_node.position.z).length()
	if horizontal_distance > 26.5:
		var clamped = Vector2(rover_node.position.x, rover_node.position.z).normalized() * 26.5
		rover_node.position.x = clamped.x
		rover_node.position.z = clamped.y
		rover_current_wp_idx = 0
		rover_target_wp_idx = 0
		rover_target_pos = rover_waypoints[0]
		rover_state = "TURNING"

	match rover_state:
		"IDLE":
			rover_state_timer -= delta
			if rover_state_timer <= 0.0:
				var next_candidates: Array = rover_nav_edges[rover_current_wp_idx]
				rover_target_wp_idx = next_candidates[randi() % next_candidates.size()]
				var rand_offset = Vector3(randf_range(-0.35, 0.35), 0, randf_range(-0.35, 0.35))
				rover_target_pos = rover_waypoints[rover_target_wp_idx] + rand_offset
				rover_state = "TURNING"

		"TURNING":
			var to_t = rover_target_pos - rover_node.position
			to_t.y = 0.0
			if to_t.length() < 0.4:
				rover_state = "IDLE"
				rover_state_timer = randf_range(2.0, 4.0)
				return

			var target_angle = atan2(to_t.x, to_t.z)
			rover_node.rotation.y = rotate_toward(rover_node.rotation.y, target_angle, rover_turn_speed * delta)
			var angle_diff = abs(angle_difference(rover_node.rotation.y, target_angle))
			if angle_diff < 0.12:
				rover_state = "DRIVING"

		"DRIVING":
			var to_t = rover_target_pos - rover_node.position
			to_t.y = 0.0
			var dist = to_t.length()

			if dist < 0.45:
				rover_node.position = Vector3(rover_target_pos.x, 0.22, rover_target_pos.z)
				rover_current_wp_idx = rover_target_wp_idx
				rover_state = "IDLE"
				rover_state_timer = randf_range(3.0, 6.0)
				rover_node.rotation.z = 0.0
				rover_node.rotation.x = 0.0
				return

			var move_dir = to_t.normalized()
			var target_angle = atan2(move_dir.x, move_dir.z)
			rover_node.rotation.y = rotate_toward(rover_node.rotation.y, target_angle, rover_turn_speed * delta * 2.0)

			var step = minf(rover_drive_speed * delta, dist)
			rover_node.position += move_dir * step
			rover_anim_timer += delta * 6.0

			rover_node.rotation.z = sin(rover_anim_timer * 1.6) * 0.015
			rover_node.rotation.x = cos(rover_anim_timer * 1.3) * 0.01

func _update_camera_transform() -> void:
	if camera == null:
		return

	# dont touch this math it works somehow
	cam_distance = clampf(cam_distance, MIN_CAM_DISTANCE, MAX_CAM_DISTANCE)
	cam_pitch = clampf(cam_pitch, MIN_PITCH, MAX_PITCH)

	var pitch_radians: float = deg_to_rad(cam_pitch)
	var yaw_radians: float = deg_to_rad(cam_yaw)

	var cam_x: float = cam_target.x + cam_distance * cos(pitch_radians) * sin(yaw_radians)
	var cam_y: float = cam_target.y + cam_distance * sin(pitch_radians)
	var cam_z: float = cam_target.z + cam_distance * cos(pitch_radians) * cos(yaw_radians)

	var camera_position: Vector3 = Vector3(cam_x, cam_y, cam_z)
	var look_target: Vector3 = cam_target

	if trauma > 0.0:
		var shake: float = pow(trauma, trauma_power)
		var shake_offset: Vector3 = Vector3(
			randf_range(-1.0, 1.0) * max_shake_offset * shake,
			randf_range(-1.0, 1.0) * (max_shake_offset * 0.5) * shake,
			randf_range(-1.0, 1.0) * max_shake_offset * shake
		)
		camera_position += shake_offset
		look_target += shake_offset * 0.35

	camera.position = camera_position
	camera.look_at(look_target, Vector3.UP)

func get_ground_intersection(screen_pos: Vector2) -> Vector3:
	if camera == null:
		return Vector3.ZERO
	# why does raycasting need all this
	var cursor_pos: Vector2 = screen_pos
	if cursor_pos == Vector2.ZERO:
		var viewport: Viewport = get_viewport()
		if viewport:
			cursor_pos = viewport.get_visible_rect().size * 0.5
	var ray_origin: Vector3 = camera.project_ray_origin(cursor_pos)
	var ray_dir: Vector3 = camera.project_ray_normal(cursor_pos)
	if absf(ray_dir.y) > 0.001:
		var hit_distance: float = (0.5 - ray_origin.y) / ray_dir.y
		if hit_distance > 0.0:
			return ray_origin + ray_dir * hit_distance
	return Vector3.ZERO

func zoom_in(amount: float = 3.5) -> void:
	zoom_in_at(Vector2.ZERO, amount)

func zoom_in_at(screen_pos: Vector2, amount: float = 3.5) -> void:
	if screen_pos != Vector2.ZERO:
		var ground_pt: Vector3 = get_ground_intersection(screen_pos)
		if ground_pt != Vector3.ZERO:
			var horiz: Vector2 = Vector2(ground_pt.x, ground_pt.z)
			if horiz.length() > 30.0:
				horiz = horiz.normalized() * 30.0
				ground_pt.x = horiz.x
				ground_pt.z = horiz.y
			if is_following_rover and ground_pt.distance_to(rover_node.position) > 4.5:
				set_follow_rover(false)
			target_cam_target = target_cam_target.lerp(Vector3(ground_pt.x, 2.0, ground_pt.z), 0.32)

	target_cam_distance = clampf(target_cam_distance - amount, MIN_CAM_DISTANCE, MAX_CAM_DISTANCE)
	zoom_changed.emit(target_cam_distance, MIN_CAM_DISTANCE, MAX_CAM_DISTANCE)

func zoom_out(amount: float = 3.5) -> void:
	zoom_out_at(Vector2.ZERO, amount)

func zoom_out_at(_screen_pos: Vector2 = Vector2.ZERO, amount: float = 3.5) -> void:
	target_cam_distance = clampf(target_cam_distance + amount, MIN_CAM_DISTANCE, MAX_CAM_DISTANCE)
	if not is_following_rover:
		var wide_ratio: float = (target_cam_distance - MIN_CAM_DISTANCE) / (MAX_CAM_DISTANCE - MIN_CAM_DISTANCE)
		if wide_ratio > 0.75:
			target_cam_target = target_cam_target.lerp(Vector3(0, 3.5, 0), (wide_ratio - 0.75) * 2.5)
	zoom_changed.emit(target_cam_distance, MIN_CAM_DISTANCE, MAX_CAM_DISTANCE)

func reset_camera() -> void:
	set_follow_rover(false)
	target_cam_target = Vector3(0, 3.5, 0)
	target_cam_distance = DEFAULT_CAM_DISTANCE
	cam_pitch = DEFAULT_PITCH
	cam_yaw = DEFAULT_YAW
	zoom_changed.emit(target_cam_distance, MIN_CAM_DISTANCE, MAX_CAM_DISTANCE)

func get_zoom_ratio() -> float:
	return DEFAULT_CAM_DISTANCE / maxf(target_cam_distance, 0.1)

func add_trauma(amount: float) -> void:
	trauma = clampf(trauma + amount, 0.0, 1.0)

func get_trauma() -> float:
	return trauma

func set_follow_rover(enable: bool) -> void:
	is_following_rover = enable
	if is_following_rover and rover_node:
		target_cam_target = rover_node.position + Vector3(0, 1.2, 0)
		target_cam_distance = clampf(target_cam_distance, MIN_CAM_DISTANCE, 45.0)
		zoom_changed.emit(target_cam_distance, MIN_CAM_DISTANCE, MAX_CAM_DISTANCE)
	rover_follow_changed.emit(is_following_rover)

func toggle_follow_rover() -> bool:
	set_follow_rover(not is_following_rover)
	return is_following_rover

func _apply_pan(delta_pos: Vector2) -> void:
	if camera == null:
		return
	if is_following_rover:
		set_follow_rover(false)

	var cam_right: Vector3 = camera.global_transform.basis.x
	cam_right.y = 0.0
	if cam_right.length_squared() > 0.001:
		cam_right = cam_right.normalized()

	var cam_fwd: Vector3 = -camera.global_transform.basis.z
	cam_fwd.y = 0.0
	if cam_fwd.length_squared() > 0.001:
		cam_fwd = cam_fwd.normalized()

	var pan_speed: float = (cam_distance / DEFAULT_CAM_DISTANCE) * 0.045
	var pan_delta: Vector3 = (-cam_right * delta_pos.x + cam_fwd * delta_pos.y) * pan_speed

	target_cam_target += pan_delta

	var horiz: Vector2 = Vector2(target_cam_target.x, target_cam_target.z)
	if horiz.length() > 30.0:
		horiz = horiz.normalized() * 30.0
		target_cam_target.x = horiz.x
		target_cam_target.z = horiz.y

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.shift_pressed:
				is_panning = event.pressed
				last_pan_pos = event.position
			else:
				if event.pressed:
					is_dragging = true
					last_mouse_pos = event.position
					has_moved_significantly = false
				else:
					is_dragging = false
					if not has_moved_significantly:
						_handle_3d_click(event.position)

		elif event.button_index == MOUSE_BUTTON_RIGHT or event.button_index == MOUSE_BUTTON_MIDDLE:
			is_panning = event.pressed
			last_pan_pos = event.position
			if event.pressed:
				has_moved_significantly = false

		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_in_at(event.position, 3.5)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_out_at(event.position, 3.5)

	elif event is InputEventMouseMotion:
		if is_panning:
			var delta_pos: Vector2 = event.position - last_pan_pos
			if delta_pos.length() > touch_drag_threshold:
				has_moved_significantly = true
			_apply_pan(delta_pos)
			last_pan_pos = event.position
		elif is_dragging:
			var delta_pos: Vector2 = event.position - last_mouse_pos
			if delta_pos.length() > touch_drag_threshold:
				has_moved_significantly = true
			cam_yaw -= delta_pos.x * 0.35
			cam_pitch = clampf(cam_pitch + delta_pos.y * 0.25, MIN_PITCH, MAX_PITCH)
			last_mouse_pos = event.position

	elif event is InputEventScreenTouch:
		if event.pressed:
			touch_points[event.index] = event.position
			if touch_points.size() == 1:
				is_dragging = true
				last_mouse_pos = event.position
				has_moved_significantly = false
			elif touch_points.size() == 2:
				is_dragging = false
				is_panning = true
				var p0: Vector2 = touch_points.get(0, event.position)
				var p1: Vector2 = touch_points.get(1, event.position)
				prev_pinch_distance = p0.distance_to(p1)
		else:
			var had_touch = touch_points.has(event.index)
			touch_points.erase(event.index)
			if touch_points.is_empty():
				is_dragging = false
				is_panning = false
				prev_pinch_distance = 0.0
				if had_touch and not has_moved_significantly:
					_handle_3d_click(event.position)
			elif touch_points.size() == 1:
				is_panning = false
				is_dragging = true
				last_mouse_pos = touch_points.values()[0]

	elif event is InputEventScreenDrag:
		touch_points[event.index] = event.position
		if touch_points.size() == 1 and is_dragging:
			var delta_pos: Vector2 = event.position - last_mouse_pos
			if delta_pos.length() > touch_drag_threshold:
				has_moved_significantly = true
			cam_yaw -= delta_pos.x * 0.35
			cam_pitch = clampf(cam_pitch + delta_pos.y * 0.25, MIN_PITCH, MAX_PITCH)
			last_mouse_pos = event.position
		elif touch_points.size() >= 2:
			# two finger pinch math makes my brain hurt
			has_moved_significantly = true
			var p0: Vector2 = touch_points.get(0, event.position)
			var p1: Vector2 = touch_points.get(1, event.position)
			var curr_dist: float = p0.distance_to(p1)
			var midpoint: Vector2 = (p0 + p1) * 0.5
			
			if prev_pinch_distance > 0.0:
				var diff: float = curr_dist - prev_pinch_distance
				if absf(diff) > 1.2:
					if diff > 0:
						zoom_in_at(midpoint, diff * 0.08)
					else:
						zoom_out_at(midpoint, -diff * 0.08)
			prev_pinch_distance = curr_dist
			_apply_pan(event.relative * 0.5)

func _handle_3d_click(screen_pos: Vector2) -> void:
	var now: float = Time.get_ticks_msec() / 1000.0
	var is_double: bool = (now - last_click_time < 0.35) and (screen_pos.distance_to(last_click_pos) < 30.0)
	last_click_time = now
	last_click_pos = screen_pos

	var ground_pt: Vector3 = get_ground_intersection(screen_pos)
	if is_double and ground_pt != Vector3.ZERO:
		var horiz: Vector2 = Vector2(ground_pt.x, ground_pt.z)
		if horiz.length() > 30.0:
			horiz = horiz.normalized() * 30.0
			ground_pt.x = horiz.x
			ground_pt.z = horiz.y
		target_cam_target = Vector3(ground_pt.x, 2.0, ground_pt.z)
		zoom_in_at(screen_pos, 14.0)

	if ground_pt != Vector3.ZERO:
		_check_module_proximity_tap(ground_pt)

func _check_module_proximity_tap(pos: Vector3) -> void:
	if pos.distance_to(solar_array_node.position) < 5.0:
		solar_cleaning_timer = 2.0
		module_interacted.emit("Solar Arrays", "✨ Solar Array Wipers Engaged! Dust cleared. Sunlight efficiency restored to 100%.")
		return

	if pos.distance_to(rover_node.position) < 4.8:
		rover_state = "IDLE"
		rover_state_timer = 3.5
		var tween: Tween = create_tween()
		tween.tween_property(rover_node, "position:y", 0.65, 0.15)
		tween.tween_property(rover_node, "position:y", 0.22, 0.15)
		toggle_follow_rover()
		module_interacted.emit("NASA Perseverance Rover", "🤖 NASA Perseverance AutoNav: Navigating canopy perimeter at 1.4 m/s. Rocker-bogie suspension and obstacle detection nominal.")
		return

	# here i insert the legendary comment
	# when i wrote this only me and god knew how this worked now only god knows
	if pos.distance_to(rtg_node.position) < 4.5:
		var tween: Tween = create_tween()
		tween.tween_property(rtg_node, "scale", Vector3(1.12, 1.12, 1.12), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(rtg_node, "scale", Vector3(1.0, 1.0, 1.0), 0.18)
		module_interacted.emit("Kilopower RTG", "☢️ NASA Kilopower RTG: Fission power active. Generates 10 kWe baseline power independently of sunlight.")
		return

	if pos.distance_to(isru_node.position) < 5.0:
		var tween: Tween = create_tween()
		tween.tween_property(isru_node, "scale", Vector3(1.1, 1.1, 1.1), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(isru_node, "scale", Vector3(1.0, 1.0, 1.0), 0.18)
		module_interacted.emit("ISRU Cryo-Depot", "🧊 Sabatier ISRU Plant: 4,000 kg cryogenic liquid oxygen and methane fuel synthesized from Martian air.")
		return

	if pos.distance_to(weather_mast_node.position) < 4.0:
		var tween: Tween = create_tween()
		tween.tween_property(weather_mast_node, "scale", Vector3(1.12, 1.12, 1.12), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(weather_mast_node, "scale", Vector3(1.0, 1.0, 1.0), 0.18)
		module_interacted.emit("REMS Weather Mast", "🌡️ Meteorological Station: Surface temp -64°C, atmospheric pressure 710 Pa, wind 24 km/h.")
		return

	if pos.distance_to(Vector3(9.5, 0.45, 1.5)) < 7.5:
		var tween: Tween = create_tween()
		tween.tween_property(bio_light, "light_energy", 5.0, 0.25)
		tween.tween_property(bio_light, "light_energy", 3.6, 0.35)
		module_interacted.emit("ECLSS Biodome", "🌱 Chlorella Algae Bioreactor: Closed-loop photosynthesis recycling 98% carbon dioxide into fresh oxygen.")
		return

	if pos.distance_to(comms_dish_node.position) < 5.5:
		dish_is_pulsing = true
		dish_pulse_timer = 0.0
		module_interacted.emit("Deep Space Network Dish", "📡 High-Gain DSN Parabolic Dish: Transmitting 128 kbps X-band telemetry packet to NASA Goldstone / Madrid ground stations.")
		return

	if pos.distance_to(Vector3(-5.0, 0.45, 0.0)) < 9.5:
		var tween: Tween = create_tween()
		tween.tween_property(dome_light, "light_energy", 4.8, 0.2)
		tween.tween_property(dome_light, "light_energy", 3.2, 0.3)
		module_interacted.emit("Command Dome", "🏠 Redshift Outpost Habitat: Geodesic hull pressurized at 101.3 kPa, crew quarters nominal.")
		return

	for rpos in martian_rock_positions:
		if pos.distance_to(rpos) < 3.2:
			module_interacted.emit("Martian Regolith Boulder", "🪨 Martian Regolith Specimen: Analyzed by rover APXS spectrometer; volcanic basalt ejecta rich in oxidized iron and olivine crystals.")
			return

	if pos.distance_to(Vector3(0, 0, 0)) < 34.0:
		var tween: Tween = create_tween()
		tween.tween_property(outer_shield_mat, "emission_energy_multiplier", 0.6, 0.2)
		tween.tween_property(outer_shield_mat, "emission_energy_multiplier", 0.25, 0.4)
		module_interacted.emit("Outer Atmospheric Canopy", "🛡️ Planetary Biosphere Canopy: 66m atmospheric radiation barrier sheltering the entire Redshift Outpost complex.")

func _on_resources_updated(new_power: float, _o2: float, new_shield: float, _sci: int, deltas: Dictionary) -> void:
	power_level = new_power
	shield_level = new_shield
	for k in ["power", "oxygen", "shielding"]:
		if deltas.has(k) and float(deltas[k]) <= -15.0:
			add_trauma(0.35)
			break

func _on_sol_started(_sol_num: int, sol_data: Dictionary) -> void:
	current_hazard = sol_data.get("hazard_type", "normal")
	_apply_hazard_environment(current_hazard)
	match current_hazard:
		"dust_storm_major":
			add_trauma(0.55)
		"cme_impact":
			add_trauma(0.65)
		"micrometeorites":
			add_trauma(0.48)
		"dust_devil":
			add_trauma(0.35)
		"extreme_cold":
			add_trauma(0.2)

func _apply_hazard_environment(hazard: String) -> void:
	match hazard:
		"dust_devil", "dust_storm_major":
			dust_particles.amount = 450
			dust_particles.initial_velocity_min = 26.0
			dust_particles.initial_velocity_max = 42.0
			dust_particles.color = Color(0.96, 0.58, 0.25, 0.9)
			if ambient_dust_motes:
				ambient_dust_motes.amount = 260
				ambient_dust_motes.initial_velocity_min = 2.5
				ambient_dust_motes.initial_velocity_max = 5.5
			if current_env:
				current_env.fog_density = 0.0062
			flare_particles.emitting = false
		"solar_flare", "cme_impact":
			dust_particles.amount = 90
			if ambient_dust_motes:
				ambient_dust_motes.amount = 60
			if current_env:
				current_env.fog_density = 0.0028
			flare_particles.emitting = true
			flare_particles.color = Color(0.3, 1.0, 0.85, 0.7)
		"extreme_cold":
			dust_particles.amount = 60
			dust_particles.color = Color(0.75, 0.88, 1.0, 0.45)
			if ambient_dust_motes:
				ambient_dust_motes.amount = 70
				ambient_dust_motes.color = Color(0.8, 0.92, 1.0, 0.5)
			if current_env:
				current_env.fog_density = 0.0040
			flare_particles.emitting = false
		"micrometeorites":
			dust_particles.amount = 120
			if ambient_dust_motes:
				ambient_dust_motes.amount = 90
			flare_particles.emitting = true
			flare_particles.color = Color(1.0, 0.95, 0.4, 0.85)
		_:
			dust_particles.amount = 320
			dust_particles.initial_velocity_min = 16.0
			dust_particles.initial_velocity_max = 28.0
			dust_particles.color = Color(0.96, 0.52, 0.28, 0.65)
			if ambient_dust_motes:
				ambient_dust_motes.amount = 180
				ambient_dust_motes.initial_velocity_min = 0.8
				ambient_dust_motes.initial_velocity_max = 2.4
				ambient_dust_motes.color = Color(1.0, 0.82, 0.52, 0.75)
			if current_env:
				current_env.fog_density = 0.0032
			flare_particles.emitting = false
