extends Node

signal resources_updated(power: float, oxygen: float, shielding: float, science: int, deltas: Dictionary)
signal sol_started(sol_number: int, sol_data: Dictionary)
signal decision_applied(choice_data: Dictionary, deltas: Dictionary, feedback: String, tradeoff: String)
signal mission_ended(status: String, summary: Dictionary)

enum MissionStatus { ACTIVE, SURVIVED, EVACUATED }

const MAX_SOLS: int = 10
const INITIAL_POWER: float = 100.0
const INITIAL_OXYGEN: float = 100.0
const INITIAL_SHIELDING: float = 100.0
const INITIAL_SCIENCE: int = 0

var current_sol: int = 1
var power: float = INITIAL_POWER
var oxygen: float = INITIAL_OXYGEN
var shielding: float = INITIAL_SHIELDING
var science: int = INITIAL_SCIENCE

var mission_status: MissionStatus = MissionStatus.ACTIVE
var evacuation_reason: String = ""
var decision_history: Array = []
var current_sol_data: Dictionary = {}
var waiting_for_advance: bool = false

func _ready() -> void:
	pass

func start_mission() -> void:
	current_sol = 1
	power = INITIAL_POWER
	oxygen = INITIAL_OXYGEN
	shielding = INITIAL_SHIELDING
	science = INITIAL_SCIENCE
	mission_status = MissionStatus.ACTIVE
	evacuation_reason = ""
	decision_history.clear()
	waiting_for_advance = false

	resources_updated.emit(power, oxygen, shielding, science, {})
	load_current_sol()

func load_current_sol() -> void:
	if current_sol > MAX_SOLS:
		_end_mission_survived()
		return

	waiting_for_advance = false
	var data_manager = get_node_or_null("/root/DataManager")
	if data_manager:
		current_sol_data = data_manager.get_sol_data(current_sol)
	sol_started.emit(current_sol, current_sol_data)

func apply_decision(choice_data: Dictionary) -> void:
	if mission_status != MissionStatus.ACTIVE or waiting_for_advance:
		return

	var deltas: Dictionary = choice_data.get("deltas", {})
	var power_change: float = float(deltas.get("power", 0.0))
	var oxygen_change: float = float(deltas.get("oxygen", 0.0))
	var shielding_change: float = float(deltas.get("shielding", 0.0))
	var science_change: int = int(deltas.get("science", 0))

	# clamping so nothing goes negative and breaks the ui
	power = clampf(power + power_change, 0.0, 100.0)
	oxygen = clampf(oxygen + oxygen_change, 0.0, 100.0)
	shielding = clampf(shielding + shielding_change, 0.0, 100.0)
	science = maxi(science + science_change, 0)

	var feedback: String = choice_data.get("feedback", "Order confirmed.")
	var tradeoff: String = choice_data.get("tradeoff", "Resources balanced.")

	var record: Dictionary = {
		"sol": current_sol,
		"hazard_badge": current_sol_data.get("badge", "NORMAL"),
		"title": current_sol_data.get("title", "Sol " + str(current_sol)),
		"choice_id": choice_data.get("id", ""),
		"choice_title": choice_data.get("title", ""),
		"deltas": deltas,
		"feedback": feedback,
		"tradeoff": tradeoff,
		"power_after": power,
		"oxygen_after": oxygen,
		"shielding_after": shielding,
		"science_after": science
	}
	decision_history.append(record)

	waiting_for_advance = true

	resources_updated.emit(power, oxygen, shielding, science, deltas)
	decision_applied.emit(choice_data, deltas, feedback, tradeoff)

	if _check_emergency_failure():
		return

func advance_to_next_sol() -> void:
	if mission_status != MissionStatus.ACTIVE:
		return

	current_sol += 1
	if current_sol > MAX_SOLS:
		_end_mission_survived()
	else:
		load_current_sol()

func _check_emergency_failure() -> bool:
	if power <= 0.0:
		_trigger_evacuation("CRITICAL POWER DEPLETION: The habitat heating and life support grids went dark. The crew had to board the emergency escape capsule.")
		return true
	elif oxygen <= 0.0:
		_trigger_evacuation("LIFE SUPPORT FAILURE: Atmospheric scrubbers ran out of breathable gas. Automated seals commanded an emergency evacuation.")
		return true
	elif shielding <= 0.0:
		_trigger_evacuation("SEVERE RADIATION EXPOSURE: Radiation levels penetrated the habitat shell beyond safe limits. Medical flight rules forced an emergency retreat.")
		return true
	return false

func _trigger_evacuation(reason: String) -> void:
	mission_status = MissionStatus.EVACUATED
	evacuation_reason = reason
	var summary: Dictionary = get_survival_summary()
	mission_ended.emit("EVACUATED", summary)

func _end_mission_survived() -> void:
	mission_status = MissionStatus.SURVIVED
	evacuation_reason = "Mission Success! Redshift Outpost thrived through all 10 Sols of Martian hazards."
	var summary: Dictionary = get_survival_summary()
	mission_ended.emit("SURVIVED", summary)

func get_survival_summary() -> Dictionary:
	var rank_info: Dictionary = calculate_junior_astronaut_rank()
	return {
		"status": "SURVIVED" if mission_status == MissionStatus.SURVIVED else "EVACUATED",
		"sols_completed": MAX_SOLS if mission_status == MissionStatus.SURVIVED else current_sol - 1,
		"total_sols": MAX_SOLS,
		"reason": evacuation_reason,
		"final_power": power,
		"final_oxygen": oxygen,
		"final_shielding": shielding,
		"final_science": science,
		"rank": rank_info.get("rank", "Junior Explorer"),
		"badge": rank_info.get("badge", "🥉"),
		"praise": rank_info.get("praise", "Well done!"),
		"history": decision_history
	}

func calculate_junior_astronaut_rank() -> Dictionary:
	if mission_status == MissionStatus.EVACUATED:
		return {
			"rank": "Mission Cadet (Evacuation)",
			"badge": "🚀",
			"praise": "Space exploration is hard! In real missions, astronaut safety always comes first. Analyze your trade-offs and try again!"
		}

	var resource_average: float = (power + oxygen + shielding) / 3.0

	if science >= 250 and resource_average >= 50.0:
		return {
			"rank": "Master Martian Commander",
			"badge": "⭐ 🎖️ ⭐",
			"praise": "Outstanding leadership! You balanced life-critical systems while making groundbreaking scientific discoveries for NASA!"
		}
	elif science >= 180 and resource_average >= 35.0:
		return {
			"rank": "Senior Flight Engineer",
			"badge": "🥇",
			"praise": "Superb engineering! You navigated solar flares and dust storms with expert resource balancing!"
		}
	elif resource_average >= 60.0:
		return {
			"rank": "Outpost Safety Specialist",
			"badge": "🛡️",
			"praise": "Incredible survival instincts! You kept your crew in pristine health and well-supplied throughout the 10 Sols."
		}
	else:
		return {
			"rank": "Junior Mars Pioneer",
			"badge": "🥈",
			"praise": "Congratulations on surviving 10 Sols on Mars! You learned firsthand that deep space has no free choices."
		}

func is_resource_low(value: float) -> bool:
	return value <= 25.0
