extends Control

# Panneau de réglages : son, musique, accessibilité.

@onready var sfx_btn: CheckButton = $Panel/Sfx
@onready var music_btn: CheckButton = $Panel/Music
@onready var access_btn: CheckButton = $Panel/Accessibility
@onready var meditation_btn: CheckButton = $Panel/Meditation
@onready var meditation_label: Label = $Panel/MeditationLabel
@onready var meditation_slider: HSlider = $Panel/MeditationSlider
@onready var wipe_btn: Button = $Panel/Wipe
@onready var close_btn: Button = $Panel/Close


func _ready() -> void:
	sfx_btn.button_pressed = bool(Store.get_setting("sfx", true))
	music_btn.button_pressed = bool(Store.get_setting("music", false))
	access_btn.button_pressed = bool(Store.get_setting("accessibility_symbols", false))
	meditation_btn.button_pressed = bool(Store.get_setting("meditation_mode", false))

	sfx_btn.toggled.connect(func(on: bool):
		Store.set_setting("sfx", on)
		Audio.set_enabled(on))
	music_btn.toggled.connect(func(on: bool):
		Store.set_setting("music", on)
		Audio.set_music(on))
	access_btn.toggled.connect(func(on: bool):
		Store.set_setting("accessibility_symbols", on))
	meditation_btn.toggled.connect(func(on: bool):
		Store.set_setting("meditation_mode", on))
	# Slider granulaire de méditation
	var initial: float = float(Store.get_setting("meditation_factor", 1.0))
	meditation_slider.value = initial
	_update_meditation_label(initial)
	meditation_slider.value_changed.connect(func(v: float):
		Store.set_setting("meditation_factor", v)
		_update_meditation_label(v))
	wipe_btn.pressed.connect(_on_wipe_pressed)
	close_btn.pressed.connect(func(): hide())


func _update_meditation_label(v: float) -> void:
	var qualifier := ""
	if v <= 1.0:
		qualifier = "normal"
	elif v <= 1.5:
		qualifier = "détendu"
	elif v <= 2.25:
		qualifier = "méditatif"
	else:
		qualifier = "très détendu"
	meditation_label.text = "Détente des chronos : %.2f×  (%s)" % [v, qualifier]


func _on_wipe_pressed() -> void:
	# Réinitialise la sauvegarde après confirmation simple (un second clic).
	if wipe_btn.text == "Effacer toute la sauvegarde":
		wipe_btn.text = "Cliquez à nouveau pour confirmer"
		wipe_btn.modulate = Color(1, 0.5, 0.5, 1)
	else:
		Store.wipe_save()
		wipe_btn.text = "Effacé."
		wipe_btn.modulate = Color(1, 1, 1, 0.6)
		wipe_btn.disabled = true
