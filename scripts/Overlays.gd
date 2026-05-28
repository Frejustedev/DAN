extends CanvasLayer

# Conteneur racine de tous les overlays.

@onready var intro: Control = $Intro
@onready var win: Control = $Win
@onready var loading: Control = $Loading
@onready var trap: Control = $Trap
@onready var scores: Control = $Scores
@onready var trophies: Control = $Trophies
@onready var settings: Control = $Settings
@onready var story: Control = $Story
@onready var tutorial: Control = $Tutorial
@onready var codex: Control = $Codex
@onready var trophy_toast: Label = $TrophyToast


func _ready() -> void:
	intro.visible = true
	win.visible = false
	loading.visible = false
	trap.visible = false
	scores.visible = false
	trophies.visible = false
	settings.visible = false
	story.visible = false
	tutorial.visible = false
	codex.visible = false
	trophy_toast.visible = false
	Store.trophy_unlocked.connect(_on_trophy_unlocked)
	Store.hidden_level_unlocked.connect(_on_hidden_level_unlocked)
	Store.fragment_unlocked.connect(_on_fragment_unlocked)


func _on_trophy_unlocked(name: String) -> void:
	_show_toast("🏆 Trophée débloqué : %s" % _pretty_trophy(name))
	Audio.play_trophy()


func _on_hidden_level_unlocked(level: int) -> void:
	const Mys = preload("res://scripts/Mysteries.gd")
	var info: Dictionary = Mys.HIDDEN_LEVELS.get(level, {})
	var name: String = info.get("name", "Temple mystère")
	_show_toast("✶ Temple caché révélé : %s" % name)
	Audio.play_hidden_reveal()


func _on_fragment_unlocked(_id: int) -> void:
	_show_toast("✶ Un nouveau fragment du Codex est apparu")
	Audio.play_fragment_unlock()


func _pretty_trophy(name: String) -> String:
	# Le panneau Trophies expose TROPHY_LABELS comme const ; on l'attrape via reflection
	if trophies != null:
		var pair = trophies.TROPHY_LABELS.get(name, null) if "TROPHY_LABELS" in trophies else null
		if pair != null:
			return pair[0]
	return name


func _show_toast(text: String) -> void:
	trophy_toast.text = text
	trophy_toast.modulate = Color(1, 1, 1, 0)
	trophy_toast.visible = true
	var tw := create_tween()
	tw.tween_property(trophy_toast, "modulate:a", 1.0, 0.35)
	tw.tween_interval(2.6)
	tw.tween_property(trophy_toast, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func(): trophy_toast.visible = false)
