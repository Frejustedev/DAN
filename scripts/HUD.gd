extends CanvasLayer

# HUD enrichi V3.1 : nom du temple + acte, autels, offrandes, pas, temps,
# pastille écaille, badges de mécanismes actifs.

const TEMPLE_NAMES_RO := [
	"", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X",
	"XI", "XII", "XIII", "XIV", "XV", "XVI", "XVII", "XVIII", "XIX", "XX",
	"XXI", "XXII", "XXIII", "XXIV", "XXV", "XXVI", "XXVII", "XXVIII", "XXIX", "XXX",
	"XXXI", "XXXII", "XXXIII", "XXXIV", "XXXV", "XXXVI", "XXXVII", "XXXVIII", "XXXIX", "XL",
	"XLI", "XLII", "XLIII", "XLIV", "XLV", "XLVI", "XLVII", "XLVIII", "XLIX", "L",
	"LI", "LII", "LIII", "LIV", "LV", "LVI", "LVII", "LVIII", "LIX", "LX",
	"LXI", "LXII", "LXIII", "LXIV", "LXV", "LXVI", "LXVII", "LXVIII", "LXIX", "LXX",
	"LXXI", "LXXII", "LXXIII", "LXXIV", "LXXV", "LXXVI", "LXXVII", "LXXVIII", "LXXIX", "LXXX",
	"LXXXI", "LXXXII", "LXXXIII", "LXXXIV", "LXXXV", "LXXXVI", "LXXXVII", "LXXXVIII", "LXXXIX", "XC",
	"XCI", "XCII", "XCIII", "XCIV", "XCV", "XCVI", "XCVII", "XCVIII", "XCIX", "C",
]

const ACT_NAMES := ["", "Acte I — Le Souffle de la Source",
	"Acte II — L'Éveil des Écailles",
	"Acte III — Les Vents Mouvants",
	"Acte IV — Le Pacte du Temps",
	"Acte V — Le Cycle Total"]

const PAL_NAMES := ["rose", "or", "turquoise"]
const PAL := [Color("ff6ea9"), Color("f4c54f"), Color("46d8c0")]

var state

@onready var temple_label: Label = $Top/Stack/Header/TempleBlock/Temple
@onready var acte_label: Label = $Top/Stack/Header/TempleBlock/Acte
@onready var altar_label: Label = $Top/Stack/Header/Center/Autels
@onready var offrandes_box: HBoxContainer = $Top/Stack/Header/Center/Offrandes
@onready var steps_label: Label = $Top/Stack/Header/StatsBlock/Steps
@onready var time_label: Label = $Top/Stack/Header/StatsBlock/Time
@onready var hint_button: Button = $Top/Stack/Header/HintButton
@onready var m_ecaille: Label = $Top/Stack/StatusRow/Mechanisms/MEcaille
@onready var m_source: Label = $Top/Stack/StatusRow/Mechanisms/MSource
@onready var m_timer: Label = $Top/Stack/StatusRow/Mechanisms/MTimer
@onready var m_ground: Label = $Top/Stack/StatusRow/Mechanisms/MGround
@onready var scale_chip: Control = $Top/Stack/StatusRow/Scale
@onready var scale_dot: ColorRect = $Top/Stack/StatusRow/Scale/Dot
@onready var scale_label: Label = $Top/Stack/StatusRow/Scale/Name
@onready var message_label: Label = $Bottom/Message
@onready var whisper_label: Label = $Top/Stack/Whisper

# Fonte italique pour le chuchotement (chargée à chaud)
var _italic_font: Font

var temple_start_ms: int = 0
var temple_timer_running: bool = false


func _ready() -> void:
	# Charge la fonte italique pour les chuchotements
	if ResourceLoader.exists("res://fonts/CormorantGaramond-Italic.ttf"):
		_italic_font = load("res://fonts/CormorantGaramond-Italic.ttf") as Font
		if _italic_font != null and whisper_label != null:
			whisper_label.add_theme_font_override("font", _italic_font)


func _process(_delta: float) -> void:
	if temple_timer_running:
		var elapsed: int = Time.get_ticks_msec() - temple_start_ms
		time_label.text = _format_time_short(elapsed)


func show_whisper(text: String, duration: float = 8.0) -> void:
	if whisper_label == null:
		return
	if text.is_empty():
		whisper_label.text = ""
		whisper_label.modulate.a = 0.0
		return
	whisper_label.text = "« " + text + " »"
	whisper_label.modulate = Color(1, 1, 1, 0)
	# Fondu plein, hold, puis fondu vers une alpha permanente faible
	var tw := create_tween()
	tw.tween_property(whisper_label, "modulate:a", 1.0, 1.0)
	tw.tween_interval(max(0.5, duration - 2.5))
	tw.tween_property(whisper_label, "modulate:a", 0.32, 1.5)
	# Reste à 32% d'opacité — le chuchotement persiste discrètement


func _format_time_short(ms: int) -> String:
	var total_s: int = ms / 1000
	var m: int = total_s / 60
	var s: int = total_s % 60
	return "%02d:%02d" % [m, s]


# ---------- API publique ----------

func set_temple(level: int) -> void:
	if level <= 0:
		temple_label.text = ""
		acte_label.text = "Tutoriel" if level == 0 else ""
		return
	if level <= 100:
		temple_label.text = "Temple " + TEMPLE_NAMES_RO[level]
	elif level >= 200:
		# Mode Infini : afficher le numéro de manche
		temple_label.text = "♾ Manche %d" % (level - 199)
	else:
		temple_label.text = "Temple ?"
	# Acte
	var act: int = 0
	if level >= 1 and level <= 20:
		act = 1
	elif level <= 40:
		act = 2
	elif level <= 60:
		act = 3
	elif level <= 80:
		act = 4
	elif level <= 100:
		act = 5
	if level >= 200:
		acte_label.text = "Mode Infini"
	elif level > 100:
		acte_label.text = "Temple mystère"
	elif act > 0:
		acte_label.text = ACT_NAMES[act]
	else:
		acte_label.text = ""


func set_altars_progress(lit: int, total: int) -> void:
	altar_label.text = "Autels  %d / %d" % [lit, total]


func set_offrandes(off: int) -> void:
	for i in offrandes_box.get_child_count():
		var lab: Label = offrandes_box.get_child(i)
		if i < off:
			lab.text = "●"
			lab.modulate = Color(1, 1, 1, 1)
		else:
			lab.text = "○"
			lab.modulate = Color(0.7, 0.6, 0.85, 0.55)


func set_step_count(n: int) -> void:
	if n == 1:
		steps_label.text = "1  pas"
	else:
		steps_label.text = "%d  pas" % n


func start_temple_timer() -> void:
	temple_start_ms = Time.get_ticks_msec()
	temple_timer_running = true
	time_label.text = "00:00"


func stop_temple_timer() -> void:
	temple_timer_running = false


func set_color_mode(active: bool) -> void:
	scale_chip.visible = active
	m_ecaille.visible = active


func set_mechanisms(source_mobile: bool, timer_altars: bool, neutral_colors: bool) -> void:
	m_source.visible = source_mobile
	m_timer.visible = timer_altars
	m_ground.visible = neutral_colors


func set_next_color(idx: int) -> void:
	if idx < 0 or idx >= 3:
		return
	if not scale_chip.visible:
		return
	scale_dot.color = PAL[idx]
	scale_label.text = PAL_NAMES[idx]


func flash_message(txt: String, secs: float = 2.4) -> void:
	message_label.text = txt
	message_label.modulate = Color(1, 1, 1, 1)
	var tween := create_tween()
	tween.tween_property(message_label, "modulate:a", 0.0, secs)
