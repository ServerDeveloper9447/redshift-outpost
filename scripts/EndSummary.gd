extends Control

signal play_again_requested()
signal open_nasa_modal_requested()
signal return_to_menu_requested()

var outcome_banner: PanelContainer
var outcome_title: Label
var rank_badge_lbl: Label
var rank_name_lbl: Label
var praise_label: Label
var stats_grid: HBoxContainer
var history_container: VBoxContainer
var play_again_btn: Button
var nasa_sources_btn: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_ui()
	var game_state = get_node_or_null("/root/GameState")
	if game_state:
		game_state.mission_ended.connect(_on_mission_ended)

func _build_ui() -> void:
	var backdrop: ColorRect = ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.03, 0.04, 0.06, 0.88)
	add_child(backdrop)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var main_panel: PanelContainer = PanelContainer.new()
	main_panel.custom_minimum_size = Vector2(740, 560)
	var panel_style: StyleBoxFlat = StyleBoxFlat.new()
	panel_style.bg_color = Color("#12161f")
	panel_style.border_color = Color("#333e52")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(4)
	panel_style.set_content_margin_all(20)
	main_panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(main_panel)

	var main_vbox: VBoxContainer = VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 12)
	main_panel.add_child(main_vbox)

	outcome_banner = PanelContainer.new()
	var banner_style: StyleBoxFlat = StyleBoxFlat.new()
	banner_style.bg_color = Color("#181d28")
	banner_style.border_color = Color("#262e3d")
	banner_style.set_border_width_all(1)
	banner_style.set_corner_radius_all(3)
	banner_style.set_content_margin_all(10)
	outcome_banner.add_theme_stylebox_override("panel", banner_style)
	main_vbox.add_child(outcome_banner)

	outcome_title = Label.new()
	outcome_title.text = "MISSION COMPLETE"
	outcome_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	outcome_title.add_theme_font_size_override("font_size", 20)
	outcome_title.add_theme_color_override("font_color", Color("#e6edf3"))
	outcome_banner.add_child(outcome_title)

	var rank_panel: PanelContainer = PanelContainer.new()
	var rank_style: StyleBoxFlat = StyleBoxFlat.new()
	rank_style.bg_color = Color("#181d28")
	rank_style.border_color = Color("#262e3d")
	rank_style.set_border_width_all(1)
	rank_style.set_corner_radius_all(3)
	rank_style.set_content_margin_all(10)
	rank_panel.add_theme_stylebox_override("panel", rank_style)
	main_vbox.add_child(rank_panel)

	var rank_vbox: VBoxContainer = VBoxContainer.new()
	rank_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	rank_panel.add_child(rank_vbox)

	var rank_hbox: HBoxContainer = HBoxContainer.new()
	rank_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	rank_hbox.add_theme_constant_override("separation", 10)
	rank_vbox.add_child(rank_hbox)

	rank_badge_lbl = Label.new()
	rank_badge_lbl.text = "⭐ 🎖️ ⭐"
	rank_badge_lbl.add_theme_font_size_override("font_size", 22)
	rank_hbox.add_child(rank_badge_lbl)

	rank_name_lbl = Label.new()
	rank_name_lbl.text = "Master Martian Commander"
	rank_name_lbl.add_theme_font_size_override("font_size", 18)
	rank_name_lbl.add_theme_color_override("font_color", Color("#eab308"))
	rank_hbox.add_child(rank_name_lbl)

	praise_label = Label.new()
	praise_label.text = "Outstanding leadership! You balanced life-critical systems while making groundbreaking discoveries."
	praise_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	praise_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	praise_label.add_theme_font_size_override("font_size", 12)
	praise_label.add_theme_color_override("font_color", Color("#8b949e"))
	rank_vbox.add_child(praise_label)

	stats_grid = HBoxContainer.new()
	stats_grid.alignment = BoxContainer.ALIGNMENT_CENTER
	stats_grid.add_theme_constant_override("separation", 10)
	main_vbox.add_child(stats_grid)

	var recap_header: Label = Label.new()
	recap_header.text = "📋 10-SOL ENGINEERING TRADE-OFF RECAP:"
	recap_header.add_theme_font_size_override("font_size", 13)
	recap_header.add_theme_color_override("font_color", Color("#60a5fa"))
	main_vbox.add_child(recap_header)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 160)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(scroll)

	history_container = VBoxContainer.new()
	history_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	history_container.add_theme_constant_override("separation", 6)
	scroll.add_child(history_container)

	var button_hbox: HBoxContainer = HBoxContainer.new()
	button_hbox.add_theme_constant_override("separation", 14)
	main_vbox.add_child(button_hbox)

	play_again_btn = Button.new()
	play_again_btn.text = "🔄 Play Again (New Space Weather)"
	play_again_btn.custom_minimum_size = Vector2(0, 54)
	play_again_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	play_again_btn.add_theme_font_size_override("font_size", 15)
	var play_again_style: StyleBoxFlat = StyleBoxFlat.new()
	play_again_style.bg_color = Color("#16a34a")
	play_again_style.set_corner_radius_all(3)
	play_again_btn.add_theme_stylebox_override("normal", play_again_style)
	var play_again_hover_style: StyleBoxFlat = play_again_style.duplicate()
	play_again_hover_style.bg_color = Color("#15803d")
	play_again_btn.add_theme_stylebox_override("hover", play_again_hover_style)
	play_again_btn.pressed.connect(func():
		var audio_manager = get_node_or_null("/root/AudioManager")
		if audio_manager and audio_manager.has_method("play_button_sound"):
			audio_manager.play_button_sound()
		_on_play_again_pressed()
	)
	button_hbox.add_child(play_again_btn)

	var main_menu_btn: Button = Button.new()
	main_menu_btn.text = "☰ Main Menu"
	main_menu_btn.custom_minimum_size = Vector2(160, 54)
	main_menu_btn.add_theme_font_size_override("font_size", 14)
	var menu_button_style: StyleBoxFlat = StyleBoxFlat.new()
	menu_button_style.bg_color = Color("#181d28")
	menu_button_style.border_color = Color("#333e52")
	menu_button_style.set_border_width_all(1)
	menu_button_style.set_corner_radius_all(3)
	main_menu_btn.add_theme_stylebox_override("normal", menu_button_style)
	var menu_hover_style: StyleBoxFlat = menu_button_style.duplicate()
	menu_hover_style.bg_color = Color("#202736")
	menu_hover_style.border_color = Color("#60a5fa")
	main_menu_btn.add_theme_stylebox_override("hover", menu_hover_style)
	main_menu_btn.pressed.connect(func():
		visible = false
		return_to_menu_requested.emit()
	)
	button_hbox.add_child(main_menu_btn)

	nasa_sources_btn = Button.new()
	nasa_sources_btn.text = "🛰️ NASA Data Sources"
	nasa_sources_btn.custom_minimum_size = Vector2(210, 54)
	nasa_sources_btn.add_theme_font_size_override("font_size", 14)
	var sources_style: StyleBoxFlat = StyleBoxFlat.new()
	sources_style.bg_color = Color("#1d4ed8")
	sources_style.set_corner_radius_all(3)
	nasa_sources_btn.add_theme_stylebox_override("normal", sources_style)
	var sources_hover_style: StyleBoxFlat = sources_style.duplicate()
	sources_hover_style.bg_color = Color("#1e40af")
	nasa_sources_btn.add_theme_stylebox_override("hover", sources_hover_style)
	nasa_sources_btn.pressed.connect(func():
		var audio_manager = get_node_or_null("/root/AudioManager")
		if audio_manager and audio_manager.has_method("play_button_sound"):
			audio_manager.play_button_sound()
		_on_nasa_sources_pressed()
	)
	button_hbox.add_child(nasa_sources_btn)

func _on_mission_ended(status_string: String, summary: Dictionary) -> void:
	# hope nobody actually loses on sol 1
	visible = true

	var is_survived: bool = (status_string == "SURVIVED")
	var banner_style: StyleBoxFlat = outcome_banner.get_theme_stylebox("panel") as StyleBoxFlat
	if is_survived:
		banner_style.bg_color = Color("#12261a")
		banner_style.border_color = Color("#16a34a")
		outcome_title.text = "🎉 MISSION ACCOMPLISHED: 10 SOLS SURVIVED ON MARS! 🎉"
	else:
		banner_style.bg_color = Color("#2a1215")
		banner_style.border_color = Color("#dc2626")
		outcome_title.text = "⚠️ EMERGENCY EVACUATION TRIGGERED ⚠️"

	rank_name_lbl.text = summary.get("rank", "Junior Explorer")
	rank_badge_lbl.text = summary.get("badge", "🚀")
	praise_label.text = summary.get("praise", "") + "\n" + summary.get("reason", "")

	for child in stats_grid.get_children():
		child.queue_free()

	_add_stat_card("Sols Completed", str(summary.get("sols_completed", 0)) + " / 10", Color("#f59e0b"))
	_add_stat_card("Final Power", str(int(summary.get("final_power", 0.0))) + "%", Color("#eab308"))
	_add_stat_card("Final Oxygen", str(int(summary.get("final_oxygen", 0.0))) + "%", Color("#3b82f6"))
	_add_stat_card("Final Shielding", str(int(summary.get("final_shielding", 0.0))) + "%", Color("#8b5cf6"))
	_add_stat_card("Total Science", str(summary.get("final_science", 0)) + " PTS ⭐", Color("#eab308"))

	for child in history_container.get_children():
		child.queue_free()

	var history: Array = summary.get("history", [])
	for entry in history:
		_add_history_card(entry)

func _add_stat_card(title: String, value_text: String, accent_color: Color) -> void:
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var card_style: StyleBoxFlat = StyleBoxFlat.new()
	card_style.bg_color = Color("#181d28")
	card_style.border_color = Color("#262e3d")
	card_style.set_border_width_all(1)
	card_style.set_content_margin_all(8)
	card_style.set_corner_radius_all(3)
	card.add_theme_stylebox_override("panel", card_style)
	stats_grid.add_child(card)

	var card_vbox: VBoxContainer = VBoxContainer.new()
	card_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(card_vbox)

	var title_label: Label = Label.new()
	title_label.text = title
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 10)
	title_label.add_theme_color_override("font_color", Color("#8b949e"))
	card_vbox.add_child(title_label)

	var value_label: Label = Label.new()
	value_label.text = value_text
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value_label.add_theme_font_size_override("font_size", 15)
	value_label.add_theme_color_override("font_color", accent_color)
	card_vbox.add_child(value_label)

func _add_history_card(entry: Dictionary) -> void:
	var card: PanelContainer = PanelContainer.new()
	var card_style: StyleBoxFlat = StyleBoxFlat.new()
	card_style.bg_color = Color("#181d28")
	card_style.border_color = Color("#262e3d")
	card_style.set_border_width_all(1)
	card_style.set_content_margin_all(8)
	card_style.set_corner_radius_all(3)
	card.add_theme_stylebox_override("panel", card_style)
	history_container.add_child(card)

	var card_vbox: VBoxContainer = VBoxContainer.new()
	card_vbox.add_theme_constant_override("separation", 2)
	card.add_child(card_vbox)

	var title_label: Label = Label.new()
	title_label.text = "Sol " + str(entry.get("sol", 1)) + " — " + entry.get("title", "")
	title_label.add_theme_font_size_override("font_size", 12)
	title_label.add_theme_color_override("font_color", Color("#60a5fa"))
	card_vbox.add_child(title_label)

	var choice_label: Label = Label.new()
	choice_label.text = "Decision: " + entry.get("choice_title", "")
	choice_label.add_theme_font_size_override("font_size", 11)
	choice_label.add_theme_color_override("font_color", Color("#e6edf3"))
	card_vbox.add_child(choice_label)

	var tradeoff_label: Label = Label.new()
	tradeoff_label.text = "⚖️ " + entry.get("tradeoff", "")
	tradeoff_label.add_theme_font_size_override("font_size", 11)
	tradeoff_label.add_theme_color_override("font_color", Color("#86efac"))
	card_vbox.add_child(tradeoff_label)

func _on_play_again_pressed() -> void:
	visible = false
	play_again_requested.emit()

func _on_nasa_sources_pressed() -> void:
	open_nasa_modal_requested.emit()
