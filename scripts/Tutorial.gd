extends Control

# Tutoriel : un Temple 0 scripté avec bulles d'aide pas-à-pas.
# La grille est 4x4, toute ouverte, 1 autel. Le serpent y apprend les
# 3 règles de base (avancer, allumer, refermer l'Ouroboros).

signal finished()

@onready var bubble: PanelContainer = $Bubble
@onready var bubble_text: RichTextLabel = $Bubble/Margin/Text
@onready var bubble_next: Button = $Bubble/Margin/Next
@onready var skip_btn: Button = $TopBar/Skip

# Référence injectée par Main.gd
var state = null

const STEPS := [
	{
		"text": "Voici [b]Dan[/b], le serpent qui dort. Il est lové sur la "
			+ "[color=#e9c46a]Source dorée[/color], en haut à gauche.\n\n"
			+ "Une seule règle compte au début : il avance, [i]il ne recule pas[/i].",
		"trigger": "next",
	},
	{
		"text": "[b]Fais-le avancer d'un pas vers la droite[/b] (touche → ou "
			+ "glissement vers la droite).",
		"trigger": "snake_size_2",
	},
	{
		"text": "Bien. Chaque pas devient son corps. Il ne pourra plus marcher dessus.\n\n"
			+ "[b]Continue d'avancer vers l'autel doré.[/b]",
		"trigger": "altar_lit",
	},
	{
		"text": "[color=#e9c46a]L'autel s'est allumé.[/color]\n\n"
			+ "Maintenant, [b]ramène Dan jusqu'à toucher la Source par un côté[/b] : "
			+ "c'est l'Ouroboros — quand le serpent se mord la queue.",
		"trigger": "won",
	},
	{
		"text": "[b]ᛜ  Ouroboros  ᛜ[/b]\n\n"
			+ "Tu connais le cycle. Les 100 temples qui t'attendent ne sont "
			+ "que des variations sur ce souffle.\n\n"
			+ "Va. Dangbé t'attend.",
		"trigger": "next",
	},
]

var step_index: int = 0


func _ready() -> void:
	bubble_next.pressed.connect(_on_next)
	skip_btn.pressed.connect(_on_skip)
	if state != null:
		state.moved.connect(_on_moved)
		state.altar_lit.connect(_on_altar_lit)
		state.won.connect(_on_won)
	_show_step(0)


func _show_step(idx: int) -> void:
	step_index = idx
	if idx >= STEPS.size():
		emit_signal("finished")
		return
	var s: Dictionary = STEPS[idx]
	bubble_text.text = s.text
	# Bouton Suivant visible uniquement pour les étapes "next"
	bubble_next.visible = s.trigger == "next"


func _on_next() -> void:
	_show_step(step_index + 1)


func _on_moved(_prev: Vector2i, _new: Vector2i) -> void:
	if step_index == 1 and state.snake.size() >= 2:
		_show_step(2)


func _on_altar_lit(_cell: Vector2i) -> void:
	if step_index == 2:
		_show_step(3)


func _on_won() -> void:
	if step_index == 3:
		_show_step(4)


func _on_skip() -> void:
	Store.set_setting("tutorial_done", true)
	emit_signal("finished")


func mark_done() -> void:
	Store.set_setting("tutorial_done", true)


# Construit la grille du Temple 0 (4×4 toute ouverte, 1 autel en (3,2)).
static func build_tutorial_data() -> Dictionary:
	var cols := 4
	var rows := 4
	var open_set := {}
	for y in rows:
		for x in cols:
			open_set[Vector2i(x, y)] = true
	var start := Vector2i(0, 0)
	var solution: Array = [
		Vector2i(0, 0),
		Vector2i(1, 0),
		Vector2i(2, 0),
		Vector2i(3, 0),
		Vector2i(3, 1),
		Vector2i(3, 2),
		Vector2i(2, 2),
		Vector2i(1, 2),
		Vector2i(0, 2),
		Vector2i(0, 1),
	]
	var altars: Array = [{"cell": Vector2i(3, 2), "color": -1, "max_step": -1}]
	var amap: Dictionary = {Vector2i(3, 2): {"color": -1, "max_step": -1}}
	return {
		"level": 0,
		"act": 0,
		"cols": cols,
		"rows": rows,
		"start": start,
		"open_set": open_set,
		"altars": altars,
		"amap": amap,
		"color_mode": false,
		"cell_colors": {},
		"has_timer_altars": false,
		"has_moving_source": false,
		"has_neutral_cell_colors": false,
		"solution": solution,
	}
