extends Control
## Rustaccordion home screen.
## START loads the first level, SETTINGS opens the audio/display panel and
## LANGUAGE cycles through English, French and Spanish.

const LEVEL_SCENE := "res://scenes/game.tscn"
const SETTINGS_FILE := "user://rustaccordion_settings.cfg"
const LANGUAGE_ORDER: Array[String] = ["en", "fr", "es"]
const MENU_WIDTH := 420.0

const COPY := {
	"en": {
		"title": "RUSTACCORDION",
		"subtitle": "A QUIET DESCENT",
		"start": "START",
		"settings": "SETTINGS",
		"language": "LANGUAGE: EN",
		"hint": "PRESS START TO DESCEND",
		"settings_title": "SETTINGS",
		"volume": "VOLUME",
		"fullscreen": "FULLSCREEN",
		"back": "BACK",
	},
	"fr": {
		"title": "RUSTACCORDION",
		"subtitle": "UNE DESCENTE PAISIBLE",
		"start": "COMMENCER",
		"settings": "PARAMETRES",
		"language": "LANGUE : FR",
		"hint": "APPUYEZ SUR COMMENCER",
		"settings_title": "PARAMETRES",
		"volume": "VOLUME",
		"fullscreen": "PLEIN ECRAN",
		"back": "RETOUR",
	},
	"es": {
		"title": "RUSTACCORDION",
		"subtitle": "UN DESCENSO SILENCIOSO",
		"start": "EMPEZAR",
		"settings": "AJUSTES",
		"language": "IDIOMA: ES",
		"hint": "PULSA EMPEZAR PARA DESCENDER",
		"settings_title": "AJUSTES",
		"volume": "VOLUMEN",
		"fullscreen": "PANTALLA COMPLETA",
		"back": "VOLVER",
	},
}

var language := "en"
var _volume_value := 80.0
var _fullscreen := false
var _fading := false

var _start_button: Button
var _settings_button: Button
var _language_button: Button
var _title_label: Label
var _subtitle_label: Label
var _hint_label: Label
var _menu_buttons: Array[Button] = []
var _transition: ColorRect

var _settings_panel: Control
var _settings_title: Label
var _volume_label: Label
var _volume_slider: HSlider
var _fullscreen_toggle: CheckButton
var _back_button: Button


func _ready() -> void:
	_transition = $Transition
	_load_settings()
	_build_menu()
	_build_settings_panel()
	_apply_language()
	_apply_audio()
	if _fullscreen and DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

	# Fade in from black.
	_transition.color = Color(0.0, 0.0, 0.0, 1.0)
	var fade := create_tween()
	fade.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	fade.tween_property(_transition, "color", Color(0.0, 0.0, 0.0, 0.0), 0.7)

	_start_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _settings_panel.visible:
		_close_settings()
		get_viewport().set_input_as_handled()


# ---------------------------------------------------------------- menu / UI

func _build_menu() -> void:
	var layer: Control = $UI
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(center)

	var menu := VBoxContainer.new()
	menu.custom_minimum_size = Vector2(MENU_WIDTH, 0.0)
	menu.alignment = BoxContainer.ALIGNMENT_CENTER
	menu.add_theme_constant_override("separation", 12)
	center.add_child(menu)

	_title_label = Label.new()
	_title_label.text = "RUSTACCORDION"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 56)
	_title_label.add_theme_color_override("font_color", Color("f1f2ef"))
	_title_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	_title_label.add_theme_constant_override("shadow_offset_x", 3)
	_title_label.add_theme_constant_override("shadow_offset_y", 5)
	menu.add_child(_title_label)

	_subtitle_label = Label.new()
	_subtitle_label.text = "A QUIET DESCENT"
	_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_label.add_theme_font_size_override("font_size", 13)
	_subtitle_label.add_theme_color_override("font_color", Color("b9bcb9"))
	menu.add_child(_subtitle_label)

	var accent := ColorRect.new()
	accent.color = Color(1.0, 1.0, 1.0, 0.55)
	accent.custom_minimum_size = Vector2(58.0, 2.0)
	accent.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(accent)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0.0, 16.0)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(gap)

	_start_button = _make_button("START", _start_game)
	_settings_button = _make_button("SETTINGS", _open_settings)
	_language_button = _make_button("LANGUAGE: EN", _cycle_language)
	menu.add_child(_start_button)
	menu.add_child(_settings_button)
	menu.add_child(_language_button)
	_menu_buttons = [_start_button, _settings_button, _language_button]

	var gap2 := Control.new()
	gap2.custom_minimum_size = Vector2(0.0, 8.0)
	gap2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(gap2)

	_hint_label = Label.new()
	_hint_label.text = "PRESS START TO DESCEND"
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.add_theme_font_size_override("font_size", 10)
	_hint_label.add_theme_color_override("font_color", Color(0.72, 0.74, 0.72, 0.7))
	menu.add_child(_hint_label)

	var version := Label.new()
	version.text = "© 2026  RUSTACCORDION"
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	version.offset_top = -42.0
	version.offset_bottom = -20.0
	version.add_theme_font_size_override("font_size", 10)
	version.add_theme_color_override("font_color", Color(0.68, 0.7, 0.68, 0.45))
	version.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(version)


func _build_settings_panel() -> void:
	var layer: Control = $UI
	_settings_panel = Control.new()
	_settings_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_settings_panel.visible = false
	_settings_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_settings_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(_settings_panel)

	var shade := ColorRect.new()
	shade.color = Color(0.0, 0.0, 0.0, 0.72)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	shade.gui_input.connect(_on_shade_input)
	_settings_panel.add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_settings_panel.add_child(center)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style())
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 34)
	margin.add_theme_constant_override("margin_right", 34)
	margin.add_theme_constant_override("margin_top", 30)
	margin.add_theme_constant_override("margin_bottom", 30)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(400.0, 0.0)
	box.add_theme_constant_override("separation", 20)
	margin.add_child(box)

	_settings_title = Label.new()
	_settings_title.text = "SETTINGS"
	_settings_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_settings_title.add_theme_font_size_override("font_size", 26)
	_settings_title.add_theme_color_override("font_color", Color("f1f2ef"))
	box.add_child(_settings_title)

	var divider := ColorRect.new()
	divider.color = Color(1.0, 1.0, 1.0, 0.14)
	divider.custom_minimum_size = Vector2(0.0, 1.0)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(divider)

	var volume_row := HBoxContainer.new()
	volume_row.add_theme_constant_override("separation", 18)
	box.add_child(volume_row)

	_volume_label = Label.new()
	_volume_label.text = "VOLUME"
	_volume_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_volume_label.add_theme_font_size_override("font_size", 15)
	_volume_label.add_theme_color_override("font_color", Color("e4e6e3"))
	_volume_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	volume_row.add_child(_volume_label)

	_volume_slider = HSlider.new()
	_volume_slider.min_value = 0.0
	_volume_slider.max_value = 100.0
	_volume_slider.step = 1.0
	_volume_slider.value = _volume_value
	_volume_slider.custom_minimum_size = Vector2(190.0, 28.0)
	_volume_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_volume_slider.value_changed.connect(_on_volume_changed)
	volume_row.add_child(_volume_slider)

	_fullscreen_toggle = CheckButton.new()
	_fullscreen_toggle.text = "FULLSCREEN"
	_fullscreen_toggle.button_pressed = _fullscreen
	_fullscreen_toggle.add_theme_font_size_override("font_size", 15)
	_fullscreen_toggle.add_theme_color_override("font_color", Color("e4e6e3"))
	_fullscreen_toggle.add_theme_color_override("font_hover_color", Color("ffffff"))
	_fullscreen_toggle.toggled.connect(_on_fullscreen_toggled)
	box.add_child(_fullscreen_toggle)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0.0, 4.0)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(gap)

	_back_button = _make_button("BACK", _close_settings)
	box.add_child(_back_button)


func _make_button(caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(MENU_WIDTH, 56.0)
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color("eeeeea"))
	button.add_theme_color_override("font_hover_color", Color("101111"))
	button.add_theme_color_override("font_pressed_color", Color("060707"))
	button.add_theme_color_override("font_focus_color", Color("ffffff"))
	button.add_theme_color_override("font_disabled_color", Color(0.6, 0.62, 0.6, 0.5))
	button.add_theme_stylebox_override("normal", _button_style(Color(0.045, 0.05, 0.05, 0.8), Color(0.78, 0.8, 0.78, 0.45)))
	button.add_theme_stylebox_override("hover", _button_style(Color(0.94, 0.945, 0.94, 0.96), Color(1.0, 1.0, 1.0, 1.0)))
	button.add_theme_stylebox_override("pressed", _button_style(Color(0.8, 0.81, 0.8, 1.0), Color(1.0, 1.0, 1.0, 1.0)))
	button.add_theme_stylebox_override("disabled", _button_style(Color(0.045, 0.05, 0.05, 0.5), Color(0.4, 0.42, 0.4, 0.25)))
	button.add_theme_stylebox_override("focus", _focus_style())
	button.pressed.connect(callback)
	return button


func _button_style(background: Color, border: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = background
	box.border_color = border
	box.set_border_width_all(1)
	box.set_corner_radius_all(3)
	box.content_margin_left = 18.0
	box.content_margin_right = 18.0
	return box


func _focus_style() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	box.border_color = Color(0.95, 0.96, 0.94, 0.85)
	box.set_border_width_all(1)
	box.set_corner_radius_all(3)
	box.expand_margin_left = 3.0
	box.expand_margin_right = 3.0
	box.expand_margin_top = 3.0
	box.expand_margin_bottom = 3.0
	return box


func _panel_style() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.03, 0.035, 0.035, 0.97)
	box.border_color = Color(0.62, 0.64, 0.62, 0.6)
	box.set_border_width_all(1)
	box.set_corner_radius_all(4)
	box.shadow_color = Color(0.0, 0.0, 0.0, 0.6)
	box.shadow_size = 18
	return box


# ---------------------------------------------------------------- actions

func _start_game() -> void:
	if _fading:
		return
	_fading = true
	_save_settings()
	for button in _menu_buttons:
		button.disabled = true
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_property(_transition, "color", Color(0.0, 0.0, 0.0, 1.0), 0.45)
	await tween.finished
	get_tree().change_scene_to_file(LEVEL_SCENE)


func _open_settings() -> void:
	_settings_panel.visible = true
	_settings_panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
	var tween := create_tween()
	tween.tween_property(_settings_panel, "modulate:a", 1.0, 0.16)
	_back_button.grab_focus()


func _close_settings() -> void:
	_settings_panel.visible = false
	_save_settings()
	_settings_button.grab_focus()


func _on_shade_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
			_close_settings()


func _cycle_language() -> void:
	var index := LANGUAGE_ORDER.find(language)
	language = LANGUAGE_ORDER[(index + 1) % LANGUAGE_ORDER.size()]
	_apply_language()
	_save_settings()


func _apply_language() -> void:
	var copy: Dictionary = COPY[language]
	_title_label.text = copy["title"]
	_subtitle_label.text = copy["subtitle"]
	_start_button.text = copy["start"]
	_settings_button.text = copy["settings"]
	_language_button.text = copy["language"]
	_hint_label.text = copy["hint"]
	_settings_title.text = copy["settings_title"]
	_volume_label.text = copy["volume"]
	_fullscreen_toggle.text = copy["fullscreen"]
	_back_button.text = copy["back"]


# ---------------------------------------------------------------- settings

func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_FILE) == OK:
		language = str(config.get_value("ui", "language", "en"))
		_volume_value = float(config.get_value("audio", "volume", 80.0))
		_fullscreen = bool(config.get_value("display", "fullscreen", false))
	if not COPY.has(language):
		language = "en"
	_volume_value = clampf(_volume_value, 0.0, 100.0)


func _save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("ui", "language", language)
	config.set_value("audio", "volume", _volume_value)
	config.set_value("display", "fullscreen", _fullscreen)
	config.save(SETTINGS_FILE)


func _apply_audio() -> void:
	var bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(_volume_value / 100.0, 0.0001)))
	AudioServer.set_bus_mute(bus, _volume_value <= 0.0)


func _on_volume_changed(value: float) -> void:
	_volume_value = value
	_apply_audio()


func _on_fullscreen_toggled(pressed: bool) -> void:
	_fullscreen = pressed
	if pressed:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	_save_settings()
