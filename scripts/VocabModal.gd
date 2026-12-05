extends Control

signal closed()

var modal_panel: PanelContainer
var term_label: Label
var definition_label: Label
var close_btn: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_ui()

func _build_ui() -> void:
	var backdrop: ColorRect = ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.03, 0.04, 0.06, 0.85)
	backdrop.gui_input.connect(_on_backdrop_input)
	add_child(backdrop)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	modal_panel = PanelContainer.new()
	modal_panel.custom_minimum_size = Vector2(520, 280)
	var panel_style: StyleBoxFlat = StyleBoxFlat.new()
	panel_style.bg_color = Color("#12161f")
	panel_style.border_color = Color("#333e52")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(4)
	panel_style.set_content_margin_all(22)
	modal_panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(modal_panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	modal_panel.add_child(vbox)

	var header_hbox: HBoxContainer = HBoxContainer.new()
	var tag_pill: PanelContainer = PanelContainer.new()
	var tag_style: StyleBoxFlat = StyleBoxFlat.new()
	tag_style.bg_color = Color("#181d28")
	tag_style.border_color = Color("#3b82f6")
	tag_style.set_border_width_all(1)
	tag_style.set_corner_radius_all(2)
	tag_style.set_content_margin_all(6)
	tag_pill.add_theme_stylebox_override("panel", tag_style)
	header_hbox.add_child(tag_pill)

	var icon_label: Label = Label.new()
	icon_label.text = "📖 JUNIOR ASTRONAUT FIELD GUIDE"
	icon_label.add_theme_font_size_override("font_size", 11)
	icon_label.add_theme_color_override("font_color", Color("#93c5fd"))
	tag_pill.add_child(icon_label)
	vbox.add_child(header_hbox)

	term_label = Label.new()
	term_label.text = "Term Name"
	term_label.add_theme_font_size_override("font_size", 22)
	term_label.add_theme_color_override("font_color", Color("#e6edf3"))
	vbox.add_child(term_label)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 110)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	definition_label = Label.new()
	definition_label.text = "Definition text..."
	definition_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	definition_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	definition_label.add_theme_font_size_override("font_size", 14)
	definition_label.add_theme_color_override("font_color", Color("#c9d1d9"))
	scroll.add_child(definition_label)

	close_btn = Button.new()
	close_btn.text = "Understood, Mission Control! 🚀"
	close_btn.custom_minimum_size = Vector2(0, 50)
	close_btn.add_theme_font_size_override("font_size", 15)
	var button_style: StyleBoxFlat = StyleBoxFlat.new()
	button_style.bg_color = Color("#2563eb")
	button_style.set_corner_radius_all(3)
	close_btn.add_theme_stylebox_override("normal", button_style)
	var button_hover_style: StyleBoxFlat = button_style.duplicate()
	button_hover_style.bg_color = Color("#1d4ed8")
	close_btn.add_theme_stylebox_override("hover", button_hover_style)
	close_btn.pressed.connect(func():
		var audio_manager = get_node_or_null("/root/AudioManager")
		if audio_manager and audio_manager.has_method("play_button_sound"):
			audio_manager.play_button_sound()
		hide_modal()
	)
	vbox.add_child(close_btn)

func show_vocab(term: String, definition: String) -> void:
	if term_label:
		term_label.text = term
	if definition_label:
		definition_label.text = definition
	visible = true

func hide_modal() -> void:
	visible = false
	closed.emit()

func _on_backdrop_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		hide_modal()
