extends Control

# Panneau de réglages : son, musique, accessibilité.

@onready var sfx_btn: CheckButton = $Panel/Sfx
@onready var music_btn: CheckButton = $Panel/Music
@onready var access_btn: CheckButton = $Panel/Accessibility
@onready var meditation_btn: CheckButton = $Panel/Meditation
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
	wipe_btn.pressed.connect(_on_wipe_pressed)
	close_btn.pressed.connect(func(): hide())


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
