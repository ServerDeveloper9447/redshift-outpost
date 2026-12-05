extends Node

signal data_ready(is_live: bool, message: String)
signal fetch_status_updated(status_message: String)

const CURATED_DATA_PATH: String = "res://data/nasa_curated_sols.json"

var is_live_data: bool = false
var data_source_label: String = "Curated NASA Scientific Archive (Curiosity REMS, InSight, DONKI, OSDR)"
var last_status_message: String = "Loaded 10 Curated NASA Sols (NASA Scientific Archive)"
var raw_curated_dict: Dictionary = {}
var active_sols: Array = []

func _ready() -> void:
	load_offline_curated_data()

func load_offline_curated_data() -> bool:
	if not FileAccess.file_exists(CURATED_DATA_PATH):
		push_error("Curated NASA data not found at " + CURATED_DATA_PATH)
		last_status_message = "Error: Curated JSON file missing."
		return false

	var data_file: FileAccess = FileAccess.open(CURATED_DATA_PATH, FileAccess.READ)
	if data_file == null:
		push_error("Failed to open " + CURATED_DATA_PATH)
		return false

	var json_text: String = data_file.get_as_text()
	data_file.close()

	var json_parser: JSON = JSON.new()
	var parse_error: Error = json_parser.parse(json_text)
	if parse_error != OK:
		push_error("JSON Parse Error: " + json_parser.get_error_message() + " in line " + str(json_parser.get_error_line()))
		return false

	if json_parser.data is Dictionary:
		raw_curated_dict = json_parser.data
		var sols_list: Array = raw_curated_dict.get("sols", [])
		active_sols = sols_list.duplicate(true)
		is_live_data = false
		data_source_label = "Curated NASA Scientific Archive (Curiosity REMS, InSight, DONKI, OSDR)"
		last_status_message = "Loaded 10 Curated NASA Sols (NASA Scientific Archive)"
		data_ready.emit(false, last_status_message)
		return true

	return false

func fetch_live_nasa_data() -> void:
	data_ready.emit(false, last_status_message)

func get_sol_data(sol_number: int) -> Dictionary:
	var sol_index: int = sol_number - 1
	if sol_index >= 0 and sol_index < active_sols.size():
		return active_sols[sol_index]
	return {}

func get_total_sols() -> int:
	return active_sols.size()

func get_attribution_info() -> Dictionary:
	return {
		"is_live": false,
		"source_label": data_source_label,
		"status_message": last_status_message,
		"primary_sources": [
			{
				"name": "NASA DONKI (Space Weather Database)",
				"description": "Solar flare (FLR) and coronal mass ejection (CME) tracking across inner planets.",
				"url": "https://kauai.ccmc.gsfc.nasa.gov/DONKI/"
			},
			{
				"name": "NASA Mars InSight Lander Archive",
				"description": "In-situ Martian subsurface heat flow and seismology (SEIS) detection of meteor impacts.",
				"url": "https://mars.nasa.gov/insight/"
			},
			{
				"name": "NASA Curiosity Rover REMS Weather Station",
				"description": "Daily surface temperature, atmospheric pressure, wind velocities, and dust devil tracking at Gale Crater.",
				"url": "https://mars.nasa.gov/msl/"
			},
			{
				"name": "NASA OSDR (Open Science Data Repository)",
				"description": "Space biology, astronaut radiation dosimetry, and closed-loop ECLSS bioreactor metrics.",
				"url": "https://osdr.nasa.gov/"
			},
			{
				"name": "NASA MRO (Mars Reconnaissance Orbiter)",
				"description": "Shallow Radar (SHARAD) subsurface glacial ice mapping and Mars Climate Sounder (MCS) dust profiles.",
				"url": "https://mars.nasa.gov/mro/"
			}
		],
		"educational_note": "Designed for Junior Astronauts (Ages 7-12) for the 2026 NASA Space Apps Challenge. All environmental conditions and engineering trade-offs reflect real spaceflight research."
	}
