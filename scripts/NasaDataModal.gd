extends Control

signal closed()

var status_badge: Label
var status_detail_lbl: Label
var close_btn: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_ui()
	var data_manager = get_node_or_null("/root/DataManager")
	if data_manager:
		data_manager.data_ready.connect(_on_data_ready)
		data_manager.fetch_status_updated.connect(_on_fetch_status_updated)

func _build_ui() -> void:
	var backdrop: ColorRect = ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.03, 0.04, 0.06, 0.86)
	backdrop.gui_input.connect(_on_backdrop_input)
	add_child(backdrop)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var modal_panel: PanelContainer = PanelContainer.new()
	modal_panel.custom_minimum_size = Vector2(700, 520)
	var panel_style: StyleBoxFlat = StyleBoxFlat.new()
	panel_style.bg_color = Color("#12161f")
	panel_style.border_color = Color("#333e52")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(4)
	panel_style.set_content_margin_all(22)
	modal_panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(modal_panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	modal_panel.add_child(vbox)

	var title_label: Label = Label.new()
	title_label.text = "🛰️ NASA OPEN DATA SOURCES & ATTRIBUTION"
	title_label.add_theme_font_size_override("font_size", 18)
	title_label.add_theme_color_override("font_color", Color("#60a5fa"))
	vbox.add_child(title_label)

	var subtitle: Label = Label.new()
	subtitle.text = "2026 NASA Space Apps Challenge // Built for Junior Astronauts (Ages 7-12)"
	subtitle.add_theme_font_size_override("font_size", 11)
	subtitle.add_theme_color_override("font_color", Color("#8b949e"))
	vbox.add_child(subtitle)

	var status_card: PanelContainer = PanelContainer.new()
	var status_card_style: StyleBoxFlat = StyleBoxFlat.new()
	status_card_style.bg_color = Color("#181d28")
	status_card_style.border_color = Color("#262e3d")
	status_card_style.set_border_width_all(1)
	status_card_style.set_content_margin_all(10)
	status_card_style.set_corner_radius_all(3)
	status_card.add_theme_stylebox_override("panel", status_card_style)
	vbox.add_child(status_card)

	var status_vbox: VBoxContainer = VBoxContainer.new()
	status_card.add_child(status_vbox)

	var status_hbox: HBoxContainer = HBoxContainer.new()
	status_hbox.add_theme_constant_override("separation", 10)
	status_vbox.add_child(status_hbox)

	var status_title: Label = Label.new()
	status_title.text = "Connection Status:"
	status_title.add_theme_font_size_override("font_size", 12)
	status_title.add_theme_color_override("font_color", Color("#c9d1d9"))
	status_hbox.add_child(status_title)

	status_badge = Label.new()
	status_badge.text = "🛰️ Curated NASA Archive Active"
	status_badge.add_theme_font_size_override("font_size", 12)
	status_badge.add_theme_color_override("font_color", Color("#60a5fa"))
	status_hbox.add_child(status_badge)

	status_detail_lbl = Label.new()
	status_detail_lbl.text = "Loaded 10 Curated NASA Sols (Offline Fallback Active)"
	status_detail_lbl.add_theme_font_size_override("font_size", 11)
	status_detail_lbl.add_theme_color_override("font_color", Color("#8b949e"))
	status_detail_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_vbox.add_child(status_detail_lbl)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 240)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	var sources_vbox: VBoxContainer = VBoxContainer.new()
	sources_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sources_vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(sources_vbox)

	_add_source_entry(sources_vbox, "1. NASA DONKI (Space Weather Database)", "Real-time notifications of Solar Flares (FLR) and Coronal Mass Ejections (CME) hitting inner planets.", "https://kauai.ccmc.gsfc.nasa.gov/DONKI/")
	_add_source_entry(sources_vbox, "2. NASA Curiosity Rover REMS Archive", "Gale Crater atmospheric pressure, air temperature, wind velocity, and dust devil tracking.", "https://mars.nasa.gov/msl/")
	_add_source_entry(sources_vbox, "3. NASA InSight Mars Lander Archive", "SEIS seismometer recordings of meteoroid impacts and HP3 subsurface thermal heat flow.", "https://mars.nasa.gov/insight/")
	_add_source_entry(sources_vbox, "4. NASA MRO (Mars Reconnaissance Orbiter)", "Shallow Radar (SHARAD) subsurface glacial water-ice mapping and Mars Climate Sounder (MCS) dust profiles.", "https://mars.nasa.gov/mro/")
	_add_source_entry(sources_vbox, "5. NASA OSDR (Open Science Data Repository)", "Space biology, astronaut radiation dosimetry, and closed-loop ECLSS bioreactor metrics.", "https://osdr.nasa.gov/")

	var button_hbox: HBoxContainer = HBoxContainer.new()
	button_hbox.add_theme_constant_override("separation", 14)
	vbox.add_child(button_hbox)

	var archive_badge: Label = Label.new()
	archive_badge.text = "🛰️ NASA Planetary Science & Space Weather Archive"
	archive_badge.add_theme_font_size_override("font_size", 12)
	archive_badge.add_theme_color_override("font_color", Color("#60a5fa"))
	button_hbox.add_child(archive_badge)

	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button_hbox.add_child(spacer)

	close_btn = Button.new()
	close_btn.text = "Close Panel"
	close_btn.custom_minimum_size = Vector2(160, 48)
	close_btn.add_theme_font_size_override("font_size", 13)
	var close_style: StyleBoxFlat = StyleBoxFlat.new()
	close_style.bg_color = Color("#1e2533")
	close_style.border_color = Color("#333e52")
	close_style.set_border_width_all(1)
	close_style.set_corner_radius_all(3)
	close_btn.add_theme_stylebox_override("normal", close_style)
	var close_hover_style: StyleBoxFlat = close_style.duplicate()
	close_hover_style.bg_color = Color("#283144")
	close_btn.add_theme_stylebox_override("hover", close_hover_style)
	close_btn.pressed.connect(func():
		var audio_manager = get_node_or_null("/root/AudioManager")
		if audio_manager and audio_manager.has_method("play_button_sound"):
			audio_manager.play_button_sound()
		hide_modal()
	)
	button_hbox.add_child(close_btn)

	_update_status_display()

func _add_source_entry(parent: Control, title: String, description: String, link: String) -> void:
	var card: PanelContainer = PanelContainer.new()
	var card_style: StyleBoxFlat = StyleBoxFlat.new()
	card_style.bg_color = Color("#181d28")
	card_style.border_color = Color("#262e3d")
	card_style.set_border_width_all(1)
	card_style.set_content_margin_all(8)
	card_style.set_corner_radius_all(3)
	card.add_theme_stylebox_override("panel", card_style)
	parent.add_child(card)

	var entry_vbox: VBoxContainer = VBoxContainer.new()
	entry_vbox.add_theme_constant_override("separation", 3)
	card.add_child(entry_vbox)

	var entry_title: Label = Label.new()
	entry_title.text = title
	entry_title.add_theme_font_size_override("font_size", 13)
	entry_title.add_theme_color_override("font_color", Color("#60a5fa"))
	entry_vbox.add_child(entry_title)

	var entry_description: Label = Label.new()
	entry_description.text = description
	entry_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	entry_description.add_theme_font_size_override("font_size", 11)
	entry_description.add_theme_color_override("font_color", Color("#c9d1d9"))
	entry_vbox.add_child(entry_description)

	var entry_link: Label = Label.new()
	entry_link.text = "Source: " + link
	entry_link.add_theme_font_size_override("font_size", 10)
	entry_link.add_theme_color_override("font_color", Color("#8b949e"))
	entry_vbox.add_child(entry_link)

func show_modal() -> void:
	_update_status_display()
	visible = true

func hide_modal() -> void:
	visible = false
	closed.emit()

func _update_status_display() -> void:
	var data_manager = get_node_or_null("/root/DataManager")
	if data_manager == null or status_badge == null:
		return

	status_badge.text = "🛰️ Curated NASA Scientific Archive Active"
	status_badge.add_theme_color_override("font_color", Color("#60a5fa"))

	if status_detail_lbl:
		status_detail_lbl.text = data_manager.last_status_message

func _on_data_ready(_is_live: bool, _message: String) -> void:
	_update_status_display()

func _on_fetch_status_updated(_message: String) -> void:
	_update_status_display()

func _on_backdrop_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		hide_modal()
