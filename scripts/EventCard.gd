extends Control

signal vocab_requested(term: String, definition: String)

var current_sol_data: Dictionary = {}

var hazard_pill: PanelContainer
var hazard_badge: Label
var title_label: Label
var source_label: Label
var briefing_label: Label
var fact_label: Label
var vocab_chips_container: HFlowContainer
var choices_container: VBoxContainer
var feedback_panel: PanelContainer
var feedback_text: Label
var tradeoff_text: Label
var advance_btn: Button

var display_font: Font = preload("res://assets/fonts/display_font.tres")
var tech_font: Font = preload("res://assets/fonts/tech_font.tres")

func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_build_ui()
	_connect_game_signals()

func _build_ui() -> void:
	var main_panel: PanelContainer = PanelContainer.new()
	main_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	var panel_style: StyleBoxFlat = StyleBoxFlat.new()
	panel_style.bg_color = Color("#12161f")
	panel_style.border_color = Color("#262e3d")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(4)
	panel_style.set_content_margin_all(14)
	main_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(main_panel)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	main_panel.add_child(scroll)

	var scroll_vbox: VBoxContainer = VBoxContainer.new()
	scroll_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_vbox.add_theme_constant_override("separation", 10)
	scroll.add_child(scroll_vbox)

	var header_vbox: VBoxContainer = VBoxContainer.new()
	header_vbox.add_theme_constant_override("separation", 5)
	scroll_vbox.add_child(header_vbox)

	var header_top_row: HBoxContainer = HBoxContainer.new()
	header_top_row.add_theme_constant_override("separation", 8)
	header_vbox.add_child(header_top_row)

	hazard_pill = PanelContainer.new()
	var hazard_style: StyleBoxFlat = StyleBoxFlat.new()
	hazard_style.bg_color = Color("#2a1215")
	hazard_style.border_color = Color("#dc2626")
	hazard_style.set_border_width_all(1)
	hazard_style.set_corner_radius_all(2)
	hazard_style.content_margin_left = 7
	hazard_style.content_margin_right = 7
	hazard_style.content_margin_top = 2
	hazard_style.content_margin_bottom = 2
	hazard_pill.add_theme_stylebox_override("panel", hazard_style)
	header_top_row.add_child(hazard_pill)

	hazard_badge = Label.new()
	hazard_badge.text = "ALERT"
	if tech_font:
		hazard_badge.add_theme_font_override("font", tech_font)
	hazard_badge.add_theme_font_size_override("font_size", 10)
	hazard_badge.add_theme_color_override("font_color", Color("#fca5a5"))
	hazard_pill.add_child(hazard_badge)

	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_top_row.add_child(spacer)

	source_label = Label.new()
	source_label.text = "📡 NASA Open Data"
	source_label.add_theme_font_size_override("font_size", 10)
	source_label.add_theme_color_override("font_color", Color("#6e7681"))
	header_top_row.add_child(source_label)

	title_label = Label.new()
	title_label.text = "Sol Mission Title"
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if display_font:
		title_label.add_theme_font_override("font", display_font)
	title_label.add_theme_font_size_override("font_size", 16)
	title_label.add_theme_color_override("font_color", Color("#e6edf3"))
	header_vbox.add_child(title_label)

	briefing_label = Label.new()
	briefing_label.text = "Mission briefing text..."
	briefing_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	briefing_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	briefing_label.add_theme_font_size_override("font_size", 13)
	briefing_label.add_theme_color_override("font_color", Color("#c9d1d9"))
	scroll_vbox.add_child(briefing_label)

	var fact_panel: PanelContainer = PanelContainer.new()
	var fact_style: StyleBoxFlat = StyleBoxFlat.new()
	fact_style.bg_color = Color("#181d28")
	fact_style.border_color = Color("#3b82f6")
	fact_style.border_width_left = 3
	fact_style.border_width_top = 0
	fact_style.border_width_right = 0
	fact_style.border_width_bottom = 0
	fact_style.set_corner_radius_all(2)
	fact_style.content_margin_left = 10
	fact_style.content_margin_right = 8
	fact_style.content_margin_top = 6
	fact_style.content_margin_bottom = 6
	fact_panel.add_theme_stylebox_override("panel", fact_style)
	scroll_vbox.add_child(fact_panel)

	fact_label = Label.new()
	fact_label.text = "💡 NASA FACT: ..."
	fact_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fact_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fact_label.add_theme_font_size_override("font_size", 11)
	fact_label.add_theme_color_override("font_color", Color("#93c5fd"))
	fact_panel.add_child(fact_label)

	var vocab_row: HBoxContainer = HBoxContainer.new()
	vocab_row.add_theme_constant_override("separation", 6)
	scroll_vbox.add_child(vocab_row)

	var vocab_hint: Label = Label.new()
	vocab_hint.text = "Guide:"
	vocab_hint.add_theme_font_size_override("font_size", 10)
	vocab_hint.add_theme_color_override("font_color", Color("#6e7681"))
	vocab_row.add_child(vocab_hint)

	vocab_chips_container = HFlowContainer.new()
	vocab_chips_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vocab_chips_container.add_theme_constant_override("h_separation", 4)
	vocab_chips_container.add_theme_constant_override("v_separation", 3)
	vocab_row.add_child(vocab_chips_container)

	var choices_header_hbox: HBoxContainer = HBoxContainer.new()
	choices_header_hbox.add_theme_constant_override("separation", 6)
	scroll_vbox.add_child(choices_header_hbox)

	var bolt_label: Label = Label.new()
	bolt_label.text = "⚡"
	bolt_label.add_theme_font_size_override("font_size", 12)
	choices_header_hbox.add_child(bolt_label)

	var choices_label: Label = Label.new()
	choices_label.text = "COMMAND DIRECTIVES"
	if display_font:
		choices_label.add_theme_font_override("font", display_font)
	choices_label.add_theme_font_size_override("font_size", 11)
	choices_label.add_theme_color_override("font_color", Color("#60a5fa"))
	choices_header_hbox.add_child(choices_label)

	var trade_hint: Label = Label.new()
	trade_hint.text = "— Select Strategy"
	trade_hint.add_theme_font_size_override("font_size", 10)
	trade_hint.add_theme_color_override("font_color", Color("#6e7681"))
	choices_header_hbox.add_child(trade_hint)

	choices_container = VBoxContainer.new()
	choices_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choices_container.add_theme_constant_override("separation", 8)
	scroll_vbox.add_child(choices_container)

	feedback_panel = PanelContainer.new()
	feedback_panel.visible = false
	var feedback_style: StyleBoxFlat = StyleBoxFlat.new()
	feedback_style.bg_color = Color("#102218")
	feedback_style.border_color = Color("#16a34a")
	feedback_style.set_border_width_all(1)
	feedback_style.set_corner_radius_all(3)
	feedback_style.content_margin_left = 12
	feedback_style.content_margin_right = 12
	feedback_style.content_margin_top = 10
	feedback_style.content_margin_bottom = 10
	feedback_panel.add_theme_stylebox_override("panel", feedback_style)
	scroll_vbox.add_child(feedback_panel)

	var feedback_vbox: VBoxContainer = VBoxContainer.new()
	feedback_vbox.add_theme_constant_override("separation", 8)
	feedback_panel.add_child(feedback_vbox)

	feedback_text = Label.new()
	feedback_text.text = "Outcome summary..."
	feedback_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feedback_text.add_theme_font_size_override("font_size", 13)
	feedback_text.add_theme_color_override("font_color", Color("#e6edf3"))
	feedback_vbox.add_child(feedback_text)

	tradeoff_text = Label.new()
	tradeoff_text.text = "⚖️ Trade-off explained..."
	tradeoff_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tradeoff_text.add_theme_font_size_override("font_size", 12)
	tradeoff_text.add_theme_color_override("font_color", Color("#86efac"))
	feedback_vbox.add_child(tradeoff_text)

	advance_btn = Button.new()
	advance_btn.text = "Proceed to Next Sol ➔"
	advance_btn.custom_minimum_size = Vector2(0, 44)
	if display_font:
		advance_btn.add_theme_font_override("font", display_font)
	advance_btn.add_theme_font_size_override("font_size", 14)
	var advance_style: StyleBoxFlat = StyleBoxFlat.new()
	advance_style.bg_color = Color("#16a34a")
	advance_style.set_corner_radius_all(3)
	advance_btn.add_theme_stylebox_override("normal", advance_style)
	var advance_hover_style: StyleBoxFlat = advance_style.duplicate()
	advance_hover_style.bg_color = Color("#15803d")
	advance_btn.add_theme_stylebox_override("hover", advance_hover_style)
	advance_btn.pressed.connect(_on_advance_pressed)
	feedback_vbox.add_child(advance_btn)

func _connect_game_signals() -> void:
	var game_state = get_node_or_null("/root/GameState")
	if game_state:
		game_state.sol_started.connect(_on_sol_started)
		game_state.decision_applied.connect(_on_decision_applied)

func _on_sol_started(_sol_number: int, sol_data: Dictionary) -> void:
	current_sol_data = sol_data
	feedback_panel.visible = false
	choices_container.visible = true
	choices_container.modulate.a = 0.0
	var tween: Tween = create_tween()
	tween.tween_property(choices_container, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	hazard_badge.text = sol_data.get("badge", "HAZARD ALERT")
	title_label.text = sol_data.get("title", "Sol Mission")
	source_label.text = "📡 " + sol_data.get("nasa_source", "NASA Open Data")
	briefing_label.text = sol_data.get("briefing", "")
	fact_label.text = "💡 NASA FACT: " + sol_data.get("science_fact", "")

	_populate_vocab_chips(sol_data.get("vocab", []))
	_populate_choices(sol_data.get("choices", []))

func _populate_vocab_chips(vocab_list: Array) -> void:
	for child in vocab_chips_container.get_children():
		child.queue_free()

	for vocab_entry in vocab_list:
		var term: String = vocab_entry.get("term", "")
		var definition: String = vocab_entry.get("simple_definition", "")
		var chip: Button = Button.new()
		chip.text = "📖 " + term
		chip.custom_minimum_size = Vector2(0, 22)
		chip.add_theme_font_size_override("font_size", 10)
		var chip_style: StyleBoxFlat = StyleBoxFlat.new()
		chip_style.bg_color = Color("#181d28")
		chip_style.border_color = Color("#333e52")
		chip_style.set_border_width_all(1)
		chip_style.set_corner_radius_all(2)
		chip_style.content_margin_left = 7
		chip_style.content_margin_right = 7
		chip_style.content_margin_top = 2
		chip_style.content_margin_bottom = 2
		chip.add_theme_stylebox_override("normal", chip_style)
		var chip_hover_style: StyleBoxFlat = chip_style.duplicate()
		chip_hover_style.bg_color = Color("#202736")
		chip_hover_style.border_color = Color("#60a5fa")
		chip.add_theme_stylebox_override("hover", chip_hover_style)

		chip.pressed.connect(func():
			var audio_manager = get_node_or_null("/root/AudioManager")
			if audio_manager and audio_manager.has_method("play_button_sound"):
				audio_manager.play_button_sound()
			vocab_requested.emit(term, definition)
		)
		vocab_chips_container.add_child(chip)

func _populate_choices(choices: Array) -> void:
	for child in choices_container.get_children():
		child.queue_free()

	for index in range(choices.size()):
		var choice_data: Dictionary = choices[index]
		var card: Control = _create_modern_choice_card(index + 1, choice_data)
		choices_container.add_child(card)

func _create_modern_choice_card(index: int, choice_data: Dictionary) -> Control:
	var card_panel: PanelContainer = PanelContainer.new()
	card_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var card_style: StyleBoxFlat = StyleBoxFlat.new()
	card_style.bg_color = Color("#181d28")
	card_style.border_color = Color("#262e3d")
	card_style.set_border_width_all(1)
	card_style.set_corner_radius_all(3)
	card_style.content_margin_left = 0
	card_style.content_margin_right = 0
	card_style.content_margin_top = 0
	card_style.content_margin_bottom = 0
	card_panel.add_theme_stylebox_override("panel", card_style)

	var margin_container: MarginContainer = MarginContainer.new()
	margin_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin_container.add_theme_constant_override("margin_left", 12)
	margin_container.add_theme_constant_override("margin_right", 12)
	margin_container.add_theme_constant_override("margin_top", 10)
	margin_container.add_theme_constant_override("margin_bottom", 10)
	card_panel.add_child(margin_container)

	var card_vbox: VBoxContainer = VBoxContainer.new()
	card_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_vbox.add_theme_constant_override("separation", 5)
	margin_container.add_child(card_vbox)

	var title_row: HBoxContainer = HBoxContainer.new()
	title_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_row.add_theme_constant_override("separation", 6)
	card_vbox.add_child(title_row)

	var number_label: Label = Label.new()
	number_label.text = "[0" + str(index) + "]"
	if tech_font:
		number_label.add_theme_font_override("font", tech_font)
	number_label.add_theme_font_size_override("font_size", 11)
	number_label.add_theme_color_override("font_color", Color("#60a5fa"))
	number_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_row.add_child(number_label)

	var title_label_node: Label = Label.new()
	title_label_node.text = choice_data.get("title", "")
	if display_font:
		title_label_node.add_theme_font_override("font", display_font)
	title_label_node.add_theme_font_size_override("font_size", 13)
	title_label_node.add_theme_color_override("font_color", Color("#e6edf3"))
	title_label_node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label_node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_row.add_child(title_label_node)

	var description_label: Label = Label.new()
	description_label.text = choice_data.get("description", "")
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description_label.add_theme_font_size_override("font_size", 11)
	description_label.add_theme_color_override("font_color", Color("#8b949e"))
	description_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_vbox.add_child(description_label)

	var deltas_flow: HFlowContainer = HFlowContainer.new()
	deltas_flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deltas_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	deltas_flow.add_theme_constant_override("h_separation", 6)
	deltas_flow.add_theme_constant_override("v_separation", 4)
	card_vbox.add_child(deltas_flow)

	var deltas: Dictionary = choice_data.get("deltas", {})
	_add_modern_delta_pill(deltas_flow, "⚡Power", float(deltas.get("power", 0.0)))
	_add_modern_delta_pill(deltas_flow, "🫁O2", float(deltas.get("oxygen", 0.0)))
	_add_modern_delta_pill(deltas_flow, "🛡️Shield", float(deltas.get("shielding", 0.0)))
	_add_modern_delta_pill(deltas_flow, "🔬Sci", float(deltas.get("science", 0)))

	# putting an invisible button on top of everything is cursed but it works
	var overlay_button: Button = Button.new()
	overlay_button.flat = true
	overlay_button.focus_mode = Control.FOCUS_ALL
	overlay_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	overlay_button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())

	var button_hover_style: StyleBoxFlat = StyleBoxFlat.new()
	button_hover_style.bg_color = Color(0.23, 0.51, 0.96, 0.1)
	button_hover_style.border_color = Color("#3b82f6")
	button_hover_style.set_border_width_all(1)
	button_hover_style.set_corner_radius_all(3)
	overlay_button.add_theme_stylebox_override("hover", button_hover_style)

	var button_pressed_style: StyleBoxFlat = button_hover_style.duplicate()
	button_pressed_style.bg_color = Color(0.23, 0.51, 0.96, 0.2)
	overlay_button.add_theme_stylebox_override("pressed", button_pressed_style)

	var button_focus_style: StyleBoxFlat = StyleBoxFlat.new()
	button_focus_style.draw_center = false
	button_focus_style.border_color = Color("#60a5fa")
	button_focus_style.set_border_width_all(2)
	button_focus_style.set_corner_radius_all(3)
	overlay_button.add_theme_stylebox_override("focus", button_focus_style)

	overlay_button.pressed.connect(func():
		var audio_manager = get_node_or_null("/root/AudioManager")
		if audio_manager and audio_manager.has_method("play_button_sound"):
			audio_manager.play_button_sound()
		_on_choice_selected(choice_data)
	)
	card_panel.add_child(overlay_button)

	return card_panel

func _add_modern_delta_pill(parent: Control, resource_name: String, value: float) -> void:
	if value == 0:
		return

	var pill: PanelContainer = PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pill_style: StyleBoxFlat = StyleBoxFlat.new()
	pill_style.set_corner_radius_all(2)
	pill_style.content_margin_left = 6
	pill_style.content_margin_right = 6
	pill_style.content_margin_top = 2
	pill_style.content_margin_bottom = 2

	var delta_label: Label = Label.new()
	delta_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if tech_font:
		delta_label.add_theme_font_override("font", tech_font)
	delta_label.add_theme_font_size_override("font_size", 10)

	if value > 0:
		pill_style.bg_color = Color("#12261a")
		pill_style.border_color = Color("#16a34a")
		pill_style.set_border_width_all(1)
		delta_label.text = resource_name + " +" + str(int(value))
		delta_label.add_theme_color_override("font_color", Color("#4ade80"))
	else:
		pill_style.bg_color = Color("#2a1215")
		pill_style.border_color = Color("#dc2626")
		pill_style.set_border_width_all(1)
		delta_label.text = resource_name + " " + str(int(value))
		delta_label.add_theme_color_override("font_color", Color("#f87171"))

	pill.add_theme_stylebox_override("panel", pill_style)
	pill.add_child(delta_label)
	parent.add_child(pill)

func _on_choice_selected(choice_data: Dictionary) -> void:
	var game_state = get_node_or_null("/root/GameState")
	if game_state:
		game_state.apply_decision(choice_data)

func _on_decision_applied(_choice_data: Dictionary, _deltas: Dictionary, feedback: String, tradeoff: String) -> void:
	choices_container.visible = false
	feedback_panel.visible = true
	feedback_panel.modulate.a = 0.0
	var tween: Tween = create_tween()
	tween.tween_property(feedback_panel, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	feedback_text.text = feedback
	tradeoff_text.text = "⚖️ ENGINEERING TRADE-OFF: " + tradeoff

	var game_state = get_node_or_null("/root/GameState")
	if game_state and game_state.current_sol >= game_state.MAX_SOLS:
		advance_btn.text = "View Final Mission Debrief ➔"
	elif game_state:
		advance_btn.text = "Proceed to Sol " + str(game_state.current_sol + 1) + " ➔"
	else:
		advance_btn.text = "Proceed ➔"

func _on_advance_pressed() -> void:
	var audio_manager = get_node_or_null("/root/AudioManager")
	if audio_manager and audio_manager.has_method("play_nextday_sound"):
		audio_manager.play_nextday_sound()
	var game_state = get_node_or_null("/root/GameState")
	if game_state:
		game_state.advance_to_next_sol()
