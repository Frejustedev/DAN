extends Control

# Tutoriel : un Temple 0 scripté avec bulles d'aide pas-à-pas.
# Grille 4x4 toute ouverte, 1 autel doré, 1 Source en haut à gauche.
# Le joueur apprend les 3 règles fondamentales : avancer, allumer, refermer.

signal finished()

@onready var bubble: PanelContainer = $Bubble
@onready var bubble_text: RichTextLabel = $Bubble/Margin/Stack/Text
@onready var bubble_next: Button = $Bubble/Margin/Stack/Next
@onready var skip_btn: Button = $TopBar/Skip

# Référence injectée par Main.gd
var state = null

const STEPS := [
	{
		"text": "[center][b][color=#e9c46a]Bienvenue, éclat.[/color][/b][/center]\n\n"
			+ "Voici [b]Dan[/b], le serpent qui dort. Il est lové sur la "
			+ "[color=#e9c46a]Source dorée[/color] en haut à gauche du temple.\n\n"
			+ "Une seule règle pour commencer : il [i]avance[/i], il ne recule pas.",
		"trigger": "next",
		"button_text": "Le réveiller",
	},
	{
		"text": "[center][b]Fais avancer Dan d'un pas.[/b][/center]\n\n"
			+ "Glisse vers la droite (ou tape la touche [b]→[/b] / [b]D[/b]).\n\n"
			+ "[color=#9b6bff][i]Tu peux aussi taper sur le pavé directionnel en bas.[/i][/color]",
		"trigger": "snake_size_2",
		"button_text": "",
	},
	{
		"text": "[center][color=#46d8c0]Parfait.[/color][/center]\n\n"
			+ "Chaque pas que fait Dan devient son [b]corps[/b]. Il ne pourra plus marcher dessus.\n\n"
			+ "[b]Continue d'avancer jusqu'à l'autel doré.[/b]",
		"trigger": "altar_lit",
		"button_text": "",
	},
	{
		"text": "[center][color=#e9c46a][b]L'autel s'est allumé.[/b][/color][/center]\n\n"
			+ "Le serpent a fait son offrande. Maintenant il doit refermer le cycle.\n\n"
			+ "[b]Ramène Dan jusqu'à toucher la Source par un côté.[/b]\n"
			+ "C'est l'Ouroboros — le serpent qui se mord la queue.",
		"trigger": "won",
		"button_text": "",
	},
	{
		"text": "[center][b][color=#e9c46a]ᛜ  Ouroboros refermé  ᛜ[/color][/b][/center]\n\n"
			+ "Tu connais le cycle. Tous les temples qui t'attendent ne sont que des variations de ce souffle.\n\n"
			+ "Au Temple IV, les écailles s'éveilleront. À partir du XLI, la Source voyagera. Au LXI, le temps pressera. Au LXXXI, le sol entier dansera.\n\n"
			+ "[i]Va. Dangbé t'attend.[/i]",
		"trigger": "next",
		"button_text": "Entrer dans le voyage",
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
	# Fondu propre entre étapes
	var tw_out := create_tween()
	tw_out.tween_property(bubble, "modulate:a", 0.0, 0.18)
	tw_out.tween_callback(func():
		bubble_text.text = s.text
		var has_btn: bool = (s.trigger == "next")
		bubble_next.visible = has_btn
		if has_btn and s.has("button_text") and str(s.button_text) != "":
			bubble_next.text = str(s.button_text)
		var tw_in := create_tween()
		tw_in.tween_property(bubble, "modulate:a", 1.0, 0.30))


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
